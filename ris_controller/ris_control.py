import time
import serial

PORT = (
    "/dev/serial/by-id/"
    "usb-FTDI_FT231X_USB_UART_D30FBB5S-if00-port0"
)

BAUDRATE = 115200
READ_TIMEOUT = 2


class OpenSourceRIS:
    def __init__(self, port=PORT):
        self.ser = serial.Serial(
            port=port,
            baudrate=BAUDRATE,
            timeout=READ_TIMEOUT,
            bytesize=serial.EIGHTBITS,
            parity=serial.PARITY_NONE,
            stopbits=serial.STOPBITS_ONE,
            rtscts=False,
            dsrdtr=False,
            xonxoff=False,
        )

        time.sleep(0.3)
        self.ser.reset_input_buffer()

    def command(self, cmd):
        """Send a newline-terminated ASCII command."""
        self.ser.write((cmd + "\n").encode("ascii"))
        self.ser.flush()

        response = self.ser.readline().decode(
            "ascii", errors="replace"
        ).strip()

        return response

    def read_pattern(self):
        """Read the 256-bit RIS configuration."""
        response = self.command("?Pattern")

        if not response.upper().startswith("#0X"):
            raise RuntimeError(
                f"Unexpected pattern response: {response!r}"
            )

        hex_pattern = response[3:]

        if len(hex_pattern) != 64:
            raise RuntimeError(
                f"Expected 64 hex digits, got {len(hex_pattern)}"
            )

        return int(hex_pattern, 16)

    def set_pattern(self, pattern):
        """Set the RIS pattern using a 256-bit integer."""
        if not 0 <= pattern < (1 << 256):
            raise ValueError("Pattern must fit in 256 bits")

        hex_pattern = f"{pattern:064X}"
        response = self.command(f"!0x{hex_pattern}")

        if response.upper() != "#OK":
            raise RuntimeError(
                f"RIS did not confirm pattern update: {response!r}"
            )

        return response

    def close(self):
        self.ser.close()


def main():
    ris = OpenSourceRIS()

    try:
        original = ris.read_pattern()

        print(f"Original pattern: 0x{original:064X}")
        print(f"Active elements: {original.bit_count()}/256")

        # Test the least-significant bit.
        # According to the README, this corresponds to element 256.
        test_pattern = original ^ 1

        print("\nTesting a single-element change...")
        ris.set_pattern(test_pattern)

        measured = ris.read_pattern()

        if measured != test_pattern:
            raise RuntimeError(
                "Readback differs from the requested test pattern"
            )

        print("Single-element pattern verified.")

    finally:
        # Restore the original pattern whenever it was read successfully.
        try:
            if "original" in locals():
                ris.set_pattern(original)
                restored = ris.read_pattern()

                if restored == original:
                    print("Original pattern restored and verified.")
                else:
                    print("WARNING: Restored pattern does not match.")
        finally:
            ris.close()


if __name__ == "__main__":
    main()
