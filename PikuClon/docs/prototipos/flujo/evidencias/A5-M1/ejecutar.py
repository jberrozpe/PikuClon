"""Run sequentially on Windows without extra dependencies; sample Godot child memory."""
import argparse
import csv
import ctypes as C
from ctypes import wintypes as W
import pathlib
import subprocess
import time
import shutil
import json

HERE = pathlib.Path(__file__).resolve().parent
PROJECT = HERE.parents[4]
SCENE = 'res://escenas/prototipos/a4_m5/valle.tscn'

class Counters(C.Structure):
    _fields_ = [('cb', W.DWORD), ('PageFaultCount', W.DWORD)] + [
        (name, C.c_size_t) for name in ('PeakWorkingSetSize', 'WorkingSetSize',
        'QuotaPeakPagedPoolUsage', 'QuotaPagedPoolUsage', 'QuotaPeakNonPagedPoolUsage',
        'QuotaNonPagedPoolUsage', 'PagefileUsage', 'PeakPagefileUsage', 'PrivateUsage')]

kernel = C.WinDLL('kernel32', use_last_error=True)
psapi = C.WinDLL('psapi', use_last_error=True)
kernel.OpenProcess.argtypes = [W.DWORD, W.BOOL, W.DWORD]
kernel.OpenProcess.restype = W.HANDLE
kernel.CloseHandle.argtypes = [W.HANDLE]
psapi.GetProcessMemoryInfo.argtypes = [W.HANDLE, C.POINTER(Counters), W.DWORD]
psapi.GetProcessMemoryInfo.restype = W.BOOL


def run(label, width, height, mode):
    prefix = HERE / label
    pid_file = pathlib.Path(str(prefix) + '-pid.txt')
    if pid_file.exists():
        raise FileExistsError(pid_file)
    exe = shutil.which('godot_console.exe')
    command = [exe, '--path', str(PROJECT), '--script', str(HERE / 'medicion.gd'),
               '--scene', SCENE, '--resolution', f'{width}x{height}', '--log-file',
               str(prefix) + '.log', '--', str(prefix), str(width), str(height), mode]
    print('RUN', label, flush=True)
    start = time.perf_counter()
    handle = None
    capture = False
    with open(str(prefix) + '-stdout.log', 'w', encoding='utf-8') as log, open(str(prefix) + '-memory.csv', 'w', newline='') as memory:
        writer = csv.writer(memory)
        writer.writerow(['seconds_from_launch', 'working_set_bytes', 'peak_working_set_bytes', 'private_bytes', 'peak_commit_bytes'])
        proc = subprocess.Popen(command, cwd=PROJECT, stdout=log, stderr=subprocess.STDOUT)
        while proc.poll() is None:
            if handle is None and pid_file.exists():
                try:
                    pid = int(pid_file.read_text().strip())
                    handle = kernel.OpenProcess(0x0400 | 0x0010, False, pid)
                except ValueError:
                    pass
            if handle:
                log_path = pathlib.Path(str(prefix) + '.log')
                if log_path.exists():
                    capture = 'CAPTURE_START' in log_path.read_text(encoding='utf-8', errors='replace')
                if not capture:
                    values = Counters()
                    values.cb = C.sizeof(values)
                    if psapi.GetProcessMemoryInfo(handle, C.byref(values), values.cb):
                        writer.writerow([round(time.perf_counter() - start, 3), values.WorkingSetSize,
                                         values.PeakWorkingSetSize, values.PrivateUsage, values.PeakPagefileUsage])
                        memory.flush()
            if time.perf_counter() - start > 150:
                proc.terminate()
                raise TimeoutError(label)
            time.sleep(.2)
        if handle:
            kernel.CloseHandle(handle)
    print('DONE', label, proc.returncode, round(time.perf_counter() - start, 2), flush=True)
    if proc.returncode != 0 or not pathlib.Path(str(prefix) + '-frames.csv').is_file():
        raise RuntimeError(label)


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('runs', nargs='*', choices=['1080', '1440', '1080-unlimited', '1440-unlimited'])
    args = parser.parse_args()
    for label in args.runs or ['1080', '1440', '1080-unlimited', '1440-unlimited']:
        size = (1920, 1080) if label.startswith('1080') else (2560, 1440)
        run(label, *size, 'unlimited' if label.endswith('unlimited') else 'capped')
