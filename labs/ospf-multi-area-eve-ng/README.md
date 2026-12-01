<div align="center">

# 🌐 Multi-Area OSPF Lab: Cisco IOSv + MikroTik in EVE-NG

**Stub · NSSA · Virtual Link · ABR · Default Route · Mixed Cisco/MikroTik**

![Level](https://img.shields.io/badge/level-CCNP-blue)
![Platform](https://img.shields.io/badge/platform-EVE--NG-orange)
![Protocol](https://img.shields.io/badge/protocol-OSPFv2-green)

</div>

A four-area OSPF network with **8 Cisco IOSv routers, 4 MikroTik (RouterOS 7) routers and one switch**. It shows how areas, area types and a **virtual link** work together, and that Cisco and MikroTik interoperate in the same OSPF domain.

| | |
|---|---|
| **Difficulty** | CCNP (ENCOR / ENARSI) |
| **Time** | 90 – 120 minutes |
| **Images** | IOSv, IOSvL2, MikroTik CHR (RouterOS 7), VPCS |
| **Login (all devices)** | user `admin` · password `123` – Cisco **and** MikroTik, lab only |

## 🗺️ Topology

![Topology](topology.svg)

<details>
<summary>Original EVE-NG canvas (click to expand)</summary>

![EVE-NG screenshot](eve-ng-screenshot.png)

</details>

## 🎯 What you will learn

- Design a multi-area OSPF network with a backbone (Area 0) and three non-backbone areas.
- Use a **stub area** (Area 2), an **NSSA** (Area 3) and a **transit area** (Area 1).
- Connect an area that has no direct link to Area 0 with a **virtual link**.
- Originate a default route with `default-information originate always` and watch it spread.
- Read ABR behaviour in the routing table: `O`, `O IA`, `O*IA`, `O*E1`.
- Configure OSPF on **RouterOS 7** (instance → area → interface template) and on Cisco IOS (per-interface `ip ospf 110 area N`).

## 🧩 Area design

| Area | Type | Routers | Border router(s) |
|:----:|------|---------|------------------|
| **0** | backbone | r4, r7, r8, r9 | r7 (to Area 1), r4 (to Area 3) |
| **1** | normal, **transit area** of the virtual link | Mikrotik10, Mikrotik11 | r3, r7 |
| **2** | **stub** | r1, r2, r3, r6, s1 LAN `172.20.16.0/24` | r3 (virtual link to r7) |
| **3** | **NSSA** | r10, Mikrotik12, Mikrotik13 | r4 |

```mermaid
graph LR
    subgraph A2[Area 2 - stub]
        R1[r1] --- R2[r2]
        R1 --- R6[r6]
        R2 --- R3
        R6 --- R3[r3 ABR]
    end
    subgraph A1[Area 1 - transit]
        M10[Mikrotik10]
        M11[Mikrotik11]
    end
    subgraph A0[Area 0 - backbone]
        R7[r7 ABR]
        R8[r8 Internet]
        R9[r9]
        R4[r4 ABR]
        R7 --- R8
        R7 --- R9
        R7 --- R4
        R8 --- R4
        R9 --- R4
    end
    subgraph A3[Area 3 - NSSA]
        M12[Mikrotik12]
        M13[Mikrotik13]
        R10[r10]
        M12 --- R10
        M13 --- R10
    end
    R3 --- M10 --- R7
    R3 --- M11 --- R7
    R3 -. virtual link .- R7
    R4 --- M12
    R4 --- M13
    R4 --- R10
```

**Special roles**
- **Virtual link `r3 ↔ r7`** through Area 1: r3 has no interface in Area 0, so the virtual link makes it part of the backbone. Area 1 is the *transit area* and must not be a stub.
- **r8** connects to the Net cloud and originates a default route into OSPF (`default-information originate always metric-type 1`).
- **Area 2 (stub)** receives no external (type 5) LSAs; r3 injects a default route instead.
- **Area 3 (NSSA)** can import external routes as type 7; r4 translates them to type 5.

## 📐 Addressing

**Point-to-point links** (all `/24`, first address = first device in the "Link" column)

| Network | Link | Addresses |
|---------|------|-----------|
| `10.16.12.0/24` | r1 Gi0/1 ↔ r2 Gi0/0 | `.1` / `.2` |
| `10.16.16.0/24` | r1 Gi0/2 ↔ r6 Gi0/0 | `.1` / `.2` |
| `10.16.23.0/24` | r2 Gi0/1 ↔ r3 Gi0/0 | `.1` / `.2` |
| `10.16.63.0/24` | r6 Gi0/1 ↔ r3 Gi0/1 | `.1` / `.2` |
| `10.16.103.0/24` | r3 Gi0/2 ↔ Mikrotik10 eth1 | `.1` / `.2` |
| `10.16.113.0/24` | r3 Gi0/3 ↔ Mikrotik11 eth2 | `.1` / `.2` |
| `10.16.107.0/24` | Mikrotik10 eth2 ↔ r7 Gi0/0 | `.1` / `.2` |
| `10.16.117.0/24` | r7 Gi0/1 ↔ Mikrotik11 eth1 | `.1` / `.2` |
| `10.16.78.0/24` | r7 Gi0/2 ↔ r8 Gi0/1 | `.1` / `.2` |
| `10.16.79.0/24` | r7 Gi0/4 ↔ r9 Gi0/0 | `.1` / `.2` |
| `10.16.47.0/24` | r7 Gi0/3 ↔ r4 Gi0/0 | `.1` / `.2` |
| `10.16.84.0/24` | r8 Gi0/2 ↔ r4 Gi0/1 | `.1` / `.2` |
| `10.16.49.0/24` | r4 Gi0/2 ↔ r9 Gi0/1 | `.1` / `.2` |
| `10.16.104.0/24` | r4 Gi0/3 ↔ r10 Gi0/2 | `.1` / `.2` |
| `10.16.124.0/24` | r4 Gi0/4 ↔ Mikrotik12 ether2 | `.1` / `.2` |
| `10.16.143.0/24` | r4 Gi0/5 ↔ Mikrotik13 eth1 | `.1` / `.2` |
| `10.16.120.0/24` | Mikrotik12 ether4 ↔ r10 Gi0/0 | `.1` / `.2` |
| `10.16.130.0/24` | r10 Gi0/1 ↔ Mikrotik13 eth3 | `.1` / `.2` |

**LAN in Area 2:** `172.20.16.0/24` – gateway `r1 Gi0/0 = .254`, switch `s1 = .253`, DHCP for the VPCs on r1.

**Internet links:** r8 Gi0/0 and Mikrotik12 ether1 are connected to a *Net* cloud and get their address by DHCP.

**Router IDs**

| Router | RID | Router | RID |
|--------|-----|--------|-----|
| r1 | 1.1.1.1 | r8 | 8.8.8.8 |
| r2 | 2.2.2.2 | r9 | 9.9.9.9 |
| r3 | 3.3.3.3 | r10 | 10.10.10.10 |
| r4 | 4.4.4.4 | Mikrotik10 | 1.1.1.10 |
| r6 | 6.6.6.6 | Mikrotik11 | 1.1.1.11 |
| r7 | 7.7.7.7 | Mikrotik12 | 12.12.12.12 |
| | | Mikrotik13 | 13.13.13.13 |

## 🔌 Switch and hosts

| Device | Port | Connects to |
|--------|------|-------------|
| s1 | Gi1/0 | r1 Gi0/0 (uplink) |
| s1 | Gi0/0 – Gi0/3 | VPC15 – VPC18 (access, port security) |

## 🔑 Login

Every device (Cisco IOSv, IOSvL2 and MikroTik) uses the same lab account:

| User | Password | Enable secret (Cisco) |
|------|----------|-----------------------|
| `admin` | `123` | `123` |

> ⚠️ A three-digit password is only acceptable inside an isolated lab. Change it for anything else.

## 🛠️ Build it step by step

1. **Create the nodes** and cable them as in the address table (router names as in the topology).
2. **Area 0 first:** `r8`, `r9`, `r4`, `r7`. Check `show ip ospf neighbor`.
3. **Area 1:** `Mikrotik10`, `Mikrotik11` (adjacencies with r7 and r3).
4. **Area 2:** `r1`, `r2`, `r6`, `r3`, `s1`. Then verify the **virtual link** on r3 and r7.
5. **Area 3:** `r10`, `Mikrotik12`, `Mikrotik13` (NSSA flags must match on all four routers).
6. **SSH keys** on every Cisco device: `crypto key generate rsa modulus 2048`.
7. **VPCs:** run `ip dhcp`.
8. **Save:** `write memory` / `/system backup save`.

Cisco paste procedure:
```
enable
configure terminal
<paste the .cfg file>
end
write memory
```
MikroTik: paste in the terminal or upload and `/import file-name=<file>.rsc`.

| Area | Config files |
|------|--------------|
| 0 | [`r4-area0.cfg`](configs/r4-area0.cfg) · [`r7-area1.cfg`](configs/r7-area1.cfg) · [`r8-area0.cfg`](configs/r8-area0.cfg) · [`r9-area0.cfg`](configs/r9-area0.cfg) |
| 1 | [`mikrotik10-area1.rsc`](configs/mikrotik10-area1.rsc) · [`mikrotik11-area1.rsc`](configs/mikrotik11-area1.rsc) |
| 2 | [`r1-area2.cfg`](configs/r1-area2.cfg) · [`r2-area2.cfg`](configs/r2-area2.cfg) · [`r3-area2.cfg`](configs/r3-area2.cfg) · [`r6-area2.cfg`](configs/r6-area2.cfg) · [`s1.cfg`](configs/s1.cfg) |
| 3 | [`r10-area3.cfg`](configs/r10-area3.cfg) · [`mikrotik-12-area3.rsc`](configs/mikrotik-12-area3.rsc) · [`mikrotik-13-area3.rsc`](configs/mikrotik-13-area3.rsc) |

## 📚 Key OSPF commands explained

**Enable OSPF per interface (Cisco)** – no `network` statements needed:
```
interface GigabitEthernet0/1
 ip ospf 110 area 2
```

**Passive interfaces** – only interfaces that must form adjacencies send hellos:
```
router ospf 110
 passive-interface default
 no passive-interface GigabitEthernet0/1
```

**Stub area** (`r1, r2, r3, r6`) – no external routes; the ABR sends a default route:
```
area 2 stub
```

**NSSA** (`r4, r10, Mikrotik12, Mikrotik13`) – external routes allowed as type 7:
```
area 3 nssa            ! Cisco
type=nssa              ! RouterOS area setting
```

**Virtual link** (configured on both ends, pointing to the other router's RID, through the transit area):
```
! r3
router ospf 110
 area 1 virtual-link 7.7.7.7
! r7
router ospf 110
 area 1 virtual-link 3.3.3.3
```

**Default route into OSPF** (`r8`):
```
default-information originate always metric-type 1
```
`always` advertises the default even if r8 has none; `metric-type 1` (E1) adds the internal cost on top of the external metric.

**RouterOS 7 OSPF** – three objects: instance, area, interface templates:
```
/routing ospf instance
add name=ospf110 router-id=12.12.12.12
/routing ospf area
add name=ospf-area-3 area-id=0.0.0.3 instance=ospf110 type=nssa
/routing ospf interface-template
add area=ospf-area-3 interfaces=ether2-lan-r4 networks=10.16.124.0/24
```

## ✅ Verification checklist

| Test | Command | Expected |
|------|---------|----------|
| Neighbors (r4) | `show ip ospf neighbor` | r7, r8, r9 (Area 0) and r10, Mikrotik12, Mikrotik13 (Area 3), all `FULL` |
| Neighbors (r3) | `show ip ospf neighbor` | r2, r6, Mikrotik10, Mikrotik11 and the virtual-link neighbor `7.7.7.7` |
| Virtual link | `show ip ospf virtual-links` (r3 or r7) | `Virtual Link OSPF_VL0 to router … is up`, adjacency `FULL` |
| Border routers | `show ip ospf border-routers` (r1) | r3 as ABR |
| Stub default | `show ip route ospf` (r1) | `O*IA 0.0.0.0/0` via r2/r6 |
| No type 5 in stub | `show ip ospf database` (r1) | no "Type-5 AS External" section |
| Inter-area routes | `show ip route ospf` (r10) | `O IA` routes for areas 0, 1, 2 |
| Default originator | `show ip route` (r7) | `O*E1 0.0.0.0/0` via r8 |
| MikroTik OSPF | `/routing ospf neighbor print` | neighbors in `Full` |
| MikroTik routes | `/ip route print where dst-address~"10.16"` | OSPF routes (`o` / `Ao` flag) |
| Hosts | VPC15: `ip dhcp`, then `ping 10.16.130.1` | replies across 4 areas |

## 🧰 Troubleshooting

| Symptom | Likely cause | Check / fix |
|---------|--------------|-------------|
| Neighbors stuck in `EXSTART` / `INIT` | MTU or network-type mismatch | same MTU and OSPF network type on both ends |
| No neighbor in a stub/NSSA area | **area flags differ** | all routers in the area must have the same type |
| Virtual link `down` | transit area is a stub, wrong RID, or no route to the other RID | `show ip ospf virtual-links`; area 1 must be a normal area; use the *router IDs* |
| Area 2 has no route to other areas | virtual link not up, so r3 is not attached to Area 0 | fix the virtual link first |
| Hosts get no DHCP address | r1 Gi0/0 passive is fine, but VPC or s1 port blocked | `show ip dhcp binding`, `show port-security` |
| MikroTik shows no neighbor | interface template does not match the interface name | `/routing ospf interface-template print`, `/routing ospf neighbor print` |
| Area 3 has no default route | r8's default is a type 5 route; NSSA blocks type 5 | see *Observations* below |

## 🧪 Challenges

1. Shut `10.16.103.0/24` (r3 Gi0/2) and check that the virtual link survives through Mikrotik11.
2. Change a link cost with `ip ospf cost` and follow the path with `traceroute`.
3. Make Area 1 a stub on one side only and watch the adjacency fail.
4. Add `area 3 nssa default-information-originate` on r4 and see the type 7 default appear in Area 3.
5. Summarize Area 2 routes on r3: `area 2 range 10.16.0.0 255.255.0.0`, then compare `show ip route` on r7 before and after.
6. Configure OSPF authentication on one link (`ip ospf authentication message-digest`).

## 🔧 Fixes compared with the original configs

| # | Device | Problem | Fix |
|---|--------|---------|-----|
| 1 | r3 | leftover `router ospf 1` with `area 1 stub` – wrong process and wrong idea, because Area 1 is the transit area of the virtual link | removed |
| 2 | r1 | DHCP pool without excluded addresses (`.253` switch, `.254` gateway could be leased) | `ip dhcp excluded-address 172.20.16.250 172.20.16.254` |
| 3 | Mikrotik10 / 11 / 13 | `ip dhcp-client` on router-to-router links | removed |
| 4 | Mikrotik12 | leftover PPP profile and an OSPF template on interface `*6` (`10.16.220.0/24`) | removed |
| 5 | Mikrotik13 | area named `ospf-area-1` but with area-id `0.0.0.3` | named `ospf-area-3` |
| 6 | Mikrotik10 / 11 / 12 | passive templates for unused `ether3` / `ether4` | removed |
| 7 | Mikrotik10 / 11 | OSPF instance `ospf1`, others `ospf110` | all `ospf110` |
| 8 | s1 | HTTP server on, VTY without transport restriction, uplink not explicit | HTTP off, SSH only, `Gi1/0` access with description |
| 9 | all Cisco | unknown password hashes in the configs | plain lab credentials: `admin` / `123` (also `enable`) |
| 10 | all MikroTik | exports contain no user/password, so the login differed from the Cisco devices | `/user set [ find name=admin ] password=123` added to every `.rsc` |
| 11 | all | banners, `--More--`, log lines in the configs | removed, comments added |

## 🔎 Observations (not changed)

- **Area 3 and the default route:** r8 originates the default as an external (type 5) route. NSSA areas do not receive type 5 LSAs, so r10 does not get that default. Mikrotik12 has its own Internet link. To give Area 3 a default route, add on r4:
  ```
  router ospf 110
   area 3 nssa default-information-originate
  ```
- **Internet access:** r8 and Mikrotik12 have no NAT, so hosts cannot actually reach the Internet; the lab is about OSPF routing.
- **Router IDs:** Mikrotik10/11 use `1.1.1.10/11`; keep them unique when you extend the lab.

## 📁 Files

```
ospf-multi-area-eve-ng/
├── README.md
├── topology.svg
├── eve-ng-screenshot.png
└── configs/
    ├── r1-area2.cfg … r10-area3.cfg      (8 Cisco routers)
    ├── s1.cfg                            (switch)
    └── mikrotik*.rsc                     (4 MikroTik routers)
```

> The configs were cleaned and corrected by hand from the original running configs and were not re-run after the changes. Test them in EVE-NG with the verification checklist.
