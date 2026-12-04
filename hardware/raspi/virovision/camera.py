"""Capture from the AI Camera (IMX500) with picamera2, or a synthetic source when there is no camera.

The photo comes out already reduced to 1024 px on its longest side and JPEG at quality 70, an exact
mirror of what the app used to do before uploading to the cloud: that way what is measured over BLE
is what would really travel (~53 KB), and the scaling is done by the ISP, not by Python. Without a
camera, `measure` sends random bytes of the requested size: throughput does not look at the content,
so the spike runs on a bare board.
"""

from __future__ import annotations

import io
import logging
import os
import threading
from pathlib import Path
from typing import Optional

log = logging.getLogger(__name__)

MAX_LONG_SIDE = 1024
JPEG_QUALITY = 70
WATCH_FPS = 15.0
"""Frames per second asked of the sensor in bus mode. The IMX500 runs yolo11n at about that rate, and
asking for more only adds frames the Pi drops."""
FULL_RES_BUFFERS = 4
"""Buffers when the sensor runs at full resolution (`full_res=True`). Each raw one is ~15 MB instead of
~4 MB, and eight of them is a quarter of a 512 MB board; the frame loop holds one at a time and copies
what it keeps, so four are enough."""
# A normal capture takes 200-500 ms; 8 s is "something jammed", not "it is slow". The app waits 20.
CAPTURE_TIMEOUT_S = 8.0
CLOSE_TIMEOUT_S = 10.0
"""How long closing the sensor may take before the camera is given up for this process. Closing a
healthy camera takes well under a second; a jammed one can block in `stop()` forever, and it does it
**holding the capture lock**, so every photo after it waits in silence (2026-09-23: the phone got
nothing, not even an error, and bus mode got no frames)."""
SETTLE_FRAMES = 6
"""Frames thrown away after waking a paused camera for a single photo, so exposure and white balance
have converged before the one that is kept (~0.4 s at WATCH_FPS)."""


def _exit_for_systemd() -> None:
    """Ends the process so systemd starts a fresh one (`Restart=always`). A dying process is the one
    thing that makes the kernel release a camera that libcamera will not let go of."""
    logging.shutdown()
    os._exit(1)


class CameraNotReady(RuntimeError):
    """The camera has not finished starting, or never will. It is its own type so the HTTP server can
    answer 503 ("no camera right now") instead of a 500 that reads as a crash: since 2026-10-05 the
    camera starts in the background, after the board is already discoverable, and a photo can be asked
    for during that minute."""


class Camera:
    def __init__(
        self,
        long_side: int = MAX_LONG_SIDE,
        quality: int = JPEG_QUALITY,
        model: Optional[Path] = None,
        full_res: bool = False,
    ) -> None:
        self._long_side = long_side
        # Run the sensor in its 4056x3040 mode instead of the 2x2-binned one picamera2 picks for a
        # 1024 px stream. Only bus mode's zoom gains from it (up to 4x of real detail instead of 2x).
        # Measured on the Zero 2 W on 2026-10-22, it does not fit: 10 fps instead of 15, 65 MB left of
        # 415, and the camera frontend timed out at the first bus, which ended in a daemon restart.
        # Kept for a board with more memory, never as the default.
        self._full_res = full_res
        self._quality = quality
        self._model = model
        self._picam = None
        self._imx500 = None
        # True while `start()` runs. Loading the detector into the IMX500 takes about a minute after a
        # boot, and since 2026-10-05 that minute happens with the board already advertising: whoever
        # asks for the camera meanwhile is told it is coming, not that it does not exist.
        self.starting = False
        # One capture at a time: BLE (`photo`) and HTTP (`/photos/latest`) can ask at the same time.
        self._lock = threading.Lock()
        # What to do when the sensor will not even close. Injectable so the tests do not exit.
        self._give_up = _exit_for_systemd
        # Whether the sensor should be streaming (2026-11-07). Streaming at WATCH_FPS with the
        # detector running in the sensor cost 0.9 W of the board's 2.2 W measured at the battery, all
        # of it heat inside a closed case, while idle and nobody looking at a frame. The owner of the
        # modes turns it off in idle (`set_active`); the camera stays configured and the detector
        # stays loaded in the sensor, so turning it back on is a `start()`, not a reload.
        self._active = True
        # True while the stream is stopped because of `_active`. Separate from `_picam` being None,
        # which means the camera itself is gone (failed, restarting) and `available` turns false.
        self._paused = False

    @property
    def available(self) -> bool:
        return self._picam is not None

    def start(self) -> bool:
        """Starts the camera once (it takes ~1 s); capturing afterwards is cheap. Returns False when
        there is no camera or picamera2 is missing, and the daemon carries on without it.

        With a `model` (a `.rpk` for the IMX500) the detector is loaded into the sensor here, at
        startup, and not when the user presses the button: the first firmware upload after a boot
        takes about a minute, and a button that answers a minute later is a broken button. Once
        loaded it stays in the sensor and costs nothing per frame on the Pi.
        """
        self.starting = True
        try:
            return self._start()
        finally:
            self.starting = False

    def _start(self) -> bool:
        try:
            from picamera2 import Picamera2  # late import: it does not exist on the Mac
        except ImportError:
            log.warning("picamera2 is not installed; carrying on without a camera")
            return False
        picam = None
        try:
            # Loaded once per process and reused by every restart (2026-10-06). A restart is about the
            # frames stopping, which is libcamera's side (`Picamera2`); the network sits in the sensor
            # and its handle survives the close. Reloading it on each restart pushed the `.rpk` again
            # and held the capture lock through it, and a watchdog that kept restarting kept every
            # photo waiting behind that. A failed start below drops the handle, so the next try does
            # load it fresh.
            if self._imx500 is None:
                self._imx500 = self._load_model()
            picam = Picamera2() if self._imx500 is None else Picamera2(self._imx500.camera_num)
            width, height = picam.sensor_resolution
            scale = self._long_side / max(width, height)
            size = (int(width * scale) // 2 * 2, int(height * scale) // 2 * 2)
            if self._imx500 is None:
                picam.configure(picam.create_still_configuration(main={"size": size}))
            else:
                # One preview configuration serves both uses: bus mode reads its frames and their
                # metadata, and `capture_jpeg` still encodes the same main stream for the phone.
                # RGB888 leaves the channels in BGR memory order, which is what OpenCV expects.
                extra = {"raw": {"size": (width, height)}} if self._full_res else {}
                picam.configure(
                    picam.create_preview_configuration(
                        main={"size": size, "format": "RGB888"},
                        controls={"FrameRate": WATCH_FPS},
                        buffer_count=FULL_RES_BUFFERS if self._full_res else 8,
                        **extra,
                    )
                )
            picam.options["quality"] = self._quality
            # A restart while idle reopens the sensor without streaming: it was paused before it.
            if self._active:
                picam.start()
            self._paused = not self._active
            self._picam = picam
            log.info(
                "camera ready: sensor %dx%d (mode %s) → %dx%d, JPEG q%d%s%s",
                width,
                height,
                "x".join(str(v) for v in picam.camera_configuration().get("raw", {}).get("size", ("?",))),
                *size,
                self._quality,
                ", detector in the sensor" if self._imx500 is not None else "",
                "" if self._active else ", paused",
            )
            return True
        except Exception as exc:  # picamera2 throws all sorts of things when no camera is attached
            log.warning("could not start the camera (%s); carrying on without it", exc)
            # Opened but not configured or started: closed here, or libcamera keeps the camera
            # acquired by a handle nobody holds, and every later start fails with "busy" until the
            # process dies (2026-10-06).
            if picam is not None and not self._close(picam):
                log.error("the half-started camera did not close in %.0f s", CLOSE_TIMEOUT_S)
            self._imx500 = None
            return False

    def _load_model(self):
        """Uploads the `.rpk` to the sensor. A missing file or a broken load is a warning, not a
        crash: the device still takes photos, and bus mode reports itself as unavailable."""
        if self._model is None:
            return None
        if not Path(self._model).exists():
            log.warning("bus model not found at %s; bus mode will be unavailable", self._model)
            return None
        try:
            from picamera2.devices.imx500 import IMX500

            imx500 = IMX500(str(self._model))
            log.info("detector loaded into the sensor: %s", self._model)
            return imx500
        except Exception as exc:  # noqa: BLE001 — every failure here ends the same way
            log.warning("could not load %s into the sensor (%s); bus mode will be unavailable", self._model, exc)
            return None

    @property
    def active(self) -> bool:
        return self._active

    def set_active(self, active: bool) -> None:
        """Starts or stops the stream (2026-11-07). Stopped, the sensor neither delivers frames nor
        runs the detector, and the Pi does not process them: see `_active`. Idempotent, and remembered
        across restarts and a start still in progress.

        A stop that does not return in CLOSE_TIMEOUT_S is a jammed sensor, handled like a close that
        does not return: the process ends so systemd can start a clean one."""
        with self._lock:
            self._active = active
            picam = self._picam
            if picam is None or self._paused == (not active):
                return
            if active:
                try:
                    picam.start()
                except Exception as exc:  # noqa: BLE001 — reopening is the one recovery there is
                    log.error("the camera did not resume (%s); reopening it", exc)
                    self._restart()
                    return
                self._paused = False
                log.info("camera: streaming")
            elif self._stop_stream(picam):
                self._paused = True
                log.info("camera: paused while idle")
            else:
                log.critical("the camera did not stop in %.0f s; restarting the daemon to free it", CLOSE_TIMEOUT_S)
                self._picam = None
                self._give_up()

    @property
    def sensor(self):
        """The IMX500 handle, or None when no model was loaded. Bus mode asks this before starting."""
        return self._imx500

    def capture_request(self):
        """One frame plus its metadata (which carries the detector's output tensors). The caller MUST
        release it: picamera2 hands out a fixed pool of buffers and a leak stalls the camera.

        It waits as long as it takes, **on purpose**. picamera2 turns each call into a job in a queue;
        asking it to give up after N seconds (`wait=N`) does not cancel that job, it leaves it there to
        swallow the next frame, and the queue only grows. Tried on the board on 2026-09-21 with a 2 s
        limit, it jammed the camera for everything, photos included. A caller who needs to notice a
        camera that stopped delivering watches the clock from outside and calls `restart`."""
        if self._picam is None:
            raise CameraNotReady("the camera is still starting" if self.starting else "camera not started")
        if self._paused:
            # Would wait forever: a stopped stream delivers nothing. The frame loop retries.
            raise CameraNotReady("the camera is paused")
        return self._picam.capture_request()

    def restart(self) -> None:
        """Closes and reopens the sensor, detector included. For a caller that saw the frames stop."""
        with self._lock:
            self._restart()

    def to_stream(self, coords, metadata) -> tuple:
        """Normalized (y1, x1, y2, x2) from the detector -> (x, y, w, h) in pixels of the main stream,
        which is the frame the banner gets cropped from. The ISP crop and scale live in the metadata,
        so this cannot be done with a plain multiplication."""
        return self._imx500.convert_inference_coords(coords, metadata, self._picam)

    def zoom_bounds(self) -> Optional[tuple]:
        """(full crop, smallest useful crop size, frame size) for bus mode's zoom (`zoom.py`), or None
        without a camera. The full crop is `ScalerCropMaximum`: what the frame shows with no zoom. The
        smallest useful crop is where one frame pixel is one pixel of the sensor mode: the binned mode
        has half the sensor's pixels, so it allows half the zoom of the full one."""
        picam = self._picam
        if picam is None:
            return None
        config = picam.camera_configuration()
        frame_w, frame_h = config["main"]["size"]
        raw_w, raw_h = config["raw"]["size"]
        sensor_w, sensor_h = picam.sensor_resolution
        full = tuple(int(v) for v in picam.camera_properties["ScalerCropMaximum"])
        return full, (frame_w * sensor_w / raw_w, frame_h * sensor_h / raw_h), (frame_w, frame_h)

    def set_zoom(self, crop: Optional[tuple]) -> None:
        """Asks the ISP for this crop of the sensor (None: no zoom). It takes effect a couple of frames
        later; each frame's metadata says which crop it really has. The detector in the sensor is not
        affected: its input region is a separate control."""
        picam = self._picam
        if picam is None:
            return
        if crop is None:
            crop = tuple(picam.camera_properties["ScalerCropMaximum"])
        picam.set_controls({"ScalerCrop": tuple(int(v) for v in crop)})

    def capture_jpeg(self, timeout_s: float = CAPTURE_TIMEOUT_S) -> bytes:
        """Blocking (~200-500 ms on the Zero 2 W): call it from an executor.

        With a time cap: on 2026-09-05 a capture never finished (the app waited 20 s and failed) with
        the device in AP mode. If it expires, the camera is restarted for the next one: a
        `capture_file` that does not return leaves libcamera's pipeline jammed until the sensor is
        closed and reopened, and one hung capture can never leave the rest of the session without a
        camera.
        """
        if self._picam is None:
            raise CameraNotReady("the camera is still starting" if self.starting else "camera not started")
        # With a deadline on the lock too: a restart in progress holds it, and a photo that waits
        # behind a restart that never ends is a photo that never answers. Failing says why.
        if not self._lock.acquire(timeout=timeout_s):
            raise TimeoutError(f"the camera is busy restarting; no photo in {timeout_s:.0f} s")
        try:
            picam = self._picam
            if picam is None:
                raise RuntimeError("camera not started")
            result: dict = {}

            # Paused (idle): woken for this one photo and paused again after it. Bus and supermarket
            # modes keep it streaming, so this is the rare path: a photo asked for outside a mode.
            woken = self._paused

            def capture():
                try:
                    if woken:
                        picam.start()
                        for _ in range(SETTLE_FRAMES):
                            picam.capture_metadata()
                    buffer = io.BytesIO()
                    picam.capture_file(buffer, format="jpeg")
                    result["jpeg"] = buffer.getvalue()
                except Exception as exc:  # noqa: BLE001 — reported whole to whoever asked for the photo
                    result["error"] = exc

            thread = threading.Thread(target=capture, name="capture", daemon=True)
            thread.start()
            thread.join(timeout_s)
            if thread.is_alive():
                log.error("the capture did not finish in %.0f s; restarting the camera", timeout_s)
                self._restart()
                raise TimeoutError(f"the camera did not deliver the photo in {timeout_s:.0f} s")
            if "error" in result:
                log.error("capture failed: %s; restarting the camera", result["error"])
                self._restart()
                raise result["error"]
            if woken and not self._stop_stream(picam):
                log.critical("the camera did not stop in %.0f s; restarting the daemon to free it", CLOSE_TIMEOUT_S)
                self._picam = None
                self._give_up()
            return result["jpeg"]
        finally:
            self._lock.release()

    def _restart(self) -> None:
        """Closes and reopens the sensor. If it cannot reopen, the camera is left as unavailable and
        the daemon carries on (the app says the device has no camera).

        The close has a deadline, in its own thread: a jammed sensor can block in `stop()` for good,
        and this runs under the capture lock. Past CLOSE_TIMEOUT_S nothing in this process can get the
        camera back —libcamera will not open it again while the old handle lives— so the process ends
        and systemd starts a clean one, ~2 s later plus the detector's load. A board that reconnects
        in under a minute is recoverable; one that answers nothing until someone unplugs it is not."""
        picam, self._picam = self._picam, None
        if picam is not None and not self._close(picam):
            log.critical("the camera did not close in %.0f s; restarting the daemon to free it", CLOSE_TIMEOUT_S)
            self._give_up()
            return
        self.start()

    @staticmethod
    def _stop_stream(picam) -> bool:
        """`picam.stop()` with a deadline, in its own thread, for the same reason as `_close`."""

        def stop():
            try:
                picam.stop()
            except Exception as exc:  # noqa: BLE001
                log.warning("while stopping the camera: %s", exc)

        stopper = threading.Thread(target=stop, name="camera-stop", daemon=True)
        stopper.start()
        stopper.join(CLOSE_TIMEOUT_S)
        return not stopper.is_alive()

    @staticmethod
    def _close(picam) -> bool:
        """Stops and closes `picam` with a deadline, in its own thread: a jammed sensor can block in
        `stop()` for good. Returns False when it did not finish in CLOSE_TIMEOUT_S."""

        def close():
            try:
                picam.stop()
                picam.close()
            except Exception as exc:  # noqa: BLE001
                log.warning("while closing the camera: %s", exc)

        closer = threading.Thread(target=close, name="camera-close", daemon=True)
        closer.start()
        closer.join(CLOSE_TIMEOUT_S)
        return not closer.is_alive()


def synthetic_payload(byte_count: int) -> bytes:
    return os.urandom(byte_count)
