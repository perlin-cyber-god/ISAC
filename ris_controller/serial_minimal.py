import serial
import time

PORT = "/dev/ttyUSB0"

try:
    with serial.Serial(
        port=PORT,
        baudrate=115200,
        bytesize=serial.EIGHTBITS,
        parity=serial.PARITY_NONE,
        stopbits=serial.STOPBITS_ONE,
        timeout=2,
        rtscts=False,
        dsrdtr=False,
        xonxoff=False
    ) as ser:

        print("Serial port opened successfully at 115200 baud.")

        time.sleep(1)
        ser.reset_input_buffer()

        ser.write(b"?Pattern\n")
        ser.flush()

        response = ser.read(512)
        print("Controller response:", repr(response))

except Exception as exc:
    print(f"{type(exc).__name__}: {exc}")
