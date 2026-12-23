# Chapter 2: State of the Art

## 2.1. RISC-V and CORE-V Wally
 ### 2.1.1. RISC-V ISA ###
   //bastante parecido a las introducciones de Marioy de Adrián, es casi repetir la misma info, descripción de RISCV basica, como funciona (basicamente el libro de Harris, recordar hacer cita \cite{harris2026}), unirlo al siguiente punto que es ua OpenHW y Wally haciendo alusión a la parte educativa de RISCV (como hacia mario). Reoranizar mejor esta parte, mejor mas parecido al recorrido temporal del libro de Harris

  RISC-V es una Instruction Set Architecture (ISA) (//RECORDAR meter ISA como siglas en Overleaf para su posterior mención//) de tipo Reduced Instruction Set Computer (RISC), de estándar abierto y actualmente gestionada por RISC-V International (\cite{harris2026}).

  A diferencia de las arquitecturas Complex Instruction Set Computer (CISC) como x86 que se basan en instrucciones de longitud variable y una lógica de decodificación compleja (lo que realentizaba el tiempo de diseño y aumentaba la frecuencia de errores), RISC minimiza el set de instrucciones necesarias para compiñar y mantiene una arquitectura más simple(// apatado de CISC and RISC en \cite{harris2026}).

  Desarrollo de RISC-V en Berkeley, muy similar al set de instrucciones MIPS. Crecimiento extraordinario de RISC-V desde 2010.

  RISC-V es una arquitectura de quinta generación de RISC. Es una ISA de load/store, donde las instrucciones operan sobre datos en registros rápidos (//alomejor qeda rarp esta traduccion de fast registers) y se usan instruccioens de load y store explicitas para mover datos entre la memoria y estos registros. La ISA base dispone de un contador de programas de anchura XLEN y de 32 registros de propósito general (x0–x31) de ancho XLEN, de los cuales el x0 está fijado físicamente al valor cero. La anchura denominada XLEN, puede ser de 32 o 64 bits, según la arquitectura implementada. Las instrucciones de la ISA base tienen una longitud fija de 32 bits y se organizan en seis formatos (R, I, S, B, U y J), cuyos campos mantienen posiciones regulares para simplificar su decodificación y ejecución \cite{harris2026}.

  Una de las principales características de RISC-V es su estructura modular, que permite combinar una ISA base de enteros con distintas extensiones estandarizadas en función de las necesidades de cada implementación. Las arquitecturas base RV32I y RV64I proporcionan las operaciones fundamentales sobre enteros, mientras que las extensiones incorporan funcionalidades adicionales, como multiplicación y división (M), operaciones atómicas (A), aritmética en coma flotante (F y D) e instrucciones comprimidas (C), que utilizan codificaciones de 16 bits para mejorar la densidad del código. Esta modularidad permite utilizar RISC-V en un amplio rango de aplicaciones, desde sistemas embebidos de recursos limitados hasta procesadores de 64 bits capaces de ejecutar sistemas operativos como Linux \cite{harris2026}.

  //Lo mas importante a mencionar en este apartado:
  El carácter abierto de RISC-V facilita su uso con fines educativos y de investigación, ya que permite tanto estudiar y modificar la arquitectura del procesador, como desarrollar nuevas funcionalidades hardware sin las restricciones propias de las arquitecturas cerradas(//no sé como denominarlas exactamente). Esto ha favorecido el desarrollo de implementaciones de código abierto y herramientas que permiten analizar el funcionamiento de los procesadores y experimentar con modificaciones arquitectónicas en System on Chip (SoC).
### 2.1.2. OpenHW Foundation & CORE-V Wally ###

  //OpenHW Foundation (formally the OpenHW Group) is a not-for-profit, global organization driven by its members and individual contributors where hardware and software designers collaborate in the development of open-source cores, related IP, tools and software.
  Del github oficial de OpenHW Foundation, importante recordar que ya no es OpenHW Group, añadir cita a el repo si al final uso esta primera frase interoductoria o algo parecido. Añadir RISC-V a la frase introductoria, además de citar (al igual que hacen mario y adrián) al resto de la familia con la que trabajan de CORE-V: CVE4 está orientado a microcontroladores embebidos de 32 bits, CVA6 proporciona un núcleo de clase aplicación de 64 bits y alto rendimiento.
  Despues de estos (ver si meter alguno más que también sea relevante) introducir ya Wally (meter CVW como sigla) decir que está diseñado específicamente para la educación, la investigación y la creación de prototipos arquitectónicos (\cite{cvw_repo}).

  Wally está implementado en SystemVerilog. ES altamente parametrizable. Se basa en una segmentación ordenada de cinco etapas (in-order pipeline). Su diseño está documentado junto con el libro RISC-V System-on-Chip Design, de Harris et al. (\cite{harris2026}). Su facilidad de parametrización incluye desde implementaciones mínimas de 32 bits para sistemas embebidos (rv32e) hasta de propósito general de 64 bits (rv64gc), incorporando cachés L1 opcionales de instrucciones y datos, predicción de saltos, soporte para memoria virtual y periféricos estándar del sistema RISC-V (CLINT, PLIC, UART, SPI y GPIO). Junto con su conjunto de herramientas de verificación de código abierto y sus flujos de implementación en FPGA ya disponibles, esta organización del RTL convierte a Wally en una plataforma accesible para la integración de extensiones hardware personalizadas. (//puedo meter la parte del repo en la que hablan de como contribuir y demas)


  //Párrafo donde explico que para implementar Wally en la FPGA Arty A7 se ha seleccionado la configuración rv64gc. decir que carga linux en la fgpa \cite{cvw_repo}. Hablar tambien en este caso sobre la ruta de datos de 64 bits, que determina el ancho del bus de la lectura de rafagas AXI4 hacia la memoria DDR3 y la delos registros de control AXI para el DMA. TAmbien mencionar la memoria y almacenamiento en caché (L1 , PMA y demás), la reconfiguración de regiones de memoria para los registros de control de los perifericos. La gestión del acceso compartido a la memoria DDR3 externa.
  Puedo meter fotos esquematicas para que se vea
### 2.1.3. Core, Uncore y despliegue FPGA (fpgaTopArtyA7) ###
  - Core: pipeline de 5 etapas, cachés L1, MMU (\cite{harris2026}).
  - Uncore: CLINT, PLIC, Boot ROM, periféricos APB/AHB (\cite{tfg_adrian}, \cite{tfg_mario}).
  - **Clave para el TFG:** En fpgaTopArtyA7, el bus AHB externo pasa por un puente AHB-to-AXI hacia el controlador DDR3 (MIG) (\cite{tfg_mario}).
  - //Insertar tabla: Mapa de memoria de Wally (destacando RAM en 0x8000_0000 y zona de periféricos).
  - // Insertar figura: wally-axi-arch.pdf (adaptada de Mario Fig. 2.2). HAcerla yo

## 2.2. AMBA Bus Architecture
### 2.2.1. Comparativa APB, AHB y AXI ###
   - Insertar tabla comparativa: Ancho de banda, segmentación, soporte de bursts y uso concreto dentro de Wally (\cite{tfg_mario} y las fuentes oficiales).
  - Breve explicación (1 párrafo cada uno mas o menos supongo) de AHB y APB para justificar por qué no sirven para vídeo en DDR3 (//alomejor citar el tfg de adrian si procede).
### 2.2.2. Protocolo AXI4 en profundidad ###
  - Terminología *Manager* / *Subordinate* (//ya no es Maestro y esclavo o lya no se llama asi creo) y separación en **5 canales**: AW, W, B, AR, R (\cite{arm_axi}).
  - Insertar figura: axi4-channels.pdf (lectura y escritura).
  - **Handshake VALID/READY:** Transferencia en flanco de subida cuando ambos están a 1. Regla anti-*deadlock* (el emisor no puede esperar a READY para subir VALID) (\cite{arm_axi}, \cite{zipcpu_axi}).
  - **Transferencias en ráfaga (*Bursts*):**
### 2.2.3. Que AXI voy a usar (//Estoy desarrolando un AXI-Lite ahoramismo) ###
### 2.2.4. Interconexión multi-maestro (*AXI Interconnect*) ###
  - En Wally base solo hay un maestro (CPU). Al añadir el DMA hay 2 maestros compartiendo la DDR3 -> necesidad del árbitro y decodificación de direcciones (\cite{xilinx_interconnect}).

## 2.3. Direct Memory Access (DMA)

## 2.4. Video Graphics Array (VGA) Standard
Señales físicas (R, G, B analógicas vía DAC RGB444 en Digilent Pmod VGA + HSYNC, VSYNC) (\cite{digilent_pmod_vga}). //me puedo orientar por lo que puso adrian en \cite{tfg_adrian}
  - Insertar figura alomejor: vga-timing.pdf.
Cálcular ancho de banda y memoria (y justificarlo)
