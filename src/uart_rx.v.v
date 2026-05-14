/*
 * Módulo: Top Level UART Echo con Buffer FIFO (16 Bytes)
 * Plataforma: Sipeed Tang Primer 20K (GW2A-18)
 * Proyecto: Dystopic Software
 */

module uart_rx #(
    parameter CLKS_PER_BIT = 434
)(
    input wire clk,
    input wire rst_n,       // Reset negado
    input wire rx_in,       // Entrada asíncrona serial
    output reg [7:0] rx_data, // Byte recibido
    output reg rx_done      // Bandera de dato listo
);

    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam DATA  = 2'b10;
    localparam STOP  = 2'b11;

    reg [1:0] state;
    reg [8:0] clk_count;
    reg [2:0] bit_index;
    
    // Sincronizador CDC (Doble Flop)
    reg rx_sync_1, rx_sync_2;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            rx_sync_1 <= 1'b1;
            rx_sync_2 <= 1'b1;
        end else begin
            rx_sync_1 <= rx_in;
            rx_sync_2 <= rx_sync_1; // Usamos rx_sync_2 en el resto del código
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= IDLE;
            rx_done <= 1'b0;
            rx_data <= 8'd0;
            clk_count <= 0;
            bit_index <= 0;
        end else begin
            case (state)
                IDLE: begin
                    rx_done <= 1'b0;
                    clk_count <= 0;
                    bit_index <= 0;
                    if (rx_sync_2 == 1'b0) begin // Detecta Start bit
                        state <= START;
                    end
                end

                START: begin
                    // Muestrea en la mitad del bit para mayor seguridad
                    if (clk_count == (CLKS_PER_BIT / 2)) begin
                        if (rx_sync_2 == 1'b0) begin // Verifica que siga siendo 0
                            clk_count <= 0;
                            state <= DATA;
                        end else begin
                            state <= IDLE; // Falsa alarma (glitch)
                        end
                    end else begin
                        clk_count <= clk_count + 1;
                    end
                end

                DATA: begin
                    if (clk_count < CLKS_PER_BIT - 1) begin
                        clk_count <= clk_count + 1'b1; // Suma un bit de magnitud
                    end else begin
                        clk_count <= 0;
                        rx_data[bit_index] <= rx_sync_2; // Guarda el bit
                        if (bit_index < 7) begin
                            bit_index <= bit_index + 1'b1;
                        end else begin
                            bit_index <= 0;
                            state <= STOP;
                        end
                    end
                end

                STOP: begin
                    if (clk_count < CLKS_PER_BIT - 1) begin
                        clk_count <= clk_count + 1'b1; // Suma un bit de magnitud
                    end else begin
                        rx_done <= 1'b1; // Dato listo
                        clk_count <= 0;
                        state <= IDLE;
                    end
                end
                
                default: state <= IDLE;
            endcase
        end
    end
endmodule