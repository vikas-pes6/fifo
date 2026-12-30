class transaction;
    bit        rst;
    bit        clk;
    rand bit [31:0] data_in;
    rand bit        wr_en;
    rand bit        rd_en;
    bit [31:0] data_op;
    bit        full;
    bit        empty;

    constraint wr_rd_en { wr_en != rd_en; }

    function transaction copy();
        transaction t = new();
        t.rst     = this.rst;
        t.clk     = this.clk;
        t.data_in = this.data_in;
        t.wr_en   = this.wr_en;
        t.rd_en   = this.rd_en;
        t.data_op = this.data_op;
        t.full    = this.full;
        t.empty   = this.empty;
        return t;
    endfunction
endclass
