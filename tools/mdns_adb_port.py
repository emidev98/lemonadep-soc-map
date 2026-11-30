#!/usr/bin/env python3
"""Ask an Android device's mDNS responder for its ADB connect port.
Usage: ./mdns_adb_port.py 192.168.178.48
Works across routed L3 (unicast UDP/5353); no multicast needed.
"""
import socket, struct, sys

HOST = sys.argv[1] if len(sys.argv) > 1 else "192.168.178.48"

def qname(n):
    return b"".join(bytes([len(x)]) + x.encode() for x in n.split(".")) + b"\x00"

def main():
    pkt = struct.pack("!HHHHHH", 0, 0, 1, 0, 0, 0)
    pkt += qname("_adb-tls-connect._tcp.local") + struct.pack("!HH", 255, 0x8001)
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    s.settimeout(3)
    s.sendto(pkt, (HOST, 5353))
    try:
        d, a = s.recvfrom(4096)
    except socket.timeout:
        sys.exit("no mDNS response")
    # SRV record: 00 21 80 01 | ttl[4] | rdlen[2] | prio[2] weight[2] port[2]
    i = d.find(b"\x00\x21\x80\x01")
    if i < 0 or len(d) < i + 16:
        sys.exit("no SRV record")
    print(struct.unpack("!H", d[i + 14:i + 16])[0])

main()
