module vmem(
    input [9:0] h_addr,
    input [8:0] v_addr,
    output [23:0] vga_data
);

reg [11:0] vga_mem [0:327679];

wire [18:0] addr={h_addr,v_addr};
wire [11:0] pixel=vga_mem[addr];

initial begin
    $readmemh("resource/picture.hex",vga_mem);
end

wire [7:0] r8={pixel[11:8],4'b0};
wire [7:0] g8={pixel[7:4],4'b0};
wire [7:0] b8={pixel[3:0],4'b0};

assign vga_data={r8,g8,b8};

endmodule
