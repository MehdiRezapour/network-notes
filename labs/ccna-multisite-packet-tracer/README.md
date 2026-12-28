<div align="center">

# 🏙️ Multi-Site Network in Packet Tracer

**Router-on-a-Stick · SVI · DHCP · VLAN & Trunk · EtherChannel · SSH · Static Routing**

![Level](https://img.shields.io/badge/level-CCNA-blue)
![Platform](https://img.shields.io/badge/platform-Packet%20Tracer-1ba1e2)
![Sites](https://img.shields.io/badge/sites-4-green)

</div>

Four sites connected through one **multilayer core switch**. Three branch sites (Shiraz, Yazd, Tehran) use **router-on-a-stick**; the head office (Tabriz) uses **SVIs** on the core switch. Every site has VLAN 10, VLAN 20 (users) and VLAN 30 (management) with DHCP.

| | |
|---|---|
| **Difficulty** | CCNA |
| **Time** | 60 – 90 minutes |
| **Devices** | 3 × ISR4331 router, 1 × Catalyst 3560 (multilayer), 6 × Catalyst 2960, 12 hosts |
| **Login (all devices)** | user `admin` · password `123` – lab only |

## 🗺️ Topology

![Packet Tracer topology](packet-tracer-topology.png)

*Screenshot of the lab in Packet Tracer (click to zoom). In the original diagram the label next to Switch4 shows `172.19.30.1/24`; its real address is `172.19.30.2`.*

## 🎯 What you will learn

- Build VLANs 10/20/30 with access and 802.1Q trunk ports.
- Route between VLANs with **router-on-a-stick** (branches) and **SVIs** (head office).
- Run **DHCP** on routers and on a multilayer switch.
- Bundle two links with **PAgP EtherChannel**.
- Manage every device over **SSH** from the management VLAN.
- Connect four sites with **static routes** through one core.

## 🔀 How traffic flows

```mermaid
graph TD
    CORE["Switch-core (3560)<br/>Tabriz HQ"]
    CORE -- "10.10.10.0/24" --- RS["r1-shiraz"]
    CORE -- "10.10.20.0/24" --- RY["r1-yazd"]
    CORE -- "10.10.30.0/24" --- RT["r1-tehran"]
    CORE -- "Po1 (PAgP)" --- TB["s1-tabriz"]
    RS -- "ROAS trunk" --- S1S["s1-shiraz"]
    S1S -- "Po1 (PAgP)" --- S2S["s2-shiraz"]
    RY -- "ROAS trunk" --- S1Y["s1-yazd"]
    RT -- "ROAS trunk" --- S1T["s1-tehran"]
    S1T -- "Po1 (PAgP)" --- S2T["s2-tehran"]
```

Every branch router has a **default route** to the core; the core has **one /16 route per site**. Traffic between two branches always crosses the core switch.

## 📐 Addressing

**WAN links (routed ports on the core)**

| Network | Core port | Branch router |
|---------|-----------|---------------|
| `10.10.10.0/24` | Switch-core Fa0/1 = `.2` | r1-shiraz Gi0/0/1 = `.1` |
| `10.10.20.0/24` | Switch-core Fa0/2 = `.1` | r1-yazd Gi0/0/0 = `.2` |
| `10.10.30.0/24` | Switch-core Fa0/3 = `.1` | r1-tehran Gi0/0/0 = `.2` |

**Sites**

| Site | Prefix | Gateway device | VLAN 10 | VLAN 20 | VLAN 30 (mgmt) |
|------|--------|----------------|---------|---------|----------------|
| Shiraz | `172.16.0.0/16` | r1-shiraz (ROAS) | `172.16.10.0/24` | `172.16.20.0/24` | `172.16.30.0/24` |
| Yazd | `172.17.0.0/16` | r1-yazd (ROAS) | `172.17.10.0/24` | `172.17.20.0/24` | `172.17.30.0/24` |
| Tabriz (HQ) | `172.18.0.0/16` | Switch-core (SVI) | `172.18.10.0/24` | `172.18.20.0/24` | `172.18.30.0/24` |
| Tehran | `172.19.0.0/16` | r1-tehran (ROAS) | `172.19.10.0/24` | `172.19.20.0/24` | `172.19.30.0/24` |

The gateway of every VLAN is `.254`. DHCP hands out `.101 – .253` for VLANs 10 and 20 (`.1 – .100` and `.254` are excluded). VLAN 30 is static.

**Management addresses (VLAN 30)**

| Device | Packet Tracer label | Address |
|--------|--------------------|---------|
| s1-shiraz | Switch0 | `172.16.30.1` |
| s2-shiraz | Switch1 | `172.16.30.2` |
| s1-yazd | Switch2 | `172.17.30.1` |
| s1-tabriz | Switch5 | `172.18.30.1` |
| s1-tehran | Switch3 | `172.19.30.1` |
| s2-tehran | Switch4 | `172.19.30.2` |

## 🔌 Cabling

Derived from the configurations (trunk, routed and EtherChannel ports).

| Device A | Port | Device B | Port | Notes |
|----------|------|----------|------|-------|
| Switch-core | Fa0/1 | r1-shiraz | Gi0/0/1 | `10.10.10.0/24` |
| Switch-core | Fa0/2 | r1-yazd | Gi0/0/0 | `10.10.20.0/24` |
| Switch-core | Fa0/3 | r1-tehran | Gi0/0/0 | `10.10.30.0/24` |
| Switch-core | Fa0/4, Fa0/5 | s1-tabriz | Fa0/1, Fa0/2 | Po1 (PAgP) |
| r1-shiraz | Gi0/0/0 | s1-shiraz | Fa0/3 | ROAS trunk |
| s1-shiraz | Fa0/1, Fa0/2 | s2-shiraz | Fa0/1, Fa0/2 | Po1 (PAgP) |
| r1-yazd | Gi0/0/1 | s1-yazd | Fa0/1 | ROAS trunk |
| r1-tehran | Gi0/0/1 | s1-tehran | Fa0/1 | ROAS trunk |
| s1-tehran | Fa0/2, Fa0/3 | s2-tehran | Fa0/1, Fa0/2 | Po1 (PAgP) |

**Hosts and VLANs**

| Switch | Ports | VLAN | Hosts |
|--------|-------|:----:|-------|
| s2-shiraz | Fa0/3 – Fa0/4 | 10 | PC0 – PC3 (two per VLAN) |
| s2-shiraz | Fa0/5 – Fa0/6 | 20 | |
| s1-yazd | Fa0/2 – Fa0/3 | 10 | PC4 – PC7 (two per VLAN) |
| s1-yazd | Fa0/4 – Fa0/5 | 20 | |
| s1-tabriz | Fa0/3 / Fa0/4 | 10 / 20 | Laptop0, PC8 |
| s2-tehran | Fa0/3 / Fa0/4 | 10 / 20 | PC9, PC10 |

## 🛠️ Build it step by step

1. **Place the devices** (3 × ISR4331, 1 × 3560, 6 × 2960, 12 hosts) and rename them as in the *Packet Tracer label* column.
2. **Cable them** with the cabling table (copper straight-through is fine between the different device types; use copper cross-over only between two switches).
3. **Core first:** paste `Switch-core.cfg`.
4. **Branch routers:** `r1-shiraz.cfg`, `r1-yazd.cfg`, `r1-tehran.cfg`.
5. **Switches:** the distribution switches (`s1-*`) before the access switches (`s2-*`).
6. **SSH keys:** on every device run once `crypto key generate rsa` and answer `1024`.
7. **Hosts:** set every PC and the laptop to **DHCP**.
8. **Save:** `write memory` on each device.

Packet Tracer paste procedure (CLI tab):
```
enable
configure terminal
<paste the .cfg file>
end
write memory
```

| Device | Packet Tracer label | Config file |
|--------|--------------------|-------------|
| Core / Tabriz | Multilayer Switch1 | [`Switch-core.cfg`](configs/Switch-core.cfg) |
| Shiraz router | Router0 | [`r1-shiraz.cfg`](configs/r1-shiraz.cfg) |
| Yazd router | Router1 | [`r1-yazd.cfg`](configs/r1-yazd.cfg) |
| Tehran router | Router2 | [`r1-tehran.cfg`](configs/r1-tehran.cfg) |
| Shiraz switches | Switch0 · Switch1 | [`s1-shiraz.cfg`](configs/s1-shiraz.cfg) · [`s2-shiraz.cfg`](configs/s2-shiraz.cfg) |
| Yazd switch | Switch2 | [`s1-yazd.cfg`](configs/s1-yazd.cfg) |
| Tehran switches | Switch3 · Switch4 | [`s1-tehran.cfg`](configs/s1-tehran.cfg) · [`s2-tehran.cfg`](configs/s2-tehran.cfg) |
| Tabriz switch | Switch5 | [`s1-tabriz.cfg`](configs/s1-tabriz.cfg) |

## 📚 Concepts used

**Router-on-a-stick.** One router port carries all VLANs; each VLAN has a sub-interface that is the gateway.
```
interface GigabitEthernet0/0/0.10
 encapsulation dot1Q 10
 ip address 172.16.10.254 255.255.255.0
```

**SVI on a multilayer switch.** With `ip routing`, a VLAN interface is the gateway and no router is needed (Tabriz).
```
ip routing
interface Vlan10
 ip address 172.18.10.254 255.255.255.0
```

**Routed port.** `no switchport` turns a switch port into a router port.
```
interface fastethernet 0/1
 no switchport
 ip address 10.10.10.2 255.255.255.0
```

**DHCP with exclusions.** The first 100 addresses and the gateway stay out of the pool.
```
ip dhcp excluded-address 172.16.10.1 172.16.10.100
ip dhcp excluded-address 172.16.10.254
ip dhcp pool VLAN10
 network 172.16.10.0 255.255.255.0
 default-router 172.16.10.254
```

**PAgP EtherChannel.** Two links act as one. `auto` + `desirable` forms the channel (`auto` + `auto` never does).
```
channel-group 1 mode desirable
```

**Static routes.** One summary per site on the core, one default route on each branch.
```
ip route 172.16.0.0 255.255.0.0 10.10.10.1     ! core
ip route 0.0.0.0 0.0.0.0 10.10.10.2            ! branch
```

**SSH.** Local user `admin`, SSH only on the VTY lines.
```
line vty 0 15
 login local
 transport input ssh
```

## ✅ Verification checklist

| Test | Command / action | Expected |
|------|------------------|----------|
| VLANs | `show vlan brief` | VLAN 10, 20, 30 on every switch; hosts in the right VLAN |
| Trunks | `show interfaces trunk` | uplinks and Po1 trunking, VLANs 10/20/30 allowed |
| EtherChannel | `show etherchannel summary` | `Po1(SU)` with both members `(P)` |
| Interfaces | `show ip interface brief` | all links `up/up` |
| Routing (core) | `show ip route` | `S 172.16.0.0/16`, `S 172.17.0.0/16`, `S 172.19.0.0/16` and the connected networks |
| DHCP | `show ip dhcp binding` (router / core) | leases starting at `.101` |
| Host address | on a PC: `ipconfig` | `172.x.10.101+` with gateway `.254` |
| Inter-VLAN | PC in VLAN 10 → PC in VLAN 20 (same site) | replies |
| Inter-site | PC in Shiraz → PC in Tehran | replies |
| Path | `tracert` from Shiraz to Tehran | `172.16.x.254` → `10.10.10.2` → `10.10.30.2` → host |
| Management | PC command prompt: `ssh -l admin 172.16.30.1` | login with `123` |

## 🧰 Troubleshooting

| Symptom | Likely cause | Check / fix |
|---------|--------------|-------------|
| Host gets `169.254.x.x` | VLAN missing on the trunk, or sub-interface down | `show interfaces trunk`, `show ip interface brief` |
| Port-channel not up | both ends `auto`, or different member settings | `show etherchannel summary`; one side must be `desirable` |
| Can ping the gateway but not another site | missing static route | compare with the core's `show ip route` |
| Switch unreachable by SSH | no RSA key, or VLAN 30 not allowed | `crypto key generate rsa`, `show vlan brief` |
| Port shows `err-disabled` | BPDU Guard on a port that received a BPDU | `shutdown` then `no shutdown` |
| Core SVI is `down/down` | VLAN has no active port in the core | create the VLAN, make sure Po1 trunks it |

## 🧪 Challenges

1. Shut one member of a Port-channel and check that traffic keeps flowing.
2. Add **port security** (`maximum 1`, `sticky`) on the access ports.
3. Write an ACL on the core so VLAN 20 of one site cannot reach VLAN 20 of another.
4. Add a fifth site: a new WAN port on the core, a new `/16` route and a router-on-a-stick branch.
5. Change the default-gateway mechanism of one site from router-on-a-stick to an SVI on a multilayer switch.

## 🔧 Fixes compared with the original configs

| # | Device | Problem | Fix |
|---|--------|---------|-----|
| 1 | all | SSH allowed only on `line vty 0`; `vty 1–4` had `login` without a password, and `vty 5–15` were not configured | `line vty 0 15`, `login local`, SSH only |
| 2 | all | passwords stored as MD5 hashes (`secret 5 ...`) | plain lab password `123` in the config; Packet Tracer hashes it again when pasted |
| 3 | all | the VLAN database is not part of `show run`, so a rebuilt device had no VLANs | `vlan 10 / 20 / 30` created explicitly |
| 4 | routers, core | DHCP exclusions did not cover the gateway `.254` | `ip dhcp excluded-address 172.x.y.254` added |
| 5 | all | leftovers of the capture: `ip classless`, `ip flow-export`, `no service timestamps`, MAC addresses on SVIs, empty default interfaces | removed |
| 6 | all | no explanations or comments | sections and comments added |
| 7 | diagram | the Switch4 label shows `172.19.30.1/24` (same as Switch3) | the real address is `172.19.30.2/24`; documented here |

Everything else (addresses, VLAN membership, trunks, EtherChannel modes, routes, DHCP ranges) is identical to the original; it was compared line by line with a script.

## 📁 Files

```
ccna-multisite-packet-tracer/
├── README.md
├── packet-tracer-topology.png
└── configs/
    ├── Switch-core.cfg
    ├── r1-shiraz.cfg · r1-yazd.cfg · r1-tehran.cfg
    └── s1-shiraz.cfg · s2-shiraz.cfg · s1-yazd.cfg · s1-tehran.cfg · s2-tehran.cfg · s1-tabriz.cfg
```

> The Packet Tracer file (`.pkt`) is not included; add yours to this folder if you want to share it. The configs were cleaned by hand from the original running configs and compared with a script, but were not re-loaded into Packet Tracer after the changes. Paste them into a fresh lab and run the verification checklist.
