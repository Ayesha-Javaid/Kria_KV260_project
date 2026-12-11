# KV260 PL-to-PS Communication
## Hardware Bring-Up and Debugging Log

**Board:** AMD Kria KV260 Vision AI Starter Kit  
**FPGA Design Tool:** AMD Vivado 2025.2  
**Software Development Tool:** AMD Vitis 2025.2  
**Processor:** Zynq UltraScale+ MPSoC – ARM Cortex-A53  
**Application:** Bare-metal C  
**Communication Interface:** AXI GPIO and PS UART1

---

# 1. Project Objective

The objective was to establish communication between custom logic implemented in the Programmable Logic (PL) and the ARM Cortex-A53 processor in the Processing System (PS) of the AMD Kria KV260.

The intended data flow was:

1. A custom Verilog module in the PL generates a 32-bit signature.
2. The signature is connected to an AXI GPIO peripheral.
3. The Cortex-A53 processor accesses the AXI GPIO through an AXI master interface.
4. A bare-metal C application reads the value from the GPIO peripheral.
5. The processor verifies the received signature.
6. The application prints a confirmation message through the KV260 USB-UART interface.

The expected serial output was:

```text
Hello World from PL!
```

# 2. Initial Hardware Implementation

## 2.1 Custom Verilog Module

A custom Verilog module named `pl_hello` was created.

Its purpose was to generate a constant 32-bit signature that could be read by the PS.

```verilog
module pl_hello (
    output wire [31:0] message
);

    assign message = 32'h48454C4C;

endmodule
```

The hexadecimal value `0x48454C4C` corresponds to the ASCII characters `HELL`.

The module does not require a clock because its output is a constant combinational assignment.

## 2.2 AXI GPIO Configuration

An AXI GPIO peripheral was added to the Vivado block design.

Configuration:

| Parameter | Value |
|---|---|
| Peripheral | AXI GPIO |
| Channel 1 width | 32 bits |
| Channel 1 direction | Input |
| Channel 2 | Disabled |
| Interrupt | Disabled |
| Base address | `0xA0000000` |
| Address range | 64 KB |
| High address | `0xA000FFFF` |

The 32-bit output of `pl_hello` was connected to:

```text
pl_hello/message[31:0]
             |
             v
axi_gpio_0/gpio_io_i[31:0]
```

## 2.3 PS-to-PL AXI Interface

The Zynq UltraScale+ MPSoC was configured to expose the `M_AXI_HPM0_LPD` interface.

The connection path was:

```text
ARM Cortex-A53
      |
      v
M_AXI_HPM0_LPD
      |
      v
AXI SmartConnect
      |
      v
AXI GPIO
      |
      v
PL Signature
```

The PL clock was configured through `pl_clk0` at 100 MHz.

The unused HPM0 FPD and HPM1 FPD interfaces were disabled.

## 2.4 Additional LED Logic

An existing `led_blink` module was retained in the design.

Initially, an external LED output was present. However, this caused implementation DRC errors because the external port did not have the required physical pin constraints.

The external LED port was deleted while retaining the `led_blink` module in the design.

The bitstream subsequently generated successfully.

No external LED was required for the PL-to-PS communication demonstration.

# 3. Vivado Implementation and Hardware Export

The Vivado block design was validated.

The AXI GPIO peripheral was assigned the base address:

```text
0xA0000000
```

The design was synthesized and implemented.

After resolving the external LED pin-constraint issue, the bitstream was successfully generated.

The initial PS UART configuration was also investigated.

UART1 was enabled in the Zynq UltraScale+ MPSoC configuration.

The following UART configuration was selected:

| Parameter | Configuration |
|---|---|
| UART peripheral | UART1 |
| TX pin | MIO36 |
| RX pin | MIO37 |
| UART0 | Disabled |
| UART1 | Enabled |

A new hardware platform export was generated:

```text
uart1_enabled.xsa
```

The KV260 was successfully programmed with the updated bitstream.

# 4. Vitis Platform and Application Development

## 4.1 Platform Configuration

The Vitis workspace was created at:

```text
C:\Users\ayesha.javaid\kria_hello_world_vitis
```

The platform was named:

```text
kv260_hw_platform
```

The processor and domain configuration were:

| Parameter | Configuration |
|---|---|
| Board | kv260_som |
| Processor | psu_cortexa53_0 |
| OS | standalone |
| Architecture | 64-bit |
| Domain | standalone_psu_cortexa53_0 |

The platform was updated using `uart1_enabled.xsa`.

## 4.2 UART Standard Input and Output

Both standard input and standard output were configured to use:

```text
psu_uart_1
```

The generated BSP configuration contained:

```c
#define XPAR_STDIN_IS_UARTPS
#define STDIN_BASEADDRESS 0xff010000
#define STDOUT_BASEADDRESS 0xff010000
#define PLATFORM_ZYNQMP
```

The generated `xparameters.h` also identified the UART driver instance.

```c
#define XPAR_UART1_BASEADDR 0xff010000
#define XPAR_XUARTPS_0_BASEADDR 0xff010000
```

Although the canonical driver instance is numbered `_0`, the actual hardware peripheral is UART1.

This distinction was important when debugging the UART configuration.

## 4.3 Bare-Metal Application

The application was named:

```text
hello_world_application
```

The original application logic was based on the Xilinx AXI GPIO driver.

Its essential operations were:

```c
#include "xparameters.h"
#include "xgpio.h"
#include "xil_printf.h"
#include "xstatus.h"

#define GPIO_BASEADDR XPAR_XGPIO_0_BASEADDR
#define PL_SIGNATURE  0x48454C4C

int main(void)
{
    XGpio Gpio;
    int Status;
    u32 value;

    xil_printf("\r\nStarting PL-to-PS communication...\r\n");

    Status = XGpio_Initialize(&Gpio, GPIO_BASEADDR);

    if (Status != XST_SUCCESS) {
        xil_printf("ERROR: GPIO initialization failed!\r\n");
        while (1);
    }

    XGpio_SetDataDirection(&Gpio, 1, 0xFFFFFFFFU);

    value = XGpio_DiscreteRead(&Gpio, 1);

    xil_printf("Value received from PL: 0x%08x\r\n",
               (unsigned int)value);

    while (1) {
        value = XGpio_DiscreteRead(&Gpio, 1);

        if (value == PL_SIGNATURE) {
            xil_printf("Hello World from PL!\r\n");
        }
        else {
            xil_printf("Unexpected value from PL!\r\n");
        }

        for (volatile int i = 0; i < 10000000; i++);
    }
}
```

The application built successfully.

# 5. UART Debugging

The most challenging part of this project was getting the PS UART1 peripheral to transmit serial data correctly.

The PL-to-PS data path was already functioning, but the serial output was initially missing.

## 5.1 Identifying the Correct Serial Port

The KV260 exposed two USB Serial Ports in Windows Device Manager.

| Port | Device Manager identification |
|---|---|
| COM4 | USB Serial Converter B |
| COM5 | USB Serial Converter C |

Both ports were associated with the FTDI USB interface.

COM4 displayed readable boot messages after powering on the KV260, including:

```text
Zynq MP First Stage Boot Loader
U-Boot 2023.01
```

COM5 did not consistently display readable output.

COM4 was therefore selected as the known boot console.

Serial terminal configuration:

| Parameter | Value |
|---|---|
| Port | COM4 |
| Baud rate | 115200 |
| Data bits | 8 |
| Parity | None |
| Stop bits | 1 |
| Flow control | None |

PuTTY and the Vitis Serial Monitor could not access the same COM port simultaneously. The active serial terminal needed to be closed before opening another one.

## 5.2 Verifying Application Execution

The debugger was used to confirm that the Cortex-A53 was executing the application.

The following observations were made:

- Cortex-A53 #0 was running.
- The AXI GPIO initialization returned `XST_SUCCESS`.
- The GPIO base address was `0xA0000000`.
- The GPIO driver reported `IsReady = 0x11111111`.
- The value read from the PL was `0x48454C4C`.
- The application reached the conditional statement that printed the confirmation message.

This established that the PL-to-PS communication path was working correctly.

The problem was narrowed down to UART transmission.

## 5.3 Verifying the UART Output Function

The application was modified temporarily to transmit characters directly using:

```c
#include "xuartps_hw.h"
```

The following test was added inside `main()`:

```c
XUartPs_SendByte(0xFF010000U, 'T');
XUartPs_SendByte(0xFF010000U, 'E');
XUartPs_SendByte(0xFF010000U, 'S');
XUartPs_SendByte(0xFF010000U, 'T');
XUartPs_SendByte(0xFF010000U, '\r');
XUartPs_SendByte(0xFF010000U, '\n');
```

The processor reached the `XUartPs_SendByte()` function and executed the FIFO write operations.

The debugger showed:

```text
Base Address: 0xFF010000
FIFO Address: 0xFF010030
Data:         0x54
```

The value `0x54` represents the ASCII character `T`.

However, no readable `TEST` output appeared in PuTTY.

This indicated that reaching the FIFO write operation alone was not sufficient to establish successful UART transmission.

## 5.4 Inspecting the UART Status Register

The UART status register was inspected using:

```c
u32 uart_status = XUartPs_ReadReg(
    0xFF010000U,
    XUARTPS_SR_OFFSET
);
```

An initial reading was:

```text
0x00000000
```

The debugger also showed a Mode Register value of:

```text
0x0000000A
```

Further inspection was required because the UART peripheral had not been correctly initialized.

# 6. Discovering the UART Reset Problem

The XSDB console was used to investigate the UART peripheral directly.

The UART1 base address was:

```text
0xFF010000
```

An initial memory read was attempted:

```tcl
mrd 0xFF010000 4
```

XSDB returned:

```text
Memory read error at 0xFF010000.
Blocked address 0xFF010000.
Block level reset, bit 2 in RST_LPD_IOU2
```

This was the first direct indication that UART1 was being held in reset.

## 6.1 Inspecting the Reset Register

The reset register was read:

```tcl
mrd 0xFF5E0238
```

Result:

```text
FF5E0238: 000103EE
```

Bit 2 was set.

UART1's reset bit is controlled by bit 2 of `RST_LPD_IOU2`.

The relevant mask was:

```text
0x00000004
```

The reset bit was temporarily cleared while preserving the other register bits.

```tcl
mwr 0xFF5E0238 0x000103EA
```

The register was read back:

```tcl
mrd 0xFF5E0238
```

Result:

```text
FF5E0238: 000103EA
```

UART1 was now accessible through XSDB.

## 6.2 Reading UART1 Registers

The UART registers were inspected:

```tcl
mrd 0xFF010000 4
```

Results:

| Register | Address | Value |
|---|---|---|
| Control | `0xFF010000` | `0x00000128` |
| Mode | `0xFF010004` | `0x00000000` |
| Interrupt Enable | `0xFF010008` | `0x00000000` |
| Interrupt Disable | `0xFF01000C` | `0x00000000` |

The baud-rate registers were also inspected.

```tcl
mrd 0xFF010018
mrd 0xFF010034
```

Results:

```text
FF010018: 0000028B
FF010034: 0000000F
```

These values showed that the UART baud-rate generator and divider had not received the intended configuration.

# 7. Investigating the PS Initialization Scripts

Two different `psu_init.tcl` files were discovered in the Vitis workspace.

## 7.1 Application-Level Initialization Script

Location:

```text
hello_world_application/_ide/psinit/psu_init.tcl
```

This script contained UART1 initialization commands, including:

```tcl
mask_write 0XFF010000 0x000001FF 0x00000017
mask_write 0XFF010018 0x0000FFFF 0x0000007C
mask_write 0XFF010034 0x000000FF 0x00000006
```

The UART1 register descriptions were present as comments, but the `mask_write` statements themselves were executable Tcl commands.

The script was sourced through XSDB:

```tcl
source C:/Users/ayesha.javaid/kria_hello_world_vitis/hello_world_application/_ide/psinit/psu_init.tcl
```

Then:

```tcl
psu_init
```

However, reading the UART registers afterward showed that the expected values had not been applied.

The application-level script was therefore not the effective initialization source in this setup.

## 7.2 Platform-Level Initialization Script

A second script was located at:

```text
kv260_hw_platform/hw/sdt/psu_init.tcl
```

This script was sourced directly through XSDB:

```tcl
source C:/Users/ayesha.javaid/kria_hello_world_vitis/kv260_hw_platform/hw/sdt/psu_init.tcl
```

The initialization procedure was executed:

```tcl
psu_init
```

XSDB returned to the prompt without errors.

The UART registers were read again:

```tcl
mrd 0xFF010000
mrd 0xFF010004
mrd 0xFF010018
mrd 0xFF010034
```

The results were:

| Register | Before | After |
|---|---:|---:|
| Control | `0x128` | `0x114` |
| Mode | `0x000` | `0x020` |
| Baud Rate Generator | `0x28B` | `0x07C` |
| Baud Rate Divider | `0x0F` | `0x06` |

The platform-generated initialization script successfully applied the intended UART1 configuration.

This was the decisive finding in the UART debugging process.

# 8. Correcting the Vitis Hardware Launch Configuration

The application was previously using:

```text
hello_world_application/_ide/psinit/psu_init.tcl
```

The launch configuration was changed to use the platform-generated initialization script:

```text
kv260_hw_platform/hw/sdt/psu_init.tcl
```

The full path was:

```text
C:\Users\ayesha.javaid\kria_hello_world_vitis\kv260_hw_platform\hw\sdt\psu_init.tcl
```

The hardware launch configuration was kept responsible for:

- Programming the FPGA device.
- Running PS initialization.
- Downloading the application ELF.
- Starting the Cortex-A53 application.

The PS initialization setting remained enabled.

This eliminated the need to manually execute XSDB commands to configure UART1 before running the application.

## 8.1 Important Tcl Path Debugging Note

An initial attempt to use:

```tcl
source ${workspaceFolder}\hello_world_application\_ide\psinit\psu_init.tcl
```

failed because `${workspaceFolder}` is a Vitis/IDE variable and is not automatically defined in the XSDB Tcl environment.

Using Windows backslashes also caused path parsing problems.

The successful approach was to use the absolute path with forward slashes:

```tcl
source C:/Users/ayesha.javaid/kria_hello_world_vitis/kv260_hw_platform/hw/sdt/psu_init.tcl
```

# 9. Successful Execution

After correcting the Vitis initialization script path, the application was run through the normal Vitis hardware launch workflow.

The Vitis Serial Monitor on COM4 displayed the application's output.

The message observed was:

```text
Hello from PL world
```

This confirmed successful execution of the application and serial output through the configured UART.

The complete communication chain was now operational:

```text
Custom Verilog PL Module
          |
          v
     AXI GPIO
          |
          v
   AXI Interconnect
          |
          v
M_AXI_HPM0_LPD Interface
          |
          v
  ARM Cortex-A53
          |
          v
  Bare-Metal C Application
          |
          v
       PS UART1
          |
          v
    KV260 USB-UART
          |
          v
  Vitis Serial Monitor
```

# 10. Final Configuration Reference

## Vivado

| Component | Configuration |
|---|---|
| Board | Kria KV260 |
| Processing System | Zynq UltraScale+ MPSoC |
| PL clock | `pl_clk0`, 100 MHz |
| AXI master | `M_AXI_HPM0_LPD` |
| AXI GPIO | 32-bit input |
| AXI GPIO base address | `0xA0000000` |
| Custom PL module | `pl_hello` |
| UART1 | Enabled |
| UART1 TX/RX | MIO36/MIO37 |

## Vitis

| Component | Configuration |
|---|---|
| Platform | `kv260_hw_platform` |
| Processor | `psu_cortexa53_0` |
| OS | standalone |
| Architecture | 64-bit |
| Application | `hello_world_application` |
| Standard input | `psu_uart_1` |
| Standard output | `psu_uart_1` |
| UART base address | `0xFF010000` |
| PS initialization | Enabled |
| Initialization script | Platform-generated `hw/sdt/psu_init.tcl` |

## Serial Monitor

| Parameter | Value |
|---|---|
| Port | COM4 |
| Baud rate | 115200 |
| Data bits | 8 |
| Parity | None |
| Stop bits | 1 |
| Flow control | None |


# 12. Reproducibility Notes

For subsequent runs, the intended workflow is:

1. Open the Vivado project.
2. Generate the bitstream if the hardware design has changed.
3. Export the XSA if the hardware configuration has changed.
4. Update the Vitis platform if required.
5. Build the bare-metal application if its source or build configuration has changed.
6. Open the Vitis hardware launch configuration.
7. Confirm that PS initialization is enabled and that the platform-generated `psu_init.tcl` is selected.
8. Program the FPGA and launch the application.
9. Open the serial monitor on COM4 at 115200 baud.

Changing only the Tcl script path in the hardware launch configuration does not require rebuilding the application ELF.

The final goal is to reproduce the PL-to-PS communication and UART output using the standard Vitis launch process, without manually sourcing Tcl scripts or writing peripheral registers through XSDB.

---
# References and Technical Resources

The following resources were used, or are relevant, for understanding the hardware architecture, register configuration, software drivers, and debugging procedures documented in this project.

## 1. Zynq UltraScale+ MPSoC Architecture and Registers

**AMD UG1085 – Zynq UltraScale+ MPSoC Technical Reference Manual**

https://docs.amd.com/r/en-US/ug1085-zynq-ultrascale-trm

Useful for:
- Processing System (PS) architecture.
- Low-Power Domain (LPD) and Full-Power Domain (FPD).
- PS UART peripheral architecture.
- Peripheral clocking and reset concepts.
- PS-to-PL and PL-to-PS connectivity.

**AMD UG1087 – Zynq UltraScale+ Devices Register Reference**

https://docs.amd.com/r/en-US/ug1087-zynq-ultrascale-registers

Particularly relevant register references:

| Register | Address | Purpose |
|---|---|---|
| UART1 Control | `0xFF010000` | UART transmitter/receiver control |
| UART1 Mode | `0xFF010004` | UART data format and operating mode |
| UART1 Baud Rate Generator | `0xFF010018` | Baud-rate configuration |
| UART1 Channel Status | `0xFF01002C` | UART FIFO and channel status |
| UART1 TX/RX FIFO | `0xFF010030` | Transmit and receive data |
| UART1 Baud Rate Divider | `0xFF010034` | Baud-rate divider |
| CRL_APB RST_LPD_IOU2 | `0xFF5E0238` | Peripheral reset control |

These references were especially useful when investigating why UART register accesses initially failed and why the UART peripheral was not transmitting.

## 2. AXI GPIO and PL-to-PS Communication

**AMD PG144 – AXI GPIO LogiCORE IP Product Guide**

https://docs.amd.com/r/en-US/pg144-axi-gpio

Useful for:
- AXI GPIO architecture.
- Channel 1 data register (`GPIO_DATA`).
- Channel 1 direction register (`GPIO_TRI`).
- Input and output configuration.
- AXI GPIO register offsets.

The AXI GPIO instance in this project is configured as a 32-bit input channel. The PL-generated value `0x48454C4C` is read by the Cortex-A53 through the AXI interface.

## 3. KV260 Board Documentation

**AMD UG1089 – Kria KV260 Vision AI Starter Kit User Guide**

https://docs.amd.com/r/en-US/ug1089-kv260-starter-kit

Useful for:
- KV260 board architecture and interfaces.
- USB and serial interfaces.
- Board power-up and boot process.
- Vitis platform integration.
- Board reset and recovery procedures.

## 4. Vitis Embedded Software Development

**AMD UG1400 – Vitis Unified Software Platform Documentation**

https://docs.amd.com/r/en-US/ug1400-vitis-embedded

Useful for:
- Creating hardware platforms and standalone applications.
- Application build and launch configurations.
- Programming the FPGA device.
- Debugging Cortex-A53 applications.
- Using the Vitis debugger and serial terminal.
- Configuring board initialization through Tcl scripts.

**AMD Embedded Software Driver Repository**

https://github.com/Xilinx/embeddedsw

Useful for:
- Xilinx standalone BSP drivers.
- AXI GPIO driver implementation (`XGpio`).
- UARTPS driver implementation (`XUartPs`).
- Understanding functions such as `XGpio_Initialize()`, `XGpio_DiscreteRead()`, and `XUartPs_SendByte()`.

## 5. Debugging Tools and Commands

**AMD XSDB Documentation**

https://docs.amd.com/r/en-US/ug1400-vitis-embedded

Relevant commands used during debugging:

| Command | Purpose |
|---|---|
| `targets` | List available hardware targets |
| `targets -set <id>` | Select a processor target |
| `state` | Check processor execution state |
| `stop` | Halt the selected processor |
| `mrd <address>` | Read memory-mapped registers |
| `mwr <address> <value>` | Write to memory-mapped registers |
| `source <path>` | Execute a Tcl initialization script |

**Important:** Register writes performed during debugging should be treated as diagnostic experiments unless they are deliberately incorporated into the final hardware initialization procedure.

## 6. Project-Specific Debugging Evidence

The following are observations from this project's own debugging sessions, rather than values taken from external documentation:

- AXI GPIO base address: `0xA0000000`.
- PL-generated signature: `0x48454C4C`.
- UART1 base address: `0xFF010000`.
- Initial reset register read: `0x000103EE`.
- Reset register after the temporary diagnostic modification: `0x000103EA`.
- UART registers after running the platform-level `psu_init.tcl`:
  - Control: `0x00000114`
  - Mode: `0x00000020`
  - Baud rate generator: `0x0000007C`
  - Baud rate divider: `0x00000006`

The platform-generated initialization script was ultimately selected in the Vitis launch configuration instead of the application-level initialization script. Serial output was then observed successfully on COM4.

---

**Documentation note:** Register addresses, bit fields, and peripheral behavior should be interpreted using the AMD reference manuals. Values recorded in this project are actual debugging observations and should not be treated as universal reset or configuration values for every Zynq UltraScale+ design.