#!/usr/bin/env bash
set -euo pipefail

if (( $# != 7 )); then
  printf 'Usage: %s <vm-name> <ovf-file> <disk-file> <disk-capacity-mb> <memory-mb> <cpus> <os-description>\n' "$0" >&2
  exit 1
fi

VM_NAME="$1"
OVF_FILE="$2"
DISK_FILE="$3"
DISK_CAPACITY_MB="$4"
MEMORY_MB="$5"
CPUS="$6"
OS_DESCRIPTION="$7"
DISK_BASENAME="$(basename "$DISK_FILE")"
DISK_SIZE_BYTES="$(stat -c '%s' "$DISK_FILE")"
INSTANCE_ID="$(date +%s)"

cat > "$OVF_FILE" <<EOF_XML
<?xml version="1.0" encoding="UTF-8"?>
<Envelope xmlns="http://schemas.dmtf.org/ovf/envelope/1"
          xmlns:cim="http://schemas.dmtf.org/wbem/wscim/1/common"
          xmlns:ovf="http://schemas.dmtf.org/ovf/envelope/1"
          xmlns:rasd="http://schemas.dmtf.org/wbem/wscim/1/cim-schema/2/CIM_ResourceAllocationSettingData"
          xmlns:vssd="http://schemas.dmtf.org/wbem/wscim/1/cim-schema/2/CIM_VirtualSystemSettingData"
          xmlns:vmw="http://www.vmware.com/schema/ovf">
  <References>
    <File ovf:href="$DISK_BASENAME" ovf:id="file1" ovf:size="$DISK_SIZE_BYTES"/>
  </References>
  <DiskSection>
    <Info>Virtual disk information</Info>
    <Disk ovf:capacity="$DISK_CAPACITY_MB"
          ovf:capacityAllocationUnits="MegaBytes"
          ovf:diskId="disk1"
          ovf:fileRef="file1"
          ovf:format="http://www.vmware.com/interfaces/specifications/vmdk.html#streamOptimized"/>
  </DiskSection>
  <NetworkSection>
    <Info>Logical networks</Info>
    <Network ovf:name="VM Network">
      <Description>Default NAT or bridged network</Description>
    </Network>
  </NetworkSection>
  <VirtualSystem ovf:id="$VM_NAME">
    <Info>Dendows 95 VMware appliance</Info>
    <Name>$VM_NAME</Name>
    <OperatingSystemSection ovf:id="101" vmw:osType="other6xLinux64Guest">
      <Info>Guest operating system</Info>
      <Description>$OS_DESCRIPTION</Description>
    </OperatingSystemSection>
    <VirtualHardwareSection>
      <Info>Virtual hardware requirements</Info>
      <System>
        <vssd:ElementName>Virtual Hardware Family</vssd:ElementName>
        <vssd:InstanceID>0</vssd:InstanceID>
        <vssd:VirtualSystemIdentifier>$VM_NAME</vssd:VirtualSystemIdentifier>
        <vssd:VirtualSystemType>vmx-19</vssd:VirtualSystemType>
      </System>
      <Item>
        <rasd:AllocationUnits>hertz * 10^6</rasd:AllocationUnits>
        <rasd:Description>Number of Virtual CPUs</rasd:Description>
        <rasd:ElementName>${CPUS} virtual CPU(s)</rasd:ElementName>
        <rasd:InstanceID>${INSTANCE_ID}1</rasd:InstanceID>
        <rasd:ResourceType>3</rasd:ResourceType>
        <rasd:VirtualQuantity>$CPUS</rasd:VirtualQuantity>
      </Item>
      <Item>
        <rasd:AllocationUnits>byte * 2^20</rasd:AllocationUnits>
        <rasd:Description>Memory Size</rasd:Description>
        <rasd:ElementName>${MEMORY_MB}MB of memory</rasd:ElementName>
        <rasd:InstanceID>${INSTANCE_ID}2</rasd:InstanceID>
        <rasd:ResourceType>4</rasd:ResourceType>
        <rasd:VirtualQuantity>$MEMORY_MB</rasd:VirtualQuantity>
      </Item>
      <Item>
        <rasd:Address>0</rasd:Address>
        <rasd:Description>IDE Controller</rasd:Description>
        <rasd:ElementName>IDE Controller 0</rasd:ElementName>
        <rasd:InstanceID>${INSTANCE_ID}3</rasd:InstanceID>
        <rasd:ResourceType>5</rasd:ResourceType>
      </Item>
      <Item>
        <rasd:AddressOnParent>0</rasd:AddressOnParent>
        <rasd:Description>Disk Drive</rasd:Description>
        <rasd:ElementName>Disk 1</rasd:ElementName>
        <rasd:HostResource>ovf:/disk/disk1</rasd:HostResource>
        <rasd:InstanceID>${INSTANCE_ID}4</rasd:InstanceID>
        <rasd:Parent>${INSTANCE_ID}3</rasd:Parent>
        <rasd:ResourceType>17</rasd:ResourceType>
      </Item>
      <Item>
        <rasd:AutomaticAllocation>true</rasd:AutomaticAllocation>
        <rasd:Connection>VM Network</rasd:Connection>
        <rasd:Description>E1000 ethernet adapter</rasd:Description>
        <rasd:ElementName>Ethernet 1</rasd:ElementName>
        <rasd:InstanceID>${INSTANCE_ID}5</rasd:InstanceID>
        <rasd:ResourceSubType>E1000</rasd:ResourceSubType>
        <rasd:ResourceType>10</rasd:ResourceType>
      </Item>
      <vmw:Config ovf:required="false" vmw:key="sound.present" vmw:value="TRUE"/>
      <vmw:Config ovf:required="false" vmw:key="sound.virtualDev" vmw:value="es1371"/>
      <vmw:Config ovf:required="false" vmw:key="svga.vramSize" vmw:value="134217728"/>
    </VirtualHardwareSection>
  </VirtualSystem>
</Envelope>
EOF_XML
