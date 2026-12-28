/** @file
  The part of CpuExceptionHandlerLib that MultiArchUefiPkg uses. In this version
  of EDK2, the instance for ARM doesn't have it.

  Copyright (c) 2026, rpi5-uefi contributors. All rights reserved.

  SPDX-License-Identifier: BSD-2-Clause-Patent

**/

#include <Uefi.h>
#include <Library/CpuExceptionHandlerLib.h>
#include <Library/DefaultExceptionHandlerLib.h>

/**
  Print the registers and stop.

  @param[in] ExceptionType  Exception type.
  @param[in] SystemContext  Pointer to EFI_SYSTEM_CONTEXT.
**/
VOID
EFIAPI
DumpCpuContext (
  IN EFI_EXCEPTION_TYPE  ExceptionType,
  IN EFI_SYSTEM_CONTEXT  SystemContext
  )
{
  DefaultExceptionHandler (ExceptionType, SystemContext);
}
