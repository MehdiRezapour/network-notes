# ======================================================================
# Device : mikrotik-13-area3   (RouterOS 7)
# Role   : Area 3 (NSSA) internal router
# Load   : paste in the terminal, or upload and run:  /import file-name=mikrotik-13-area3.rsc
# ======================================================================
/system identity
set name=mikrotik-13-area3

# ---- Lab credentials (user admin / password 123) - lab only! ---------
/user
set [ find name=admin ] password=123

# ---- Interfaces: friendly names ---------------------------------------
/interface ethernet
set [ find default-name=ether1 ] name=eth1-lan-r4
set [ find default-name=ether3 ] name=eth3-lan-r10

# ---- Addresses --------------------------------------------------------
/ip address
add address=10.16.130.2/24 interface=eth3-lan-r10 network=10.16.130.0
add address=10.16.143.2/24 interface=eth1-lan-r4 network=10.16.143.0

# ---- OSPF (RouterOS 7 style: instance -> area -> interface templates) --
/routing ospf instance
add name=ospf110 router-id=13.13.13.13 disabled=no
/routing ospf area
add name=ospf-area-3 area-id=0.0.0.3 instance=ospf110 disabled=no type=nssa nssa-translator=candidate
/routing ospf interface-template
add area=ospf-area-3 interfaces=eth3-lan-r10 networks=10.16.130.0/24 disabled=no
add area=ospf-area-3 interfaces=eth1-lan-r4 networks=10.16.143.0/24 disabled=no
