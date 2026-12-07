import json
from pathlib import Path
import sys


def select(runtimes, device_types):
    runtime = next((item['identifier'] for item in runtimes
                    if item.get('isAvailable') and item.get('version') == '18.5'
                    and '.iOS-' in item['identifier']), None)
    if runtime is None:
        raise RuntimeError('Xcode 16.4 requires an available iOS 18.5 runtime')
    by_name = {item['name']: item['identifier'] for item in device_types}
    compact = next((by_name[name] for name in ('iPhone SE (3rd generation)', 'iPhone 16e', 'iPhone 16', 'iPhone 15')
                    if name in by_name), None)
    large = next((by_name[name] for name in ('iPhone 16 Pro Max', 'iPhone 15 Pro Max', 'iPhone 16 Plus', 'iPhone 15 Plus')
                  if name in by_name), None)
    if compact is None or large is None or compact == large:
        raise RuntimeError('Two supported iPhone sizes are required')
    return runtime, compact, large


if __name__ == '__main__':
    runtimes = json.loads(Path(sys.argv[1]).read_text())['runtimes']
    device_types = json.loads(Path(sys.argv[2]).read_text())['devicetypes']
    print(*select(runtimes, device_types))
