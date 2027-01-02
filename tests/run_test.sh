#!/bin/bash

set -e

python3 generate_program.py

iverilog -g2012 -s PipelinedProcessor_tb -o sim ../src/*.sv PipelinedProcessor_tb.sv

vvp sim