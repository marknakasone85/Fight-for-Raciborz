"""Made-up games for tests/badwifi.sh: python3 tests/liar.py PORT SECONDS. Nonsense and invented games, to this computer only."""
import json, socket, sys, time
port, secs = int(sys.argv[1]), float(sys.argv[2])
s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
tag = open("autoload/net.gd", encoding="utf-8").read().split('const TAG := "')[1].split('"')[0]
end = time.time() + secs
n = 0
while time.time() < end:
    for i in range(25):
        n += 1
        d = {"tag": tag, "u": "x", "v": "r1", "s": "made-up-%d" % (n % 60), "host": "A\nB" * 40, "port": 1e300, "players": [1], "in_game": 1, "code": {}}
        s.sendto(json.dumps(d).encode(), ("127.0.0.1", port))
        s.sendto(b"\xff\x00[[[[", ("127.0.0.1", port))
    time.sleep(0.3)
