module uart_tx #(
    parameter CLKS_PER_BIT = 434
)(
    input wire clk,
    input wire rst_n,       // Reset negado
    input wire tx_start,    // Señal para iniciar transmisión
    input wire [7:0] tx_data, // Byte a transmitir
    output reg tx_out,      // Salida serial
    output reg tx_done      // Bandera de finalización
);

    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam DATA  = 2'b10;
    localparam STOP  = 2'b11;

    reg [1:0] state;
    reg [8:0] clk_count;
    reg [2:0] bit_index;
    reg [7:0] data_reg;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= IDLE;
            tx_out <= 1'b1; // Línea en alto por defecto (Idle)
            tx_done <= 1'b0;
            clk_count <= 0;
            bit_index <= 0;
            data_reg <= 8'd0;
        end else begin
            case (state)
                IDLE: begin
                    tx_out <= 1'b1;
                    tx_done <= 1'b0;
                    clk_count <= 0;
                    bit_index <= 0;
                    if (tx_start) begin
                        data_reg <= tx_data;
                        state <= START;
                    end
                end

                START: begin
                    tx_out <= 1'b0; // Bit de inicio (0)
                    if (clk_count < CLKS_PER_BIT - 1) begin
                        clk_count <= clk_count + 1'b1; // Suma un bit de magnitud
                    end else begin
                        clk_count <= 0;
                        state <= DATA;
                    end
                end

                DATA: begin
                    tx_out <= data_reg[bit_index];
                    if (clk_count < CLKS_PER_BIT - 1) begin
                        clk_count <= clk_count + 1'b1; // Suma un bit de magnitud
                    end else begin
                        clk_count <= 0;
                        if (bit_index < 7) begin
                            bit_index <= bit_index + 1'b1;
                        end else begin
                            bit_index <= 0;
                            state <= STOP;
                        end
                    end
                end

                STOP: begin
                    tx_out <= 1'b1; // Bit de parada (1)
                    if (clk_count < CLKS_PER_BIT - 1) begin
                        clk_count <= clk_count + 1'b1; // Suma un bit de magnitud
                    end else begin
                        tx_done <= 1'b1;
                        clk_count <= 0;
                        state <= IDLE;
                    end
                end
                
                default: state <= IDLE;
            endcase
        end
    end
endmodule