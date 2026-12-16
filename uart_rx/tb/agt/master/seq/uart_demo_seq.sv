// Sends the corner bytes, then num_write random bytes.
// with_glitch = 1 inserts a false start (glitch) item before every 3rd random byte
// and injects a data error into every 4th random byte.
class uart_demo_seq #(type REQ = uvm_sequence_item, type RSP = uvm_sequence_item) extends uvm_sequence #(REQ,RSP);

  `uvm_object_param_utils(uart_demo_seq #(REQ,RSP))

  int unsigned num_write   = 20;
  bit          with_glitch = 0;
  int unsigned n_glitch    = 0;

  function new(string name = "uart_demo_seq");
    super.new(name);
  endfunction

  task send(bit [7:0] d, bit g, bit use_d, bit e = 0);
    REQ req = REQ::type_id::create("req");
    start_item(req);
    assert(req.randomize());
    if (use_d) req.data = d;
    req.glitch = g;
    req.inject_err = e;
    // alternate short [10:20] / long [21:40] glitch so both cg_err bins are always hit
    if (g) req.glitch_len = (n_glitch++ % 2) ? $urandom_range(21,40) : $urandom_range(10,20);
    finish_item(req);
  endtask

  int unsigned cp_n, cp_err;

  // [CHECKPOINT] line for the phase that just ended: PASS when no UVM_ERROR was reported during it.
  // The scoreboard can report an error a few clocks after the stimulus, so it may land in the next phase.
  function void cp_log(string what);
    uvm_report_server rs = uvm_report_server::get_server();
    int unsigned      e  = rs.get_severity_count(UVM_ERROR);
    cp_n++;
    `uvm_info("CHECKPOINT", $sformatf("%0d. %s ... %s", cp_n, what, e == cp_err ? "PASS" : "FAIL"), UVM_NONE)
    cp_err = e;
  endfunction

  task body;
    bit [7:0] corner[6] = '{8'h00, 8'hFF, 8'h55, 8'hAA, 8'h01, 8'h80};
    foreach (corner[i]) send(corner[i], 0, 1);
    cp_log("1.2, 1.3: corner bytes 00 FF 55 AA 01 80");
    for (int ii = 0; ii < num_write; ii++) begin
      if (with_glitch && ii % 3 == 1) send(0, 1, 0);
      send(0, 0, 0, with_glitch && ii % 4 == 2);
    end
    cp_log("1.1, 1.4, 1.5, 2.5: random bytes and gaps, glitches in the err test");
  endtask

endclass
