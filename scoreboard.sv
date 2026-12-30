class scoreboard;

    mailbox mon2scb;
    int no_trans;
    int pass_count;
    int fail_count;
    logic [31:0] ref_q[$];

    localparam int DEPTH = 32;

    function new(mailbox mon2scb);
        this.mon2scb = mon2scb;
    endfunction

    task main();
        transaction trans;
        logic [31:0] expected;
        bit exp_full;
        bit exp_empty;

        forever begin
            mon2scb.get(trans);
            exp_full  = (ref_q.size() == DEPTH);
            exp_empty = (ref_q.size() == 0);
            
            if (trans.full !== exp_full) begin
                $error("[%0t] FULL mismatch: exp=%b got=%b", $time, exp_full, trans.full);
                fail_count++;
            end
            
            if (trans.empty !== exp_empty) begin
                $error("[%0t] EMPTY mismatch: exp=%b got=%b", $time, exp_empty, trans.empty);
                fail_count++;
            end

            if (trans.wr_en && !trans.rd_en) begin
                if (!exp_full) begin
                    ref_q.push_back(trans.data_in);
                    $display("[%0t] SCB WRITE: data=%h size=%0d", $time, trans.data_in,ref_q.size());
                end
                else begin
                    $display("[%0t] SCB: Write when FULL", $time);
                end
            end

            else if (trans.rd_en && !trans.wr_en) begin
                if (!exp_empty) begin
                    expected = ref_q.pop_front();
                    if (trans.data_op === expected) begin
                        $display("[%0t] SCB PASS: exp=%h got=%h", $time, expected,trans.data_op);
                        pass_count++;
                    end
                    else begin
                        $error("[%0t] SCB FAIL: exp=%h got=%h", $time, expected,trans.data_op);
                        fail_count++;
                    end
                end
                else begin
                    $display("[%0t] SCB: Read when EMPTY", $time);
                end
            end
            no_trans++;
        end
    endtask
endclass
