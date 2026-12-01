# ======================================================================
# Device : mikrotik10-area1   (RouterOS 7)
# Role   : Area 1 (transit area of the virtual link) - between r3 and r7
# Load   : paste in the terminal, or upload and run:  /import file-name=mikrotik10-area1.rsc
# ======================================================================
/system identity
set name=mikrotik10-area1

# ---- Lab credentials (user admin / password 123) - lab only! ---------
/user
set [ find name=admin ] password=123

# ---- Interfaces: friendly names ---------------------------------------
/interface ethernet
set [ find default-name=ether1 ] name=eth1-lan-r3
set [ find default-name=ether2 ] name=eth2-lan-r7

# ---- Addresses --------------------------------------------------------
/ip address
add address=10.16.103.2/24 interface=eth1-lan-r3 network=10.16.103.0
add address=10.16.107.1/24 interface=eth2-lan-r7 network=10.16.107.0

# ---- OSPF (RouterOS 7 style: instance -> area -> interface templates) --
/routing ospf instance
add name=ospf110 router-id=1.1.1.10 disabled=no
/routing ospf area
add name=ospf-area-1 area-id=0.0.0.1 instance=ospf110 disabled=no
/routing ospf interface-template
add area=ospf-area-1 interfaces=eth1-lan-r3 networks=10.16.103.0/24 disabled=no
add area=ospf-area-1 interfaces=eth2-lan-r7 networks=10.16.107.0/24 disabled=no
