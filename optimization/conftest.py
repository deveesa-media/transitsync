import sys
from pathlib import Path

# Ensure the parent directory of optimization is on sys.path
root_dir = Path(__file__).resolve().parent
parent_dir = root_dir.parent
if str(parent_dir) not in sys.path:
    sys.path.insert(0, str(parent_dir))
if str(root_dir) not in sys.path:
    sys.path.insert(0, str(root_dir))
