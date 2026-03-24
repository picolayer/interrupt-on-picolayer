# Test Automation with Renode on Picolayer

Firmware testing example using [Picolayer](https://picolayer.dev) for automated Renode emulation in CI.

Originally based on the Interrupt blog post: [Firmware Testing with Renode and Github Actions](https://interrupt.memfault.com/blog/test-automation-renode).

## Overview

This repo contains a bare-metal STM32F429 UART shell firmware tested via Renode emulation on the Picolayer platform. The firmware implements a simple command-line interface over USART2 with commands like `ping`, `help`, `greet <name>`, and `fault`.

## How It Works

1. **Build** — `arm-none-eabi-gcc` compiles the firmware into an ELF binary
2. **Upload** — The Picolayer GitHub Action uploads the firmware and Robot Framework test to Picolayer's cloud
3. **Emulate** — Picolayer spins up a Renode container matching the hardware defined in `picolayer.yml`
4. **Test** — Robot Framework drives the emulated UART to verify firmware behavior
5. **Report** — Results (pass/fail, logs, HTML report) are returned to the GitHub Actions run

## Project Structure

```
picolayer.yml                       # Hardware definition (STM32F429 + CCM)
.github/workflows/picolayer.yml     # CI workflow using Picolayer action
tests/test-basic.robot              # Robot Framework test cases
src/                                # Firmware source (C, libopencm3)
Makefile                            # Firmware build
stm32f429i-discovery.ld             # Linker script
```

## Configuration

### `picolayer.yml`

Declares the emulated hardware in full hardware mode:
- **CPU**: Cortex-M4F
- **Flash**: 1MB at `0x08000000`
- **SRAM**: 256KB at `0x20000000`
- **CCM**: 64KB at `0x10000000` (Core-Coupled Memory)
- **Peripherals**: USART2, GPIOA, GPIOD

### Test Cases

| Test | Description |
|------|-------------|
| Ping | Sends `ping`, expects `PONG` |
| Help Menu | Sends `help`, verifies command listing |
| Greet | Sends `greet Tyler`, expects `Hello Tyler!` |
| Trigger Fault | Sends `fault`, expects crash (non-critical) |

## Setup

### Prerequisites

- A [Picolayer](https://picolayer.dev) account with an API key
- `PICOLAYER_TOKEN` added as a GitHub Actions secret

### CI

Push to `master` or open a PR — the workflow builds firmware and runs Picolayer tests automatically.

### Local Development

Build firmware locally (requires `arm-none-eabi-gcc`):

```bash
make -j4
```

## License

MIT — See [LICENSE](LICENSE).
