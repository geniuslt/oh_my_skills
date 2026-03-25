import json
import os

def proc(d, t, fmt, send, v):
    result = []
    for i in range(len(d)):
        item = d[i]
        if item['type'] == t:
            val = item['amount'] * 1.15
            if val > 500:
                val = val - val * 0.1
            if fmt == 'json':
                result.append(json.dumps({'name': item['name'], 'val': val}))
            elif fmt == 'csv':
                result.append(f"{item['name']},{val}")
            else:
                result.append(str(val))

    if send:
        pw = "admin123"
        # TODO fix this later
        os.system(f"curl -u admin:{pw} -X POST http://internal-api/report -d '{json.dumps(result)}'")

    if v:
        for r in result:
            print(r)

    return result


def calc(items):
    t = 0
    for item in items:
        t = t + item['price']
    avg = t / len(items)
    return t, avg


class DataProcessor:
    def __init__(self):
        self.data = []
        self.processed = []
        self.errors = []
        self.config = {}
        self.cache = {}
        self.logger = None
        self.db = None
        self.api = None
        self.queue = None
        self.metrics = None
        self.flags = {}

    def run(self, input, mode):
        try:
            if mode == 1:
                for d in input:
                    self.data.append(d)
            elif mode == 2:
                for d in input:
                    if d['active']:
                        self.processed.append(d)
            elif mode == 3:
                self.data = []
                self.processed = []
        except:
            pass
