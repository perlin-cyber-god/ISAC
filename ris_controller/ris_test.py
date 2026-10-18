import serial
import time

PORT = "/dev/serial/by-id/usb-FTDI_FT231X_USB_UART_D30FBB5S-if00-port0"

try:
    with serial.Serial(
        PORT,
        baudrate=115200,
        bytesize=serial.EIGHTBITS,
        parity=serial.PARITY_NONE,
        stopbits=serial.STOPBITS_ONE,
        timeout=2
    ) as ser:

        time.sleep(1)
        ser.reset_input_buffer()

        print("Connected to RIS controller:", PORT)

        ser.write(b"?Pattern\n")
        ser.flush()

        time.sleep(0.5)
        response = ser.read_all().decode(errors="replace")

        print("Controller response:", repr(response))

except serial.SerialException as e:
    print("Serial communication error:", e)
