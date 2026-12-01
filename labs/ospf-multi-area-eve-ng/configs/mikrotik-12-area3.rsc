# ======================================================================
# Device : mikrotik-12-area3   (RouterOS 7)
# Role   : Area 3 (NSSA) internal router with its own Internet link
# Load   : paste in the terminal, or upload and run:  /import file-name=mikrotik-12-area3.rsc
# ======================================================================
/system identity
set name=mikrotik-12-area3

# ---- Lab credentials (user admin / password 123) - lab only! ---------
/user
set [ find name=admin ] password=123

# ---- Interfaces: friendly names ---------------------------------------
/interface ethernet
set [ find default-name=ether1 ] name=ether1-wan
set [ find default-name=ether2 ] name=ether2-lan-r4
set [ find default-name=ether4 ] name=ether4-lan-r10

# ---- Addresses --------------------------------------------------------
/ip address
add address=10.16.124.2/24 interface=ether2-lan-r4 network=10.16.124.0
add address=10.16.120.1/24 interface=ether4-lan-r10 network=10.16.120.0

# ---- OSPF (RouterOS 7 style: instance -> area -> interface templates) --
/routing ospf instance
add name=ospf110 router-id=12.12.12.12 disabled=no
/routing ospf area
add name=ospf-area-3 area-id=0.0.0.3 instance=ospf110 disabled=no type=nssa nssa-translator=candidate
/routing ospf interface-template
add area=ospf-area-3 interfaces=ether2-lan-r4 networks=10.16.124.0/24 disabled=no
add area=ospf-area-3 interfaces=ether4-lan-r10 networks=10.16.120.0/24 disabled=no
# passive: advertises the WAN subnet without forming a neighbor
add area=ospf-area-3 interfaces=ether1-wan passive disabled=no

# ---- WAN: address and default route from the Net cloud ----------------
/ip dhcp-client
add interface=ether1-wan
