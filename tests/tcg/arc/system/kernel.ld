OUTPUT_ARCH(arc)
ENTRY(_start)

MEMORY
{
    code (rx) : ORIGIN = DEFINED(__code_origin) ? __code_origin : 0x80000000,
                LENGTH = DEFINED(__code_length) ? __code_length : 4M
    data (rw) : ORIGIN = DEFINED(__data_origin) ? __data_origin : 0x80400000,
                LENGTH = DEFINED(__data_length) ? __data_length : 4M
}

SECTIONS
{
    .text : {
        /* INT_VECTOR_BASE ignores the low 10 bits (11 on ARCv3 64-bit) */
        . = ALIGN(2048);
        KEEP(*(.vectors))
        KEEP(*(.text.init))
        *(.text .text.* .gnu.linkonce.t.*)
    } >code

    /* JLI (Jump and Link Indexed) table, used with code density */
    .jlitab : {
        __JLI_TABLE__ = .;
        *(.jlitab*)
    } >code

    .rodata : {
        *(.rodata .rodata.* .gnu.linkonce.r.*)
        *(.rodata1)
        *(.sdata2 .sdata2.* .gnu.linkonce.s2.*)
    } >code

    .data : ALIGN(8) {
        *(.data .data.* .gnu.linkonce.d.*)
        *(.data1)
    } >data

    /*
     * Small data is addressed relative to gp (= __SDATA_BEGIN__) with
     * short offsets (about +-1 KB for word accesses), so .sdata and .sbss
     * get their own output sections, right next to each other. Inside
     * .bss, .sbss would move along with the .bss alignment, which can be
     * large (16 KB for test_data in the memory test), and go out of range.
     */
    .sdata : ALIGN(4) {
        __SDATA_BEGIN__ = . + 0x100;
        *(.sdata .sdata.* .gnu.linkonce.s.*)
    } >data

    .sbss : ALIGN(4) {
        __bss_start = .;
        *(.sbss .sbss.* .gnu.linkonce.sb.*)
        *(.scommon)
    } >data

    .bss : ALIGN(8) {
        *(.bss .bss.* .gnu.linkonce.b.*)
        *(COMMON)
        . = ALIGN(8);
        __bss_end = .;
    } >data
    _end = .;

    /* Reserving the stack here makes the linker check that it fits */
    .stack (NOLOAD) : ALIGN(16) {
        . += DEFINED(__stack_size) ? __stack_size : 64K;
        __stack = .;
    } >data

    /DISCARD/ : {
        *(.note .note.*)
        *(.eh_frame .eh_frame.*)
    }
}
