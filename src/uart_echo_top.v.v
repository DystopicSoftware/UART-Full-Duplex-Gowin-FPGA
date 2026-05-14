/*
 * Módulo: Top Level UART Echo con Buffer FIFO (16 Bytes)
 * Plataforma: Sipeed Tang Primer 20K (GW2A-18)
 * Proyecto: Dystopic Software
 */

module uart_echo_top #(
    parameter CLKS_PER_BIT = 234 // 27MHz / 115200 baudios
)(
    input wire clk,
    input wire rst_n,
    input wire rx_in,
    output wire tx_out
);

    // Señales de interconexión
    wire [7:0] rx_data;
    wire rx_done;
    reg [7:0] tx_data;
    reg tx_start;
    wire tx_done;

    // --- Instancia de Módulos ---
    uart_rx #(.CLKS_PER_BIT(CLKS_PER_BIT)) rx_inst (
        .clk(clk), .rst_n(rst_n), .rx_in(rx_in),
        .rx_data(rx_data), .rx_done(rx_done)
    );

    uart_tx #(.CLKS_PER_BIT(CLKS_PER_BIT)) tx_inst (
        .clk(clk), .rst_n(rst_n), .tx_start(tx_start),
        .tx_data(tx_data), .tx_out(tx_out), .tx_done(tx_done)
    );

    // --- Memoria FIFO Circular (Profundidad: 16) ---
    reg [7:0] fifo_mem [0:15];
    reg [3:0] write_ptr; // Puntero de escritura (RX)
    reg [3:0] read_ptr;  // Puntero de lectura (TX)
    
    wire fifo_empty = (write_ptr == read_ptr);
    wire fifo_full  = (write_ptr + 1'b1 == read_ptr);

    // --- Bloque 1: Escritura en FIFO y Conversión ASCII ---
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            write_ptr <= 4'd0;
        end else begin
            if (rx_done && !fifo_full) begin
                // Corrección Lógica (Compuerta AND implementada por rango)
                if (rx_data >= 8'h61 && rx_data <= 8'h7A) 
                    fifo_mem[write_ptr] <= rx_data - 8'h20;
                else 
                    fifo_mem[write_ptr] <= rx_data;
                
                write_ptr <= write_ptr + 1'b1; // Avanza en el anillo circular
            end
        end
    end

    // --- Bloque 2: FSM de Transmisión (Basado en tu diagrama) ---
    reg [1:0] tx_state;
    reg tx_busy; // Bandera interna para emular tu diagrama

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            read_ptr <= 4'd0;
            tx_start <= 1'b0;
            tx_state <= 2'd0;
            tx_busy <= 1'b0;
        end else begin
            // Capturar la finalización del TX del módulo inferior
            if (tx_done) tx_busy <= 1'b0;

            case (tx_state)
                0: begin // ESTADO IDLE: Esperar datos en la FIFO
                    if (!fifo_empty && !tx_busy) begin
                        tx_data <= fifo_mem[read_ptr];
                        tx_start <= 1'b1;
                        tx_busy <= 1'b1; // Marcamos ocupado (Handshake)
                        tx_state <= 2'd1;
                    end
                end
                
                1: begin // ESTADO START: Dar un ciclo de reloj para activar TX
                    tx_start <= 1'b0;
                    read_ptr <= read_ptr + 1'b1; // Avanzamos el puntero de lectura
                    tx_state <= 2'd2;
                end
                
                2: begin // ESTADO WAIT: Equivalente a tu bucle "If Tx.busy"
                    if (!tx_busy) begin
                        tx_state <= 2'd0; // Volver a revisar la FIFO
                    end
                end
                
                default: tx_state <= 2'd0;
            endcase
        end
    end

endmodule