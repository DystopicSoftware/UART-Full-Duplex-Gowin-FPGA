\# 📡 Diseño y Verificación UART Full Duplex con Buffer FIFO



\*\*Autor:\*\* Juan Esteban Villada  

\*\*Laboratorio/Organización:\*\* Dystopic Software  



\## 📝 Descripción del Proyecto

Este proyecto implementa un sistema de comunicación serial asíncrona (UART) bidireccional (Full Duplex) desde cero utilizando Verilog. El sistema incluye un módulo de procesamiento en hardware que intercepta los datos de recepción, convierte los caracteres alfabéticos en minúscula a mayúscula (mediante manipulación de la tabla ASCII) y los retransmite a la computadora.



Para garantizar la integridad de los datos ante ráfagas de transmisión (Data Overrun), se diseñó e integró una memoria FIFO circular de 16 bytes controlada por una Máquina de Estados Finitos (FSM) con protocolo de \*handshaking\*.



\## ⚙️ Especificaciones Técnicas

\* \*\*Hardware Target:\*\* Sipeed Tang Primer 20K Dock Full (FPGA Gowin GW2A-LV18PG256C8/I7)

\* \*\*Frecuencia de Reloj:\*\* 27 MHz

\* \*\*Baud Rate:\*\* 115200 bps

\* \*\*Trama:\*\* 8 Bits de datos, Sin paridad, 1 Bit de parada (8N1)

\* \*\*Sobremuestreo RX:\*\* 16x (Lectura en el centro del bit)

\* \*\*Protección CDC (Clock Domain Crossing):\*\* Sincronizador de 2 etapas (Double-Flop) en la línea de recepción.



\## 🗂️ Arquitectura del Sistema

El diseño modular consta de tres bloques principales:

1\. `uart\_rx.v`: Receptor con mitigación de metaestabilidad y sobremuestreo.

2\. `uart\_tx.v`: Transmisor controlado por FSM.

3\. `uart\_echo\_top.v`: Módulo de nivel superior (Top Level) que instancia el RX, el TX, la memoria RAM interna (Buffer FIFO) y la lógica combinacional para la resta hexadecimal (`- 0x20`) del procesamiento ASCII.



\## 📌 Mapa de Pines (Physical Constraints)

El ruteo se realizó hacia el puente USB-UART (CH552/BL702) integrado en el Dock de la placa:

\* \*\*Reloj (`clk`):\*\* Pin H11

\* \*\*Reset (`rst\_n`):\*\* Pin T10 (Botón S1)

\* \*\*Recepción (`rx\_in`):\*\* Pin T13

\* \*\*Transmisión (`tx\_out`):\*\* Pin M11



\## 🔬 Verificación y Pruebas

<img width="1864" height="485" alt="Captura de pantalla 2026-05-14 112032" src="https://github.com/user-attachments/assets/5a65e4c3-dabe-4302-b278-b1a6e05331cc" />


El diseño superó dos fases estrictas de verificación:

1\. \*\*Simulación (Unit \& Integration Testing):\*\* Uso de Icarus Verilog y visualización de formas de onda en EPWave para comprobar la sincronización del \*baud tick\* y el comportamiento de los punteros (`read\_ptr`, `write\_ptr`) de la memoria FIFO.

2\. \*\*Implementación Física:\*\* Síntesis y PnR exitosos en Gowin EDA, sin violaciones de temporización. Pruebas de estrés enviando ráfagas continuas de datos desde un terminal serial (YAT) confirmando el cero por ciento (0%) de pérdida de paquetes.

