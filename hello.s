.bss
.balign 8

chunk_list:
	.skip 64

	.data

hello:
	.ascii "Hello, World!\n"
	hello_len = . - hello

intervals:
	.quad 32, 64, 128, 256, 512, 1024, 2048, 4096

	.text

	//	.global _start

	.global hello_alloc
	.global hello_free
	.global hello_init

/* _start:

	adr x1, hello
	mov x2, hello_len

	bl init

	bl write

	mov x1, #0
	mov x8, #0x5D
	svc #0*/
hello_init:
	stp x29, x30, [sp, #-16]!
	mov x29, sp

	mov x9, #10
	bl  getStartPages

	mov x1, #16384
	mov x2, #32
	mov x3, #0

	// x1 page size x2 chunk size all in bytes x3 n
	// laver det her ordenlidt en gang
	bl loop2

	mov x1, #16384
	mov x2, #64
	mov x3, #1
	bl  loop2

	mov x1, #16384
	mov x2, #128
	mov x3, #2
	bl  loop2

	mov x1, #16384
	mov x2, #256
	mov x3, #3
	bl  loop2

	mov x1, #16384
	mov x2, #512
	mov x3, #4
	bl  loop2

	mov x1, #16384
	mov x2, #1024
	mov x3, #5
	bl  loop2

	mov x1, #16384
	mov x2, #2048
	mov x3, #6
	bl  loop2

	mov x1, #16384
	mov x2, #4096
	mov x3, #7
	bl  loop2

	ldp x29, x30, [sp], #16

	ret

getStartPages:  // get start pages
	subs x9, x9, #1

	adrp x10, chunk_list
	add  x10, x10, :lo12:chunk_list

	// mmap args :)
	mov x0, #0
	mov x1, #16384
	mov x2, #3
	mov x3, #0x22
	mov x4, #-1
	mov x5, #0
	mov x8, #222
	svc #0

	str x0, [x10, x9, lsl #3]

	cbnz x9, getStartPages
	ret

loop2:  // Burde stifte navn
	adrp x10, chunk_list
	add  x10, x10, :lo12:chunk_list

	ldr x11, [x10, x3, lsl #3]

	mov x14, x11

	//

	mov x12, #0
	mov x13, x1
	sub x13, x13, x2

1:

	add  x12, x11, x2
	str  x12, [x11]
	mov  x11, x12
	subs x13, x13, x2
	cbnz x13, 1b

	mov x8, #0
	sub x8, x1, x2
	str xzr, [x14, x8]
	ret
/*
	mov x12, x1
	sub x12, x12, x2
	sub x1, x1, x2

	sub x13, x12, x1

	add x14, x13, x2
	add x15, x11, x14

	str x15, [x11, x13]

	subs x1, x1, x2
	cbnz x1, loop2

	str xzr, [x11, x12]*/
	ret

findRightChunkForSize:  // x1 size x2 smallet chunk sizein byets
	mov x12, #-1
	mov x9, #0

1:
	mov  x10, #2
	mov  x11, #1
	subs x9, x1, x2

	add  x12, x11, x12 // HUSK AT SÆT x12 til -1 før func
	mul  x2, x2, x10
	b.mi 1b            // findRightChunkForSize

	mov x0, x12
	ret

getAdressAndReplace:  // x1 hotlist index x0 return adress for place
	adrp x10, chunk_list
	add  x10, x10, :lo12:chunk_list

	ldr x0, [x10, x1, lsl #3]

	ldr x11, [x0]

	cbz x11, addNewMemPage

	str x11, [x10, x1, lsl #3]

	str xzr, [x0]

	ret

addNewMemPage:  // yet to implement

getRawMemPageSize:  // x1 wished size x2 page size
	mov x9, #0

2:
	add  x9, x9, x2
	subs x3, x1, x9
	b.gt 2b
	mov  x0, x9
	ret

hello_alloc: // x1 size x2 align do later x3 return adress
	stp x29, x30, [sp, #-16]!
	mov x29, sp

	mov  x13, #4096
	subs x13, x1, x13
	b.gt 1f

	subs x14, x2, x1    // maybe move size check
	csel x1, x2, x1, gt // just changes the size to the aligment if its bigger it works i guess

	mov x2, #32
	mov x12, #-1
	bl  findRightChunkForSize

	adrp x10, chunk_list
	add  x10, x10, :lo12:chunk_list
	mov  x22, x0

	ldr x20, [x10, x22, lsl #3]
	ldr x21, [x20]
	cbz x21, exstendPage

	str x21, [x10, x22, lsl #3]

	str xzr, [x20]

	mov x0, x20

	ldp x29, x30, [sp], #16

	ret

1:

	mov x2, #16384
	bl  getRawMemPageSize
	mov x1, x0
	mov x0, #0

	//	mov x1, #16384
	mov x2, #3
	mov x3, #0x22
	mov x4, #-1
	mov x5, #0
	mov x8, #222
	svc #0
	ldp x29, x30, [sp], #16
	ret

exstendPage:  // x0 is list index
	stp x20, x21, [sp, #-16]!
	stp x22, x23, [sp, #-16]!

	mov x9, x0

	mov x0, #0
	mov x1, #16384
	mov x2, #3
	mov x3, #0x22
	mov x4, #-1
	mov x5, #0
	mov x8, #222
	svc #0

	mov x13, x0

	adrp x22, intervals
	add  x22, x22, :lo12:intervals

	ldr x2, [x22, x9, lsl #3]

	mov x11, #0

	mov x23, #16384
	sub x23, x23, x2

1:

	add  x11, x0, x2
	str  x11, [x0]
	add  x0, x0, x2
	subs x23, x23, x2

	cbnz x23, 1b

	mov x0, x13
	ldp x20, x21, [sp], #16
	ldp x22, x23, [sp], #16

	str x0, [x21]
	ret

hello_free: // x1 ptr x2 size x3align il do later x4 return adress
	stp x29, x30, [sp, #-16]!
	mov x29, sp

	stp x20, x21, [sp, #-16]!

	mov  x13, #4096
	subs x13, x2, x13
	b.gt 1f

	mov x20, x1 // x20 was x9

	mov x1, x2
	mov x2, #32
	bl  findRightChunkForSize // sets x0 to hotlist index

	adrp x10, chunk_list
	add  x10, x10, :lo12:chunk_list

	ldr x11, [x10, x0, lsl #3]

	// clear chunk first right now il only do first 8 byte
	str xzr, [x20]             // + rest of chunk
	str x11, [x20]
	str x20, [x10, x0, lsl #3]

	mov x0, #0
	ldp x20, x21, [sp], #16
	ldp x29, x30, [sp], #16
	ret

1:
	mov x9, x1
	mov x1, x2
	mov x2, #16384
	bl  getRawMemPageSize

	mov x1, x0
	mov x0, x9
	mov x8, #215
	svc #0

	ldp x29, x30, [sp], #16

	ret

realloc:
	mov x0, #1 // il do later
	ret

giveOwnPage:  // x1 size x2 maybe aligment later it shoud not need it as its 16kb
	mov x0, #0

	//	mov x1, #16384
	mov x2, #3
	mov x3, #0x22
	mov x4, #-1
	mov x5, #0
	mov x8, #222
	svc #0
	ret

write:
	stp x29, x30, [sp, #-16]!
	mov x29, sp
	mov x8, #0x40
	mov x3, #7
	mov x0, #1

	bl loop

	ldp x29, x30, [sp], #16

	ret

loop:
	svc  #0
	mov  x0, #1
	subs x3, x3, #1
	cbnz x3, loop

	ret

stuck:

	bl stuck
