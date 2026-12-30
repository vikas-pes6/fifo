`timescale 1ns / 1ps

interface fifo_intf (input logic clk, input logic rst);
    logic [31:0] data_in;
    logic        wr_en;
    logic        rd_en;
    logic [31:0] data_op;
    logic        full;
    logic        empty;

    clocking driver_cb @(posedge clk);
        default input #1step output #1step;
        output data_in, wr_en, rd_en;
        input  data_op, full, empty;
    endclocking

    clocking monitor_cb @(posedge clk);
        default input #1step output #1step;
        input data_in, wr_en, rd_en, data_op, full, empty;
    endclocking

    modport DRIVER  (clocking driver_cb,  input clk, rst);
    modport MONITOR (clocking monitor_cb, input clk, rst);
endinterface
