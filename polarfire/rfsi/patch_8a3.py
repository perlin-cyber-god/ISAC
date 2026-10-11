s = open("scanner.py").read()
old = "            self.peaks = [self.g0 + p * 1e3 for p in pk]"
new = "            self.peaks = [self.g0 + (max(p - 31, 0) + int(np.argmax(self.medS[max(p - 31, 0):p + 32]))) * 1e3 for p in pk]"
assert s.count(old) == 1, "pattern not found"
open("scanner.py", "w").write(s.replace(old, new)); print("patched scanner.py (steady peak = max of the 9 kHz spectrum within +/-31 kHz)")
