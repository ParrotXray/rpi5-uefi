## @file
#  Builds the x86-64 emulator, MultiArchUefiPkg. This is separate from the build of
#  the firmware, as Unicorn needs its own compiler options.
#
#  Emulator.dsc of MultiArchUefiPkg does the same, but for a newer version of EDK2.
#
#  Copyright (c) 2026, rpi5-uefi contributors. All rights reserved.
#
#  SPDX-License-Identifier: BSD-2-Clause-Patent
#
##

[Defines]
  PLATFORM_NAME                  = X86Emulator
  PLATFORM_GUID                  = 3b7a1c52-6c0e-4c55-8a1f-0e4c1d6f9b27
  PLATFORM_VERSION               = 1.0
  DSC_SPECIFICATION              = 0x0001001C
  OUTPUT_DIRECTORY               = Build/X86Emulator
  SUPPORTED_ARCHITECTURES        = AARCH64
  BUILD_TARGETS                  = DEBUG|RELEASE
  SKUID_IDENTIFIER               = DEFAULT

  MAU_ON_PRIVATE_STACK           = NO
  MAU_TRY_WITHOUT_MMU            = NO
  MAU_WRAPPED_ENTRY_POINTS       = NO
  MAU_CHECK_ORPHAN_CONTEXTS      = NO
  MAU_EMU_TIMEOUT_NONE           = NO
  MAU_SUPPORTS_X64_BINS          = YES
  MAU_SUPPORTS_AARCH64_BINS      = NO
  # Port accesses go to ArmPciCpuIo2Dxe, which handles the missing I/O window.
  MAU_EMU_X64_RAZ_WI_PIO         = NO
  UC_LTO_JOBS                    = auto

!include MdePkg/MdeLibs.dsc.inc
!include MultiArchUefiPkg/MultiArchUefiPkg.dsc.inc

[PcdsFixedAtBuild]
!if $(TARGET) == RELEASE
  gEfiMdePkgTokenSpaceGuid.PcdDebugPropertyMask|0x23
!else
  gEfiMdePkgTokenSpaceGuid.PcdDebugPropertyMask|0x2f
  gEfiMdePkgTokenSpaceGuid.PcdDebugPrintErrorLevel|0x8000004F
!endif

[LibraryClasses]
  BaseLib|MdePkg/Library/BaseLib/BaseLib.inf
  BaseMemoryLib|MdePkg/Library/BaseMemoryLib/BaseMemoryLib.inf
  PrintLib|MdePkg/Library/BasePrintLib/BasePrintLib.inf
  PeCoffLib|MdePkg/Library/BasePeCoffLib/BasePeCoffLib.inf
  PeCoffGetEntryPointLib|MdePkg/Library/BasePeCoffGetEntryPointLib/BasePeCoffGetEntryPointLib.inf
  PeCoffExtraActionLib|MdePkg/Library/BasePeCoffExtraActionLibNull/BasePeCoffExtraActionLibNull.inf
  CpuExceptionHandlerLib|X86EmulatorPkg/Library/CpuExceptionHandlerLib/CpuExceptionHandlerLib.inf
  DefaultExceptionHandlerLib|ArmPkg/Library/DefaultExceptionHandlerLib/DefaultExceptionHandlerLib.inf
  ArmDisassemblerLib|ArmPkg/Library/ArmDisassemblerLib/ArmDisassemblerLib.inf
  ArmLib|ArmPkg/Library/ArmLib/ArmBaseLib.inf
  CacheMaintenanceLib|ArmPkg/Library/ArmCacheMaintenanceLib/ArmCacheMaintenanceLib.inf
  NULL|ArmPkg/Library/CompilerIntrinsicsLib/CompilerIntrinsicsLib.inf
  NULL|MdePkg/Library/BaseStackCheckLib/BaseStackCheckLib.inf
  UefiBootServicesTableLib|MdePkg/Library/UefiBootServicesTableLib/UefiBootServicesTableLib.inf
  UefiRuntimeServicesTableLib|MdePkg/Library/UefiRuntimeServicesTableLib/UefiRuntimeServicesTableLib.inf
  UefiLib|MdePkg/Library/UefiLib/UefiLib.inf
  DevicePathLib|MdePkg/Library/UefiDevicePathLib/UefiDevicePathLib.inf
  DxeServicesTableLib|MdePkg/Library/DxeServicesTableLib/DxeServicesTableLib.inf
  MemoryAllocationLib|MdePkg/Library/UefiMemoryAllocationLib/UefiMemoryAllocationLib.inf
  PcdLib|MdePkg/Library/BasePcdLibNull/BasePcdLibNull.inf
  DebugPrintErrorLevelLib|MdePkg/Library/BaseDebugPrintErrorLevelLib/BaseDebugPrintErrorLevelLib.inf
  DebugLib|MdePkg/Library/BaseDebugLibSerialPort/BaseDebugLibSerialPort.inf
  SerialPortLib|MultiArchUefiPkg/Library/BaseSerialPortLibSerialIoProtocol/BaseSerialPortLibSerialIoProtocol.inf
