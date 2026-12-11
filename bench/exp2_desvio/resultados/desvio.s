	.file	"desvio.c"
	.text
	.type	cmp, @function
cmp:
.LFB54:
	.cfi_startproc
	endbr64
	movl	(%rdi), %ecx
	movl	(%rsi), %edx
	cmpl	%ecx, %edx
	setb	%al
	movzbl	%al, %eax
	cmpl	%edx, %ecx
	sbbl	$0, %eax
	ret
	.cfi_endproc
.LFE54:
	.size	cmp, .-cmp
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC0:
	.string	"uso: %s <ordenado|aleatorio> <if|mascara>\n"
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC1:
	.string	"ordenado"
.LC2:
	.string	"if"
.LC3:
	.string	"soma = %u\n"
	.text
	.globl	main
	.type	main, @function
main:
.LFB55:
	.cfi_startproc
	endbr64
	pushq	%r14
	.cfi_def_cfa_offset 16
	.cfi_offset 14, -16
	pushq	%r13
	.cfi_def_cfa_offset 24
	.cfi_offset 13, -24
	pushq	%r12
	.cfi_def_cfa_offset 32
	.cfi_offset 12, -32
	pushq	%rbp
	.cfi_def_cfa_offset 40
	.cfi_offset 6, -40
	pushq	%rbx
	.cfi_def_cfa_offset 48
	.cfi_offset 3, -48
	movq	%rsi, %rbx
	cmpl	$3, %edi
	jne	.L19
	movq	8(%rsi), %rdi
	leaq	.LC1(%rip), %rsi
	call	strcmp@PLT
	movl	%eax, %r14d
	movq	16(%rbx), %rdi
	leaq	.LC2(%rip), %rsi
	call	strcmp@PLT
	movl	%eax, %r13d
	movl	$131072, %edi
	call	malloc@PLT
	movq	%rax, %rbp
	testq	%rax, %rax
	je	.L13
	movl	$42, %edi
	call	srand@PLT
	leaq	131072(%rbp), %rbx
	movq	%rbp, %r12
.L5:
	call	rand@PLT
	cltd
	shrl	$24, %edx
	addl	%edx, %eax
	movzbl	%al, %eax
	subl	%edx, %eax
	movl	%eax, (%r12)
	addq	$4, %r12
	cmpq	%rbx, %r12
	jne	.L5
	testl	%r14d, %r14d
	je	.L20
.L6:
	testl	%r13d, %r13d
	je	.L14
	movl	$0, %edi
	movl	$0, %edx
	movl	$0, %r8d
.L8:
	movq	%rbp, %rax
	.p2align 5
.L12:
	movl	(%rax), %esi
	leal	(%rsi,%rdi), %ecx
	cmpl	$127, %esi
	cmovbe	%r8d, %ecx
	addl	%ecx, %edx
	addq	$4, %rax
	cmpq	%rbx, %rax
	jne	.L12
	addl	$1, %edi
	cmpl	$20000, %edi
	jne	.L8
.L11:
	leaq	.LC3(%rip), %rsi
	movl	$2, %edi
	movl	$0, %eax
	call	__printf_chk@PLT
	movq	%rbp, %rdi
	call	free@PLT
	movl	$0, %eax
.L2:
	popq	%rbx
	.cfi_remember_state
	.cfi_def_cfa_offset 40
	popq	%rbp
	.cfi_def_cfa_offset 32
	popq	%r12
	.cfi_def_cfa_offset 24
	popq	%r13
	.cfi_def_cfa_offset 16
	popq	%r14
	.cfi_def_cfa_offset 8
	ret
.L19:
	.cfi_restore_state
	movq	(%rsi), %rcx
	leaq	.LC0(%rip), %rdx
	movl	$2, %esi
	movq	stderr(%rip), %rdi
	movl	$0, %eax
	call	__fprintf_chk@PLT
	movl	$2, %eax
	jmp	.L2
.L20:
	leaq	cmp(%rip), %rcx
	movl	$4, %edx
	movl	$32768, %esi
	movq	%rbp, %rdi
	call	qsort@PLT
	jmp	.L6
	.p2align 4
.L9:
	addq	$4, %rax
	cmpq	%rbx, %rax
	je	.L21
.L10:
	movl	(%rax), %ecx
	cmpl	$127, %ecx
	jbe	.L9
	addl	%esi, %edx
	addl	%ecx, %edx
	jmp	.L9
.L21:
	addl	$1, %esi
	cmpl	$20000, %esi
	je	.L11
.L7:
	movq	%rbp, %rax
	jmp	.L10
.L14:
	movl	$0, %esi
	movl	$0, %edx
	jmp	.L7
.L13:
	movl	$1, %eax
	jmp	.L2
	.cfi_endproc
.LFE55:
	.size	main, .-main
	.ident	"GCC: (Ubuntu 15.2.0-16ubuntu1) 15.2.0"
	.section	.note.GNU-stack,"",@progbits
	.section	.note.gnu.property,"a"
	.align 8
	.long	1f - 0f
	.long	4f - 1f
	.long	5
0:
	.string	"GNU"
1:
	.align 8
	.long	0xc0000002
	.long	3f - 2f
2:
	.long	0x3
3:
	.align 8
4:
