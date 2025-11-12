import subprocess
import os


def main():
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    regen_path = os.path.join(root, "regen.sh")
    subprocess.run(["bash", regen_path], check=True)
