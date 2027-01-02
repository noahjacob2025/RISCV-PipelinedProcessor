import re
import subprocess
from pathlib import Path

TESTBENCH = Path("PipelinedProcessor_tb.sv")
ASSEMBLER = Path("../assembler/assembler")
OUTPUT = Path("../assembler/program.hex")

text = TESTBENCH.read_text()

pattern = r'^\s*asm\(\s*(\d+)\s*,\s*"([^"]+)"\s*\)\s*;'

matches = re.findall(pattern, text, re.MULTILINE)

if len(matches) == 0:
  raise RuntimeError("No assembly instructions found")

memory = ["00000013"] * 128

for address_text, instruction in matches:
  address = int(address_text)

  if address % 4 != 0 or address < 0 or address >= 512:
    raise RuntimeError(f"Invalid instruction address: {address}")

  result = subprocess.run(
    [str(ASSEMBLER), str(address), instruction],
    capture_output=True,
    text=True,
    check=True
  )

  memory[address // 4] = result.stdout.strip()

OUTPUT.write_text("\n".join(memory) + "\n")

print(f"Generated program.hex with {len(matches)} instructions")