FPGA Day 5 – Print Queue

This project is my RTL solution for Advent of Code 2024 – Day 5 (Print Queue).

The task is to check whether page update lists already follow a set of ordering rules.
Each rule X|Y means that if both pages appear in an update, page X must come before page Y.

Only updates that already satisfy all applicable rules are considered valid.

Design overview

The design stores:

a fixed list of ordering rules

a set of page updates with different lengths

For each update:

the logic checks all rules

rules referring to missing pages are ignored

if any rule is violated, the update is marked invalid

If the update is valid, the middle page number of that update is added to an accumulator.

After all updates are processed, the final sum is presented on the output.

RTL interface

Inputs

clk – system clock

reset_n – active-low reset

start – begin processing

Outputs

done – asserted when all updates are processed

sum_out – sum of middle pages from valid updates

Testbench

The testbench:

applies reset

starts the operation

waits for completion

prints the final sum

For the example input provided in the problem statement, the expected result is:

SUM = 143

Files

day5_print_queue.vhd – RTL implementation

tb_day5_print_queue.vhd – testbench

README.md – documentation
