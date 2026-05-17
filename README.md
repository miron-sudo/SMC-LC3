# Simple Math Calculator (SMC)

## Introduction

The Simple Math Calculator is an LC-3 assembly program that performs basic arithmetic. Instead of typing expressions like `3 + 4`, the user enters the operands first, followed by the operator. For example, to calculate `3 + 4`, the user enters `3 4 +`.

The calculator supports addition, subtraction, multiplication, and division. It uses a stack to store numbers while calculations are being performed. The top of the stack, or TOS, holds the most recent value. When the user enters a period `.`, the calculator finishes and stores the final result in memory.

This program is written for the LC-3 architecture and can only be assembled and executed using LC-3 tools.

## Features

- Supports Reverse Polish Notation calculations
- Accepts numbers up to 4 digits
- Supports addition, subtraction, multiplication, and division
- Uses prompts to show calculator status
- Stores the final answer in the `RESULT` memory location

## Prompts

The calculator uses the following prompts:

- `>` ready to calculate
- `?` operation error
- `$` stack error
- `!` numeric overflow or underflow

## Installation

To run this program, you need to install LC-3 tools
1. Head to the [releases](https://github.com/chiragsakhuja/lc3tools/releases) page of the official lc3tools repo and pick the version supported for your system.
2. Open the program once installed.

### Steps

1. Save the program as an assembly file named `calculator.asm`.
2. Open the file in your LC-3 tool.
3. Assemble the program.
4. Load the assembled object file into the LC-3 simulator.
5. Run the program.

The program begins at memory address `.ORIG x3000`.

## Usage

When the program starts, it displays a title and instructions. The calculator then shows the ready prompt:

    >

Enter numbers and operators using RPN format.

The basic format is:

    number number operator

To finish the calculation, enter a period:

    .

## Usage Examples

### Addition

To calculate `3 + 4`, enter:

    >3 
    >4 
    >+ 
    >.

Expected result:

    RESULT = 7

### Subtraction

To calculate `9 - 5`, enter:

    >9 
    >5 
    >- 
    >.

Expected result:

    RESULT = 4

### Multiplication

To calculate `6 * 7`, enter:

    >6 
    >7 
    >* 
    >.

Expected result:

    RESULT = 42

### Division

To calculate `8 / 2`, enter:

    >8 
    >2 
    >/ 
    >.

Expected result:

    RESULT = 4

### Multi-Step RPN Calculation

To calculate `(3 + 4) * 2`, enter:

    >3 
    >4 
    >+ 
    >2 
    >* 
    >.

How it works:

    3 4 + gives 7
    7 2 * gives 14

Expected result:

    RESULT = 14

## Error Examples

### Operation Error

The `?` prompt appears when an operation cannot be completed.

Example:

    >5 
    >0 
    >/

This causes an operation error because division by zero is invalid.

### Stack Error

The `$` prompt appears when the stack does not contain enough numbers for an operation.

Example:

    >5 
    >+

The `+` operator needs two numbers, but only one number is on the stack.

### Numeric Overflow or Underflow

The `!` prompt appears when a calculation produces a value outside the range the calculator can safely represent.

Example:

    >9999 
    >9999 
    >*

This may cause numeric overflow because the result is too large for the calculator to safely store.

## Program Notes

- The calculator uses `R4` as the stack pointer.
- The stack begins at memory address `x4000`.
- The final result is stored in the memory label `RESULT`.
- The program uses `GETC` to read user input.
- The program uses `OUT` and `PUTS` to display output.
- The period `.` tells the calculator to finish input and use the top of the stack as the final answer.

## Limitations

- This program must be run using LC-3 tools.
- Input numbers are limited to 4 digits.
- The calculator uses a revised form of RPN, so normal infix expressions like `3 + 4` are not entered directly.
- Decimal numbers are not supported.
- Negative numbers cannot be typed directly, although subtraction may produce negative results depending on the calculation.
- Result is not printed in the console.
- Division is not accurate, and acts using integer division

## Example Session

    SMC RPN calculator
    Enter numbers up to 4 digits or +, -, *, /, or .
    >3 
    >4 
    >+ 
    >.
    Result: check RESULT in mem (should say 7)
