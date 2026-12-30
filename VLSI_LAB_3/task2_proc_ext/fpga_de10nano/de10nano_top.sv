// DE10-Nano (Cyclone V SoC 5CSEBA6U23I7) wrapper for the Lab 3 extension, stepped by hand.
// KEY[0] = mclock (press: fetch the next instruction), KEY[1] = pclock (press: one processor clock).
// SW[0] = resetn (down = reset), SW[1] = run, SW[3:2] = what the LEDs show:
//   00 bus[7:0]   01 bus[15:8]   1x {done, 2'b00, address counter}
// KEY pressed = 0 (debounced on the board), SW up = 1, LED 1 = on. GPIO_0[15:0] = bus, GPIO_0[16] = done.
module de10nano_top (
  input  logic [1:0]  KEY,
  input  logic [3:0]  SW,
  output logic [7:0]  LED,
  output logic [16:0] GPIO_0
);
  logic        done;
  logic [4:0]  addr;
  logic [15:0] buswires;

  proc_ext u_proc_ext (
    .mclock   (~KEY[0]),
    .pclock   (~KEY[1]),
    .resetn   (SW[0]),
    .run      (SW[1]),
    .done     (done),
    .addr     (addr),
    .buswires (buswires)
  );

  assign LED    = SW[3] ? {done, 2'b00, addr} : (SW[2] ? buswires[15:8] : buswires[7:0]);
  assign GPIO_0 = {done, buswires};

endmodule : de10nano_top
