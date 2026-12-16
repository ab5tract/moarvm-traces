
.superpowers/pb/po-c-base/lib/libmoar.so:     file format elf64-x86-64


Disassembly of section .text:

00000000007e9c60 <MVM_interp_run@@Base>:
  7e9c60:	push   %rbp
  7e9c61:	push   %r15
  7e9c63:	push   %r14
  7e9c65:	push   %r13
  7e9c67:	push   %r12
  7e9c69:	push   %rbx
  7e9c6a:	sub    $0x628,%rsp
  7e9c71:	mov    %rcx,0x3b0(%rsp)
  7e9c79:	mov    %rsi,%rax
  7e9c7c:	mov    %rdi,%r15
  7e9c7f:	movq   $0x0,0x28(%rsp)
  7e9c88:	movq   $0x0,0x48(%rsp)
  7e9c91:	movq   $0x0,0x30(%rsp)
  7e9c9a:	movq   $0x0,0x38(%rsp)
  7e9ca3:	lea    0xc0(%rdi),%rcx
  7e9caa:	mov    %rcx,0x2d0(%rsp)
  7e9cb2:	lea    0x28(%rsp),%rcx
  7e9cb7:	mov    %rcx,0xc0(%rdi)
  7e9cbe:	lea    0x48(%rsp),%rcx
  7e9cc3:	mov    %rcx,0xc8(%rdi)
  7e9cca:	lea    0x30(%rsp),%rcx
  7e9ccf:	mov    %rcx,0xd0(%rdi)
  7e9cd6:	lea    0x38(%rsp),%rcx
  7e9cdb:	mov    %rcx,0xd8(%rdi)
  7e9ce2:	mov    %rdx,%rsi
  7e9ce5:	call   *%rax
  7e9ce7:	cmpq   $0x0,0x28(%rsp)
  7e9ced:	je     7eae0e <MVM_interp_run@@Base+0x11ae>
  7e9cf3:	lea    0xe0(%r15),%rdi
  7e9cfa:	call   9cfb80 <_setjmp@plt>
  7e9cff:	lea    0x1c8(%r15),%rax
  7e9d06:	mov    %rax,0x298(%rsp)
  7e9d0e:	lea    0x2d0e1b(%rip),%rdi        # abab30 <OP_INFO_TABLE@@Base+0xcec0>
  7e9d15:	call   9d2ad0 <__tls_get_addr@plt>
  7e9d1a:	lea    0x0(%rax),%rax
  7e9d21:	mov    %rax,0x70(%rsp)
  7e9d26:	mov    0x28(%rsp),%rax
  7e9d2b:	lea    0x2(%rax),%r12
  7e9d2f:	lea    0x1eaa5a(%rip),%rbp        # 9d4790 <MVM_zig_repr_ops@@Base+0xc48>
  7e9d36:	mov    %r15,0x40(%rsp)
  7e9d3b:	movzwl (%rax),%eax
  7e9d3e:	mov    %r12,0x28(%rsp)
  7e9d43:	mov    %eax,%r13d
  7e9d46:	jmp    *0x0(%rbp,%r13,8)
  7e9d4b:	lea    -0x4f252e(%rip),%rsi        # 2f7824 <MVM_running_threads_context@@Base+0x2b77fc>
  7e9d52:	xor    %eax,%eax
  7e9d54:	mov    %r15,%rdi
  7e9d57:	vzeroupper
  7e9d5a:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7e9d5f:	nop
  7e9d60:	mov    0x2(%r12),%rax
  7e9d65:	mov    0x30(%rsp),%rcx
  7e9d6a:	movzwl (%r12),%edx
  7e9d6f:	mov    %rax,(%rcx,%rdx,8)
  7e9d73:	mov    0x28(%rsp),%rax
  7e9d78:	lea    0xa(%rax),%rcx
  7e9d7c:	add    $0xc,%rax
  7e9d80:	mov    %rax,%r12
  7e9d83:	movzwl (%rcx),%eax
  7e9d86:	mov    %r12,0x28(%rsp)
  7e9d8b:	mov    %eax,%r13d
  7e9d8e:	jmp    *0x0(%rbp,%r13,8)
  7e9d93:	lea    -0x4f2467(%rip),%rsi        # 2f7933 <MVM_running_threads_context@@Base+0x2b790b>
  7e9d9a:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7e9d9c:	nopl   0x0(%rax)
  7e9da0:	vmovsd 0x2(%r12),%xmm0
  7e9da7:	mov    0x30(%rsp),%rax
  7e9dac:	movzwl (%r12),%ecx
  7e9db1:	vmovsd %xmm0,(%rax,%rcx,8)
  7e9db6:	mov    0x28(%rsp),%rax
  7e9dbb:	lea    0xa(%rax),%rcx
  7e9dbf:	add    $0xc,%rax
  7e9dc3:	mov    %rax,%r12
  7e9dc6:	movzwl (%rcx),%eax
  7e9dc9:	mov    %r12,0x28(%rsp)
  7e9dce:	mov    %eax,%r13d
  7e9dd1:	jmp    *0x0(%rbp,%r13,8)
  7e9dd6:	mov    0x38(%rsp),%rsi
  7e9ddb:	mov    0x2(%r12),%eax
  7e9de0:	mov    0x70(%rsi),%rcx
  7e9de4:	mov    (%rcx,%rax,8),%rcx
  7e9de8:	test   %rcx,%rcx
  7e9deb:	jne    7e9e02 <MVM_interp_run@@Base+0x1a2>
  7e9ded:	mov    %eax,%edx
  7e9def:	mov    %r15,%rdi
  7e9df2:	vzeroupper
  7e9df5:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7e9dfa:	mov    0x28(%rsp),%r12
  7e9dff:	mov    %rax,%rcx
  7e9e02:	mov    0x30(%rsp),%rax
  7e9e07:	movzwl (%r12),%edx
  7e9e0c:	mov    %rcx,(%rax,%rdx,8)
  7e9e10:	mov    0x28(%rsp),%rax
  7e9e15:	lea    0x6(%rax),%rcx
  7e9e19:	add    $0x8,%rax
  7e9e1d:	mov    %rax,%r12
  7e9e20:	movzwl (%rcx),%eax
  7e9e23:	mov    %r12,0x28(%rsp)
  7e9e28:	mov    %eax,%r13d
  7e9e2b:	jmp    *0x0(%rbp,%r13,8)
  7e9e30:	mov    0x30(%rsp),%rax
  7e9e35:	movzwl (%r12),%ecx
  7e9e3a:	movzwl 0x2(%r12),%edx
  7e9e40:	mov    (%rax,%rdx,8),%rdx
  7e9e44:	mov    %rdx,(%rax,%rcx,8)
  7e9e48:	mov    0x28(%rsp),%rax
  7e9e4d:	lea    0x4(%rax),%rcx
  7e9e51:	add    $0x6,%rax
  7e9e55:	mov    %rax,%r12
  7e9e58:	movzwl (%rcx),%eax
  7e9e5b:	mov    %r12,0x28(%rsp)
  7e9e60:	mov    %eax,%r13d
  7e9e63:	jmp    *0x0(%rbp,%r13,8)
  7e9e68:	mov    0x30(%rsp),%rax
  7e9e6d:	movzwl 0x2(%r12),%ecx
  7e9e73:	movzbl (%rax,%rcx,8),%ecx
  7e9e77:	movzwl (%r12),%edx
  7e9e7c:	mov    %rcx,(%rax,%rdx,8)
  7e9e80:	mov    0x28(%rsp),%rax
  7e9e85:	lea    0x4(%rax),%rcx
  7e9e89:	add    $0x6,%rax
  7e9e8d:	mov    %rax,%r12
  7e9e90:	movzwl (%rcx),%eax
  7e9e93:	mov    %r12,0x28(%rsp)
  7e9e98:	mov    %eax,%r13d
  7e9e9b:	jmp    *0x0(%rbp,%r13,8)
  7e9ea0:	mov    0x30(%rsp),%rax
  7e9ea5:	movzwl 0x2(%r12),%ecx
  7e9eab:	movzwl (%rax,%rcx,8),%ecx
  7e9eaf:	movzwl (%r12),%edx
  7e9eb4:	mov    %rcx,(%rax,%rdx,8)
  7e9eb8:	mov    0x28(%rsp),%rax
  7e9ebd:	lea    0x4(%rax),%rcx
  7e9ec1:	add    $0x6,%rax
  7e9ec5:	mov    %rax,%r12
  7e9ec8:	movzwl (%rcx),%eax
  7e9ecb:	mov    %r12,0x28(%rsp)
  7e9ed0:	mov    %eax,%r13d
  7e9ed3:	jmp    *0x0(%rbp,%r13,8)
  7e9ed8:	mov    0x30(%rsp),%rax
  7e9edd:	movzwl 0x2(%r12),%ecx
  7e9ee3:	mov    (%rax,%rcx,8),%ecx
  7e9ee6:	movzwl (%r12),%edx
  7e9eeb:	mov    %rcx,(%rax,%rdx,8)
  7e9eef:	mov    0x28(%rsp),%rax
  7e9ef4:	lea    0x4(%rax),%rcx
  7e9ef8:	add    $0x6,%rax
  7e9efc:	mov    %rax,%r12
  7e9eff:	movzwl (%rcx),%eax
  7e9f02:	mov    %r12,0x28(%rsp)
  7e9f07:	mov    %eax,%r13d
  7e9f0a:	jmp    *0x0(%rbp,%r13,8)
  7e9f0f:	mov    0x30(%rsp),%rax
  7e9f14:	movzwl 0x2(%r12),%ecx
  7e9f1a:	movsbq (%rax,%rcx,8),%rcx
  7e9f1f:	movzwl (%r12),%edx
  7e9f24:	mov    %rcx,(%rax,%rdx,8)
  7e9f28:	mov    0x28(%rsp),%rax
  7e9f2d:	lea    0x4(%rax),%rcx
  7e9f31:	add    $0x6,%rax
  7e9f35:	mov    %rax,%r12
  7e9f38:	movzwl (%rcx),%eax
  7e9f3b:	mov    %r12,0x28(%rsp)
  7e9f40:	mov    %eax,%r13d
  7e9f43:	jmp    *0x0(%rbp,%r13,8)
  7e9f48:	mov    0x30(%rsp),%rax
  7e9f4d:	movzwl 0x2(%r12),%ecx
  7e9f53:	movswq (%rax,%rcx,8),%rcx
  7e9f58:	movzwl (%r12),%edx
  7e9f5d:	mov    %rcx,(%rax,%rdx,8)
  7e9f61:	mov    0x28(%rsp),%rax
  7e9f66:	lea    0x4(%rax),%rcx
  7e9f6a:	add    $0x6,%rax
  7e9f6e:	mov    %rax,%r12
  7e9f71:	movzwl (%rcx),%eax
  7e9f74:	mov    %r12,0x28(%rsp)
  7e9f79:	mov    %eax,%r13d
  7e9f7c:	jmp    *0x0(%rbp,%r13,8)
  7e9f81:	mov    0x30(%rsp),%rax
  7e9f86:	movzwl 0x2(%r12),%ecx
  7e9f8c:	movslq (%rax,%rcx,8),%rcx
  7e9f90:	movzwl (%r12),%edx
  7e9f95:	mov    %rcx,(%rax,%rdx,8)
  7e9f99:	mov    0x28(%rsp),%rax
  7e9f9e:	lea    0x4(%rax),%rcx
  7e9fa2:	add    $0x6,%rax
  7e9fa6:	mov    %rax,%r12
  7e9fa9:	movzwl (%rcx),%eax
  7e9fac:	mov    %r12,0x28(%rsp)
  7e9fb1:	mov    %eax,%r13d
  7e9fb4:	jmp    *0x0(%rbp,%r13,8)
  7e9fb9:	mov    0x30(%rsp),%rax
  7e9fbe:	movzwl 0x2(%r12),%ecx
  7e9fc4:	movzbl (%rax,%rcx,8),%ecx
  7e9fc8:	movzwl (%r12),%edx
  7e9fcd:	mov    %cl,(%rax,%rdx,8)
  7e9fd0:	mov    0x28(%rsp),%rax
  7e9fd5:	lea    0x4(%rax),%rcx
  7e9fd9:	add    $0x6,%rax
  7e9fdd:	mov    %rax,%r12
  7e9fe0:	movzwl (%rcx),%eax
  7e9fe3:	mov    %r12,0x28(%rsp)
  7e9fe8:	mov    %eax,%r13d
  7e9feb:	jmp    *0x0(%rbp,%r13,8)
  7e9ff0:	mov    0x30(%rsp),%rax
  7e9ff5:	movzwl 0x2(%r12),%ecx
  7e9ffb:	movzwl (%rax,%rcx,8),%ecx
  7e9fff:	movzwl (%r12),%edx
  7ea004:	mov    %cx,(%rax,%rdx,8)
  7ea008:	mov    0x28(%rsp),%rax
  7ea00d:	lea    0x4(%rax),%rcx
  7ea011:	add    $0x6,%rax
  7ea015:	mov    %rax,%r12
  7ea018:	movzwl (%rcx),%eax
  7ea01b:	mov    %r12,0x28(%rsp)
  7ea020:	mov    %eax,%r13d
  7ea023:	jmp    *0x0(%rbp,%r13,8)
  7ea028:	mov    0x30(%rsp),%rax
  7ea02d:	movzwl 0x2(%r12),%ecx
  7ea033:	mov    (%rax,%rcx,8),%ecx
  7ea036:	movzwl (%r12),%edx
  7ea03b:	mov    %ecx,(%rax,%rdx,8)
  7ea03e:	mov    0x28(%rsp),%rax
  7ea043:	lea    0x4(%rax),%rcx
  7ea047:	add    $0x6,%rax
  7ea04b:	mov    %rax,%r12
  7ea04e:	movzwl (%rcx),%eax
  7ea051:	mov    %r12,0x28(%rsp)
  7ea056:	mov    %eax,%r13d
  7ea059:	jmp    *0x0(%rbp,%r13,8)
  7ea05e:	mov    0x30(%rsp),%rax
  7ea063:	movzwl 0x2(%r12),%ecx
  7ea069:	vmovss (%rax,%rcx,8),%xmm0
  7ea06e:	vcvtss2sd %xmm0,%xmm0,%xmm0
  7ea072:	movzwl (%r12),%ecx
  7ea077:	vmovsd %xmm0,(%rax,%rcx,8)
  7ea07c:	mov    0x28(%rsp),%rax
  7ea081:	lea    0x4(%rax),%rcx
  7ea085:	add    $0x6,%rax
  7ea089:	mov    %rax,%r12
  7ea08c:	movzwl (%rcx),%eax
  7ea08f:	mov    %r12,0x28(%rsp)
  7ea094:	mov    %eax,%r13d
  7ea097:	jmp    *0x0(%rbp,%r13,8)
  7ea09c:	nopl   0x0(%rax)
  7ea0a0:	mov    0x30(%rsp),%rax
  7ea0a5:	movzwl 0x2(%r12),%ecx
  7ea0ab:	vmovsd (%rax,%rcx,8),%xmm0
  7ea0b0:	vcvtsd2ss %xmm0,%xmm0,%xmm0
  7ea0b4:	movzwl (%r12),%ecx
  7ea0b9:	vmovss %xmm0,(%rax,%rcx,8)
  7ea0be:	mov    0x28(%rsp),%rax
  7ea0c3:	lea    0x4(%rax),%rcx
  7ea0c7:	add    $0x6,%rax
  7ea0cb:	mov    %rax,%r12
  7ea0ce:	movzwl (%rcx),%eax
  7ea0d1:	mov    %r12,0x28(%rsp)
  7ea0d6:	mov    %eax,%r13d
  7ea0d9:	jmp    *0x0(%rbp,%r13,8)
  7ea0de:	mov    (%r12),%eax
  7ea0e2:	add    0x48(%rsp),%rax
  7ea0e7:	mov    %rax,0x28(%rsp)
  7ea0ec:	mov    0x40(%r15),%rax
  7ea0f0:	test   %rax,%rax
  7ea0f3:	je     7ea100 <MVM_interp_run@@Base+0x4a0>
  7ea0f5:	mov    %r15,%rdi
  7ea0f8:	vzeroupper
  7ea0fb:	call   7ab4b0 <MVMP6str_get_str@@Base+0xf00>
  7ea100:	mov    0x28(%rsp),%rax
  7ea105:	lea    0x2(%rax),%r12
  7ea109:	movzwl (%rax),%eax
  7ea10c:	mov    %r12,0x28(%rsp)
  7ea111:	mov    %eax,%r13d
  7ea114:	jmp    *0x0(%rbp,%r13,8)
  7ea119:	mov    0x30(%rsp),%rax
  7ea11e:	movzwl (%r12),%ecx
  7ea123:	cmpq   $0x0,(%rax,%rcx,8)
  7ea128:	je     7ea23e <MVM_interp_run@@Base+0x5de>
  7ea12e:	mov    0x2(%r12),%eax
  7ea133:	jmp    7ea0e2 <MVM_interp_run@@Base+0x482>
  7ea135:	mov    0x30(%rsp),%rax
  7ea13a:	movzwl (%r12),%ecx
  7ea13f:	vmovsd (%rax,%rcx,8),%xmm0
  7ea144:	vxorpd %xmm1,%xmm1,%xmm1
  7ea148:	vucomisd %xmm1,%xmm0
  7ea14c:	jne    7ea12e <MVM_interp_run@@Base+0x4ce>
  7ea14e:	jp     7ea12e <MVM_interp_run@@Base+0x4ce>
  7ea150:	jmp    7ea23e <MVM_interp_run@@Base+0x5de>
  7ea155:	mov    0x30(%rsp),%rax
  7ea15a:	movzwl (%r12),%ecx
  7ea15f:	vmovsd (%rax,%rcx,8),%xmm0
  7ea164:	vxorpd %xmm1,%xmm1,%xmm1
  7ea168:	vucomisd %xmm1,%xmm0
  7ea16c:	jne    7ea23e <MVM_interp_run@@Base+0x5de>
  7ea172:	jp     7ea23e <MVM_interp_run@@Base+0x5de>
  7ea178:	jmp    7ea12e <MVM_interp_run@@Base+0x4ce>
  7ea17a:	mov    0x30(%rsp),%rax
  7ea17f:	movzwl (%r12),%ecx
  7ea184:	mov    (%rax,%rcx,8),%rax
  7ea188:	test   %rax,%rax
  7ea18b:	je     7ea23e <MVM_interp_run@@Base+0x5de>
  7ea191:	testb  $0x1,0xc(%rax)
  7ea195:	je     7ea1fa <MVM_interp_run@@Base+0x59a>
  7ea197:	lea    -0x59e8d0(%rip),%rsi        # 24b8ce <MVM_running_threads_context@@Base+0x20b8a6>
  7ea19e:	lea    -0x5a23bc(%rip),%rdx        # 247de9 <MVM_running_threads_context@@Base+0x207dc1>
  7ea1a5:	lea    -0x5a3ced(%rip),%rcx        # 2464bf <MVM_running_threads_context@@Base+0x206497>
  7ea1ac:	xor    %eax,%eax
  7ea1ae:	mov    %r15,%rdi
  7ea1b1:	vzeroupper
  7ea1b4:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7ea1b9:	mov    0x30(%rsp),%rax
  7ea1be:	movzwl (%r12),%ecx
  7ea1c3:	mov    (%rax,%rcx,8),%rax
  7ea1c7:	test   %rax,%rax
  7ea1ca:	je     7ea12e <MVM_interp_run@@Base+0x4ce>
  7ea1d0:	testb  $0x1,0xc(%rax)
  7ea1d4:	jne    7ea197 <MVM_interp_run@@Base+0x537>
  7ea1d6:	cmpl   $0x0,0x24(%rax)
  7ea1da:	jne    7ea23e <MVM_interp_run@@Base+0x5de>
  7ea1dc:	jmp    7ea12e <MVM_interp_run@@Base+0x4ce>
  7ea1e1:	mov    0x30(%rsp),%rax
  7ea1e6:	movzwl (%r12),%ecx
  7ea1eb:	mov    (%rax,%rcx,8),%rax
  7ea1ef:	test   %rax,%rax
  7ea1f2:	je     7ea23e <MVM_interp_run@@Base+0x5de>
  7ea1f4:	testb  $0x1,0xc(%rax)
  7ea1f8:	jne    7ea23e <MVM_interp_run@@Base+0x5de>
  7ea1fa:	cmpl   $0x0,0x24(%rax)
  7ea1fe:	jne    7ea12e <MVM_interp_run@@Base+0x4ce>
  7ea204:	jmp    7ea23e <MVM_interp_run@@Base+0x5de>
  7ea206:	mov    0x30(%rsp),%rax
  7ea20b:	movzwl (%r12),%ecx
  7ea210:	mov    (%rax,%rcx,8),%rax
  7ea214:	test   %rax,%rax
  7ea217:	je     7ea12e <MVM_interp_run@@Base+0x4ce>
  7ea21d:	testb  $0x1,0xc(%rax)
  7ea221:	jne    7ea12e <MVM_interp_run@@Base+0x4ce>
  7ea227:	jmp    7ea1d6 <MVM_interp_run@@Base+0x576>
  7ea229:	mov    0x30(%rsp),%rax
  7ea22e:	movzwl (%r12),%ecx
  7ea233:	cmpq   $0x0,(%rax,%rcx,8)
  7ea238:	je     7ea12e <MVM_interp_run@@Base+0x4ce>
  7ea23e:	add    $0x6,%r12
  7ea242:	mov    %r12,%rax
  7ea245:	jmp    7ea0e7 <MVM_interp_run@@Base+0x487>
  7ea24a:	mov    (%r12),%rax
  7ea24e:	mov    0x30(%rsp),%rcx
  7ea253:	movzwl 0x8(%r12),%edx
  7ea259:	mov    (%rcx,%rdx,8),%rcx
  7ea25d:	add    $0xa,%r12
  7ea261:	mov    %r12,0x28(%rsp)
  7ea266:	test   %rcx,%rcx
  7ea269:	js     7ea292 <MVM_interp_run@@Base+0x632>
  7ea26b:	cmp    %rax,%rcx
  7ea26e:	jge    7ea292 <MVM_interp_run@@Base+0x632>
  7ea270:	lea    (%rcx,%rcx,2),%rax
  7ea274:	shl    $0x21,%rax
  7ea278:	movabs $0x200000000,%rcx
  7ea282:	add    %rax,%rcx
  7ea285:	sar    $0x20,%rcx
  7ea289:	mov    (%r12,%rcx,1),%eax
  7ea28d:	jmp    7ea0e2 <MVM_interp_run@@Base+0x482>
  7ea292:	lea    (%rax,%rax,2),%rax
  7ea296:	lea    (%r12,%rax,2),%rax
  7ea29a:	jmp    7ea0e7 <MVM_interp_run@@Base+0x487>
  7ea29f:	nop
  7ea2a0:	mov    0x20(%rsi),%rsi
  7ea2a4:	test   %rsi,%rsi
  7ea2a7:	je     7ff88e <MVM_interp_run@@Base+0x15c2e>
  7ea2ad:	dec    %cx
  7ea2b0:	jne    7ea2a0 <MVM_interp_run@@Base+0x640>
  7ea2b2:	jmp    7ea2cc <MVM_interp_run@@Base+0x66c>
  7ea2b4:	mov    0x1a8(%r15),%rsi
  7ea2bb:	movzwl 0x2(%r12),%eax
  7ea2c1:	movzwl 0x4(%r12),%ecx
  7ea2c7:	test   %cx,%cx
  7ea2ca:	jne    7ea2a0 <MVM_interp_run@@Base+0x640>
  7ea2cc:	mov    0x70(%rsi),%rcx
  7ea2d0:	test   %rcx,%rcx
  7ea2d3:	je     7ea32b <MVM_interp_run@@Base+0x6cb>
  7ea2d5:	mov    0xb8(%rcx),%rcx
  7ea2dc:	test   %rcx,%rcx
  7ea2df:	je     7ea32b <MVM_interp_run@@Base+0x6cb>
  7ea2e1:	cmpw   $0x8,(%rcx,%rax,2)
  7ea2e6:	jne    7ea33a <MVM_interp_run@@Base+0x6da>
  7ea2e8:	mov    0x10(%rsi),%rcx
  7ea2ec:	mov    (%rcx,%rax,8),%rcx
  7ea2f0:	test   %rcx,%rcx
  7ea2f3:	jne    7ea30a <MVM_interp_run@@Base+0x6aa>
  7ea2f5:	mov    %eax,%edx
  7ea2f7:	mov    %r15,%rdi
  7ea2fa:	vzeroupper
  7ea2fd:	call   9cfb90 <MVM_frame_vivify_lexical@plt>
  7ea302:	mov    0x28(%rsp),%r12
  7ea307:	mov    %rax,%rcx
  7ea30a:	mov    %rcx,%rsi
  7ea30d:	mov    0x30(%rsp),%rax
  7ea312:	movzwl (%r12),%ecx
  7ea317:	mov    %rsi,(%rax,%rcx,8)
  7ea31b:	mov    0x1a8(%r15),%rax
  7ea322:	cmpq   $0x0,0x70(%rax)
  7ea327:	jne    7ea390 <MVM_interp_run@@Base+0x730>
  7ea329:	jmp    7ea34a <MVM_interp_run@@Base+0x6ea>
  7ea32b:	mov    0x30(%rsi),%rcx
  7ea32f:	mov    0x40(%rcx),%rcx
  7ea333:	cmpw   $0x8,(%rcx,%rax,2)
  7ea338:	je     7ea2e8 <MVM_interp_run@@Base+0x688>
  7ea33a:	mov    0x30(%rsp),%rcx
  7ea33f:	movzwl (%r12),%edx
  7ea344:	mov    0x10(%rsi),%rsi
  7ea348:	jmp    7ea388 <MVM_interp_run@@Base+0x728>
  7ea34a:	cmpl   $0x0,0x94(%rax)
  7ea351:	je     7ea390 <MVM_interp_run@@Base+0x730>
  7ea353:	cmpq   $0x0,0x1f0(%r15)
  7ea35b:	je     7ea390 <MVM_interp_run@@Base+0x730>
  7ea35d:	mov    %r15,%rdi
  7ea360:	vzeroupper
  7ea363:	call   9cfba0 <MVM_spesh_log_type@plt>
  7ea368:	mov    0x28(%rsp),%rax
  7ea36d:	lea    0x6(%rax),%rcx
  7ea371:	add    $0x8,%rax
  7ea375:	mov    %rax,%r12
  7ea378:	movzwl (%rcx),%eax
  7ea37b:	mov    %r12,0x28(%rsp)
  7ea380:	mov    %eax,%r13d
  7ea383:	jmp    *0x0(%rbp,%r13,8)
  7ea388:	mov    (%rsi,%rax,8),%rax
  7ea38c:	mov    %rax,(%rcx,%rdx,8)
  7ea390:	mov    0x28(%rsp),%rax
  7ea395:	lea    0x6(%rax),%rcx
  7ea399:	add    $0x8,%rax
  7ea39d:	mov    %rax,%r12
  7ea3a0:	movzwl (%rcx),%eax
  7ea3a3:	mov    %r12,0x28(%rsp)
  7ea3a8:	mov    %eax,%r13d
  7ea3ab:	jmp    *0x0(%rbp,%r13,8)
  7ea3b0:	mov    0x1a8(%r15),%rdx
  7ea3b7:	mov    0x70(%rdx),%rax
  7ea3bb:	test   %rax,%rax
  7ea3be:	je     7ea3cc <MVM_interp_run@@Base+0x76c>
  7ea3c0:	mov    0xb0(%rax),%rax
  7ea3c7:	test   %rax,%rax
  7ea3ca:	jne    7ea3d4 <MVM_interp_run@@Base+0x774>
  7ea3cc:	mov    0x30(%rdx),%rax
  7ea3d0:	mov    0x38(%rax),%rax
  7ea3d4:	mov    %rax,%rcx
  7ea3d7:	movzwl 0x2(%r12),%esi
  7ea3dd:	movzwl 0x4(%r12),%eax
  7ea3e3:	movzwl (%rcx,%rax,2),%ecx
  7ea3e7:	test   %si,%si
  7ea3ea:	je     7ea402 <MVM_interp_run@@Base+0x7a2>
  7ea3ec:	nopl   0x0(%rax)
  7ea3f0:	mov    0x20(%rdx),%rdx
  7ea3f4:	test   %rdx,%rdx
  7ea3f7:	je     7fd86a <MVM_interp_run@@Base+0x13c0a>
  7ea3fd:	dec    %si
  7ea400:	jne    7ea3f0 <MVM_interp_run@@Base+0x790>
  7ea402:	mov    %rdx,%r13
  7ea405:	add    $0xfffffff9,%ecx
  7ea408:	cmp    $0x1,%cx
  7ea40c:	ja     7ea47f <MVM_interp_run@@Base+0x81f>
  7ea40e:	mov    0x30(%rsp),%rcx
  7ea413:	mov    (%rcx,%rax,8),%rbx
  7ea417:	test   %rbx,%rbx
  7ea41a:	je     7ea452 <MVM_interp_run@@Base+0x7f2>
  7ea41c:	movzbl 0xd(%r13),%eax
  7ea421:	mov    %eax,%ecx
  7ea423:	and    $0x2,%cl
  7ea426:	je     7ea452 <MVM_interp_run@@Base+0x7f2>
  7ea428:	movzbl 0xd(%rbx),%ecx
  7ea42c:	test   $0x2,%cl
  7ea42f:	jne    7ea452 <MVM_interp_run@@Base+0x7f2>
  7ea431:	test   $0x4,%al
  7ea433:	jne    7ea44c <MVM_interp_run@@Base+0x7ec>
  7ea435:	mov    %r15,%rdi
  7ea438:	mov    %r13,%rsi
  7ea43b:	vzeroupper
  7ea43e:	call   7aaca0 <MVMP6str_get_str@@Base+0x6f0>
  7ea443:	movzbl 0xd(%rbx),%ecx
  7ea447:	mov    0x28(%rsp),%r12
  7ea44c:	or     $0x20,%cl
  7ea44f:	mov    %cl,0xd(%rbx)
  7ea452:	mov    0x10(%r13),%rax
  7ea456:	movzwl (%r12),%ecx
  7ea45b:	mov    %rbx,(%rax,%rcx,8)
  7ea45f:	mov    0x28(%rsp),%rax
  7ea464:	lea    0x6(%rax),%rcx
  7ea468:	add    $0x8,%rax
  7ea46c:	mov    %rax,%r12
  7ea46f:	movzwl (%rcx),%eax
  7ea472:	mov    %r12,0x28(%rsp)
  7ea477:	mov    %eax,%r13d
  7ea47a:	jmp    *0x0(%rbp,%r13,8)
  7ea47f:	mov    0x10(%r13),%rcx
  7ea483:	movzwl (%r12),%edx
  7ea488:	mov    0x30(%rsp),%rsi
  7ea48d:	jmp    7ea388 <MVM_interp_run@@Base+0x728>
  7ea492:	mov    0x38(%rsp),%rsi
  7ea497:	mov    0x2(%r12),%eax
  7ea49c:	mov    0x70(%rsi),%rcx
  7ea4a0:	mov    (%rcx,%rax,8),%rcx
  7ea4a4:	test   %rcx,%rcx
  7ea4a7:	jne    7ea4b9 <MVM_interp_run@@Base+0x859>
  7ea4a9:	mov    %eax,%edx
  7ea4ab:	mov    %r15,%rdi
  7ea4ae:	vzeroupper
  7ea4b1:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7ea4b6:	mov    %rax,%rcx
  7ea4b9:	mov    %rcx,%rsi
  7ea4bc:	mov    %r15,%rdi
  7ea4bf:	mov    $0x4,%edx
  7ea4c4:	vzeroupper
  7ea4c7:	call   9cfbb0 <MVM_frame_find_lexical_by_name@plt>
  7ea4cc:	mov    (%rax),%rax
  7ea4cf:	jmp    7fe8d5 <MVM_interp_run@@Base+0x14c75>
  7ea4d4:	mov    0x38(%rsp),%rsi
  7ea4d9:	mov    0x2(%r12),%eax
  7ea4de:	mov    0x70(%rsi),%rcx
  7ea4e2:	mov    (%rcx,%rax,8),%rcx
  7ea4e6:	test   %rcx,%rcx
  7ea4e9:	jne    7ea4fb <MVM_interp_run@@Base+0x89b>
  7ea4eb:	mov    %eax,%edx
  7ea4ed:	mov    %r15,%rdi
  7ea4f0:	vzeroupper
  7ea4f3:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7ea4f8:	mov    %rax,%rcx
  7ea4fb:	mov    %rcx,%rsi
  7ea4fe:	mov    %r15,%rdi
  7ea501:	mov    $0x6,%edx
  7ea506:	vzeroupper
  7ea509:	call   9cfbb0 <MVM_frame_find_lexical_by_name@plt>
  7ea50e:	vmovsd (%rax),%xmm0
  7ea512:	mov    0x30(%rsp),%rax
  7ea517:	mov    0x28(%rsp),%rcx
  7ea51c:	movzwl (%rcx),%ecx
  7ea51f:	vmovsd %xmm0,(%rax,%rcx,8)
  7ea524:	mov    0x28(%rsp),%rax
  7ea529:	lea    0x6(%rax),%rcx
  7ea52d:	add    $0x8,%rax
  7ea531:	mov    %rax,%r12
  7ea534:	movzwl (%rcx),%eax
  7ea537:	mov    %r12,0x28(%rsp)
  7ea53c:	mov    %eax,%r13d
  7ea53f:	jmp    *0x0(%rbp,%r13,8)
  7ea544:	mov    0x38(%rsp),%rsi
  7ea549:	mov    0x2(%r12),%eax
  7ea54e:	mov    0x70(%rsi),%rcx
  7ea552:	mov    (%rcx,%rax,8),%rcx
  7ea556:	test   %rcx,%rcx
  7ea559:	jne    7ea56b <MVM_interp_run@@Base+0x90b>
  7ea55b:	mov    %eax,%edx
  7ea55d:	mov    %r15,%rdi
  7ea560:	vzeroupper
  7ea563:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7ea568:	mov    %rax,%rcx
  7ea56b:	mov    %rcx,%rsi
  7ea56e:	mov    %r15,%rdi
  7ea571:	mov    $0x7,%edx
  7ea576:	jmp    7ea4c4 <MVM_interp_run@@Base+0x864>
  7ea57b:	mov    0x38(%rsp),%rsi
  7ea580:	mov    0x2(%r12),%eax
  7ea585:	mov    0x70(%rsi),%rcx
  7ea589:	mov    (%rcx,%rax,8),%rcx
  7ea58d:	test   %rcx,%rcx
  7ea590:	jne    7ea5a2 <MVM_interp_run@@Base+0x942>
  7ea592:	mov    %eax,%edx
  7ea594:	mov    %r15,%rdi
  7ea597:	vzeroupper
  7ea59a:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7ea59f:	mov    %rax,%rcx
  7ea5a2:	mov    %rcx,%rdx
  7ea5a5:	mov    0x1a8(%r15),%rax
  7ea5ac:	mov    %rax,0xa0(%rsp)
  7ea5b4:	movq   $0x0,0xb8(%rsp)
  7ea5c0:	movw   $0x0,0xc2(%rsp)
  7ea5ca:	movb   $0x0,0xc4(%rsp)
  7ea5d2:	movl   $0xfffffffe,0xb4(%rsp)
  7ea5dd:	mov    0x60(%r15),%eax
  7ea5e1:	cmp    $0xf,%rax
  7ea5e5:	ja     7ea684 <MVM_interp_run@@Base+0xa24>
  7ea5eb:	mov    0x70(%r15),%rsi
  7ea5ef:	lea    0xa0(%rsp),%rdi
  7ea5f7:	mov    %rdi,(%rsi,%rax,8)
  7ea5fb:	inc    %eax
  7ea5fd:	mov    %eax,0x60(%r15)
  7ea601:	cmp    $0xf,%eax
  7ea604:	ja     7ea6aa <MVM_interp_run@@Base+0xa4a>
  7ea60a:	mov    0x70(%r15),%rcx
  7ea60e:	mov    %eax,%esi
  7ea610:	lea    0xb8(%rsp),%rdi
  7ea618:	mov    %rdi,(%rcx,%rsi,8)
  7ea61c:	inc    %eax
  7ea61e:	mov    %eax,0x60(%r15)
  7ea622:	movw   $0x1,0xc0(%rsp)
  7ea62c:	lea    0xa0(%rsp),%rsi
  7ea634:	mov    %r15,%rdi
  7ea637:	mov    $0x8,%ecx
  7ea63c:	vzeroupper
  7ea63f:	call   9d0b10 <MVM_frame_lexical_lookup_using_frame_walker@plt>
  7ea644:	test   %rax,%rax
  7ea647:	je     7ea674 <MVM_interp_run@@Base+0xa14>
  7ea649:	mov    (%rax),%rsi
  7ea64c:	mov    0x30(%rsp),%rax
  7ea651:	mov    0x28(%rsp),%rcx
  7ea656:	movzwl (%rcx),%ecx
  7ea659:	mov    %rsi,(%rax,%rcx,8)
  7ea65d:	mov    0x1a8(%r15),%rax
  7ea664:	cmpq   $0x0,0x70(%rax)
  7ea669:	jne    7ea390 <MVM_interp_run@@Base+0x730>
  7ea66f:	jmp    7ea34a <MVM_interp_run@@Base+0x6ea>
  7ea674:	mov    0x10(%r15),%rax
  7ea678:	mov    0x708(%rax),%rax
  7ea67f:	jmp    7fe8d5 <MVM_interp_run@@Base+0x14c75>
  7ea684:	lea    0xa0(%rsp),%rsi
  7ea68c:	mov    %r15,%rdi
  7ea68f:	mov    %rdx,%rbx
  7ea692:	vzeroupper
  7ea695:	call   7aaf20 <MVMP6str_get_str@@Base+0x970>
  7ea69a:	mov    %rbx,%rdx
  7ea69d:	mov    0x60(%r15),%eax
  7ea6a1:	cmp    $0xf,%eax
  7ea6a4:	jbe    7ea60a <MVM_interp_run@@Base+0x9aa>
  7ea6aa:	mov    %r15,%rdi
  7ea6ad:	lea    0xb8(%rsp),%rsi
  7ea6b5:	mov    %rdx,%rbx
  7ea6b8:	vzeroupper
  7ea6bb:	call   7aaf20 <MVMP6str_get_str@@Base+0x970>
  7ea6c0:	mov    %rbx,%rdx
  7ea6c3:	jmp    7ea622 <MVM_interp_run@@Base+0x9c2>
  7ea6c8:	nopl   0x0(%rax,%rax,1)
  7ea6d0:	mov    0x38(%rsp),%rsi
  7ea6d5:	mov    (%r12),%eax
  7ea6d9:	mov    0x70(%rsi),%rcx
  7ea6dd:	mov    (%rcx,%rax,8),%rcx
  7ea6e1:	test   %rcx,%rcx
  7ea6e4:	jne    7ea6fb <MVM_interp_run@@Base+0xa9b>
  7ea6e6:	mov    %eax,%edx
  7ea6e8:	mov    %r15,%rdi
  7ea6eb:	vzeroupper
  7ea6ee:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7ea6f3:	mov    0x28(%rsp),%r12
  7ea6f8:	mov    %rax,%rcx
  7ea6fb:	mov    %rcx,%rsi
  7ea6fe:	mov    0x30(%rsp),%rax
  7ea703:	movzwl 0x4(%r12),%ecx
  7ea709:	mov    (%rax,%rcx,8),%rcx
  7ea70d:	mov    %r15,%rdi
  7ea710:	mov    $0x4,%edx
  7ea715:	vzeroupper
  7ea718:	call   9cfbc0 <MVM_frame_bind_lexical_by_name@plt>
  7ea71d:	mov    0x28(%rsp),%rax
  7ea722:	lea    0x6(%rax),%rcx
  7ea726:	add    $0x8,%rax
  7ea72a:	mov    %rax,%r12
  7ea72d:	movzwl (%rcx),%eax
  7ea730:	mov    %r12,0x28(%rsp)
  7ea735:	mov    %eax,%r13d
  7ea738:	jmp    *0x0(%rbp,%r13,8)
  7ea73d:	nopl   (%rax)
  7ea740:	mov    0x38(%rsp),%rsi
  7ea745:	mov    (%r12),%eax
  7ea749:	mov    0x70(%rsi),%rcx
  7ea74d:	mov    (%rcx,%rax,8),%rcx
  7ea751:	test   %rcx,%rcx
  7ea754:	jne    7ea76b <MVM_interp_run@@Base+0xb0b>
  7ea756:	mov    %eax,%edx
  7ea758:	mov    %r15,%rdi
  7ea75b:	vzeroupper
  7ea75e:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7ea763:	mov    0x28(%rsp),%r12
  7ea768:	mov    %rax,%rcx
  7ea76b:	mov    %rcx,%rsi
  7ea76e:	mov    0x30(%rsp),%rax
  7ea773:	movzwl 0x4(%r12),%ecx
  7ea779:	mov    (%rax,%rcx,8),%rcx
  7ea77d:	mov    %r15,%rdi
  7ea780:	mov    $0x6,%edx
  7ea785:	vzeroupper
  7ea788:	call   9cfbc0 <MVM_frame_bind_lexical_by_name@plt>
  7ea78d:	mov    0x28(%rsp),%rax
  7ea792:	lea    0x6(%rax),%rcx
  7ea796:	add    $0x8,%rax
  7ea79a:	mov    %rax,%r12
  7ea79d:	movzwl (%rcx),%eax
  7ea7a0:	mov    %r12,0x28(%rsp)
  7ea7a5:	mov    %eax,%r13d
  7ea7a8:	jmp    *0x0(%rbp,%r13,8)
  7ea7ad:	nopl   (%rax)
  7ea7b0:	mov    0x38(%rsp),%rsi
  7ea7b5:	mov    (%r12),%eax
  7ea7b9:	mov    0x70(%rsi),%rcx
  7ea7bd:	mov    (%rcx,%rax,8),%rcx
  7ea7c1:	test   %rcx,%rcx
  7ea7c4:	jne    7ea7db <MVM_interp_run@@Base+0xb7b>
  7ea7c6:	mov    %eax,%edx
  7ea7c8:	mov    %r15,%rdi
  7ea7cb:	vzeroupper
  7ea7ce:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7ea7d3:	mov    0x28(%rsp),%r12
  7ea7d8:	mov    %rax,%rcx
  7ea7db:	mov    %rcx,%rsi
  7ea7de:	mov    0x30(%rsp),%rax
  7ea7e3:	movzwl 0x4(%r12),%ecx
  7ea7e9:	mov    (%rax,%rcx,8),%rcx
  7ea7ed:	mov    %r15,%rdi
  7ea7f0:	mov    $0x7,%edx
  7ea7f5:	vzeroupper
  7ea7f8:	call   9cfbc0 <MVM_frame_bind_lexical_by_name@plt>
  7ea7fd:	mov    0x28(%rsp),%rax
  7ea802:	lea    0x6(%rax),%rcx
  7ea806:	add    $0x8,%rax
  7ea80a:	mov    %rax,%r12
  7ea80d:	movzwl (%rcx),%eax
  7ea810:	mov    %r12,0x28(%rsp)
  7ea815:	mov    %eax,%r13d
  7ea818:	jmp    *0x0(%rbp,%r13,8)
  7ea81d:	nopl   (%rax)
  7ea820:	mov    0x38(%rsp),%rsi
  7ea825:	mov    (%r12),%eax
  7ea829:	mov    0x70(%rsi),%rcx
  7ea82d:	mov    (%rcx,%rax,8),%rcx
  7ea831:	test   %rcx,%rcx
  7ea834:	jne    7ea84b <MVM_interp_run@@Base+0xbeb>
  7ea836:	mov    %eax,%edx
  7ea838:	mov    %r15,%rdi
  7ea83b:	vzeroupper
  7ea83e:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7ea843:	mov    0x28(%rsp),%r12
  7ea848:	mov    %rax,%rcx
  7ea84b:	mov    %rcx,%rsi
  7ea84e:	mov    0x30(%rsp),%rax
  7ea853:	movzwl 0x4(%r12),%ecx
  7ea859:	mov    (%rax,%rcx,8),%rcx
  7ea85d:	mov    %r15,%rdi
  7ea860:	mov    $0x8,%edx
  7ea865:	vzeroupper
  7ea868:	call   9cfbc0 <MVM_frame_bind_lexical_by_name@plt>
  7ea86d:	mov    0x28(%rsp),%rax
  7ea872:	lea    0x6(%rax),%rcx
  7ea876:	add    $0x8,%rax
  7ea87a:	mov    %rax,%r12
  7ea87d:	movzwl (%rcx),%eax
  7ea880:	mov    %r12,0x28(%rsp)
  7ea885:	mov    %eax,%r13d
  7ea888:	jmp    *0x0(%rbp,%r13,8)
  7ea88d:	lea    -0x4f30c6(%rip),%rsi        # 2f77ce <MVM_running_threads_context@@Base+0x2b77a6>
  7ea894:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7ea899:	mov    0x1a8(%r15),%rax
  7ea8a0:	mov    0x28(%rax),%rax
  7ea8a4:	test   %rax,%rax
  7ea8a7:	je     7ea949 <MVM_interp_run@@Base+0xce9>
  7ea8ad:	mov    0x30(%rsp),%rcx
  7ea8b2:	movzwl 0x2(%r12),%edx
  7ea8b8:	mov    (%rcx,%rdx,8),%rdx
  7ea8bc:	mov    %rax,0xa0(%rsp)
  7ea8c4:	movq   $0x0,0xb8(%rsp)
  7ea8d0:	movw   $0x0,0xc2(%rsp)
  7ea8da:	movb   $0x0,0xc4(%rsp)
  7ea8e2:	movl   $0xfffffffe,0xb4(%rsp)
  7ea8ed:	mov    0x60(%r15),%eax
  7ea8f1:	cmp    $0xf,%rax
  7ea8f5:	ja     7ea955 <MVM_interp_run@@Base+0xcf5>
  7ea8f7:	mov    0x70(%r15),%rsi
  7ea8fb:	lea    0xa0(%rsp),%rdi
  7ea903:	mov    %rdi,(%rsi,%rax,8)
  7ea907:	inc    %eax
  7ea909:	mov    %eax,0x60(%r15)
  7ea90d:	cmp    $0xf,%eax
  7ea910:	ja     7ea977 <MVM_interp_run@@Base+0xd17>
  7ea912:	mov    0x70(%r15),%rcx
  7ea916:	mov    %eax,%esi
  7ea918:	lea    0xb8(%rsp),%rdi
  7ea920:	mov    %rdi,(%rcx,%rsi,8)
  7ea924:	inc    %eax
  7ea926:	mov    %eax,0x60(%r15)
  7ea92a:	movw   $0x100,0xc0(%rsp)
  7ea934:	lea    0xa0(%rsp),%rsi
  7ea93c:	mov    %r15,%rdi
  7ea93f:	vzeroupper
  7ea942:	call   9d0b40 <MVM_frame_getdynlex_with_frame_walker@plt>
  7ea947:	jmp    7ea992 <MVM_interp_run@@Base+0xd32>
  7ea949:	lea    -0x58a330(%rip),%rsi        # 260620 <MVM_running_threads_context@@Base+0x2205f8>
  7ea950:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7ea955:	lea    0xa0(%rsp),%rsi
  7ea95d:	mov    %r15,%rdi
  7ea960:	mov    %rdx,%rbx
  7ea963:	vzeroupper
  7ea966:	call   7aaf20 <MVMP6str_get_str@@Base+0x970>
  7ea96b:	mov    %rbx,%rdx
  7ea96e:	mov    0x60(%r15),%eax
  7ea972:	cmp    $0xf,%eax
  7ea975:	jbe    7ea912 <MVM_interp_run@@Base+0xcb2>
  7ea977:	mov    %r15,%rdi
  7ea97a:	lea    0xb8(%rsp),%rsi
  7ea982:	mov    %rdx,%rbx
  7ea985:	vzeroupper
  7ea988:	call   7aaf20 <MVMP6str_get_str@@Base+0x970>
  7ea98d:	mov    %rbx,%rdx
  7ea990:	jmp    7ea92a <MVM_interp_run@@Base+0xcca>
  7ea992:	mov    0x30(%rsp),%rcx
  7ea997:	mov    0x28(%rsp),%rdx
  7ea99c:	movzwl (%rdx),%edx
  7ea99f:	mov    %rax,(%rcx,%rdx,8)
  7ea9a3:	mov    0x28(%rsp),%rax
  7ea9a8:	lea    0x4(%rax),%rcx
  7ea9ac:	add    $0x6,%rax
  7ea9b0:	mov    %rax,%r12
  7ea9b3:	movzwl (%rcx),%eax
  7ea9b6:	mov    %r12,0x28(%rsp)
  7ea9bb:	mov    %eax,%r13d
  7ea9be:	jmp    *0x0(%rbp,%r13,8)
  7ea9c3:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ea9d0:	mov    0x30(%rsp),%rax
  7ea9d5:	movzwl (%r12),%ecx
  7ea9da:	mov    (%rax,%rcx,8),%rsi
  7ea9de:	movzwl 0x2(%r12),%ecx
  7ea9e4:	mov    (%rax,%rcx,8),%rdx
  7ea9e8:	mov    0x1a8(%r15),%rax
  7ea9ef:	mov    0x28(%rax),%rcx
  7ea9f3:	mov    %r15,%rdi
  7ea9f6:	vzeroupper
  7ea9f9:	call   9cfbd0 <MVM_frame_binddynlex@plt>
  7ea9fe:	mov    0x28(%rsp),%rax
  7eaa03:	lea    0x4(%rax),%rcx
  7eaa07:	add    $0x6,%rax
  7eaa0b:	mov    %rax,%r12
  7eaa0e:	movzwl (%rcx),%eax
  7eaa11:	mov    %r12,0x28(%rsp)
  7eaa16:	mov    %eax,%r13d
  7eaa19:	jmp    *0x0(%rbp,%r13,8)
  7eaa1e:	xchg   %ax,%ax
  7eaa20:	mov    0x30(%rsp),%rdx
  7eaa25:	movzwl (%r12),%eax
  7eaa2a:	mov    (%rdx,%rax,8),%r14
  7eaa2e:	mov    0x38(%rsp),%rsi
  7eaa33:	mov    0x2(%r12),%eax
  7eaa38:	mov    0x70(%rsi),%rcx
  7eaa3c:	mov    (%rcx,%rax,8),%r13
  7eaa40:	mov    %r12,%rcx
  7eaa43:	test   %r13,%r13
  7eaa46:	jne    7eaa62 <MVM_interp_run@@Base+0xe02>
  7eaa48:	mov    %eax,%edx
  7eaa4a:	mov    %r15,%rdi
  7eaa4d:	vzeroupper
  7eaa50:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7eaa55:	mov    %rax,%r13
  7eaa58:	mov    0x30(%rsp),%rdx
  7eaa5d:	mov    0x28(%rsp),%rcx
  7eaa62:	movswl 0x8(%rcx),%ebp
  7eaa66:	cmp    $0x3,%ebp
  7eaa69:	jae    7eac76 <MVM_interp_run@@Base+0x1016>
  7eaa6f:	testb  $0x1,0xc(%r14)
  7eaa74:	jne    7eac5a <MVM_interp_run@@Base+0xffa>
  7eaa7a:	mov    %rdx,%rax
  7eaa7d:	mov    0x10(%r14),%rdx
  7eaa81:	mov    0x10(%rdx),%rdx
  7eaa85:	cmpl   $0x6,0x1c8(%rdx)
  7eaa8c:	jne    7eac5a <MVM_interp_run@@Base+0xffa>
  7eaa92:	movzwl 0x6(%rcx),%ecx
  7eaa96:	mov    (%rax,%rcx,8),%rax
  7eaa9a:	mov    %rax,0x398(%rsp)
  7eaaa2:	mov    0x18(%r14),%r12
  7eaaa6:	cmpb   $0x0,0xac(%r12)
  7eaaaf:	jne    7eaac6 <MVM_interp_run@@Base+0xe66>
  7eaab1:	mov    0x20(%r12),%rsi
  7eaab6:	mov    %r15,%rdi
  7eaab9:	mov    %r12,%rdx
  7eaabc:	xor    %ecx,%ecx
  7eaabe:	vzeroupper
  7eaac1:	call   9cfbe0 <MVM_bytecode_finish_frame@plt>
  7eaac6:	mov    0x88(%r12),%eax
  7eaace:	mov    %eax,%r15d
  7eaad1:	test   %r15,%r15
  7eaad4:	je     7eac17 <MVM_interp_run@@Base+0xfb7>
  7eaada:	mov    0x48(%r12),%rsi
  7eaadf:	mov    0x50(%r12),%r14
  7eaae4:	test   %rsi,%rsi
  7eaae7:	je     7eab40 <MVM_interp_run@@Base+0xee0>
  7eaae9:	test   %r13,%r13
  7eaaec:	je     7eac8c <MVM_interp_run@@Base+0x102c>
  7eaaf2:	mov    0x40(%rsp),%rdi
  7eaaf7:	mov    0x10(%rdi),%rax
  7eaafb:	cmp    0x708(%rax),%r13
  7eab02:	je     7eac66 <MVM_interp_run@@Base+0x1006>
  7eab08:	mov    0x10(%r13),%rax
  7eab0c:	mov    0x10(%rax),%rax
  7eab10:	cmpl   $0x0,0x1c8(%rax)
  7eab17:	jne    7eac66 <MVM_interp_run@@Base+0x1006>
  7eab1d:	testb  $0x1,0xc(%r13)
  7eab22:	jne    7eac66 <MVM_interp_run@@Base+0x1006>
  7eab28:	mov    %r14,%rdx
  7eab2b:	mov    %r13,%rcx
  7eab2e:	vzeroupper
  7eab31:	call   7d3560 <MVM_index_hash_fetch@@Base+0x90>
  7eab36:	cmp    $0xffffffff,%eax
  7eab39:	jne    7eab8b <MVM_interp_run@@Base+0xf2b>
  7eab3b:	jmp    7eac17 <MVM_interp_run@@Base+0xfb7>
  7eab40:	xor    %eax,%eax
  7eab42:	mov    %eax,%ebx
  7eab44:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7eab50:	mov    (%r14,%rbx,8),%rdx
  7eab54:	mov    0x40(%rsp),%rdi
  7eab59:	mov    %r13,%rsi
  7eab5c:	vzeroupper
  7eab5f:	call   9cf6a0 <MVM_string_equal@plt>
  7eab64:	test   %rax,%rax
  7eab67:	jne    7eab80 <MVM_interp_run@@Base+0xf20>
  7eab69:	inc    %rbx
  7eab6c:	cmp    %rbx,%r15
  7eab6f:	jne    7eab50 <MVM_interp_run@@Base+0xef0>
  7eab71:	jmp    7eac17 <MVM_interp_run@@Base+0xfb7>
  7eab76:	cs nopw 0x0(%rax,%rax,1)
  7eab80:	mov    %ebx,%eax
  7eab82:	cmp    $0xffffffff,%eax
  7eab85:	je     7eac17 <MVM_interp_run@@Base+0xfb7>
  7eab8b:	mov    0x40(%r12),%rcx
  7eab90:	mov    %eax,%eax
  7eab92:	mov    %eax,%r14d
  7eab95:	cmpw   $0x8,(%rcx,%r14,2)
  7eab9b:	jne    7eac17 <MVM_interp_run@@Base+0xfb7>
  7eab9d:	mov    0x398(%rsp),%rbx
  7eaba5:	test   %rbx,%rbx
  7eaba8:	mov    0x40(%rsp),%r15
  7eabad:	je     7eabde <MVM_interp_run@@Base+0xf7e>
  7eabaf:	movzbl 0xd(%r12),%eax
  7eabb5:	mov    %eax,%ecx
  7eabb7:	and    $0x2,%cl
  7eabba:	je     7eabde <MVM_interp_run@@Base+0xf7e>
  7eabbc:	movzbl 0xd(%rbx),%ecx
  7eabc0:	test   $0x2,%cl
  7eabc3:	jne    7eabde <MVM_interp_run@@Base+0xf7e>
  7eabc5:	test   $0x4,%al
  7eabc7:	jne    7eabd8 <MVM_interp_run@@Base+0xf78>
  7eabc9:	mov    %r15,%rdi
  7eabcc:	mov    %r12,%rsi
  7eabcf:	call   7aaca0 <MVMP6str_get_str@@Base+0x6f0>
  7eabd4:	movzbl 0xd(%rbx),%ecx
  7eabd8:	or     $0x20,%cl
  7eabdb:	mov    %cl,0xd(%rbx)
  7eabde:	mov    0x58(%r12),%rax
  7eabe3:	mov    %rbx,(%rax,%r14,8)
  7eabe7:	mov    0x60(%r12),%rcx
  7eabec:	mov    %bpl,(%rcx,%r14,1)
  7eabf0:	mov    0x28(%rsp),%rax
  7eabf5:	lea    0xa(%rax),%rcx
  7eabf9:	add    $0xc,%rax
  7eabfd:	mov    %rax,%r12
  7eac00:	lea    0x1e9b89(%rip),%rbp        # 9d4790 <MVM_zig_repr_ops@@Base+0xc48>
  7eac07:	movzwl (%rcx),%eax
  7eac0a:	mov    %r12,0x28(%rsp)
  7eac0f:	mov    %eax,%r13d
  7eac12:	jmp    *0x0(%rbp,%r13,8)
  7eac17:	mov    0x40(%rsp),%rbx
  7eac1c:	mov    %rbx,%rdi
  7eac1f:	mov    %r13,%rsi
  7eac22:	vzeroupper
  7eac25:	call   9cd280 <MVM_string_utf8_encode_C_string@plt>
  7eac2a:	mov    %rax,%rcx
  7eac2d:	mov    %rax,0x5b0(%rsp)
  7eac35:	movq   $0x0,0x5b8(%rsp)
  7eac41:	lea    -0x41a150(%rip),%rdx        # 3d0af8 <MVM_running_threads_context@@Base+0x390ad0>
  7eac48:	xor    %eax,%eax
  7eac4a:	lea    0x5b0(%rsp),%rsi
  7eac52:	mov    %rbx,%rdi
  7eac55:	call   9cd290 <MVM_exception_throw_adhoc_free@plt>
  7eac5a:	lea    -0x58da18(%rip),%rsi        # 25d249 <MVM_running_threads_context@@Base+0x21d221>
  7eac61:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7eac66:	mov    %r13,%rsi
  7eac69:	mov    0x40(%rsp),%rdi
  7eac6e:	vzeroupper
  7eac71:	call   7d3510 <MVM_index_hash_fetch@@Base+0x40>
  7eac76:	lea    -0x41b39b(%rip),%rsi        # 3cf8e2 <MVM_running_threads_context@@Base+0x38f8ba>
  7eac7d:	xor    %eax,%eax
  7eac7f:	mov    %r15,%rdi
  7eac82:	mov    %ebp,%edx
  7eac84:	vzeroupper
  7eac87:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7eac8c:	xor    %eax,%eax
  7eac8e:	mov    %eax,%esi
  7eac90:	mov    0x40(%rsp),%rdi
  7eac95:	vzeroupper
  7eac98:	call   7d3510 <MVM_index_hash_fetch@@Base+0x40>
  7eac9d:	mov    0x30(%rsp),%rax
  7eaca2:	movzwl 0x2(%r12),%ecx
  7eaca8:	mov    (%rax,%rcx,8),%rsi
  7eacac:	mov    0x10(%rsi),%rcx
  7eacb0:	mov    0x10(%rcx),%rcx
  7eacb4:	cmpl   $0x10,0x1c8(%rcx)
  7eacbb:	jne    7eacdd <MVM_interp_run@@Base+0x107d>
  7eacbd:	testb  $0x1,0xc(%rsi)
  7eacc1:	jne    7eacdd <MVM_interp_run@@Base+0x107d>
  7eacc3:	movzwl 0x4(%r12),%ecx
  7eacc9:	mov    (%rax,%rcx,8),%rdx
  7eaccd:	mov    %r15,%rdi
  7eacd0:	vzeroupper
  7eacd3:	call   9cfbf0 <MVM_context_lexical_primspec@plt>
  7eacd8:	jmp    7fe8d5 <MVM_interp_run@@Base+0x14c75>
  7eacdd:	lea    -0x5a87ab(%rip),%rsi        # 242539 <MVM_running_threads_context@@Base+0x202511>
  7eace4:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7eace9:	mov    0x30(%rsp),%rax
  7eacee:	movzwl (%r12),%ecx
  7eacf3:	mov    (%rax,%rcx,8),%rsi
  7eacf7:	mov    %r15,%rdi
  7eacfa:	xor    %edx,%edx
  7eacfc:	vzeroupper
  7eacff:	call   9cf800 <MVM_args_set_result_int@plt>
  7ead04:	mov    %r15,%rdi
  7ead07:	call   9cf990 <MVM_frame_try_return@plt>
  7ead0c:	test   %rax,%rax
  7ead0f:	jne    7ea100 <MVM_interp_run@@Base+0x4a0>
  7ead15:	jmp    7eae0e <MVM_interp_run@@Base+0x11ae>
  7ead1a:	nopw   0x0(%rax,%rax,1)
  7ead20:	mov    0x30(%rsp),%rax
  7ead25:	movzwl (%r12),%ecx
  7ead2a:	mov    (%rax,%rcx,8),%rsi
  7ead2e:	mov    %r15,%rdi
  7ead31:	xor    %edx,%edx
  7ead33:	vzeroupper
  7ead36:	call   9cf810 <MVM_args_set_result_uint@plt>
  7ead3b:	mov    %r15,%rdi
  7ead3e:	call   9cf990 <MVM_frame_try_return@plt>
  7ead43:	test   %rax,%rax
  7ead46:	je     7eae0e <MVM_interp_run@@Base+0x11ae>
  7ead4c:	mov    0x28(%rsp),%rax
  7ead51:	lea    0x2(%rax),%r12
  7ead55:	movzwl (%rax),%eax
  7ead58:	mov    %r12,0x28(%rsp)
  7ead5d:	mov    %eax,%r13d
  7ead60:	jmp    *0x0(%rbp,%r13,8)
  7ead65:	mov    0x30(%rsp),%rax
  7ead6a:	movzwl (%r12),%ecx
  7ead6f:	vmovsd (%rax,%rcx,8),%xmm0
  7ead74:	mov    %r15,%rdi
  7ead77:	xor    %esi,%esi
  7ead79:	vzeroupper
  7ead7c:	call   9cf840 <MVM_args_set_result_num@plt>
  7ead81:	mov    %r15,%rdi
  7ead84:	call   9cf990 <MVM_frame_try_return@plt>
  7ead89:	test   %rax,%rax
  7ead8c:	jne    7ea100 <MVM_interp_run@@Base+0x4a0>
  7ead92:	jmp    7eae0e <MVM_interp_run@@Base+0x11ae>
  7ead94:	mov    0x30(%rsp),%rax
  7ead99:	movzwl (%r12),%ecx
  7ead9e:	mov    (%rax,%rcx,8),%rsi
  7eada2:	mov    %r15,%rdi
  7eada5:	xor    %edx,%edx
  7eada7:	vzeroupper
  7eadaa:	call   9cf860 <MVM_args_set_result_str@plt>
  7eadaf:	mov    %r15,%rdi
  7eadb2:	call   9cf990 <MVM_frame_try_return@plt>
  7eadb7:	test   %rax,%rax
  7eadba:	jne    7ea100 <MVM_interp_run@@Base+0x4a0>
  7eadc0:	jmp    7eae0e <MVM_interp_run@@Base+0x11ae>
  7eadc2:	mov    0x30(%rsp),%rax
  7eadc7:	movzwl (%r12),%ecx
  7eadcc:	mov    (%rax,%rcx,8),%rsi
  7eadd0:	mov    %r15,%rdi
  7eadd3:	xor    %edx,%edx
  7eadd5:	vzeroupper
  7eadd8:	call   9cf7e0 <MVM_args_set_result_obj@plt>
  7eaddd:	mov    %r15,%rdi
  7eade0:	call   9cf990 <MVM_frame_try_return@plt>
  7eade5:	test   %rax,%rax
  7eade8:	jne    7ea100 <MVM_interp_run@@Base+0x4a0>
  7eadee:	jmp    7eae0e <MVM_interp_run@@Base+0x11ae>
  7eadf0:	mov    %r15,%rdi
  7eadf3:	xor    %esi,%esi
  7eadf5:	vzeroupper
  7eadf8:	call   9cf880 <MVM_args_assert_void_return_ok@plt>
  7eadfd:	mov    %r15,%rdi
  7eae00:	call   9cf990 <MVM_frame_try_return@plt>
  7eae05:	test   %rax,%rax
  7eae08:	jne    7ea100 <MVM_interp_run@@Base+0x4a0>
  7eae0e:	cmpl   $0x0,0x31c(%r15)
  7eae16:	je     7eae51 <MVM_interp_run@@Base+0x11f1>
  7eae18:	mov    0x28(%rsp),%rax
  7eae1d:	mov    0x3b0(%rsp),%rdx
  7eae25:	mov    (%rdx),%rcx
  7eae28:	mov    %rax,(%rcx)
  7eae2b:	mov    0x48(%rsp),%rax
  7eae30:	mov    0x8(%rdx),%rcx
  7eae34:	mov    %rax,(%rcx)
  7eae37:	mov    0x30(%rsp),%rax
  7eae3c:	mov    0x10(%rdx),%rcx
  7eae40:	mov    %rax,(%rcx)
  7eae43:	mov    0x38(%rsp),%rax
  7eae48:	mov    0x18(%rdx),%rcx
  7eae4c:	mov    %rax,(%rcx)
  7eae4f:	jmp    7eae61 <MVM_interp_run@@Base+0x1201>
  7eae51:	vxorps %xmm0,%xmm0,%xmm0
  7eae55:	mov    0x2d0(%rsp),%rax
  7eae5d:	vmovups %ymm0,(%rax)
  7eae61:	lock orl $0x0,-0x40(%rsp)
  7eae67:	add    $0x628,%rsp
  7eae6e:	pop    %rbx
  7eae6f:	pop    %r12
  7eae71:	pop    %r13
  7eae73:	pop    %r14
  7eae75:	pop    %r15
  7eae77:	pop    %rbp
  7eae78:	vzeroupper
  7eae7b:	ret
  7eae7c:	mov    0x30(%rsp),%rax
  7eae81:	movzwl 0x2(%r12),%ecx
  7eae87:	mov    (%rax,%rcx,8),%rcx
  7eae8b:	movzwl 0x4(%r12),%edx
  7eae91:	xor    %esi,%esi
  7eae93:	cmp    (%rax,%rdx,8),%rcx
  7eae97:	sete   %cl
  7eae9a:	mov    %cl,%sil
  7eae9d:	mov    %esi,%ecx
  7eae9f:	movzwl (%r12),%edx
  7eaea4:	mov    %rcx,(%rax,%rdx,8)
  7eaea8:	mov    0x28(%rsp),%rax
  7eaead:	lea    0x6(%rax),%rcx
  7eaeb1:	add    $0x8,%rax
  7eaeb5:	mov    %rax,%r12
  7eaeb8:	movzwl (%rcx),%eax
  7eaebb:	mov    %r12,0x28(%rsp)
  7eaec0:	mov    %eax,%r13d
  7eaec3:	jmp    *0x0(%rbp,%r13,8)
  7eaec8:	mov    0x30(%rsp),%rax
  7eaecd:	movzwl 0x2(%r12),%ecx
  7eaed3:	mov    (%rax,%rcx,8),%rcx
  7eaed7:	movzwl 0x4(%r12),%edx
  7eaedd:	xor    %esi,%esi
  7eaedf:	cmp    (%rax,%rdx,8),%rcx
  7eaee3:	setne  %cl
  7eaee6:	jmp    7eae9a <MVM_interp_run@@Base+0x123a>
  7eaee8:	mov    0x30(%rsp),%rax
  7eaeed:	movzwl 0x2(%r12),%ecx
  7eaef3:	mov    (%rax,%rcx,8),%rcx
  7eaef7:	movzwl 0x4(%r12),%edx
  7eaefd:	xor    %esi,%esi
  7eaeff:	cmp    (%rax,%rdx,8),%rcx
  7eaf03:	setl   %cl
  7eaf06:	jmp    7eae9a <MVM_interp_run@@Base+0x123a>
  7eaf08:	mov    0x30(%rsp),%rax
  7eaf0d:	movzwl 0x2(%r12),%ecx
  7eaf13:	mov    (%rax,%rcx,8),%rcx
  7eaf17:	movzwl 0x4(%r12),%edx
  7eaf1d:	xor    %esi,%esi
  7eaf1f:	cmp    (%rax,%rdx,8),%rcx
  7eaf23:	setb   %cl
  7eaf26:	jmp    7eae9a <MVM_interp_run@@Base+0x123a>
  7eaf2b:	mov    0x30(%rsp),%rax
  7eaf30:	movzwl 0x2(%r12),%ecx
  7eaf36:	mov    (%rax,%rcx,8),%rcx
  7eaf3a:	movzwl 0x4(%r12),%edx
  7eaf40:	xor    %esi,%esi
  7eaf42:	cmp    (%rax,%rdx,8),%rcx
  7eaf46:	setle  %cl
  7eaf49:	jmp    7eae9a <MVM_interp_run@@Base+0x123a>
  7eaf4e:	mov    0x30(%rsp),%rax
  7eaf53:	movzwl 0x2(%r12),%ecx
  7eaf59:	mov    (%rax,%rcx,8),%rcx
  7eaf5d:	movzwl 0x4(%r12),%edx
  7eaf63:	xor    %esi,%esi
  7eaf65:	cmp    (%rax,%rdx,8),%rcx
  7eaf69:	setbe  %cl
  7eaf6c:	jmp    7eae9a <MVM_interp_run@@Base+0x123a>
  7eaf71:	mov    0x30(%rsp),%rax
  7eaf76:	movzwl 0x2(%r12),%ecx
  7eaf7c:	mov    (%rax,%rcx,8),%rcx
  7eaf80:	movzwl 0x4(%r12),%edx
  7eaf86:	xor    %esi,%esi
  7eaf88:	cmp    (%rax,%rdx,8),%rcx
  7eaf8c:	setg   %cl
  7eaf8f:	jmp    7eae9a <MVM_interp_run@@Base+0x123a>
  7eaf94:	mov    0x30(%rsp),%rax
  7eaf99:	movzwl 0x2(%r12),%ecx
  7eaf9f:	mov    (%rax,%rcx,8),%rcx
  7eafa3:	movzwl 0x4(%r12),%edx
  7eafa9:	xor    %esi,%esi
  7eafab:	cmp    (%rax,%rdx,8),%rcx
  7eafaf:	seta   %cl
  7eafb2:	jmp    7eae9a <MVM_interp_run@@Base+0x123a>
  7eafb7:	mov    0x30(%rsp),%rax
  7eafbc:	movzwl 0x2(%r12),%ecx
  7eafc2:	mov    (%rax,%rcx,8),%rcx
  7eafc6:	movzwl 0x4(%r12),%edx
  7eafcc:	xor    %esi,%esi
  7eafce:	cmp    (%rax,%rdx,8),%rcx
  7eafd2:	setge  %cl
  7eafd5:	jmp    7eae9a <MVM_interp_run@@Base+0x123a>
  7eafda:	mov    0x30(%rsp),%rax
  7eafdf:	movzwl 0x2(%r12),%ecx
  7eafe5:	mov    (%rax,%rcx,8),%rcx
  7eafe9:	movzwl 0x4(%r12),%edx
  7eafef:	xor    %esi,%esi
  7eaff1:	cmp    (%rax,%rdx,8),%rcx
  7eaff5:	setae  %cl
  7eaff8:	jmp    7eae9a <MVM_interp_run@@Base+0x123a>
  7eaffd:	mov    0x30(%rsp),%rax
  7eb002:	movzwl 0x2(%r12),%ecx
  7eb008:	mov    (%rax,%rcx,8),%rcx
  7eb00c:	movzwl 0x4(%r12),%edx
  7eb012:	cmp    (%rax,%rdx,8),%rcx
  7eb016:	setl   %cl
  7eb019:	setg   %dl
  7eb01c:	sub    %cl,%dl
  7eb01e:	movsbq %dl,%rcx
  7eb022:	movzwl (%r12),%edx
  7eb027:	mov    %rcx,(%rax,%rdx,8)
  7eb02b:	mov    0x28(%rsp),%rax
  7eb030:	lea    0x6(%rax),%rcx
  7eb034:	add    $0x8,%rax
  7eb038:	mov    %rax,%r12
  7eb03b:	movzwl (%rcx),%eax
  7eb03e:	mov    %r12,0x28(%rsp)
  7eb043:	mov    %eax,%r13d
  7eb046:	jmp    *0x0(%rbp,%r13,8)
  7eb04b:	mov    0x30(%rsp),%rax
  7eb050:	movzwl 0x2(%r12),%ecx
  7eb056:	mov    (%rax,%rcx,8),%rcx
  7eb05a:	movzwl 0x4(%r12),%edx
  7eb060:	cmp    (%rax,%rdx,8),%rcx
  7eb064:	seta   %cl
  7eb067:	sbb    $0x0,%cl
  7eb06a:	movsbq %cl,%rcx
  7eb06e:	movzwl (%r12),%edx
  7eb073:	mov    %rcx,(%rax,%rdx,8)
  7eb077:	mov    0x28(%rsp),%rax
  7eb07c:	lea    0x6(%rax),%rcx
  7eb080:	add    $0x8,%rax
  7eb084:	mov    %rax,%r12
  7eb087:	movzwl (%rcx),%eax
  7eb08a:	mov    %r12,0x28(%rsp)
  7eb08f:	mov    %eax,%r13d
  7eb092:	jmp    *0x0(%rbp,%r13,8)
  7eb097:	mov    0x30(%rsp),%rax
  7eb09c:	movzwl 0x2(%r12),%ecx
  7eb0a2:	movzwl 0x4(%r12),%edx
  7eb0a8:	mov    (%rax,%rdx,8),%rdx
  7eb0ac:	add    (%rax,%rcx,8),%rdx
  7eb0b0:	movzwl (%r12),%ecx
  7eb0b5:	mov    %rdx,(%rax,%rcx,8)
  7eb0b9:	mov    0x28(%rsp),%rax
  7eb0be:	lea    0x6(%rax),%rcx
  7eb0c2:	add    $0x8,%rax
  7eb0c6:	mov    %rax,%r12
  7eb0c9:	movzwl (%rcx),%eax
  7eb0cc:	mov    %r12,0x28(%rsp)
  7eb0d1:	mov    %eax,%r13d
  7eb0d4:	jmp    *0x0(%rbp,%r13,8)
  7eb0d9:	mov    0x30(%rsp),%rax
  7eb0de:	movzwl 0x2(%r12),%ecx
  7eb0e4:	mov    (%rax,%rcx,8),%rcx
  7eb0e8:	movzwl 0x4(%r12),%edx
  7eb0ee:	sub    (%rax,%rdx,8),%rcx
  7eb0f2:	movzwl (%r12),%edx
  7eb0f7:	mov    %rcx,(%rax,%rdx,8)
  7eb0fb:	mov    0x28(%rsp),%rax
  7eb100:	lea    0x6(%rax),%rcx
  7eb104:	add    $0x8,%rax
  7eb108:	mov    %rax,%r12
  7eb10b:	movzwl (%rcx),%eax
  7eb10e:	mov    %r12,0x28(%rsp)
  7eb113:	mov    %eax,%r13d
  7eb116:	jmp    *0x0(%rbp,%r13,8)
  7eb11b:	mov    0x30(%rsp),%rax
  7eb120:	movzwl 0x2(%r12),%ecx
  7eb126:	movzwl 0x4(%r12),%edx
  7eb12c:	mov    (%rax,%rdx,8),%rdx
  7eb130:	imul   (%rax,%rcx,8),%rdx
  7eb135:	movzwl (%r12),%ecx
  7eb13a:	mov    %rdx,(%rax,%rcx,8)
  7eb13e:	mov    0x28(%rsp),%rax
  7eb143:	lea    0x6(%rax),%rcx
  7eb147:	add    $0x8,%rax
  7eb14b:	mov    %rax,%r12
  7eb14e:	movzwl (%rcx),%eax
  7eb151:	mov    %r12,0x28(%rsp)
  7eb156:	mov    %eax,%r13d
  7eb159:	jmp    *0x0(%rbp,%r13,8)
  7eb15e:	xchg   %ax,%ax
  7eb160:	mov    0x30(%rsp),%rsi
  7eb165:	movzwl 0x4(%r12),%eax
  7eb16b:	mov    (%rsi,%rax,8),%rdi
  7eb16f:	test   %rdi,%rdi
  7eb172:	je     7eb1e4 <MVM_interp_run@@Base+0x1584>
  7eb174:	movzwl 0x2(%r12),%eax
  7eb17a:	mov    (%rsi,%rax,8),%rcx
  7eb17e:	mov    %rcx,%rax
  7eb181:	or     %rdi,%rax
  7eb184:	shr    $0x20,%rax
  7eb188:	je     7eb1a0 <MVM_interp_run@@Base+0x1540>
  7eb18a:	mov    %rcx,%rax
  7eb18d:	cqto
  7eb18f:	idiv   %rdi
  7eb192:	jmp    7eb1a6 <MVM_interp_run@@Base+0x1546>
  7eb194:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7eb1a0:	mov    %ecx,%eax
  7eb1a2:	xor    %edx,%edx
  7eb1a4:	div    %edi
  7eb1a6:	xor    %rcx,%rdi
  7eb1a9:	cmp    $0x1,%rdx
  7eb1ad:	mov    %rax,%rcx
  7eb1b0:	adc    $0xffffffffffffffff,%rcx
  7eb1b4:	test   %rdi,%rdi
  7eb1b7:	cmovns %rax,%rcx
  7eb1bb:	movzwl (%r12),%eax
  7eb1c0:	mov    %rcx,(%rsi,%rax,8)
  7eb1c4:	mov    0x28(%rsp),%rax
  7eb1c9:	lea    0x6(%rax),%rcx
  7eb1cd:	add    $0x8,%rax
  7eb1d1:	mov    %rax,%r12
  7eb1d4:	movzwl (%rcx),%eax
  7eb1d7:	mov    %r12,0x28(%rsp)
  7eb1dc:	mov    %eax,%r13d
  7eb1df:	jmp    *0x0(%rbp,%r13,8)
  7eb1e4:	lea    -0x599fba(%rip),%rsi        # 251231 <MVM_running_threads_context@@Base+0x211209>
  7eb1eb:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7eb1f0:	mov    0x30(%rsp),%rcx
  7eb1f5:	movzwl 0x2(%r12),%eax
  7eb1fb:	mov    (%rcx,%rax,8),%rax
  7eb1ff:	movzwl 0x4(%r12),%edx
  7eb205:	mov    (%rcx,%rdx,8),%rsi
  7eb209:	mov    %rax,%rdx
  7eb20c:	or     %rsi,%rdx
  7eb20f:	shr    $0x20,%rdx
  7eb213:	je     7eb21c <MVM_interp_run@@Base+0x15bc>
  7eb215:	xor    %edx,%edx
  7eb217:	div    %rsi
  7eb21a:	jmp    7eb220 <MVM_interp_run@@Base+0x15c0>
  7eb21c:	xor    %edx,%edx
  7eb21e:	div    %esi
  7eb220:	movzwl (%r12),%edx
  7eb225:	jmp    7ea38c <MVM_interp_run@@Base+0x72c>
  7eb22a:	mov    0x30(%rsp),%rcx
  7eb22f:	movzwl 0x4(%r12),%eax
  7eb235:	mov    (%rcx,%rax,8),%rsi
  7eb239:	test   %rsi,%rsi
  7eb23c:	je     7eb25e <MVM_interp_run@@Base+0x15fe>
  7eb23e:	movzwl 0x2(%r12),%eax
  7eb244:	mov    (%rcx,%rax,8),%rax
  7eb248:	mov    %rax,%rdx
  7eb24b:	or     %rsi,%rdx
  7eb24e:	shr    $0x20,%rdx
  7eb252:	je     7eb26a <MVM_interp_run@@Base+0x160a>
  7eb254:	cqto
  7eb256:	idiv   %rsi
  7eb259:	mov    %rdx,%rax
  7eb25c:	jmp    7eb220 <MVM_interp_run@@Base+0x15c0>
  7eb25e:	lea    -0x59a047(%rip),%rsi        # 25121e <MVM_running_threads_context@@Base+0x2111f6>
  7eb265:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7eb26a:	xor    %edx,%edx
  7eb26c:	div    %esi
  7eb26e:	mov    %edx,%eax
  7eb270:	jmp    7eb220 <MVM_interp_run@@Base+0x15c0>
  7eb272:	mov    0x30(%rsp),%rcx
  7eb277:	movzwl 0x2(%r12),%eax
  7eb27d:	mov    (%rcx,%rax,8),%rax
  7eb281:	movzwl 0x4(%r12),%edx
  7eb287:	mov    (%rcx,%rdx,8),%rsi
  7eb28b:	mov    %rax,%rdx
  7eb28e:	or     %rsi,%rdx
  7eb291:	shr    $0x20,%rdx
  7eb295:	je     7eb26a <MVM_interp_run@@Base+0x160a>
  7eb297:	xor    %edx,%edx
  7eb299:	div    %rsi
  7eb29c:	mov    %rdx,%rax
  7eb29f:	jmp    7eb220 <MVM_interp_run@@Base+0x15c0>
  7eb2a4:	mov    0x30(%rsp),%rax
  7eb2a9:	movzwl 0x2(%r12),%ecx
  7eb2af:	xor    %edx,%edx
  7eb2b1:	sub    (%rax,%rcx,8),%rdx
  7eb2b5:	movzwl (%r12),%ecx
  7eb2ba:	mov    %rdx,(%rax,%rcx,8)
  7eb2be:	mov    0x28(%rsp),%rax
  7eb2c3:	lea    0x4(%rax),%rcx
  7eb2c7:	add    $0x6,%rax
  7eb2cb:	mov    %rax,%r12
  7eb2ce:	movzwl (%rcx),%eax
  7eb2d1:	mov    %r12,0x28(%rsp)
  7eb2d6:	mov    %eax,%r13d
  7eb2d9:	jmp    *0x0(%rbp,%r13,8)
  7eb2de:	mov    0x30(%rsp),%rax
  7eb2e3:	movzwl 0x2(%r12),%ecx
  7eb2e9:	mov    (%rax,%rcx,8),%rcx
  7eb2ed:	mov    %rcx,%rdx
  7eb2f0:	neg    %rdx
  7eb2f3:	cmovs  %rcx,%rdx
  7eb2f7:	movzwl (%r12),%ecx
  7eb2fc:	mov    %rdx,(%rax,%rcx,8)
  7eb300:	mov    0x28(%rsp),%rax
  7eb305:	lea    0x4(%rax),%rcx
  7eb309:	add    $0x6,%rax
  7eb30d:	mov    %rax,%r12
  7eb310:	movzwl (%rcx),%eax
  7eb313:	mov    %r12,0x28(%rsp)
  7eb318:	mov    %eax,%r13d
  7eb31b:	jmp    *0x0(%rbp,%r13,8)
  7eb320:	mov    0x30(%rsp),%rax
  7eb325:	movzwl (%r12),%ecx
  7eb32a:	incq   (%rax,%rcx,8)
  7eb32e:	mov    0x28(%rsp),%rax
  7eb333:	lea    0x2(%rax),%rcx
  7eb337:	add    $0x4,%rax
  7eb33b:	mov    %rax,%r12
  7eb33e:	movzwl (%rcx),%eax
  7eb341:	mov    %r12,0x28(%rsp)
  7eb346:	mov    %eax,%r13d
  7eb349:	jmp    *0x0(%rbp,%r13,8)
  7eb34e:	mov    0x30(%rsp),%rax
  7eb353:	movzwl (%r12),%ecx
  7eb358:	decq   (%rax,%rcx,8)
  7eb35c:	mov    0x28(%rsp),%rax
  7eb361:	lea    0x2(%rax),%rcx
  7eb365:	add    $0x4,%rax
  7eb369:	mov    %rax,%r12
  7eb36c:	movzwl (%rcx),%eax
  7eb36f:	mov    %r12,0x28(%rsp)
  7eb374:	mov    %eax,%r13d
  7eb377:	jmp    *0x0(%rbp,%r13,8)
  7eb37c:	mov    0x30(%rsp),%rax
  7eb381:	movzwl 0x2(%r12),%ecx
  7eb387:	movzwl 0x4(%r12),%edx
  7eb38d:	mov    (%rax,%rdx,8),%rdx
  7eb391:	and    (%rax,%rcx,8),%rdx
  7eb395:	movzwl (%r12),%ecx
  7eb39a:	mov    %rdx,(%rax,%rcx,8)
  7eb39e:	mov    0x28(%rsp),%rax
  7eb3a3:	lea    0x6(%rax),%rcx
  7eb3a7:	add    $0x8,%rax
  7eb3ab:	mov    %rax,%r12
  7eb3ae:	movzwl (%rcx),%eax
  7eb3b1:	mov    %r12,0x28(%rsp)
  7eb3b6:	mov    %eax,%r13d
  7eb3b9:	jmp    *0x0(%rbp,%r13,8)
  7eb3be:	mov    0x30(%rsp),%rax
  7eb3c3:	movzwl 0x2(%r12),%ecx
  7eb3c9:	movzwl 0x4(%r12),%edx
  7eb3cf:	mov    (%rax,%rdx,8),%rdx
  7eb3d3:	or     (%rax,%rcx,8),%rdx
  7eb3d7:	movzwl (%r12),%ecx
  7eb3dc:	mov    %rdx,(%rax,%rcx,8)
  7eb3e0:	mov    0x28(%rsp),%rax
  7eb3e5:	lea    0x6(%rax),%rcx
  7eb3e9:	add    $0x8,%rax
  7eb3ed:	mov    %rax,%r12
  7eb3f0:	movzwl (%rcx),%eax
  7eb3f3:	mov    %r12,0x28(%rsp)
  7eb3f8:	mov    %eax,%r13d
  7eb3fb:	jmp    *0x0(%rbp,%r13,8)
  7eb400:	mov    0x30(%rsp),%rax
  7eb405:	movzwl 0x2(%r12),%ecx
  7eb40b:	movzwl 0x4(%r12),%edx
  7eb411:	mov    (%rax,%rdx,8),%rdx
  7eb415:	xor    (%rax,%rcx,8),%rdx
  7eb419:	movzwl (%r12),%ecx
  7eb41e:	mov    %rdx,(%rax,%rcx,8)
  7eb422:	mov    0x28(%rsp),%rax
  7eb427:	lea    0x6(%rax),%rcx
  7eb42b:	add    $0x8,%rax
  7eb42f:	mov    %rax,%r12
  7eb432:	movzwl (%rcx),%eax
  7eb435:	mov    %r12,0x28(%rsp)
  7eb43a:	mov    %eax,%r13d
  7eb43d:	jmp    *0x0(%rbp,%r13,8)
  7eb442:	mov    0x30(%rsp),%rax
  7eb447:	movzwl 0x2(%r12),%ecx
  7eb44d:	mov    (%rax,%rcx,8),%rcx
  7eb451:	not    %rcx
  7eb454:	movzwl (%r12),%edx
  7eb459:	mov    %rcx,(%rax,%rdx,8)
  7eb45d:	mov    0x28(%rsp),%rax
  7eb462:	lea    0x4(%rax),%rcx
  7eb466:	add    $0x6,%rax
  7eb46a:	mov    %rax,%r12
  7eb46d:	movzwl (%rcx),%eax
  7eb470:	mov    %r12,0x28(%rsp)
  7eb475:	mov    %eax,%r13d
  7eb478:	jmp    *0x0(%rbp,%r13,8)
  7eb47d:	mov    0x30(%rsp),%rax
  7eb482:	movzwl 0x2(%r12),%ecx
  7eb488:	mov    (%rax,%rcx,8),%rcx
  7eb48c:	not    %rcx
  7eb48f:	movzwl (%r12),%edx
  7eb494:	mov    %rcx,(%rax,%rdx,8)
  7eb498:	mov    0x28(%rsp),%rax
  7eb49d:	lea    0x4(%rax),%rcx
  7eb4a1:	add    $0x6,%rax
  7eb4a5:	mov    %rax,%r12
  7eb4a8:	movzwl (%rcx),%eax
  7eb4ab:	mov    %r12,0x28(%rsp)
  7eb4b0:	mov    %eax,%r13d
  7eb4b3:	jmp    *0x0(%rbp,%r13,8)
  7eb4b8:	mov    0x30(%rsp),%rax
  7eb4bd:	movzwl 0x2(%r12),%ecx
  7eb4c3:	movzwl 0x4(%r12),%edx
  7eb4c9:	movzbl (%rax,%rdx,8),%edx
  7eb4cd:	shlx   %rdx,(%rax,%rcx,8),%rcx
  7eb4d3:	movzwl (%r12),%edx
  7eb4d8:	mov    %rcx,(%rax,%rdx,8)
  7eb4dc:	mov    0x28(%rsp),%rax
  7eb4e1:	lea    0x6(%rax),%rcx
  7eb4e5:	add    $0x8,%rax
  7eb4e9:	mov    %rax,%r12
  7eb4ec:	movzwl (%rcx),%eax
  7eb4ef:	mov    %r12,0x28(%rsp)
  7eb4f4:	mov    %eax,%r13d
  7eb4f7:	jmp    *0x0(%rbp,%r13,8)
  7eb4fc:	mov    0x30(%rsp),%rax
  7eb501:	movzwl 0x2(%r12),%ecx
  7eb507:	movzwl 0x4(%r12),%edx
  7eb50d:	movzbl (%rax,%rdx,8),%edx
  7eb511:	sarx   %rdx,(%rax,%rcx,8),%rcx
  7eb517:	movzwl (%r12),%edx
  7eb51c:	mov    %rcx,(%rax,%rdx,8)
  7eb520:	mov    0x28(%rsp),%rax
  7eb525:	lea    0x6(%rax),%rcx
  7eb529:	add    $0x8,%rax
  7eb52d:	mov    %rax,%r12
  7eb530:	movzwl (%rcx),%eax
  7eb533:	mov    %r12,0x28(%rsp)
  7eb538:	mov    %eax,%r13d
  7eb53b:	jmp    *0x0(%rbp,%r13,8)
  7eb540:	mov    0x30(%rsp),%rax
  7eb545:	movzwl 0x4(%r12),%ecx
  7eb54b:	mov    (%rax,%rcx,8),%rsi
  7eb54f:	test   %rsi,%rsi
  7eb552:	js     7eb599 <MVM_interp_run@@Base+0x1939>
  7eb554:	je     7eb59f <MVM_interp_run@@Base+0x193f>
  7eb556:	movzwl 0x2(%r12),%ecx
  7eb55c:	mov    (%rax,%rcx,8),%rdx
  7eb560:	mov    $0x1,%ecx
  7eb565:	mov    %rsi,%rdi
  7eb568:	mov    %rcx,%r8
  7eb56b:	nopl   0x0(%rax,%rax,1)
  7eb570:	mov    %rdi,%r9
  7eb573:	test   $0x1,%dil
  7eb577:	mov    %rdx,%rsi
  7eb57a:	cmove  %rcx,%rdx
  7eb57e:	imul   %rdx,%r8
  7eb582:	shr    $1,%r9
  7eb585:	imul   %rsi,%rsi
  7eb589:	mov    %rsi,%rdx
  7eb58c:	mov    %r8,%rsi
  7eb58f:	test   %r9,%r9
  7eb592:	mov    %r9,%rdi
  7eb595:	jne    7eb570 <MVM_interp_run@@Base+0x1910>
  7eb597:	jmp    7eb5a4 <MVM_interp_run@@Base+0x1944>
  7eb599:	xor    %ecx,%ecx
  7eb59b:	mov    %ecx,%esi
  7eb59d:	jmp    7eb5a4 <MVM_interp_run@@Base+0x1944>
  7eb59f:	mov    $0x1,%esi
  7eb5a4:	movzwl (%r12),%ecx
  7eb5a9:	mov    %rsi,(%rax,%rcx,8)
  7eb5ad:	mov    0x28(%rsp),%rax
  7eb5b2:	lea    0x6(%rax),%rcx
  7eb5b6:	add    $0x8,%rax
  7eb5ba:	mov    %rax,%r12
  7eb5bd:	movzwl (%rcx),%eax
  7eb5c0:	mov    %r12,0x28(%rsp)
  7eb5c5:	mov    %eax,%r13d
  7eb5c8:	jmp    *0x0(%rbp,%r13,8)
  7eb5cd:	mov    0x30(%rsp),%rax
  7eb5d2:	movzwl 0x2(%r12),%ecx
  7eb5d8:	xor    %edx,%edx
  7eb5da:	cmpq   $0x0,(%rax,%rcx,8)
  7eb5df:	sete   %cl
  7eb5e2:	mov    %cl,%dl
  7eb5e4:	mov    %edx,%ecx
  7eb5e6:	movzwl (%r12),%edx
  7eb5eb:	mov    %rcx,(%rax,%rdx,8)
  7eb5ef:	mov    0x28(%rsp),%rax
  7eb5f4:	lea    0x4(%rax),%rcx
  7eb5f8:	add    $0x6,%rax
  7eb5fc:	mov    %rax,%r12
  7eb5ff:	movzwl (%rcx),%eax
  7eb602:	mov    %r12,0x28(%rsp)
  7eb607:	mov    %eax,%r13d
  7eb60a:	jmp    *0x0(%rbp,%r13,8)
  7eb60f:	mov    0x30(%rsp),%rax
  7eb614:	movzwl 0x2(%r12),%ecx
  7eb61a:	mov    (%rax,%rcx,8),%rcx
  7eb61e:	mov    %rcx,%rdx
  7eb621:	neg    %rdx
  7eb624:	cmovs  %rcx,%rdx
  7eb628:	movzwl 0x4(%r12),%esi
  7eb62e:	mov    (%rax,%rsi,8),%rdi
  7eb632:	mov    %rdi,%rsi
  7eb635:	neg    %rsi
  7eb638:	cmovs  %rdi,%rsi
  7eb63c:	test   %rcx,%rcx
  7eb63f:	je     7eb5a4 <MVM_interp_run@@Base+0x1944>
  7eb645:	test   %rdi,%rdi
  7eb648:	je     7eb6b2 <MVM_interp_run@@Base+0x1a52>
  7eb64a:	xor    %r8d,%r8d
  7eb64d:	tzcnt  %rcx,%r8
  7eb652:	tzcnt  %rdi,%rdi
  7eb657:	cmp    %rdi,%r8
  7eb65a:	mov    %rdi,%rcx
  7eb65d:	mov    %edi,%r9d
  7eb660:	cmovb  %r8,%rcx
  7eb664:	shrx   %r8,%rdx,%rdi
  7eb669:	shrx   %r9,%rsi,%rdx
  7eb66e:	cmp    %rdi,%rdx
  7eb671:	je     7eb6a8 <MVM_interp_run@@Base+0x1a48>
  7eb673:	mov    %rdi,%rsi
  7eb676:	cs nopw 0x0(%rax,%rax,1)
  7eb680:	mov    %rdx,%rdi
  7eb683:	sub    %rsi,%rdi
  7eb686:	cmovb  %rdx,%rsi
  7eb68a:	xor    %edx,%edx
  7eb68c:	tzcnt  %rdi,%rdx
  7eb691:	mov    %rdi,%r8
  7eb694:	neg    %r8
  7eb697:	cmovs  %rdi,%r8
  7eb69b:	shrx   %rdx,%r8,%rdx
  7eb6a0:	cmp    %rsi,%rdx
  7eb6a3:	mov    %rsi,%rdi
  7eb6a6:	jne    7eb680 <MVM_interp_run@@Base+0x1a20>
  7eb6a8:	shlx   %rcx,%rdi,%rsi
  7eb6ad:	jmp    7eb5a4 <MVM_interp_run@@Base+0x1944>
  7eb6b2:	mov    %rdx,%rsi
  7eb6b5:	jmp    7eb5a4 <MVM_interp_run@@Base+0x1944>
  7eb6ba:	nopw   0x0(%rax,%rax,1)
  7eb6c0:	mov    0x30(%rsp),%rsi
  7eb6c5:	movzwl 0x2(%r12),%eax
  7eb6cb:	mov    (%rsi,%rax,8),%rcx
  7eb6cf:	movzwl 0x4(%r12),%eax
  7eb6d5:	mov    (%rsi,%rax,8),%rdi
  7eb6d9:	mov    %rcx,%rax
  7eb6dc:	mov    %rdi,%r8
  7eb6df:	test   %rdi,%rdi
  7eb6e2:	jne    7eb716 <MVM_interp_run@@Base+0x1ab6>
  7eb6e4:	mov    %rax,%r8
  7eb6e7:	mov    %rcx,%rax
  7eb6ea:	or     %r8,%rax
  7eb6ed:	shr    $0x20,%rax
  7eb6f1:	je     7eb730 <MVM_interp_run@@Base+0x1ad0>
  7eb6f3:	mov    %rcx,%rax
  7eb6f6:	cqto
  7eb6f8:	idiv   %r8
  7eb6fb:	jmp    7eb737 <MVM_interp_run@@Base+0x1ad7>
  7eb6fd:	nopl   (%rax)
  7eb700:	cqto
  7eb702:	idiv   %r8
  7eb705:	mov    %rdx,%rax
  7eb708:	mov    %rax,%rdx
  7eb70b:	mov    %r8,%rax
  7eb70e:	test   %rdx,%rdx
  7eb711:	mov    %rdx,%r8
  7eb714:	je     7eb6e4 <MVM_interp_run@@Base+0x1a84>
  7eb716:	mov    %rax,%rdx
  7eb719:	or     %r8,%rdx
  7eb71c:	shr    $0x20,%rdx
  7eb720:	jne    7eb700 <MVM_interp_run@@Base+0x1aa0>
  7eb722:	xor    %edx,%edx
  7eb724:	div    %r8d
  7eb727:	mov    %edx,%eax
  7eb729:	jmp    7eb708 <MVM_interp_run@@Base+0x1aa8>
  7eb72b:	nopl   0x0(%rax,%rax,1)
  7eb730:	mov    %ecx,%eax
  7eb732:	xor    %edx,%edx
  7eb734:	div    %r8d
  7eb737:	imul   %rdi,%rax
  7eb73b:	movzwl (%r12),%ecx
  7eb740:	mov    %rax,(%rsi,%rcx,8)
  7eb744:	mov    0x28(%rsp),%rax
  7eb749:	lea    0x6(%rax),%rcx
  7eb74d:	add    $0x8,%rax
  7eb751:	mov    %rax,%r12
  7eb754:	movzwl (%rcx),%eax
  7eb757:	mov    %r12,0x28(%rsp)
  7eb75c:	mov    %eax,%r13d
  7eb75f:	jmp    *0x0(%rbp,%r13,8)
  7eb764:	mov    0x30(%rsp),%rax
  7eb769:	movzwl 0x2(%r12),%ecx
  7eb76f:	movzwl 0x4(%r12),%edx
  7eb775:	vmovsd (%rax,%rdx,8),%xmm0
  7eb77a:	vcmpeqsd (%rax,%rcx,8),%xmm0,%xmm0
  7eb780:	vmovq  %xmm0,%rcx
  7eb785:	and    $0x1,%ecx
  7eb788:	movzwl (%r12),%edx
  7eb78d:	mov    %rcx,(%rax,%rdx,8)
  7eb791:	mov    0x28(%rsp),%rax
  7eb796:	lea    0x6(%rax),%rcx
  7eb79a:	add    $0x8,%rax
  7eb79e:	mov    %rax,%r12
  7eb7a1:	movzwl (%rcx),%eax
  7eb7a4:	mov    %r12,0x28(%rsp)
  7eb7a9:	mov    %eax,%r13d
  7eb7ac:	jmp    *0x0(%rbp,%r13,8)
  7eb7b1:	mov    0x30(%rsp),%rax
  7eb7b6:	movzwl 0x2(%r12),%ecx
  7eb7bc:	movzwl 0x4(%r12),%edx
  7eb7c2:	vmovsd (%rax,%rdx,8),%xmm0
  7eb7c7:	vcmpneqsd (%rax,%rcx,8),%xmm0,%xmm0
  7eb7cd:	jmp    7eb780 <MVM_interp_run@@Base+0x1b20>
  7eb7cf:	mov    0x30(%rsp),%rax
  7eb7d4:	movzwl 0x2(%r12),%ecx
  7eb7da:	movzwl 0x4(%r12),%edx
  7eb7e0:	vmovsd (%rax,%rdx,8),%xmm0
  7eb7e5:	xor    %edx,%edx
  7eb7e7:	vucomisd (%rax,%rcx,8),%xmm0
  7eb7ec:	seta   %cl
  7eb7ef:	mov    %cl,%dl
  7eb7f1:	mov    %edx,%ecx
  7eb7f3:	movzwl (%r12),%edx
  7eb7f8:	mov    %rcx,(%rax,%rdx,8)
  7eb7fc:	mov    0x28(%rsp),%rax
  7eb801:	lea    0x6(%rax),%rcx
  7eb805:	add    $0x8,%rax
  7eb809:	mov    %rax,%r12
  7eb80c:	movzwl (%rcx),%eax
  7eb80f:	mov    %r12,0x28(%rsp)
  7eb814:	mov    %eax,%r13d
  7eb817:	jmp    *0x0(%rbp,%r13,8)
  7eb81c:	mov    0x30(%rsp),%rax
  7eb821:	movzwl 0x2(%r12),%ecx
  7eb827:	movzwl 0x4(%r12),%edx
  7eb82d:	vmovsd (%rax,%rdx,8),%xmm0
  7eb832:	xor    %edx,%edx
  7eb834:	vucomisd (%rax,%rcx,8),%xmm0
  7eb839:	setae  %cl
  7eb83c:	jmp    7eb7ef <MVM_interp_run@@Base+0x1b8f>
  7eb83e:	mov    0x30(%rsp),%rax
  7eb843:	movzwl 0x2(%r12),%ecx
  7eb849:	vmovsd (%rax,%rcx,8),%xmm0
  7eb84e:	movzwl 0x4(%r12),%ecx
  7eb854:	jmp    7eb7e5 <MVM_interp_run@@Base+0x1b85>
  7eb856:	mov    0x30(%rsp),%rax
  7eb85b:	movzwl 0x2(%r12),%ecx
  7eb861:	vmovsd (%rax,%rcx,8),%xmm0
  7eb866:	movzwl 0x4(%r12),%ecx
  7eb86c:	jmp    7eb832 <MVM_interp_run@@Base+0x1bd2>
  7eb86e:	mov    0x30(%rsp),%rax
  7eb873:	movzwl 0x2(%r12),%ecx
  7eb879:	vmovsd (%rax,%rcx,8),%xmm0
  7eb87e:	movzwl 0x4(%r12),%ecx
  7eb884:	vmovsd (%rax,%rcx,8),%xmm1
  7eb889:	xor    %ecx,%ecx
  7eb88b:	vucomisd %xmm1,%xmm0
  7eb88f:	seta   %dl
  7eb892:	mov    %dl,%cl
  7eb894:	xor    %edx,%edx
  7eb896:	vucomisd %xmm0,%xmm1
  7eb89a:	seta   %sil
  7eb89e:	mov    %sil,%dl
  7eb8a1:	sub    %rdx,%rcx
  7eb8a4:	movzwl (%r12),%edx
  7eb8a9:	mov    %rcx,(%rax,%rdx,8)
  7eb8ad:	mov    0x28(%rsp),%rax
  7eb8b2:	lea    0x6(%rax),%rcx
  7eb8b6:	add    $0x8,%rax
  7eb8ba:	mov    %rax,%r12
  7eb8bd:	movzwl (%rcx),%eax
  7eb8c0:	mov    %r12,0x28(%rsp)
  7eb8c5:	mov    %eax,%r13d
  7eb8c8:	jmp    *0x0(%rbp,%r13,8)
  7eb8cd:	mov    0x30(%rsp),%rax
  7eb8d2:	movzwl 0x2(%r12),%ecx
  7eb8d8:	vmovsd (%rax,%rcx,8),%xmm0
  7eb8dd:	movzwl 0x4(%r12),%ecx
  7eb8e3:	vaddsd (%rax,%rcx,8),%xmm0,%xmm0
  7eb8e8:	movzwl (%r12),%ecx
  7eb8ed:	vmovsd %xmm0,(%rax,%rcx,8)
  7eb8f2:	mov    0x28(%rsp),%rax
  7eb8f7:	lea    0x6(%rax),%rcx
  7eb8fb:	add    $0x8,%rax
  7eb8ff:	mov    %rax,%r12
  7eb902:	movzwl (%rcx),%eax
  7eb905:	mov    %r12,0x28(%rsp)
  7eb90a:	mov    %eax,%r13d
  7eb90d:	jmp    *0x0(%rbp,%r13,8)
  7eb912:	mov    0x30(%rsp),%rax
  7eb917:	movzwl 0x2(%r12),%ecx
  7eb91d:	vmovsd (%rax,%rcx,8),%xmm0
  7eb922:	movzwl 0x4(%r12),%ecx
  7eb928:	vsubsd (%rax,%rcx,8),%xmm0,%xmm0
  7eb92d:	movzwl (%r12),%ecx
  7eb932:	vmovsd %xmm0,(%rax,%rcx,8)
  7eb937:	mov    0x28(%rsp),%rax
  7eb93c:	lea    0x6(%rax),%rcx
  7eb940:	add    $0x8,%rax
  7eb944:	mov    %rax,%r12
  7eb947:	movzwl (%rcx),%eax
  7eb94a:	mov    %r12,0x28(%rsp)
  7eb94f:	mov    %eax,%r13d
  7eb952:	jmp    *0x0(%rbp,%r13,8)
  7eb957:	mov    0x30(%rsp),%rax
  7eb95c:	movzwl 0x2(%r12),%ecx
  7eb962:	vmovsd (%rax,%rcx,8),%xmm0
  7eb967:	movzwl 0x4(%r12),%ecx
  7eb96d:	vmulsd (%rax,%rcx,8),%xmm0,%xmm0
  7eb972:	movzwl (%r12),%ecx
  7eb977:	vmovsd %xmm0,(%rax,%rcx,8)
  7eb97c:	mov    0x28(%rsp),%rax
  7eb981:	lea    0x6(%rax),%rcx
  7eb985:	add    $0x8,%rax
  7eb989:	mov    %rax,%r12
  7eb98c:	movzwl (%rcx),%eax
  7eb98f:	mov    %r12,0x28(%rsp)
  7eb994:	mov    %eax,%r13d
  7eb997:	jmp    *0x0(%rbp,%r13,8)
  7eb99c:	mov    0x30(%rsp),%rax
  7eb9a1:	movzwl 0x2(%r12),%ecx
  7eb9a7:	vmovsd (%rax,%rcx,8),%xmm0
  7eb9ac:	movzwl 0x4(%r12),%ecx
  7eb9b2:	vdivsd (%rax,%rcx,8),%xmm0,%xmm0
  7eb9b7:	movzwl (%r12),%ecx
  7eb9bc:	vmovsd %xmm0,(%rax,%rcx,8)
  7eb9c1:	mov    0x28(%rsp),%rax
  7eb9c6:	lea    0x6(%rax),%rcx
  7eb9ca:	add    $0x8,%rax
  7eb9ce:	mov    %rax,%r12
  7eb9d1:	movzwl (%rcx),%eax
  7eb9d4:	mov    %r12,0x28(%rsp)
  7eb9d9:	mov    %eax,%r13d
  7eb9dc:	jmp    *0x0(%rbp,%r13,8)
  7eb9e1:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7eb9f0:	mov    0x30(%rsp),%rax
  7eb9f5:	movzwl 0x2(%r12),%ecx
  7eb9fb:	vmovsd (%rax,%rcx,8),%xmm0
  7eba00:	movzwl 0x4(%r12),%ecx
  7eba06:	vmovsd (%rax,%rcx,8),%xmm1
  7eba0b:	vdivsd %xmm1,%xmm0,%xmm2
  7eba0f:	vroundsd $0x9,%xmm2,%xmm2,%xmm2
  7eba15:	vfnmadd213sd %xmm0,%xmm1,%xmm2
  7eba1a:	vxorpd %xmm3,%xmm3,%xmm3
  7eba1e:	vcmpeqsd %xmm3,%xmm1,%xmm1
  7eba23:	vblendvpd %xmm1,%xmm0,%xmm2,%xmm0
  7eba29:	movzwl (%r12),%ecx
  7eba2e:	vmovlpd %xmm0,(%rax,%rcx,8)
  7eba33:	mov    0x28(%rsp),%rax
  7eba38:	lea    0x6(%rax),%rcx
  7eba3c:	add    $0x8,%rax
  7eba40:	mov    %rax,%r12
  7eba43:	movzwl (%rcx),%eax
  7eba46:	mov    %r12,0x28(%rsp)
  7eba4b:	mov    %eax,%r13d
  7eba4e:	jmp    *0x0(%rbp,%r13,8)
  7eba53:	mov    0x30(%rsp),%rax
  7eba58:	movzwl 0x2(%r12),%ecx
  7eba5e:	movabs $0x8000000000000000,%rdx
  7eba68:	xor    (%rax,%rcx,8),%rdx
  7eba6c:	movzwl (%r12),%ecx
  7eba71:	mov    %rdx,(%rax,%rcx,8)
  7eba75:	mov    0x28(%rsp),%rax
  7eba7a:	lea    0x4(%rax),%rcx
  7eba7e:	add    $0x6,%rax
  7eba82:	mov    %rax,%r12
  7eba85:	movzwl (%rcx),%eax
  7eba88:	mov    %r12,0x28(%rsp)
  7eba8d:	mov    %eax,%r13d
  7eba90:	jmp    *0x0(%rbp,%r13,8)
  7eba95:	mov    0x30(%rsp),%rax
  7eba9a:	movzwl 0x2(%r12),%ecx
  7ebaa0:	mov    $0x3f,%dl
  7ebaa2:	bzhi   %rdx,(%rax,%rcx,8),%rcx
  7ebaa8:	movzwl (%r12),%edx
  7ebaad:	mov    %rcx,(%rax,%rdx,8)
  7ebab1:	mov    0x28(%rsp),%rax
  7ebab6:	lea    0x4(%rax),%rcx
  7ebaba:	add    $0x6,%rax
  7ebabe:	mov    %rax,%r12
  7ebac1:	movzwl (%rcx),%eax
  7ebac4:	mov    %r12,0x28(%rsp)
  7ebac9:	mov    %eax,%r13d
  7ebacc:	jmp    *0x0(%rbp,%r13,8)
  7ebad1:	mov    0x30(%rsp),%rbx
  7ebad6:	movzwl 0x2(%r12),%eax
  7ebadc:	vmovsd (%rbx,%rax,8),%xmm0
  7ebae1:	movzwl 0x4(%r12),%eax
  7ebae7:	vmovsd (%rbx,%rax,8),%xmm1
  7ebaec:	vzeroupper
  7ebaef:	call   9cfc00 <pow@plt>
  7ebaf4:	movzwl (%r12),%eax
  7ebaf9:	vmovsd %xmm0,(%rbx,%rax,8)
  7ebafe:	mov    0x28(%rsp),%rax
  7ebb03:	lea    0x6(%rax),%rcx
  7ebb07:	add    $0x8,%rax
  7ebb0b:	mov    %rax,%r12
  7ebb0e:	movzwl (%rcx),%eax
  7ebb11:	mov    %r12,0x28(%rsp)
  7ebb16:	mov    %eax,%r13d
  7ebb19:	jmp    *0x0(%rbp,%r13,8)
  7ebb1e:	mov    0x30(%rsp),%rax
  7ebb23:	movzwl 0x2(%r12),%ecx
  7ebb29:	vmovsd (%rax,%rcx,8),%xmm0
  7ebb2e:	vroundsd $0xa,%xmm0,%xmm0,%xmm0
  7ebb34:	movzwl (%r12),%ecx
  7ebb39:	vmovsd %xmm0,(%rax,%rcx,8)
  7ebb3e:	mov    0x28(%rsp),%rax
  7ebb43:	lea    0x4(%rax),%rcx
  7ebb47:	add    $0x6,%rax
  7ebb4b:	mov    %rax,%r12
  7ebb4e:	movzwl (%rcx),%eax
  7ebb51:	mov    %r12,0x28(%rsp)
  7ebb56:	mov    %eax,%r13d
  7ebb59:	jmp    *0x0(%rbp,%r13,8)
  7ebb5e:	mov    0x30(%rsp),%rax
  7ebb63:	movzwl 0x2(%r12),%ecx
  7ebb69:	vmovsd (%rax,%rcx,8),%xmm0
  7ebb6e:	vroundsd $0x9,%xmm0,%xmm0,%xmm0
  7ebb74:	movzwl (%r12),%ecx
  7ebb79:	vmovsd %xmm0,(%rax,%rcx,8)
  7ebb7e:	mov    0x28(%rsp),%rax
  7ebb83:	lea    0x4(%rax),%rcx
  7ebb87:	add    $0x6,%rax
  7ebb8b:	mov    %rax,%r12
  7ebb8e:	movzwl (%rcx),%eax
  7ebb91:	mov    %r12,0x28(%rsp)
  7ebb96:	mov    %eax,%r13d
  7ebb99:	jmp    *0x0(%rbp,%r13,8)
  7ebb9e:	mov    0x30(%rsp),%rbx
  7ebba3:	movzwl 0x2(%r12),%eax
  7ebba9:	vmovsd (%rbx,%rax,8),%xmm0
  7ebbae:	vzeroupper
  7ebbb1:	call   7a9780 <uv_exepath@@Base+0x2630>
  7ebbb6:	movzwl (%r12),%eax
  7ebbbb:	vmovsd %xmm0,(%rbx,%rax,8)
  7ebbc0:	mov    0x28(%rsp),%rax
  7ebbc5:	lea    0x4(%rax),%rcx
  7ebbc9:	add    $0x6,%rax
  7ebbcd:	mov    %rax,%r12
  7ebbd0:	movzwl (%rcx),%eax
  7ebbd3:	mov    %r12,0x28(%rsp)
  7ebbd8:	mov    %eax,%r13d
  7ebbdb:	jmp    *0x0(%rbp,%r13,8)
  7ebbe0:	mov    0x30(%rsp),%rbx
  7ebbe5:	movzwl 0x2(%r12),%eax
  7ebbeb:	vmovsd (%rbx,%rax,8),%xmm0
  7ebbf0:	vzeroupper
  7ebbf3:	call   9cfc10 <asin@plt>
  7ebbf8:	movzwl (%r12),%eax
  7ebbfd:	vmovsd %xmm0,(%rbx,%rax,8)
  7ebc02:	mov    0x28(%rsp),%rax
  7ebc07:	lea    0x4(%rax),%rcx
  7ebc0b:	add    $0x6,%rax
  7ebc0f:	mov    %rax,%r12
  7ebc12:	movzwl (%rcx),%eax
  7ebc15:	mov    %r12,0x28(%rsp)
  7ebc1a:	mov    %eax,%r13d
  7ebc1d:	jmp    *0x0(%rbp,%r13,8)
  7ebc22:	mov    0x30(%rsp),%rbx
  7ebc27:	movzwl 0x2(%r12),%eax
  7ebc2d:	vmovsd (%rbx,%rax,8),%xmm0
  7ebc32:	vzeroupper
  7ebc35:	call   7a9f90 <uv_exepath@@Base+0x2e40>
  7ebc3a:	movzwl (%r12),%eax
  7ebc3f:	vmovsd %xmm0,(%rbx,%rax,8)
  7ebc44:	mov    0x28(%rsp),%rax
  7ebc49:	lea    0x4(%rax),%rcx
  7ebc4d:	add    $0x6,%rax
  7ebc51:	mov    %rax,%r12
  7ebc54:	movzwl (%rcx),%eax
  7ebc57:	mov    %r12,0x28(%rsp)
  7ebc5c:	mov    %eax,%r13d
  7ebc5f:	jmp    *0x0(%rbp,%r13,8)
  7ebc64:	mov    0x30(%rsp),%rbx
  7ebc69:	movzwl 0x2(%r12),%eax
  7ebc6f:	vmovsd (%rbx,%rax,8),%xmm0
  7ebc74:	vzeroupper
  7ebc77:	call   9cfc20 <acos@plt>
  7ebc7c:	movzwl (%r12),%eax
  7ebc81:	vmovsd %xmm0,(%rbx,%rax,8)
  7ebc86:	mov    0x28(%rsp),%rax
  7ebc8b:	lea    0x4(%rax),%rcx
  7ebc8f:	add    $0x6,%rax
  7ebc93:	mov    %rax,%r12
  7ebc96:	movzwl (%rcx),%eax
  7ebc99:	mov    %r12,0x28(%rsp)
  7ebc9e:	mov    %eax,%r13d
  7ebca1:	jmp    *0x0(%rbp,%r13,8)
  7ebca6:	mov    0x30(%rsp),%rbx
  7ebcab:	movzwl 0x2(%r12),%eax
  7ebcb1:	vmovsd (%rbx,%rax,8),%xmm0
  7ebcb6:	vzeroupper
  7ebcb9:	call   7a8d40 <uv_exepath@@Base+0x1bf0>
  7ebcbe:	movzwl (%r12),%eax
  7ebcc3:	vmovsd %xmm0,(%rbx,%rax,8)
  7ebcc8:	mov    0x28(%rsp),%rax
  7ebccd:	lea    0x4(%rax),%rcx
  7ebcd1:	add    $0x6,%rax
  7ebcd5:	mov    %rax,%r12
  7ebcd8:	movzwl (%rcx),%eax
  7ebcdb:	mov    %r12,0x28(%rsp)
  7ebce0:	mov    %eax,%r13d
  7ebce3:	jmp    *0x0(%rbp,%r13,8)
  7ebce8:	mov    0x30(%rsp),%rbx
  7ebced:	movzwl 0x2(%r12),%eax
  7ebcf3:	vmovsd (%rbx,%rax,8),%xmm0
  7ebcf8:	vzeroupper
  7ebcfb:	call   9cfc30 <atan@plt>
  7ebd00:	movzwl (%r12),%eax
  7ebd05:	vmovsd %xmm0,(%rbx,%rax,8)
  7ebd0a:	mov    0x28(%rsp),%rax
  7ebd0f:	lea    0x4(%rax),%rcx
  7ebd13:	add    $0x6,%rax
  7ebd17:	mov    %rax,%r12
  7ebd1a:	movzwl (%rcx),%eax
  7ebd1d:	mov    %r12,0x28(%rsp)
  7ebd22:	mov    %eax,%r13d
  7ebd25:	jmp    *0x0(%rbp,%r13,8)
  7ebd2a:	mov    0x30(%rsp),%rbx
  7ebd2f:	movzwl 0x2(%r12),%eax
  7ebd35:	vmovsd (%rbx,%rax,8),%xmm0
  7ebd3a:	movzwl 0x4(%r12),%eax
  7ebd40:	vmovsd (%rbx,%rax,8),%xmm1
  7ebd45:	vzeroupper
  7ebd48:	call   9cfc40 <atan2@plt>
  7ebd4d:	movzwl (%r12),%eax
  7ebd52:	vmovsd %xmm0,(%rbx,%rax,8)
  7ebd57:	mov    0x28(%rsp),%rax
  7ebd5c:	lea    0x6(%rax),%rcx
  7ebd60:	add    $0x8,%rax
  7ebd64:	mov    %rax,%r12
  7ebd67:	movzwl (%rcx),%eax
  7ebd6a:	mov    %r12,0x28(%rsp)
  7ebd6f:	mov    %eax,%r13d
  7ebd72:	jmp    *0x0(%rbp,%r13,8)
  7ebd77:	mov    0x30(%rsp),%rbx
  7ebd7c:	movzwl 0x2(%r12),%eax
  7ebd82:	vmovsd (%rbx,%rax,8),%xmm0
  7ebd87:	vzeroupper
  7ebd8a:	call   9cfc50 <sinh@plt>
  7ebd8f:	movzwl (%r12),%eax
  7ebd94:	vmovsd %xmm0,(%rbx,%rax,8)
  7ebd99:	mov    0x28(%rsp),%rax
  7ebd9e:	lea    0x4(%rax),%rcx
  7ebda2:	add    $0x6,%rax
  7ebda6:	mov    %rax,%r12
  7ebda9:	movzwl (%rcx),%eax
  7ebdac:	mov    %r12,0x28(%rsp)
  7ebdb1:	mov    %eax,%r13d
  7ebdb4:	jmp    *0x0(%rbp,%r13,8)
  7ebdb9:	mov    0x30(%rsp),%rbx
  7ebdbe:	movzwl 0x2(%r12),%eax
  7ebdc4:	vmovsd (%rbx,%rax,8),%xmm0
  7ebdc9:	vzeroupper
  7ebdcc:	call   9cfc60 <cosh@plt>
  7ebdd1:	movzwl (%r12),%eax
  7ebdd6:	vmovsd %xmm0,(%rbx,%rax,8)
  7ebddb:	mov    0x28(%rsp),%rax
  7ebde0:	lea    0x4(%rax),%rcx
  7ebde4:	add    $0x6,%rax
  7ebde8:	mov    %rax,%r12
  7ebdeb:	movzwl (%rcx),%eax
  7ebdee:	mov    %r12,0x28(%rsp)
  7ebdf3:	mov    %eax,%r13d
  7ebdf6:	jmp    *0x0(%rbp,%r13,8)
  7ebdfb:	mov    0x30(%rsp),%rbx
  7ebe00:	movzwl 0x2(%r12),%eax
  7ebe06:	vmovsd (%rbx,%rax,8),%xmm0
  7ebe0b:	vzeroupper
  7ebe0e:	call   9cfc70 <tanh@plt>
  7ebe13:	movzwl (%r12),%eax
  7ebe18:	vmovsd %xmm0,(%rbx,%rax,8)
  7ebe1d:	mov    0x28(%rsp),%rax
  7ebe22:	lea    0x4(%rax),%rcx
  7ebe26:	add    $0x6,%rax
  7ebe2a:	mov    %rax,%r12
  7ebe2d:	movzwl (%rcx),%eax
  7ebe30:	mov    %r12,0x28(%rsp)
  7ebe35:	mov    %eax,%r13d
  7ebe38:	jmp    *0x0(%rbp,%r13,8)
  7ebe3d:	mov    0x30(%rsp),%rbx
  7ebe42:	movzwl 0x2(%r12),%eax
  7ebe48:	vmovsd (%rbx,%rax,8),%xmm0
  7ebe4d:	vxorpd %xmm1,%xmm1,%xmm1
  7ebe51:	vucomisd %xmm1,%xmm0
  7ebe55:	jb     7ebe85 <MVM_interp_run@@Base+0x2225>
  7ebe57:	vsqrtsd %xmm0,%xmm0,%xmm0
  7ebe5b:	movzwl (%r12),%eax
  7ebe60:	vmovsd %xmm0,(%rbx,%rax,8)
  7ebe65:	mov    0x28(%rsp),%rax
  7ebe6a:	lea    0x4(%rax),%rcx
  7ebe6e:	add    $0x6,%rax
  7ebe72:	mov    %rax,%r12
  7ebe75:	movzwl (%rcx),%eax
  7ebe78:	mov    %r12,0x28(%rsp)
  7ebe7d:	mov    %eax,%r13d
  7ebe80:	jmp    *0x0(%rbp,%r13,8)
  7ebe85:	vzeroupper
  7ebe88:	call   7a95d0 <uv_exepath@@Base+0x2480>
  7ebe8d:	movzwl (%r12),%eax
  7ebe92:	vmovsd %xmm0,(%rbx,%rax,8)
  7ebe97:	mov    0x28(%rsp),%rax
  7ebe9c:	lea    0x4(%rax),%rcx
  7ebea0:	add    $0x6,%rax
  7ebea4:	mov    %rax,%r12
  7ebea7:	movzwl (%rcx),%eax
  7ebeaa:	mov    %r12,0x28(%rsp)
  7ebeaf:	mov    %eax,%r13d
  7ebeb2:	jmp    *0x0(%rbp,%r13,8)
  7ebeb7:	mov    0x30(%rsp),%rbx
  7ebebc:	movzwl 0x2(%r12),%eax
  7ebec2:	vmovsd (%rbx,%rax,8),%xmm0
  7ebec7:	vzeroupper
  7ebeca:	call   7a9a50 <uv_exepath@@Base+0x2900>
  7ebecf:	movzwl (%r12),%eax
  7ebed4:	vmovsd %xmm0,(%rbx,%rax,8)
  7ebed9:	mov    0x28(%rsp),%rax
  7ebede:	lea    0x4(%rax),%rcx
  7ebee2:	add    $0x6,%rax
  7ebee6:	mov    %rax,%r12
  7ebee9:	movzwl (%rcx),%eax
  7ebeec:	mov    %r12,0x28(%rsp)
  7ebef1:	mov    %eax,%r13d
  7ebef4:	jmp    *0x0(%rbp,%r13,8)
  7ebef9:	mov    0x30(%rsp),%rbx
  7ebefe:	movzwl 0x2(%r12),%eax
  7ebf04:	vmovsd (%rbx,%rax,8),%xmm0
  7ebf09:	vzeroupper
  7ebf0c:	call   7a9e20 <uv_exepath@@Base+0x2cd0>
  7ebf11:	movzwl (%r12),%eax
  7ebf16:	vmovsd %xmm0,(%rbx,%rax,8)
  7ebf1b:	mov    0x28(%rsp),%rax
  7ebf20:	lea    0x4(%rax),%rcx
  7ebf24:	add    $0x6,%rax
  7ebf28:	mov    %rax,%r12
  7ebf2b:	movzwl (%rcx),%eax
  7ebf2e:	mov    %r12,0x28(%rsp)
  7ebf33:	mov    %eax,%r13d
  7ebf36:	jmp    *0x0(%rbp,%r13,8)
  7ebf3b:	mov    0x30(%rsp),%rax
  7ebf40:	movzwl 0x2(%r12),%ecx
  7ebf46:	vxorps %xmm15,%xmm15,%xmm15
  7ebf4b:	vcvtsi2sdq (%rax,%rcx,8),%xmm15,%xmm0
  7ebf51:	movzwl (%r12),%ecx
  7ebf56:	vmovsd %xmm0,(%rax,%rcx,8)
  7ebf5b:	mov    0x28(%rsp),%rax
  7ebf60:	lea    0x4(%rax),%rcx
  7ebf64:	add    $0x6,%rax
  7ebf68:	mov    %rax,%r12
  7ebf6b:	movzwl (%rcx),%eax
  7ebf6e:	mov    %r12,0x28(%rsp)
  7ebf73:	mov    %eax,%r13d
  7ebf76:	jmp    *0x0(%rbp,%r13,8)
  7ebf7b:	mov    0x30(%rsp),%rax
  7ebf80:	movzwl 0x2(%r12),%ecx
  7ebf86:	vcvttsd2si (%rax,%rcx,8),%rcx
  7ebf8c:	movzwl (%r12),%edx
  7ebf91:	mov    %rcx,(%rax,%rdx,8)
  7ebf95:	mov    0x28(%rsp),%rax
  7ebf9a:	lea    0x4(%rax),%rcx
  7ebf9e:	add    $0x6,%rax
  7ebfa2:	mov    %rax,%r12
  7ebfa5:	movzwl (%rcx),%eax
  7ebfa8:	mov    %r12,0x28(%rsp)
  7ebfad:	mov    %eax,%r13d
  7ebfb0:	jmp    *0x0(%rbp,%r13,8)
  7ebfb5:	mov    0x30(%rsp),%rax
  7ebfba:	movzwl 0x2(%r12),%ecx
  7ebfc0:	mov    (%rax,%rcx,8),%rsi
  7ebfc4:	mov    %r15,%rdi
  7ebfc7:	vzeroupper
  7ebfca:	call   9cfc80 <MVM_coerce_i_s@plt>
  7ebfcf:	jmp    7ea992 <MVM_interp_run@@Base+0xd32>
  7ebfd4:	mov    0x30(%rsp),%rax
  7ebfd9:	movzwl 0x2(%r12),%ecx
  7ebfdf:	vmovsd (%rax,%rcx,8),%xmm0
  7ebfe4:	mov    %r15,%rdi
  7ebfe7:	vzeroupper
  7ebfea:	call   9cfc90 <MVM_coerce_n_s@plt>
  7ebfef:	jmp    7ea992 <MVM_interp_run@@Base+0xd32>
  7ebff4:	mov    0x30(%rsp),%rax
  7ebff9:	movzwl 0x2(%r12),%ecx
  7ebfff:	mov    (%rax,%rcx,8),%rsi
  7ec003:	mov    %r15,%rdi
  7ec006:	vzeroupper
  7ec009:	call   9cfca0 <MVM_coerce_s_i@plt>
  7ec00e:	jmp    7ea992 <MVM_interp_run@@Base+0xd32>
  7ec013:	mov    0x30(%rsp),%rax
  7ec018:	movzwl 0x2(%r12),%ecx
  7ec01e:	mov    (%rax,%rcx,8),%rsi
  7ec022:	mov    %r15,%rdi
  7ec025:	vzeroupper
  7ec028:	call   9cfcb0 <MVM_coerce_s_u@plt>
  7ec02d:	jmp    7f6e8f <MVM_interp_run@@Base+0xd22f>
  7ec032:	mov    0x30(%rsp),%rax
  7ec037:	movzwl 0x2(%r12),%ecx
  7ec03d:	mov    (%rax,%rcx,8),%rsi
  7ec041:	mov    %r15,%rdi
  7ec044:	vzeroupper
  7ec047:	call   9cfcc0 <MVM_coerce_s_n@plt>
  7ec04c:	mov    0x30(%rsp),%rax
  7ec051:	mov    0x28(%rsp),%rcx
  7ec056:	movzwl (%rcx),%ecx
  7ec059:	vmovsd %xmm0,(%rax,%rcx,8)
  7ec05e:	mov    0x28(%rsp),%rax
  7ec063:	lea    0x4(%rax),%rcx
  7ec067:	add    $0x6,%rax
  7ec06b:	mov    %rax,%r12
  7ec06e:	movzwl (%rcx),%eax
  7ec071:	mov    %r12,0x28(%rsp)
  7ec076:	mov    %eax,%r13d
  7ec079:	jmp    *0x0(%rbp,%r13,8)
  7ec07e:	lea    -0x596de9(%rip),%rsi        # 25529c <MVM_running_threads_context@@Base+0x215274>
  7ec085:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7ec08a:	mov    0x1a8(%r15),%rdx
  7ec091:	movzwl (%r12),%ecx
  7ec096:	movzwl 0x2(%r12),%eax
  7ec09c:	mov    0x40(%rdx),%rdx
  7ec0a0:	movzwl 0xc(%rdx),%edx
  7ec0a4:	cmp    %cx,%dx
  7ec0a7:	jb     7ec0c7 <MVM_interp_run@@Base+0x2467>
  7ec0a9:	cmp    %ax,%dx
  7ec0ac:	ja     7ec0c7 <MVM_interp_run@@Base+0x2467>
  7ec0ae:	lea    0x4(%r12),%rax
  7ec0b3:	add    $0x6,%r12
  7ec0b7:	movzwl (%rax),%eax
  7ec0ba:	mov    %r12,0x28(%rsp)
  7ec0bf:	mov    %eax,%r13d
  7ec0c2:	jmp    *0x0(%rbp,%r13,8)
  7ec0c7:	movzwl %dx,%r9d
  7ec0cb:	cmp    %ax,%dx
  7ec0ce:	lea    -0x5abc3b(%rip),%rdi        # 24049a <MVM_running_threads_context@@Base+0x200472>
  7ec0d5:	lea    -0x5aacb9(%rip),%rdx        # 241423 <MVM_running_threads_context@@Base+0x2013fb>
  7ec0dc:	cmova  %rdi,%rdx
  7ec0e0:	cmp    %ax,%cx
  7ec0e3:	jne    7ec110 <MVM_interp_run@@Base+0x24b0>
  7ec0e5:	cmp    $0x1,%ecx
  7ec0e8:	lea    -0x4169a0(%rip),%rax        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7ec0ef:	lea    -0x59ecb5(%rip),%r8        # 24d441 <MVM_running_threads_context@@Base+0x20d419>
  7ec0f6:	cmove  %rax,%r8
  7ec0fa:	lea    -0x58648f(%rip),%rsi        # 265c72 <MVM_running_threads_context@@Base+0x225c4a>
  7ec101:	xor    %eax,%eax
  7ec103:	mov    0x40(%rsp),%rdi
  7ec108:	vzeroupper
  7ec10b:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7ec110:	movzwl %ax,%r10d
  7ec114:	cmp    $0xffff,%r10d
  7ec11b:	jne    7ec136 <MVM_interp_run@@Base+0x24d6>
  7ec11d:	lea    -0x5865c4(%rip),%rsi        # 265b60 <MVM_running_threads_context@@Base+0x225b38>
  7ec124:	xor    %eax,%eax
  7ec126:	mov    0x40(%rsp),%rdi
  7ec12b:	mov    %r9d,%r8d
  7ec12e:	vzeroupper
  7ec131:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7ec136:	mov    %ecx,%eax
  7ec138:	inc    %eax
  7ec13a:	cmp    %r10d,%eax
  7ec13d:	lea    -0x59e08f(%rip),%rax        # 24e0b5 <MVM_running_threads_context@@Base+0x20e08d>
  7ec144:	lea    -0x59af7b(%rip),%r8        # 2511d0 <MVM_running_threads_context@@Base+0x2111a8>
  7ec14b:	cmove  %rax,%r8
  7ec14f:	mov    %rsp,%rax
  7ec152:	mov    %r9d,(%rax)
  7ec155:	lea    -0x586528(%rip),%rsi        # 265c34 <MVM_running_threads_context@@Base+0x225c0c>
  7ec15c:	xor    %eax,%eax
  7ec15e:	mov    0x40(%rsp),%rdi
  7ec163:	mov    %r10d,%r9d
  7ec166:	vzeroupper
  7ec169:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7ec16e:	mov    0x1a8(%r15),%rsi
  7ec175:	add    $0x40,%rsi
  7ec179:	movzwl 0x2(%r12),%edx
  7ec17f:	mov    %r15,%rdi
  7ec182:	vzeroupper
  7ec185:	call   9cf710 <MVM_args_get_required_pos_num@plt>
  7ec18a:	jmp    7f024f <MVM_interp_run@@Base+0x65ef>
  7ec18f:	mov    0x1a8(%r15),%rsi
  7ec196:	add    $0x40,%rsi
  7ec19a:	movzwl 0x2(%r12),%edx
  7ec1a0:	mov    %r15,%rdi
  7ec1a3:	vzeroupper
  7ec1a6:	call   9cf730 <MVM_args_get_required_pos_str@plt>
  7ec1ab:	jmp    7eef84 <MVM_interp_run@@Base+0x5324>
  7ec1b0:	movzwl 0x2(%r12),%edx
  7ec1b6:	mov    0x1a8(%r15),%rsi
  7ec1bd:	add    $0x40,%rsi
  7ec1c1:	mov    %r15,%rdi
  7ec1c4:	vzeroupper
  7ec1c7:	call   9cf6d0 <MVM_args_get_required_pos_obj@plt>
  7ec1cc:	jmp    7eef84 <MVM_interp_run@@Base+0x5324>
  7ec1d1:	mov    0x1a8(%r15),%rsi
  7ec1d8:	add    $0x40,%rsi
  7ec1dc:	movzwl 0x2(%r12),%edx
  7ec1e2:	mov    %r15,%rdi
  7ec1e5:	vzeroupper
  7ec1e8:	call   9cf700 <MVM_args_get_optional_pos_int@plt>
  7ec1ed:	test   $0xff00,%edx
  7ec1f3:	je     7ec227 <MVM_interp_run@@Base+0x25c7>
  7ec1f5:	mov    0x30(%rsp),%rcx
  7ec1fa:	mov    0x28(%rsp),%rdx
  7ec1ff:	movzwl (%rdx),%edx
  7ec202:	mov    %rax,(%rcx,%rdx,8)
  7ec206:	mov    0x28(%rsp),%rax
  7ec20b:	mov    0x4(%rax),%eax
  7ec20e:	add    0x48(%rsp),%rax
  7ec213:	lea    0x2(%rax),%r12
  7ec217:	movzwl (%rax),%eax
  7ec21a:	mov    %r12,0x28(%rsp)
  7ec21f:	mov    %eax,%r13d
  7ec222:	jmp    *0x0(%rbp,%r13,8)
  7ec227:	mov    0x28(%rsp),%rax
  7ec22c:	add    $0x8,%rax
  7ec230:	lea    0x2(%rax),%r12
  7ec234:	movzwl (%rax),%eax
  7ec237:	mov    %r12,0x28(%rsp)
  7ec23c:	mov    %eax,%r13d
  7ec23f:	jmp    *0x0(%rbp,%r13,8)
  7ec244:	mov    0x1a8(%r15),%rsi
  7ec24b:	add    $0x40,%rsi
  7ec24f:	movzwl 0x2(%r12),%edx
  7ec255:	mov    %r15,%rdi
  7ec258:	vzeroupper
  7ec25b:	call   9cf720 <MVM_args_get_optional_pos_num@plt>
  7ec260:	jmp    7ec1ed <MVM_interp_run@@Base+0x258d>
  7ec262:	mov    0x1a8(%r15),%rsi
  7ec269:	add    $0x40,%rsi
  7ec26d:	movzwl 0x2(%r12),%edx
  7ec273:	mov    %r15,%rdi
  7ec276:	vzeroupper
  7ec279:	call   9cf740 <MVM_args_get_optional_pos_str@plt>
  7ec27e:	jmp    7ec1ed <MVM_interp_run@@Base+0x258d>
  7ec283:	movzwl 0x2(%r12),%edx
  7ec289:	mov    0x1a8(%r15),%rsi
  7ec290:	add    $0x40,%rsi
  7ec294:	mov    %r15,%rdi
  7ec297:	vzeroupper
  7ec29a:	call   9cf6e0 <MVM_args_get_optional_pos_obj@plt>
  7ec29f:	jmp    7ec1ed <MVM_interp_run@@Base+0x258d>
  7ec2a4:	mov    0x1a8(%r15),%rbx
  7ec2ab:	mov    0x38(%rsp),%rsi
  7ec2b0:	mov    0x2(%r12),%eax
  7ec2b5:	mov    0x70(%rsi),%rcx
  7ec2b9:	mov    (%rcx,%rax,8),%rdx
  7ec2bd:	test   %rdx,%rdx
  7ec2c0:	jne    7ec2d2 <MVM_interp_run@@Base+0x2672>
  7ec2c2:	mov    %eax,%edx
  7ec2c4:	mov    %r15,%rdi
  7ec2c7:	vzeroupper
  7ec2ca:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7ec2cf:	mov    %rax,%rdx
  7ec2d2:	mov    %rbx,%rsi
  7ec2d5:	add    $0x40,%rsi
  7ec2d9:	mov    %r15,%rdi
  7ec2dc:	mov    $0x1,%ecx
  7ec2e1:	vzeroupper
  7ec2e4:	call   9cf780 <MVM_args_get_named_int@plt>
  7ec2e9:	jmp    7f0052 <MVM_interp_run@@Base+0x63f2>
  7ec2ee:	mov    0x1a8(%r15),%rbx
  7ec2f5:	mov    0x38(%rsp),%rsi
  7ec2fa:	mov    0x2(%r12),%eax
  7ec2ff:	mov    0x70(%rsi),%rcx
  7ec303:	mov    (%rcx,%rax,8),%rdx
  7ec307:	test   %rdx,%rdx
  7ec30a:	jne    7ec31c <MVM_interp_run@@Base+0x26bc>
  7ec30c:	mov    %eax,%edx
  7ec30e:	mov    %r15,%rdi
  7ec311:	vzeroupper
  7ec314:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7ec319:	mov    %rax,%rdx
  7ec31c:	mov    %rbx,%rsi
  7ec31f:	add    $0x40,%rsi
  7ec323:	mov    %r15,%rdi
  7ec326:	mov    $0x1,%ecx
  7ec32b:	vzeroupper
  7ec32e:	call   9cf790 <MVM_args_get_named_num@plt>
  7ec333:	jmp    7f0052 <MVM_interp_run@@Base+0x63f2>
  7ec338:	mov    0x1a8(%r15),%rbx
  7ec33f:	mov    0x38(%rsp),%rsi
  7ec344:	mov    0x2(%r12),%eax
  7ec349:	mov    0x70(%rsi),%rcx
  7ec34d:	mov    (%rcx,%rax,8),%rdx
  7ec351:	test   %rdx,%rdx
  7ec354:	jne    7ec366 <MVM_interp_run@@Base+0x2706>
  7ec356:	mov    %eax,%edx
  7ec358:	mov    %r15,%rdi
  7ec35b:	vzeroupper
  7ec35e:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7ec363:	mov    %rax,%rdx
  7ec366:	mov    %rbx,%rsi
  7ec369:	add    $0x40,%rsi
  7ec36d:	mov    %r15,%rdi
  7ec370:	mov    $0x1,%ecx
  7ec375:	vzeroupper
  7ec378:	call   9cf7a0 <MVM_args_get_named_str@plt>
  7ec37d:	jmp    7f0052 <MVM_interp_run@@Base+0x63f2>
  7ec382:	mov    0x1a8(%r15),%rbx
  7ec389:	mov    0x38(%rsp),%rsi
  7ec38e:	mov    0x2(%r12),%eax
  7ec393:	mov    0x70(%rsi),%rcx
  7ec397:	mov    (%rcx,%rax,8),%rdx
  7ec39b:	test   %rdx,%rdx
  7ec39e:	jne    7ec3b0 <MVM_interp_run@@Base+0x2750>
  7ec3a0:	mov    %eax,%edx
  7ec3a2:	mov    %r15,%rdi
  7ec3a5:	vzeroupper
  7ec3a8:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7ec3ad:	mov    %rax,%rdx
  7ec3b0:	mov    %rbx,%rsi
  7ec3b3:	add    $0x40,%rsi
  7ec3b7:	mov    %r15,%rdi
  7ec3ba:	mov    $0x1,%ecx
  7ec3bf:	vzeroupper
  7ec3c2:	call   9cf770 <MVM_args_get_named_obj@plt>
  7ec3c7:	jmp    7f0052 <MVM_interp_run@@Base+0x63f2>
  7ec3cc:	mov    0x1a8(%r15),%rbx
  7ec3d3:	mov    0x38(%rsp),%rsi
  7ec3d8:	mov    0x2(%r12),%eax
  7ec3dd:	mov    0x70(%rsi),%rcx
  7ec3e1:	mov    (%rcx,%rax,8),%rdx
  7ec3e5:	test   %rdx,%rdx
  7ec3e8:	jne    7ec3fa <MVM_interp_run@@Base+0x279a>
  7ec3ea:	mov    %eax,%edx
  7ec3ec:	mov    %r15,%rdi
  7ec3ef:	vzeroupper
  7ec3f2:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7ec3f7:	mov    %rax,%rdx
  7ec3fa:	mov    %rbx,%rsi
  7ec3fd:	add    $0x40,%rsi
  7ec401:	mov    %r15,%rdi
  7ec404:	xor    %ecx,%ecx
  7ec406:	vzeroupper
  7ec409:	call   9cf780 <MVM_args_get_named_int@plt>
  7ec40e:	test   $0xff00,%edx
  7ec414:	je     7ec448 <MVM_interp_run@@Base+0x27e8>
  7ec416:	mov    0x30(%rsp),%rcx
  7ec41b:	mov    0x28(%rsp),%rdx
  7ec420:	movzwl (%rdx),%edx
  7ec423:	mov    %rax,(%rcx,%rdx,8)
  7ec427:	mov    0x28(%rsp),%rax
  7ec42c:	mov    0x6(%rax),%eax
  7ec42f:	add    0x48(%rsp),%rax
  7ec434:	lea    0x2(%rax),%r12
  7ec438:	movzwl (%rax),%eax
  7ec43b:	mov    %r12,0x28(%rsp)
  7ec440:	mov    %eax,%r13d
  7ec443:	jmp    *0x0(%rbp,%r13,8)
  7ec448:	mov    0x28(%rsp),%rax
  7ec44d:	add    $0xa,%rax
  7ec451:	lea    0x2(%rax),%r12
  7ec455:	movzwl (%rax),%eax
  7ec458:	mov    %r12,0x28(%rsp)
  7ec45d:	mov    %eax,%r13d
  7ec460:	jmp    *0x0(%rbp,%r13,8)
  7ec465:	mov    0x1a8(%r15),%rbx
  7ec46c:	mov    0x38(%rsp),%rsi
  7ec471:	mov    0x2(%r12),%eax
  7ec476:	mov    0x70(%rsi),%rcx
  7ec47a:	mov    (%rcx,%rax,8),%rdx
  7ec47e:	test   %rdx,%rdx
  7ec481:	jne    7ec493 <MVM_interp_run@@Base+0x2833>
  7ec483:	mov    %eax,%edx
  7ec485:	mov    %r15,%rdi
  7ec488:	vzeroupper
  7ec48b:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7ec490:	mov    %rax,%rdx
  7ec493:	mov    %rbx,%rsi
  7ec496:	add    $0x40,%rsi
  7ec49a:	mov    %r15,%rdi
  7ec49d:	xor    %ecx,%ecx
  7ec49f:	vzeroupper
  7ec4a2:	call   9cf790 <MVM_args_get_named_num@plt>
  7ec4a7:	jmp    7ec40e <MVM_interp_run@@Base+0x27ae>
  7ec4ac:	mov    0x1a8(%r15),%rbx
  7ec4b3:	mov    0x38(%rsp),%rsi
  7ec4b8:	mov    0x2(%r12),%eax
  7ec4bd:	mov    0x70(%rsi),%rcx
  7ec4c1:	mov    (%rcx,%rax,8),%rdx
  7ec4c5:	test   %rdx,%rdx
  7ec4c8:	jne    7ec4da <MVM_interp_run@@Base+0x287a>
  7ec4ca:	mov    %eax,%edx
  7ec4cc:	mov    %r15,%rdi
  7ec4cf:	vzeroupper
  7ec4d2:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7ec4d7:	mov    %rax,%rdx
  7ec4da:	mov    %rbx,%rsi
  7ec4dd:	add    $0x40,%rsi
  7ec4e1:	mov    %r15,%rdi
  7ec4e4:	xor    %ecx,%ecx
  7ec4e6:	vzeroupper
  7ec4e9:	call   9cf7a0 <MVM_args_get_named_str@plt>
  7ec4ee:	jmp    7ec40e <MVM_interp_run@@Base+0x27ae>
  7ec4f3:	mov    0x1a8(%r15),%rbx
  7ec4fa:	mov    0x38(%rsp),%rsi
  7ec4ff:	mov    0x2(%r12),%eax
  7ec504:	mov    0x70(%rsi),%rcx
  7ec508:	mov    (%rcx,%rax,8),%rdx
  7ec50c:	test   %rdx,%rdx
  7ec50f:	jne    7ec521 <MVM_interp_run@@Base+0x28c1>
  7ec511:	mov    %eax,%edx
  7ec513:	mov    %r15,%rdi
  7ec516:	vzeroupper
  7ec519:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7ec51e:	mov    %rax,%rdx
  7ec521:	mov    %rbx,%rsi
  7ec524:	add    $0x40,%rsi
  7ec528:	mov    %r15,%rdi
  7ec52b:	xor    %ecx,%ecx
  7ec52d:	vzeroupper
  7ec530:	call   9cf770 <MVM_args_get_named_obj@plt>
  7ec535:	jmp    7ec40e <MVM_interp_run@@Base+0x27ae>
  7ec53a:	movzwl 0x2(%r12),%edx
  7ec540:	xor    %eax,%eax
  7ec542:	mov    %eax,%esi
  7ec544:	mov    %r15,%rdi
  7ec547:	vzeroupper
  7ec54a:	call   9cf890 <MVM_args_slurpy_positional@plt>
  7ec54f:	jmp    7eef84 <MVM_interp_run@@Base+0x5324>
  7ec554:	xor    %eax,%eax
  7ec556:	mov    %eax,%esi
  7ec558:	mov    %r15,%rdi
  7ec55b:	vzeroupper
  7ec55e:	call   9cf8a0 <MVM_args_slurpy_named@plt>
  7ec563:	mov    0x30(%rsp),%rcx
  7ec568:	mov    0x28(%rsp),%rdx
  7ec56d:	movzwl (%rdx),%edx
  7ec570:	mov    %rax,(%rcx,%rdx,8)
  7ec574:	mov    0x28(%rsp),%rax
  7ec579:	lea    0x2(%rax),%rcx
  7ec57d:	add    $0x4,%rax
  7ec581:	mov    %rax,%r12
  7ec584:	movzwl (%rcx),%eax
  7ec587:	mov    %r12,0x28(%rsp)
  7ec58c:	mov    %eax,%r13d
  7ec58f:	jmp    *0x0(%rbp,%r13,8)
  7ec594:	mov    0x38(%rsp),%rax
  7ec599:	mov    0x28(%rax),%rax
  7ec59d:	movzwl 0x2(%r12),%ecx
  7ec5a3:	mov    (%rax,%rcx,8),%rax
  7ec5a7:	mov    0x30(%rsp),%rcx
  7ec5ac:	movzwl (%r12),%edx
  7ec5b1:	jmp    7eef91 <MVM_interp_run@@Base+0x5331>
  7ec5b6:	mov    0x30(%rsp),%rax
  7ec5bb:	mov    0x1a8(%r15),%rcx
  7ec5c2:	test   %rcx,%rcx
  7ec5c5:	setne  %dl
  7ec5c8:	je     7ec66d <MVM_interp_run@@Base+0x2a0d>
  7ec5ce:	movzwl 0x2(%r12),%esi
  7ec5d4:	mov    (%rax,%rsi,8),%r8
  7ec5d8:	test   %r8,%r8
  7ec5db:	jle    7ec631 <MVM_interp_run@@Base+0x29d1>
  7ec5dd:	mov    %rcx,%rsi
  7ec5e0:	mov    0x28(%rsi),%rcx
  7ec5e4:	test   %rcx,%rcx
  7ec5e7:	setne  %dil
  7ec5eb:	je     7ec5fc <MVM_interp_run@@Base+0x299c>
  7ec5ed:	mov    %r8,%rdx
  7ec5f0:	dec    %r8
  7ec5f3:	mov    %rcx,%rsi
  7ec5f6:	cmp    $0x1,%rdx
  7ec5fa:	ja     7ec5e0 <MVM_interp_run@@Base+0x2980>
  7ec5fc:	test   %dil,%dil
  7ec5ff:	je     7ec638 <MVM_interp_run@@Base+0x29d8>
  7ec601:	add    $0x38,%rcx
  7ec605:	mov    (%rcx),%rcx
  7ec608:	movzwl (%r12),%edx
  7ec60d:	mov    %rcx,(%rax,%rdx,8)
  7ec611:	mov    0x28(%rsp),%rax
  7ec616:	lea    0x4(%rax),%rcx
  7ec61a:	add    $0x6,%rax
  7ec61e:	mov    %rax,%r12
  7ec621:	movzwl (%rcx),%eax
  7ec624:	mov    %r12,0x28(%rsp)
  7ec629:	mov    %eax,%r13d
  7ec62c:	jmp    *0x0(%rbp,%r13,8)
  7ec631:	mov    %edx,%edi
  7ec633:	test   %dil,%dil
  7ec636:	jne    7ec601 <MVM_interp_run@@Base+0x29a1>
  7ec638:	mov    $0x708,%ecx
  7ec63d:	add    0x10(%r15),%rcx
  7ec641:	mov    (%rcx),%rcx
  7ec644:	movzwl (%r12),%edx
  7ec649:	mov    %rcx,(%rax,%rdx,8)
  7ec64d:	mov    0x28(%rsp),%rax
  7ec652:	lea    0x4(%rax),%rcx
  7ec656:	add    $0x6,%rax
  7ec65a:	mov    %rax,%r12
  7ec65d:	movzwl (%rcx),%eax
  7ec660:	mov    %r12,0x28(%rsp)
  7ec665:	mov    %eax,%r13d
  7ec668:	jmp    *0x0(%rbp,%r13,8)
  7ec66d:	mov    %edx,%edi
  7ec66f:	test   %dil,%dil
  7ec672:	jne    7ec601 <MVM_interp_run@@Base+0x29a1>
  7ec674:	jmp    7ec638 <MVM_interp_run@@Base+0x29d8>
  7ec676:	cs nopw 0x0(%rax,%rax,1)
  7ec680:	mov    0x30(%rsp),%rax
  7ec685:	movzwl (%r12),%ecx
  7ec68a:	mov    (%rax,%rcx,8),%rsi
  7ec68e:	mov    %r15,%rdi
  7ec691:	vzeroupper
  7ec694:	call   9cfcd0 <MVM_frame_capturelex@plt>
  7ec699:	mov    0x28(%rsp),%rax
  7ec69e:	lea    0x2(%rax),%rcx
  7ec6a2:	add    $0x4,%rax
  7ec6a6:	mov    %rax,%r12
  7ec6a9:	movzwl (%rcx),%eax
  7ec6ac:	mov    %r12,0x28(%rsp)
  7ec6b1:	mov    %eax,%r13d
  7ec6b4:	jmp    *0x0(%rbp,%r13,8)
  7ec6b9:	mov    0x30(%rsp),%rax
  7ec6be:	movzwl 0x2(%r12),%ecx
  7ec6c4:	mov    (%rax,%rcx,8),%rsi
  7ec6c8:	mov    %r15,%rdi
  7ec6cb:	vzeroupper
  7ec6ce:	call   9cfce0 <MVM_frame_takeclosure@plt>
  7ec6d3:	jmp    7eef84 <MVM_interp_run@@Base+0x5324>
  7ec6d8:	mov    0x1d0(%r15),%rax
  7ec6df:	test   %rax,%rax
  7ec6e2:	je     7ec6ea <MVM_interp_run@@Base+0x2a8a>
  7ec6e4:	add    $0x18,%rax
  7ec6e8:	jmp    7ec6f3 <MVM_interp_run@@Base+0x2a93>
  7ec6ea:	mov    $0x708,%eax
  7ec6ef:	add    0x10(%r15),%rax
  7ec6f3:	mov    (%rax),%rax
  7ec6f6:	mov    0x30(%rsp),%rcx
  7ec6fb:	movzwl (%r12),%edx
  7ec700:	mov    %rax,(%rcx,%rdx,8)
  7ec704:	mov    0x28(%rsp),%rax
  7ec709:	lea    0x2(%rax),%rcx
  7ec70d:	add    $0x4,%rax
  7ec711:	mov    %rax,%r12
  7ec714:	movzwl (%rcx),%eax
  7ec717:	mov    %r12,0x28(%rsp)
  7ec71c:	mov    %eax,%r13d
  7ec71f:	jmp    *0x0(%rbp,%r13,8)
  7ec724:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ec730:	mov    0x30(%rsp),%rax
  7ec735:	movzwl (%r12),%ecx
  7ec73a:	mov    (%rax,%rcx,8),%r13
  7ec73e:	mov    0x10(%r13),%rcx
  7ec742:	mov    0x10(%rcx),%rdx
  7ec746:	testb  $0x1,0xc(%r13)
  7ec74b:	jne    7ec7b8 <MVM_interp_run@@Base+0x2b58>
  7ec74d:	cmpl   $0x15,0x1c8(%rdx)
  7ec754:	jne    7ec7b8 <MVM_interp_run@@Base+0x2b58>
  7ec756:	movzwl 0x2(%r12),%ecx
  7ec75c:	mov    (%rax,%rcx,8),%rbx
  7ec760:	test   %rbx,%rbx
  7ec763:	je     7ec79b <MVM_interp_run@@Base+0x2b3b>
  7ec765:	movzbl 0xd(%r13),%eax
  7ec76a:	mov    %eax,%ecx
  7ec76c:	and    $0x2,%cl
  7ec76f:	je     7ec79b <MVM_interp_run@@Base+0x2b3b>
  7ec771:	movzbl 0xd(%rbx),%ecx
  7ec775:	test   $0x2,%cl
  7ec778:	jne    7ec79b <MVM_interp_run@@Base+0x2b3b>
  7ec77a:	test   $0x4,%al
  7ec77c:	jne    7ec795 <MVM_interp_run@@Base+0x2b35>
  7ec77e:	mov    %r15,%rdi
  7ec781:	mov    %r13,%rsi
  7ec784:	vzeroupper
  7ec787:	call   7aaca0 <MVMP6str_get_str@@Base+0x6f0>
  7ec78c:	movzbl 0xd(%rbx),%ecx
  7ec790:	mov    0x28(%rsp),%r12
  7ec795:	or     $0x20,%cl
  7ec798:	mov    %cl,0xd(%rbx)
  7ec79b:	mov    %rbx,0x18(%r13)
  7ec79f:	lea    0x4(%r12),%rax
  7ec7a4:	add    $0x6,%r12
  7ec7a8:	movzwl (%rax),%eax
  7ec7ab:	mov    %r12,0x28(%rsp)
  7ec7b0:	mov    %eax,%r13d
  7ec7b3:	jmp    *0x0(%rbp,%r13,8)
  7ec7b8:	mov    0x1c0(%rdx),%rdx
  7ec7bf:	mov    0x98(%rcx),%rax
  7ec7c6:	test   %rax,%rax
  7ec7c9:	lea    -0x417081(%rip),%rcx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7ec7d0:	cmovne %rax,%rcx
  7ec7d4:	lea    -0x41ece8(%rip),%rsi        # 3cdaf3 <MVM_running_threads_context@@Base+0x38dacb>
  7ec7db:	jmp    7ea1ac <MVM_interp_run@@Base+0x54c>
  7ec7e0:	mov    0x30(%rsp),%rax
  7ec7e5:	movzwl (%r12),%ecx
  7ec7ea:	mov    (%rax,%rcx,8),%r13
  7ec7ee:	mov    0x10(%r13),%rcx
  7ec7f2:	mov    0x10(%rcx),%rdx
  7ec7f6:	testb  $0x1,0xc(%r13)
  7ec7fb:	jne    7ec868 <MVM_interp_run@@Base+0x2c08>
  7ec7fd:	cmpl   $0x15,0x1c8(%rdx)
  7ec804:	jne    7ec868 <MVM_interp_run@@Base+0x2c08>
  7ec806:	movzwl 0x2(%r12),%ecx
  7ec80c:	mov    (%rax,%rcx,8),%rbx
  7ec810:	test   %rbx,%rbx
  7ec813:	je     7ec84b <MVM_interp_run@@Base+0x2beb>
  7ec815:	movzbl 0xd(%r13),%eax
  7ec81a:	mov    %eax,%ecx
  7ec81c:	and    $0x2,%cl
  7ec81f:	je     7ec84b <MVM_interp_run@@Base+0x2beb>
  7ec821:	movzbl 0xd(%rbx),%ecx
  7ec825:	test   $0x2,%cl
  7ec828:	jne    7ec84b <MVM_interp_run@@Base+0x2beb>
  7ec82a:	test   $0x4,%al
  7ec82c:	jne    7ec845 <MVM_interp_run@@Base+0x2be5>
  7ec82e:	mov    %r15,%rdi
  7ec831:	mov    %r13,%rsi
  7ec834:	vzeroupper
  7ec837:	call   7aaca0 <MVMP6str_get_str@@Base+0x6f0>
  7ec83c:	movzbl 0xd(%rbx),%ecx
  7ec840:	mov    0x28(%rsp),%r12
  7ec845:	or     $0x20,%cl
  7ec848:	mov    %cl,0xd(%rbx)
  7ec84b:	mov    %rbx,0x20(%r13)
  7ec84f:	lea    0x4(%r12),%rax
  7ec854:	add    $0x6,%r12
  7ec858:	movzwl (%rax),%eax
  7ec85b:	mov    %r12,0x28(%rsp)
  7ec860:	mov    %eax,%r13d
  7ec863:	jmp    *0x0(%rbp,%r13,8)
  7ec868:	mov    0x1c0(%rdx),%rdx
  7ec86f:	mov    0x98(%rcx),%rax
  7ec876:	test   %rax,%rax
  7ec879:	lea    -0x417131(%rip),%rcx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7ec880:	cmovne %rax,%rcx
  7ec884:	lea    -0x41ed06(%rip),%rsi        # 3cdb85 <MVM_running_threads_context@@Base+0x38db5d>
  7ec88b:	jmp    7ea1ac <MVM_interp_run@@Base+0x54c>
  7ec890:	mov    0x30(%rsp),%rax
  7ec895:	movzwl (%r12),%ecx
  7ec89a:	mov    (%rax,%rcx,8),%rcx
  7ec89e:	mov    0x10(%rcx),%rsi
  7ec8a2:	mov    0x10(%rsi),%rdx
  7ec8a6:	testb  $0x1,0xc(%rcx)
  7ec8aa:	jne    7ec8da <MVM_interp_run@@Base+0x2c7a>
  7ec8ac:	cmpl   $0x15,0x1c8(%rdx)
  7ec8b3:	jne    7ec8da <MVM_interp_run@@Base+0x2c7a>
  7ec8b5:	movzwl 0x2(%r12),%edx
  7ec8bb:	mov    (%rax,%rdx,8),%eax
  7ec8be:	mov    %eax,0x28(%rcx)
  7ec8c1:	lea    0x4(%r12),%rax
  7ec8c6:	add    $0x6,%r12
  7ec8ca:	movzwl (%rax),%eax
  7ec8cd:	mov    %r12,0x28(%rsp)
  7ec8d2:	mov    %eax,%r13d
  7ec8d5:	jmp    *0x0(%rbp,%r13,8)
  7ec8da:	mov    0x1c0(%rdx),%rdx
  7ec8e1:	mov    0x98(%rsi),%rax
  7ec8e8:	test   %rax,%rax
  7ec8eb:	lea    -0x4171a3(%rip),%rcx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7ec8f2:	cmovne %rax,%rcx
  7ec8f6:	lea    -0x41ee68(%rip),%rsi        # 3cda95 <MVM_running_threads_context@@Base+0x38da6d>
  7ec8fd:	jmp    7ea1ac <MVM_interp_run@@Base+0x54c>
  7ec902:	mov    0x30(%rsp),%rax
  7ec907:	movzwl 0x2(%r12),%ecx
  7ec90d:	mov    (%rax,%rcx,8),%rcx
  7ec911:	mov    0x10(%rcx),%rsi
  7ec915:	mov    0x10(%rsi),%rdx
  7ec919:	testb  $0x1,0xc(%rcx)
  7ec91d:	jne    7ec955 <MVM_interp_run@@Base+0x2cf5>
  7ec91f:	cmpl   $0x15,0x1c8(%rdx)
  7ec926:	jne    7ec955 <MVM_interp_run@@Base+0x2cf5>
  7ec928:	mov    0x18(%rcx),%rcx
  7ec92c:	movzwl (%r12),%edx
  7ec931:	mov    %rcx,(%rax,%rdx,8)
  7ec935:	mov    0x28(%rsp),%rax
  7ec93a:	lea    0x4(%rax),%rcx
  7ec93e:	add    $0x6,%rax
  7ec942:	mov    %rax,%r12
  7ec945:	movzwl (%rcx),%eax
  7ec948:	mov    %r12,0x28(%rsp)
  7ec94d:	mov    %eax,%r13d
  7ec950:	jmp    *0x0(%rbp,%r13,8)
  7ec955:	mov    0x1c0(%rdx),%rdx
  7ec95c:	mov    0x98(%rsi),%rax
  7ec963:	test   %rax,%rax
  7ec966:	lea    -0x41721e(%rip),%rcx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7ec96d:	cmovne %rax,%rcx
  7ec971:	lea    -0x41eeb3(%rip),%rsi        # 3cdac5 <MVM_running_threads_context@@Base+0x38da9d>
  7ec978:	jmp    7ea1ac <MVM_interp_run@@Base+0x54c>
  7ec97d:	mov    0x30(%rsp),%rax
  7ec982:	movzwl 0x2(%r12),%ecx
  7ec988:	mov    (%rax,%rcx,8),%rcx
  7ec98c:	mov    0x10(%rcx),%rsi
  7ec990:	mov    0x10(%rsi),%rdx
  7ec994:	testb  $0x1,0xc(%rcx)
  7ec998:	jne    7ec9d9 <MVM_interp_run@@Base+0x2d79>
  7ec99a:	cmpl   $0x15,0x1c8(%rdx)
  7ec9a1:	jne    7ec9d9 <MVM_interp_run@@Base+0x2d79>
  7ec9a3:	mov    0x20(%rcx),%rcx
  7ec9a7:	test   %rcx,%rcx
  7ec9aa:	je     7ef015 <MVM_interp_run@@Base+0x53b5>
  7ec9b0:	movzwl (%r12),%edx
  7ec9b5:	mov    %rcx,(%rax,%rdx,8)
  7ec9b9:	mov    0x28(%rsp),%rax
  7ec9be:	lea    0x4(%rax),%rcx
  7ec9c2:	add    $0x6,%rax
  7ec9c6:	mov    %rax,%r12
  7ec9c9:	movzwl (%rcx),%eax
  7ec9cc:	mov    %r12,0x28(%rsp)
  7ec9d1:	mov    %eax,%r13d
  7ec9d4:	jmp    *0x0(%rbp,%r13,8)
  7ec9d9:	mov    0x1c0(%rdx),%rdx
  7ec9e0:	mov    0x98(%rsi),%rax
  7ec9e7:	test   %rax,%rax
  7ec9ea:	lea    -0x4172a2(%rip),%rcx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7ec9f1:	cmovne %rax,%rcx
  7ec9f5:	lea    -0x41eea5(%rip),%rsi        # 3cdb57 <MVM_running_threads_context@@Base+0x38db2f>
  7ec9fc:	jmp    7ea1ac <MVM_interp_run@@Base+0x54c>
  7eca01:	mov    0x30(%rsp),%rax
  7eca06:	movzwl 0x2(%r12),%ecx
  7eca0c:	mov    (%rax,%rcx,8),%rcx
  7eca10:	mov    0x10(%rcx),%rsi
  7eca14:	mov    0x10(%rsi),%rdx
  7eca18:	testb  $0x1,0xc(%rcx)
  7eca1c:	jne    7eca54 <MVM_interp_run@@Base+0x2df4>
  7eca1e:	cmpl   $0x15,0x1c8(%rdx)
  7eca25:	jne    7eca54 <MVM_interp_run@@Base+0x2df4>
  7eca27:	movslq 0x28(%rcx),%rcx
  7eca2b:	movzwl (%r12),%edx
  7eca30:	mov    %rcx,(%rax,%rdx,8)
  7eca34:	mov    0x28(%rsp),%rax
  7eca39:	lea    0x4(%rax),%rcx
  7eca3d:	add    $0x6,%rax
  7eca41:	mov    %rax,%r12
  7eca44:	movzwl (%rcx),%eax
  7eca47:	mov    %r12,0x28(%rsp)
  7eca4c:	mov    %eax,%r13d
  7eca4f:	jmp    *0x0(%rbp,%r13,8)
  7eca54:	mov    0x1c0(%rdx),%rdx
  7eca5b:	mov    0x98(%rsi),%rax
  7eca62:	test   %rax,%rax
  7eca65:	lea    -0x41731d(%rip),%rcx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7eca6c:	cmovne %rax,%rcx
  7eca70:	lea    -0x41f011(%rip),%rsi        # 3cda66 <MVM_running_threads_context@@Base+0x38da3e>
  7eca77:	jmp    7ea1ac <MVM_interp_run@@Base+0x54c>
  7eca7c:	nopl   0x0(%rax)
  7eca80:	mov    0x30(%rsp),%rax
  7eca85:	movzwl (%r12),%ecx
  7eca8a:	lea    (%rax,%rcx,8),%rcx
  7eca8e:	movzwl 0x2(%r12),%edx
  7eca94:	mov    (%rax,%rdx,8),%rdx
  7eca98:	add    $0x4,%r12
  7eca9c:	mov    %r12,0x28(%rsp)
  7ecaa1:	mov    %r15,%rdi
  7ecaa4:	xor    %esi,%esi
  7ecaa6:	vzeroupper
  7ecaa9:	call   9cfa00 <MVM_exception_throwobj@plt>
  7ecaae:	mov    0x28(%rsp),%rax
  7ecab3:	lea    0x2(%rax),%r12
  7ecab7:	movzwl (%rax),%eax
  7ecaba:	mov    %r12,0x28(%rsp)
  7ecabf:	mov    %eax,%r13d
  7ecac2:	jmp    *0x0(%rbp,%r13,8)
  7ecac7:	nopw   0x0(%rax,%rax,1)
  7ecad0:	mov    0x30(%rsp),%rax
  7ecad5:	movzwl (%r12),%ecx
  7ecada:	lea    (%rax,%rcx,8),%rcx
  7ecade:	movzwl 0x2(%r12),%edx
  7ecae4:	mov    (%rax,%rdx,8),%rdx
  7ecae8:	add    $0x4,%r12
  7ecaec:	mov    %r12,0x28(%rsp)
  7ecaf1:	mov    %r15,%rdi
  7ecaf4:	mov    $0x1,%esi
  7ecaf9:	vzeroupper
  7ecafc:	call   9cfa00 <MVM_exception_throwobj@plt>
  7ecb01:	mov    0x28(%rsp),%rax
  7ecb06:	lea    0x2(%rax),%r12
  7ecb0a:	movzwl (%rax),%eax
  7ecb0d:	mov    %r12,0x28(%rsp)
  7ecb12:	mov    %eax,%r13d
  7ecb15:	jmp    *0x0(%rbp,%r13,8)
  7ecb1a:	nopw   0x0(%rax,%rax,1)
  7ecb20:	mov    0x30(%rsp),%rax
  7ecb25:	movzwl (%r12),%ecx
  7ecb2a:	lea    (%rax,%rcx,8),%rcx
  7ecb2e:	movzwl 0x2(%r12),%edx
  7ecb34:	mov    (%rax,%rdx,8),%rdx
  7ecb38:	add    $0x4,%r12
  7ecb3c:	mov    %r12,0x28(%rsp)
  7ecb41:	mov    %r15,%rdi
  7ecb44:	mov    $0x2,%esi
  7ecb49:	vzeroupper
  7ecb4c:	call   9cfa00 <MVM_exception_throwobj@plt>
  7ecb51:	mov    0x28(%rsp),%rax
  7ecb56:	lea    0x2(%rax),%r12
  7ecb5a:	movzwl (%rax),%eax
  7ecb5d:	mov    %r12,0x28(%rsp)
  7ecb62:	mov    %eax,%r13d
  7ecb65:	jmp    *0x0(%rbp,%r13,8)
  7ecb6a:	mov    0x2(%r12),%ebp
  7ecb6f:	add    $0x4,%r12
  7ecb73:	mov    %r12,0x28(%rsp)
  7ecb78:	mov    0x1a8(%r15),%rdx
  7ecb7f:	xor    %eax,%eax
  7ecb81:	mov    %eax,%r9d
  7ecb84:	lea    0xa0(%rsp),%rdi
  7ecb8c:	mov    %r15,%rsi
  7ecb8f:	xor    %ecx,%ecx
  7ecb91:	mov    %ebp,%r8d
  7ecb94:	vzeroupper
  7ecb97:	call   7e7930 <MVM_dump_backtrace@@Base+0xd0>
  7ecb9c:	cmpq   $0x0,0xa0(%rsp)
  7ecba5:	je     7ecbee <MVM_interp_run@@Base+0x2f8e>
  7ecba7:	mov    %rsp,%rax
  7ecbaa:	vmovups 0xa0(%rsp),%ymm0
  7ecbb3:	vmovups %ymm0,(%rax)
  7ecbb7:	xor    %eax,%eax
  7ecbb9:	mov    %eax,%ecx
  7ecbbb:	mov    %r15,%rdi
  7ecbbe:	mov    %rcx,%rsi
  7ecbc1:	mov    %ebp,%edx
  7ecbc3:	mov    %rcx,%r8
  7ecbc6:	vzeroupper
  7ecbc9:	call   7e84c0 <MVM_dump_backtrace@@Base+0xc60>
  7ecbce:	mov    0x28(%rsp),%rax
  7ecbd3:	lea    0x2(%rax),%r12
  7ecbd7:	lea    0x1e7bb2(%rip),%rbp        # 9d4790 <MVM_zig_repr_ops@@Base+0xc48>
  7ecbde:	movzwl (%rax),%eax
  7ecbe1:	mov    %r12,0x28(%rsp)
  7ecbe6:	mov    %eax,%r13d
  7ecbe9:	jmp    *0x0(%rbp,%r13,8)
  7ecbee:	mov    %r15,%rdi
  7ecbf1:	mov    %ebp,%esi
  7ecbf3:	call   7e8de0 <MVM_oops@@Base+0x2a0>
  7ecbf8:	nopl   0x0(%rax,%rax,1)
  7ecc00:	mov    0x2(%r12),%edx
  7ecc05:	add    $0x4,%r12
  7ecc09:	mov    %r12,0x28(%rsp)
  7ecc0e:	mov    %r15,%rdi
  7ecc11:	mov    $0x1,%esi
  7ecc16:	vzeroupper
  7ecc19:	call   9cf9e0 <MVM_exception_throwcat@plt>
  7ecc1e:	mov    0x28(%rsp),%rax
  7ecc23:	lea    0x2(%rax),%r12
  7ecc27:	movzwl (%rax),%eax
  7ecc2a:	mov    %r12,0x28(%rsp)
  7ecc2f:	mov    %eax,%r13d
  7ecc32:	jmp    *0x0(%rbp,%r13,8)
  7ecc37:	mov    0x2(%r12),%ebp
  7ecc3c:	add    $0x4,%r12
  7ecc40:	mov    %r12,0x28(%rsp)
  7ecc45:	mov    0x1a8(%r15),%rdx
  7ecc4c:	xor    %eax,%eax
  7ecc4e:	mov    %eax,%r9d
  7ecc51:	lea    0xa0(%rsp),%rdi
  7ecc59:	mov    %r15,%rsi
  7ecc5c:	mov    $0x2,%ecx
  7ecc61:	jmp    7ecb91 <MVM_interp_run@@Base+0x2f31>
  7ecc66:	cs nopw 0x0(%rax,%rax,1)
  7ecc70:	mov    0x30(%rsp),%rax
  7ecc75:	movzwl (%r12),%ecx
  7ecc7a:	lea    (%rax,%rcx,8),%rdx
  7ecc7e:	movzwl 0x2(%r12),%ecx
  7ecc84:	mov    (%rax,%rcx,8),%rsi
  7ecc88:	add    $0x4,%r12
  7ecc8c:	mov    %r12,0x28(%rsp)
  7ecc91:	mov    %r15,%rdi
  7ecc94:	vzeroupper
  7ecc97:	call   9cf9f0 <MVM_exception_die@plt>
  7ecc9c:	mov    0x28(%rsp),%rax
  7ecca1:	lea    0x2(%rax),%r12
  7ecca5:	movzwl (%rax),%eax
  7ecca8:	mov    %r12,0x28(%rsp)
  7eccad:	mov    %eax,%r13d
  7eccb0:	jmp    *0x0(%rbp,%r13,8)
  7eccb5:	data16 cs nopw 0x0(%rax,%rax,1)
  7eccc0:	mov    0x30(%rsp),%rax
  7eccc5:	movzwl (%r12),%ecx
  7eccca:	mov    (%rax,%rcx,8),%rdx
  7eccce:	xor    %eax,%eax
  7eccd0:	mov    %eax,%ecx
  7eccd2:	mov    %r15,%rdi
  7eccd5:	xor    %esi,%esi
  7eccd7:	vzeroupper
  7eccda:	call   9cfa00 <MVM_exception_throwobj@plt>
  7eccdf:	mov    0x28(%rsp),%rax
  7ecce4:	lea    0x2(%rax),%r12
  7ecce8:	movzwl (%rax),%eax
  7ecceb:	mov    %r12,0x28(%rsp)
  7eccf0:	mov    %eax,%r13d
  7eccf3:	jmp    *0x0(%rbp,%r13,8)
  7eccf8:	nopl   0x0(%rax,%rax,1)
  7ecd00:	mov    0x30(%rsp),%rax
  7ecd05:	movzwl (%r12),%ecx
  7ecd0a:	mov    (%rax,%rcx,8),%rsi
  7ecd0e:	mov    %r15,%rdi
  7ecd11:	vzeroupper
  7ecd14:	call   9cfa20 <MVM_exception_resume@plt>
  7ecd19:	mov    0x28(%rsp),%rax
  7ecd1e:	lea    0x2(%rax),%r12
  7ecd22:	movzwl (%rax),%eax
  7ecd25:	mov    %r12,0x28(%rsp)
  7ecd2a:	mov    %eax,%r13d
  7ecd2d:	jmp    *0x0(%rbp,%r13,8)
  7ecd32:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ecd40:	mov    0x1d8(%r15),%rax
  7ecd47:	test   %rax,%rax
  7ecd4a:	jne    7ecd57 <MVM_interp_run@@Base+0x30f7>
  7ecd4c:	mov    0x10(%r15),%rax
  7ecd50:	mov    0x708(%rax),%rax
  7ecd57:	mov    0x30(%rsp),%rcx
  7ecd5c:	movzwl (%r12),%edx
  7ecd61:	mov    %rax,(%rcx,%rdx,8)
  7ecd65:	movq   $0x0,0x1d8(%r15)
  7ecd70:	mov    0x28(%rsp),%rax
  7ecd75:	lea    0x2(%rax),%rcx
  7ecd79:	add    $0x4,%rax
  7ecd7d:	mov    %rax,%r12
  7ecd80:	movzwl (%rcx),%eax
  7ecd83:	mov    %r12,0x28(%rsp)
  7ecd88:	mov    %eax,%r13d
  7ecd8b:	jmp    *0x0(%rbp,%r13,8)
  7ecd90:	mov    0x30(%rsp),%rax
  7ecd95:	movzwl 0x2(%r12),%ecx
  7ecd9b:	mov    (%rax,%rcx,8),%rsi
  7ecd9f:	mov    %r15,%rdi
  7ecda2:	vzeroupper
  7ecda5:	call   9cf9c0 <MVM_exception_backtrace_strings@plt>
  7ecdaa:	jmp    7eef84 <MVM_interp_run@@Base+0x5324>
  7ecdaf:	mov    0x1a8(%r15),%rax
  7ecdb6:	mov    %rsp,%rcx
  7ecdb9:	mov    0x50(%rax),%rdx
  7ecdbd:	mov    %rdx,0x10(%rcx)
  7ecdc1:	vmovups 0x40(%rax),%xmm0
  7ecdc6:	vmovups %xmm0,(%rcx)
  7ecdca:	mov    %r15,%rdi
  7ecdcd:	vzeroupper
  7ecdd0:	call   9cf930 <MVM_capture_from_args@plt>
  7ecdd5:	jmp    7ec563 <MVM_interp_run@@Base+0x2903>
  7ecdda:	mov    0x30(%rsp),%rax
  7ecddf:	movzwl 0x2(%r12),%ecx
  7ecde5:	mov    (%rax,%rcx,8),%rcx
  7ecde9:	mov    0x10(%rcx),%rdx
  7ecded:	mov    0x10(%rdx),%rdx
  7ecdf1:	cmpl   $0x2c,0x1c8(%rdx)
  7ecdf8:	jne    7ece31 <MVM_interp_run@@Base+0x31d1>
  7ecdfa:	testb  $0x1,0xc(%rcx)
  7ecdfe:	jne    7ece3d <MVM_interp_run@@Base+0x31dd>
  7ece00:	mov    0x18(%rcx),%rcx
  7ece04:	movzwl 0xc(%rcx),%ecx
  7ece08:	movzwl (%r12),%edx
  7ece0d:	mov    %rcx,(%rax,%rdx,8)
  7ece11:	mov    0x28(%rsp),%rax
  7ece16:	lea    0x4(%rax),%rcx
  7ece1a:	add    $0x6,%rax
  7ece1e:	mov    %rax,%r12
  7ece21:	movzwl (%rcx),%eax
  7ece24:	mov    %r12,0x28(%rsp)
  7ece29:	mov    %eax,%r13d
  7ece2c:	jmp    *0x0(%rbp,%r13,8)
  7ece31:	lea    -0x58da72(%rip),%rsi        # 25f3c6 <MVM_running_threads_context@@Base+0x21f39e>
  7ece38:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7ece3d:	lea    -0x5a6baa(%rip),%rsi        # 24629a <MVM_running_threads_context@@Base+0x206272>
  7ece44:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7ece49:	mov    0x30(%rsp),%rax
  7ece4e:	movzwl 0x2(%r12),%ecx
  7ece54:	mov    (%rax,%rcx,8),%rsi
  7ece58:	mov    0x10(%rsi),%rcx
  7ece5c:	mov    0x10(%rcx),%rcx
  7ece60:	cmpl   $0x2c,0x1c8(%rcx)
  7ece67:	jne    7ece31 <MVM_interp_run@@Base+0x31d1>
  7ece69:	testb  $0x1,0xc(%rsi)
  7ece6d:	jne    7ece3d <MVM_interp_run@@Base+0x31dd>
  7ece6f:	movzwl 0x4(%r12),%ecx
  7ece75:	mov    (%rax,%rcx,8),%rcx
  7ece79:	mov    %ecx,%edx
  7ece7b:	mov    0x18(%rsi),%rdi
  7ece7f:	movzwl 0xc(%rdi),%ecx
  7ece83:	cmp    %ecx,%edx
  7ece85:	jae    7eceae <MVM_interp_run@@Base+0x324e>
  7ece87:	mov    %edx,%edx
  7ece89:	mov    %edx,%ecx
  7ece8b:	mov    (%rdi),%rdx
  7ece8e:	movzbl (%rdx,%rcx,1),%edx
  7ece92:	and    $0xffffff8f,%edx
  7ece95:	cmp    $0x1,%edx
  7ece98:	je     7ecec2 <MVM_interp_run@@Base+0x3262>
  7ece9a:	lea    -0x5877a0(%rip),%rsi        # 265701 <MVM_running_threads_context@@Base+0x2256d9>
  7ecea1:	xor    %eax,%eax
  7ecea3:	mov    %r15,%rdi
  7ecea6:	vzeroupper
  7ecea9:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7eceae:	lea    -0x59106a(%rip),%rsi        # 25be4b <MVM_running_threads_context@@Base+0x21be23>
  7eceb5:	xor    %eax,%eax
  7eceb7:	mov    %r15,%rdi
  7eceba:	vzeroupper
  7ecebd:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7ecec2:	mov    0x20(%rsi),%rdx
  7ecec6:	mov    (%rdx,%rcx,8),%rcx
  7ececa:	movzwl (%r12),%edx
  7ececf:	mov    %rcx,(%rax,%rdx,8)
  7eced3:	mov    0x28(%rsp),%rax
  7eced8:	lea    0x6(%rax),%rcx
  7ecedc:	add    $0x8,%rax
  7ecee0:	mov    %rax,%r12
  7ecee3:	movzwl (%rcx),%eax
  7ecee6:	mov    %r12,0x28(%rsp)
  7eceeb:	mov    %eax,%r13d
  7eceee:	jmp    *0x0(%rbp,%r13,8)
  7ecef3:	mov    0x30(%rsp),%rax
  7ecef8:	movzwl 0x2(%r12),%ecx
  7ecefe:	mov    (%rax,%rcx,8),%rsi
  7ecf02:	mov    0x10(%rsi),%rcx
  7ecf06:	mov    0x10(%rcx),%rcx
  7ecf0a:	cmpl   $0x2c,0x1c8(%rcx)
  7ecf11:	jne    7ece31 <MVM_interp_run@@Base+0x31d1>
  7ecf17:	testb  $0x1,0xc(%rsi)
  7ecf1b:	jne    7ece3d <MVM_interp_run@@Base+0x31dd>
  7ecf21:	movzwl 0x4(%r12),%ecx
  7ecf27:	mov    (%rax,%rcx,8),%rcx
  7ecf2b:	mov    %ecx,%edx
  7ecf2d:	mov    0x18(%rsi),%rdi
  7ecf31:	movzwl 0xc(%rdi),%ecx
  7ecf35:	cmp    %ecx,%edx
  7ecf37:	jae    7ecf56 <MVM_interp_run@@Base+0x32f6>
  7ecf39:	mov    %edx,%edx
  7ecf3b:	mov    %edx,%ecx
  7ecf3d:	mov    (%rdi),%rdx
  7ecf40:	testb  $0x82,(%rdx,%rcx,1)
  7ecf44:	jne    7ecec2 <MVM_interp_run@@Base+0x3262>
  7ecf4a:	lea    -0x592a31(%rip),%rsi        # 25a520 <MVM_running_threads_context@@Base+0x21a4f8>
  7ecf51:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7ecf56:	lea    -0x5929fd(%rip),%rsi        # 25a560 <MVM_running_threads_context@@Base+0x21a538>
  7ecf5d:	jmp    7eceb5 <MVM_interp_run@@Base+0x3255>
  7ecf62:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ecf70:	mov    0x30(%rsp),%rax
  7ecf75:	movzwl 0x2(%r12),%ecx
  7ecf7b:	mov    (%rax,%rcx,8),%rsi
  7ecf7f:	mov    0x10(%rsi),%rcx
  7ecf83:	mov    0x10(%rcx),%rcx
  7ecf87:	cmpl   $0x2c,0x1c8(%rcx)
  7ecf8e:	jne    7ece31 <MVM_interp_run@@Base+0x31d1>
  7ecf94:	testb  $0x1,0xc(%rsi)
  7ecf98:	jne    7ece3d <MVM_interp_run@@Base+0x31dd>
  7ecf9e:	movzwl 0x4(%r12),%ecx
  7ecfa4:	mov    (%rax,%rcx,8),%rcx
  7ecfa8:	mov    %ecx,%edx
  7ecfaa:	mov    0x18(%rsi),%rdi
  7ecfae:	movzwl 0xc(%rdi),%ecx
  7ecfb2:	cmp    %ecx,%edx
  7ecfb4:	jae    7ed008 <MVM_interp_run@@Base+0x33a8>
  7ecfb6:	mov    %edx,%edx
  7ecfb8:	mov    %edx,%ecx
  7ecfba:	mov    (%rdi),%rdx
  7ecfbd:	movzbl (%rdx,%rcx,1),%edx
  7ecfc1:	and    $0x8f,%dl
  7ecfc4:	cmp    $0x4,%dl
  7ecfc7:	jne    7ecffc <MVM_interp_run@@Base+0x339c>
  7ecfc9:	mov    0x20(%rsi),%rdx
  7ecfcd:	vmovsd (%rdx,%rcx,8),%xmm0
  7ecfd2:	movzwl (%r12),%ecx
  7ecfd7:	vmovsd %xmm0,(%rax,%rcx,8)
  7ecfdc:	mov    0x28(%rsp),%rax
  7ecfe1:	lea    0x6(%rax),%rcx
  7ecfe5:	add    $0x8,%rax
  7ecfe9:	mov    %rax,%r12
  7ecfec:	movzwl (%rcx),%eax
  7ecfef:	mov    %r12,0x28(%rsp)
  7ecff4:	mov    %eax,%r13d
  7ecff7:	jmp    *0x0(%rbp,%r13,8)
  7ecffc:	lea    -0x5984ad(%rip),%rsi        # 254b56 <MVM_running_threads_context@@Base+0x214b2e>
  7ed003:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7ed008:	lea    -0x59847b(%rip),%rsi        # 254b94 <MVM_running_threads_context@@Base+0x214b6c>
  7ed00f:	jmp    7eceb5 <MVM_interp_run@@Base+0x3255>
  7ed014:	mov    0x30(%rsp),%rax
  7ed019:	movzwl 0x2(%r12),%ecx
  7ed01f:	mov    (%rax,%rcx,8),%rsi
  7ed023:	mov    0x10(%rsi),%rcx
  7ed027:	mov    0x10(%rcx),%rcx
  7ed02b:	cmpl   $0x2c,0x1c8(%rcx)
  7ed032:	jne    7ece31 <MVM_interp_run@@Base+0x31d1>
  7ed038:	testb  $0x1,0xc(%rsi)
  7ed03c:	jne    7ece3d <MVM_interp_run@@Base+0x31dd>
  7ed042:	movzwl 0x4(%r12),%ecx
  7ed048:	mov    (%rax,%rcx,8),%rcx
  7ed04c:	mov    %ecx,%edx
  7ed04e:	mov    0x18(%rsi),%rdi
  7ed052:	movzwl 0xc(%rdi),%ecx
  7ed056:	cmp    %ecx,%edx
  7ed058:	jae    7ed07d <MVM_interp_run@@Base+0x341d>
  7ed05a:	mov    %edx,%edx
  7ed05c:	mov    %edx,%ecx
  7ed05e:	mov    (%rdi),%rdx
  7ed061:	movzbl (%rdx,%rcx,1),%edx
  7ed065:	and    $0x8f,%dl
  7ed068:	cmp    $0x8,%dl
  7ed06b:	je     7ecec2 <MVM_interp_run@@Base+0x3262>
  7ed071:	lea    -0x5a1b68(%rip),%rsi        # 24b510 <MVM_running_threads_context@@Base+0x20b4e8>
  7ed078:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7ed07d:	lea    -0x5a1b36(%rip),%rsi        # 24b54e <MVM_running_threads_context@@Base+0x20b526>
  7ed084:	jmp    7eceb5 <MVM_interp_run@@Base+0x3255>
  7ed089:	mov    0x30(%rsp),%rax
  7ed08e:	movzwl 0x2(%r12),%ecx
  7ed094:	mov    (%rax,%rcx,8),%rcx
  7ed098:	mov    0x10(%rcx),%rdx
  7ed09c:	mov    0x10(%rdx),%rdx
  7ed0a0:	cmpl   $0x2c,0x1c8(%rdx)
  7ed0a7:	jne    7ece31 <MVM_interp_run@@Base+0x31d1>
  7ed0ad:	testb  $0x1,0xc(%rcx)
  7ed0b1:	jne    7ece3d <MVM_interp_run@@Base+0x31dd>
  7ed0b7:	movzwl 0x4(%r12),%edx
  7ed0bd:	mov    (%rax,%rdx,8),%rdx
  7ed0c1:	mov    0x18(%rcx),%rsi
  7ed0c5:	movzwl 0xc(%rsi),%ecx
  7ed0c9:	cmp    %ecx,%edx
  7ed0cb:	jae    7ed129 <MVM_interp_run@@Base+0x34c9>
  7ed0cd:	mov    %edx,%edx
  7ed0cf:	mov    %edx,%ecx
  7ed0d1:	mov    (%rsi),%rdx
  7ed0d4:	movzbl (%rdx,%rcx,1),%ecx
  7ed0d8:	and    $0xffffff8f,%ecx
  7ed0db:	xor    %edx,%edx
  7ed0dd:	popcnt %ecx,%edx
  7ed0e1:	cmp    $0x1,%edx
  7ed0e4:	jne    7ed135 <MVM_interp_run@@Base+0x34d5>
  7ed0e6:	tzcnt  %rcx,%rcx
  7ed0eb:	mov    %ecx,%edx
  7ed0ed:	dec    %edx
  7ed0ef:	cmp    $0x6,%edx
  7ed0f2:	ja     7ed135 <MVM_interp_run@@Base+0x34d5>
  7ed0f4:	lea    -0x3bbf4b(%rip),%rdx        # 4311b0 <ltm_prime_tab@@Base+0x587b0>
  7ed0fb:	mov    -0x8(%rdx,%rcx,8),%rcx
  7ed100:	movzwl (%r12),%edx
  7ed105:	mov    %rcx,(%rax,%rdx,8)
  7ed109:	mov    0x28(%rsp),%rax
  7ed10e:	lea    0x6(%rax),%rcx
  7ed112:	add    $0x8,%rax
  7ed116:	mov    %rax,%r12
  7ed119:	movzwl (%rcx),%eax
  7ed11c:	mov    %r12,0x28(%rsp)
  7ed121:	mov    %eax,%r13d
  7ed124:	jmp    *0x0(%rbp,%r13,8)
  7ed129:	lea    -0x585dcd(%rip),%rsi        # 267363 <MVM_running_threads_context@@Base+0x22733b>
  7ed130:	jmp    7eceb5 <MVM_interp_run@@Base+0x3255>
  7ed135:	xor    %ecx,%ecx
  7ed137:	movzwl (%r12),%edx
  7ed13c:	mov    %rcx,(%rax,%rdx,8)
  7ed140:	mov    0x28(%rsp),%rax
  7ed145:	lea    0x6(%rax),%rcx
  7ed149:	add    $0x8,%rax
  7ed14d:	mov    %rax,%r12
  7ed150:	movzwl (%rcx),%eax
  7ed153:	mov    %r12,0x28(%rsp)
  7ed158:	mov    %eax,%r13d
  7ed15b:	jmp    *0x0(%rbp,%r13,8)
  7ed160:	mov    0x30(%rsp),%rax
  7ed165:	movzwl 0x2(%r12),%ecx
  7ed16b:	mov    (%rax,%rcx,8),%rcx
  7ed16f:	mov    0x10(%rcx),%rdx
  7ed173:	mov    0x10(%rdx),%rdx
  7ed177:	cmpl   $0x2c,0x1c8(%rdx)
  7ed17e:	jne    7ece31 <MVM_interp_run@@Base+0x31d1>
  7ed184:	testb  $0x1,0xc(%rcx)
  7ed188:	jne    7ece3d <MVM_interp_run@@Base+0x31dd>
  7ed18e:	mov    0x18(%rcx),%rbx
  7ed192:	movzwl 0x8(%rbx),%ecx
  7ed196:	movzwl 0xc(%rbx),%edx
  7ed19a:	cmp    %dx,%cx
  7ed19d:	je     7ed135 <MVM_interp_run@@Base+0x34d5>
  7ed19f:	movzwl 0x4(%r12),%esi
  7ed1a5:	mov    (%rax,%rsi,8),%r14
  7ed1a9:	sub    %edx,%ecx
  7ed1ab:	mov    %ecx,%r15d
  7ed1ae:	xor    %eax,%eax
  7ed1b0:	mov    %eax,%r12d
  7ed1b3:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ed1c0:	mov    0x10(%rbx),%rax
  7ed1c4:	mov    (%rax,%r12,8),%rsi
  7ed1c8:	mov    0x40(%rsp),%rdi
  7ed1cd:	mov    %r14,%rdx
  7ed1d0:	vzeroupper
  7ed1d3:	call   9cf6a0 <MVM_string_equal@plt>
  7ed1d8:	test   %rax,%rax
  7ed1db:	jne    7ed1e9 <MVM_interp_run@@Base+0x3589>
  7ed1dd:	inc    %r12
  7ed1e0:	cmp    %r12,%r15
  7ed1e3:	jne    7ed1c0 <MVM_interp_run@@Base+0x3560>
  7ed1e5:	xor    %eax,%eax
  7ed1e7:	jmp    7ed1ee <MVM_interp_run@@Base+0x358e>
  7ed1e9:	mov    $0x1,%eax
  7ed1ee:	mov    %rax,%rcx
  7ed1f1:	mov    0x30(%rsp),%rax
  7ed1f6:	mov    0x28(%rsp),%r12
  7ed1fb:	mov    0x40(%rsp),%r15
  7ed200:	movzwl (%r12),%edx
  7ed205:	mov    %rcx,(%rax,%rdx,8)
  7ed209:	mov    0x28(%rsp),%rax
  7ed20e:	lea    0x6(%rax),%rcx
  7ed212:	add    $0x8,%rax
  7ed216:	mov    %rax,%r12
  7ed219:	movzwl (%rcx),%eax
  7ed21c:	mov    %r12,0x28(%rsp)
  7ed221:	mov    %eax,%r13d
  7ed224:	jmp    *0x0(%rbp,%r13,8)
  7ed229:	mov    0x30(%rsp),%rax
  7ed22e:	movzwl 0x2(%r12),%ecx
  7ed234:	mov    (%rax,%rcx,8),%rcx
  7ed238:	mov    0x10(%rcx),%rdx
  7ed23c:	mov    0x10(%rdx),%rdx
  7ed240:	cmpl   $0x2c,0x1c8(%rdx)
  7ed247:	jne    7ece31 <MVM_interp_run@@Base+0x31d1>
  7ed24d:	testb  $0x1,0xc(%rcx)
  7ed251:	jne    7ece3d <MVM_interp_run@@Base+0x31dd>
  7ed257:	mov    0x18(%rcx),%rcx
  7ed25b:	movzwl 0x8(%rcx),%edx
  7ed25f:	xor    %esi,%esi
  7ed261:	cmp    0xc(%rcx),%dx
  7ed265:	setne  %cl
  7ed268:	mov    %cl,%sil
  7ed26b:	mov    %esi,%ecx
  7ed26d:	movzwl (%r12),%edx
  7ed272:	mov    %rcx,(%rax,%rdx,8)
  7ed276:	mov    0x28(%rsp),%rax
  7ed27b:	lea    0x4(%rax),%rcx
  7ed27f:	add    $0x6,%rax
  7ed283:	mov    %rax,%r12
  7ed286:	movzwl (%rcx),%eax
  7ed289:	mov    %r12,0x28(%rsp)
  7ed28e:	mov    %eax,%r13d
  7ed291:	jmp    *0x0(%rbp,%r13,8)
  7ed296:	lea    -0x5980c8(%rip),%rsi        # 2551d5 <MVM_running_threads_context@@Base+0x2151ad>
  7ed29d:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7ed2a2:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ed2b0:	mov    0x30(%rsp),%rax
  7ed2b5:	movzwl (%r12),%ecx
  7ed2ba:	movq   $0x0,(%rax,%rcx,8)
  7ed2c2:	mov    0x28(%rsp),%rax
  7ed2c7:	lea    0x2(%rax),%rcx
  7ed2cb:	add    $0x4,%rax
  7ed2cf:	mov    %rax,%r12
  7ed2d2:	movzwl (%rcx),%eax
  7ed2d5:	mov    %r12,0x28(%rsp)
  7ed2da:	mov    %eax,%r13d
  7ed2dd:	jmp    *0x0(%rbp,%r13,8)
  7ed2e2:	mov    0x30(%rsp),%rax
  7ed2e7:	movzwl 0x2(%r12),%ecx
  7ed2ed:	xor    %edx,%edx
  7ed2ef:	cmpq   $0x0,(%rax,%rcx,8)
  7ed2f4:	sete   %cl
  7ed2f7:	mov    %cl,%dl
  7ed2f9:	mov    %edx,%ecx
  7ed2fb:	movzwl (%r12),%edx
  7ed300:	mov    %rcx,(%rax,%rdx,8)
  7ed304:	mov    0x28(%rsp),%rax
  7ed309:	lea    0x4(%rax),%rcx
  7ed30d:	add    $0x6,%rax
  7ed311:	mov    %rax,%r12
  7ed314:	movzwl (%rcx),%eax
  7ed317:	mov    %r12,0x28(%rsp)
  7ed31c:	mov    %eax,%r13d
  7ed31f:	jmp    *0x0(%rbp,%r13,8)
  7ed324:	mov    0x30(%rsp),%rax
  7ed329:	movzwl 0x2(%r12),%ecx
  7ed32f:	mov    (%rax,%rcx,8),%rsi
  7ed333:	movzwl 0x4(%r12),%ecx
  7ed339:	mov    (%rax,%rcx,8),%rdx
  7ed33d:	mov    %r15,%rdi
  7ed340:	vzeroupper
  7ed343:	call   9cf6a0 <MVM_string_equal@plt>
  7ed348:	xor    $0x1,%rax
  7ed34c:	jmp    7f0052 <MVM_interp_run@@Base+0x63f2>
  7ed351:	mov    0x30(%rsp),%rax
  7ed356:	movzwl 0x2(%r12),%ecx
  7ed35c:	mov    (%rax,%rcx,8),%rsi
  7ed360:	movzwl 0x4(%r12),%ecx
  7ed366:	mov    (%rax,%rcx,8),%rdx
  7ed36a:	mov    %r15,%rdi
  7ed36d:	vzeroupper
  7ed370:	call   9cfd10 <MVM_string_compare@plt>
  7ed375:	xor    %ecx,%ecx
  7ed377:	cmp    $0x1,%rax
  7ed37b:	sete   %al
  7ed37e:	mov    %al,%cl
  7ed380:	mov    %ecx,%eax
  7ed382:	jmp    7f0052 <MVM_interp_run@@Base+0x63f2>
  7ed387:	mov    0x30(%rsp),%rax
  7ed38c:	movzwl 0x2(%r12),%ecx
  7ed392:	mov    (%rax,%rcx,8),%rsi
  7ed396:	movzwl 0x4(%r12),%ecx
  7ed39c:	mov    (%rax,%rcx,8),%rdx
  7ed3a0:	mov    %r15,%rdi
  7ed3a3:	vzeroupper
  7ed3a6:	call   9cfd10 <MVM_string_compare@plt>
  7ed3ab:	not    %rax
  7ed3ae:	shr    $0x3f,%rax
  7ed3b2:	jmp    7f0052 <MVM_interp_run@@Base+0x63f2>
  7ed3b7:	mov    0x30(%rsp),%rax
  7ed3bc:	movzwl 0x2(%r12),%ecx
  7ed3c2:	mov    (%rax,%rcx,8),%rsi
  7ed3c6:	movzwl 0x4(%r12),%ecx
  7ed3cc:	mov    (%rax,%rcx,8),%rdx
  7ed3d0:	mov    %r15,%rdi
  7ed3d3:	vzeroupper
  7ed3d6:	call   9cfd10 <MVM_string_compare@plt>
  7ed3db:	xor    %ecx,%ecx
  7ed3dd:	cmp    $0xffffffffffffffff,%rax
  7ed3e1:	jmp    7ed37b <MVM_interp_run@@Base+0x371b>
  7ed3e3:	mov    0x30(%rsp),%rax
  7ed3e8:	movzwl 0x2(%r12),%ecx
  7ed3ee:	mov    (%rax,%rcx,8),%rsi
  7ed3f2:	movzwl 0x4(%r12),%ecx
  7ed3f8:	mov    (%rax,%rcx,8),%rdx
  7ed3fc:	mov    %r15,%rdi
  7ed3ff:	vzeroupper
  7ed402:	call   9cfd10 <MVM_string_compare@plt>
  7ed407:	xor    %ecx,%ecx
  7ed409:	test   %rax,%rax
  7ed40c:	setle  %al
  7ed40f:	jmp    7ed37e <MVM_interp_run@@Base+0x371e>
  7ed414:	mov    0x30(%rsp),%rax
  7ed419:	movzwl 0x2(%r12),%ecx
  7ed41f:	mov    (%rax,%rcx,8),%rsi
  7ed423:	movzwl 0x4(%r12),%ecx
  7ed429:	mov    (%rax,%rcx,8),%rdx
  7ed42d:	mov    %r15,%rdi
  7ed430:	vzeroupper
  7ed433:	call   9cfd10 <MVM_string_compare@plt>
  7ed438:	jmp    7f0052 <MVM_interp_run@@Base+0x63f2>
  7ed43d:	mov    0x30(%rsp),%rax
  7ed442:	movzwl 0x2(%r12),%ecx
  7ed448:	mov    (%rax,%rcx,8),%rsi
  7ed44c:	movzwl 0x4(%r12),%ecx
  7ed452:	mov    (%rax,%rcx,8),%rdx
  7ed456:	movzwl 0x6(%r12),%ecx
  7ed45c:	mov    (%rax,%rcx,8),%rcx
  7ed460:	mov    %r15,%rdi
  7ed463:	vzeroupper
  7ed466:	call   9cfd20 <MVM_string_equal_at@plt>
  7ed46b:	jmp    7eff11 <MVM_interp_run@@Base+0x62b1>
  7ed470:	mov    0x30(%rsp),%rax
  7ed475:	movzwl 0x2(%r12),%ecx
  7ed47b:	mov    (%rax,%rcx,8),%rsi
  7ed47f:	movzwl 0x4(%r12),%ecx
  7ed485:	mov    (%rax,%rcx,8),%rdx
  7ed489:	movzwl 0x6(%r12),%ecx
  7ed48f:	mov    (%rax,%rcx,8),%rcx
  7ed493:	mov    %r15,%rdi
  7ed496:	xor    %r8d,%r8d
  7ed499:	mov    $0x1,%r9d
  7ed49f:	vzeroupper
  7ed4a2:	call   920d40 <MVM_string_equal_at_ignore_case@@Base+0x10>
  7ed4a7:	jmp    7eff11 <MVM_interp_run@@Base+0x62b1>
  7ed4ac:	nopl   0x0(%rax)
  7ed4b0:	mov    0x30(%rsp),%rax
  7ed4b5:	movzwl 0x2(%r12),%ecx
  7ed4bb:	mov    (%rax,%rcx,8),%rsi
  7ed4bf:	movzwl 0x4(%r12),%ecx
  7ed4c5:	mov    (%rax,%rcx,8),%rdx
  7ed4c9:	movzwl 0x6(%r12),%ecx
  7ed4cf:	mov    (%rax,%rcx,8),%rcx
  7ed4d3:	movzwl 0x8(%r12),%edi
  7ed4d9:	mov    (%rax,%rdi,8),%r8
  7ed4dd:	movzwl 0xa(%r12),%edi
  7ed4e3:	mov    (%rax,%rdi,8),%r9
  7ed4e7:	mov    %r15,%rdi
  7ed4ea:	vzeroupper
  7ed4ed:	call   9cfd30 <MVM_string_have_at@plt>
  7ed4f2:	mov    0x30(%rsp),%rcx
  7ed4f7:	mov    0x28(%rsp),%rdx
  7ed4fc:	movzwl (%rdx),%edx
  7ed4ff:	mov    %rax,(%rcx,%rdx,8)
  7ed503:	mov    0x28(%rsp),%rax
  7ed508:	lea    0xc(%rax),%rcx
  7ed50c:	add    $0xe,%rax
  7ed510:	mov    %rax,%r12
  7ed513:	movzwl (%rcx),%eax
  7ed516:	mov    %r12,0x28(%rsp)
  7ed51b:	mov    %eax,%r13d
  7ed51e:	jmp    *0x0(%rbp,%r13,8)
  7ed523:	mov    0x30(%rsp),%rax
  7ed528:	movzwl 0x2(%r12),%ecx
  7ed52e:	mov    (%rax,%rcx,8),%rsi
  7ed532:	movzwl 0x4(%r12),%ecx
  7ed538:	mov    (%rax,%rcx,8),%rdx
  7ed53c:	mov    %r15,%rdi
  7ed53f:	vzeroupper
  7ed542:	call   9cfd40 <MVM_string_concatenate@plt>
  7ed547:	jmp    7f0052 <MVM_interp_run@@Base+0x63f2>
  7ed54c:	mov    0x30(%rsp),%rax
  7ed551:	movzwl 0x2(%r12),%ecx
  7ed557:	mov    (%rax,%rcx,8),%rsi
  7ed55b:	movzwl 0x4(%r12),%ecx
  7ed561:	mov    (%rax,%rcx,8),%rdx
  7ed565:	mov    %r15,%rdi
  7ed568:	vzeroupper
  7ed56b:	call   9cfd50 <MVM_string_repeat@plt>
  7ed570:	jmp    7f0052 <MVM_interp_run@@Base+0x63f2>
  7ed575:	mov    0x30(%rsp),%rax
  7ed57a:	movzwl 0x2(%r12),%ecx
  7ed580:	mov    (%rax,%rcx,8),%rsi
  7ed584:	movzwl 0x4(%r12),%ecx
  7ed58a:	mov    (%rax,%rcx,8),%rdx
  7ed58e:	movzwl 0x6(%r12),%ecx
  7ed594:	mov    (%rax,%rcx,8),%rcx
  7ed598:	mov    %r15,%rdi
  7ed59b:	vzeroupper
  7ed59e:	call   9cfd60 <MVM_string_substring@plt>
  7ed5a3:	jmp    7eff11 <MVM_interp_run@@Base+0x62b1>
  7ed5a8:	mov    0x30(%rsp),%rax
  7ed5ad:	movzwl 0x2(%r12),%ecx
  7ed5b3:	mov    (%rax,%rcx,8),%rsi
  7ed5b7:	movzwl 0x4(%r12),%ecx
  7ed5bd:	mov    (%rax,%rcx,8),%rdx
  7ed5c1:	movzwl 0x6(%r12),%ecx
  7ed5c7:	mov    (%rax,%rcx,8),%rcx
  7ed5cb:	mov    %r15,%rdi
  7ed5ce:	vzeroupper
  7ed5d1:	call   9cfd70 <MVM_string_index@plt>
  7ed5d6:	jmp    7eff11 <MVM_interp_run@@Base+0x62b1>
  7ed5db:	nopl   0x0(%rax,%rax,1)
  7ed5e0:	mov    0x30(%rsp),%rbx
  7ed5e5:	movzwl 0x2(%r12),%eax
  7ed5eb:	mov    (%rbx,%rax,8),%rax
  7ed5ef:	test   %rax,%rax
  7ed5f2:	je     7edcc0 <MVM_interp_run@@Base+0x4060>
  7ed5f8:	testb  $0x1,0xc(%rax)
  7ed5fc:	jne    7edcda <MVM_interp_run@@Base+0x407a>
  7ed602:	mov    0x24(%rax),%ecx
  7ed605:	xor    %edx,%edx
  7ed607:	test   %ecx,%ecx
  7ed609:	je     7ed650 <MVM_interp_run@@Base+0x39f0>
  7ed60b:	cmpw   $0x3,0x20(%rax)
  7ed610:	jne    7ed680 <MVM_interp_run@@Base+0x3a20>
  7ed612:	mov    0x18(%rax),%r11
  7ed616:	mov    (%r11),%rdx
  7ed619:	lea    0x18(%rdx),%rcx
  7ed61d:	add    $0x20,%rdx
  7ed621:	movzwl 0x22(%rax),%eax
  7ed625:	dec    %eax
  7ed627:	mov    %eax,%edi
  7ed629:	mov    0x8(%r11),%r9d
  7ed62d:	mov    0x10(%r11),%r10d
  7ed631:	mov    0xc(%r11),%eax
  7ed635:	add    $0x18,%r11
  7ed639:	mov    %rdx,%r8
  7ed63c:	mov    %r10d,%esi
  7ed63f:	mov    %r11,%rdx
  7ed642:	jmp    7ed69d <MVM_interp_run@@Base+0x3a3d>
  7ed644:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ed650:	mov    %edx,%eax
  7ed652:	movzwl (%r12),%ecx
  7ed657:	mov    %rax,(%rbx,%rcx,8)
  7ed65b:	mov    0x28(%rsp),%rax
  7ed660:	lea    0x4(%rax),%rcx
  7ed664:	add    $0x6,%rax
  7ed668:	mov    %rax,%r12
  7ed66b:	movzwl (%rcx),%eax
  7ed66e:	mov    %r12,0x28(%rsp)
  7ed673:	mov    %eax,%r13d
  7ed676:	jmp    *0x0(%rbp,%r13,8)
  7ed67b:	nopl   0x0(%rax,%rax,1)
  7ed680:	lea    0x18(%rax),%rsi
  7ed684:	mov    %rax,%r8
  7ed687:	add    $0x20,%r8
  7ed68b:	mov    %edx,%r10d
  7ed68e:	mov    %edx,%edi
  7ed690:	mov    %ecx,%eax
  7ed692:	mov    %rsi,%rcx
  7ed695:	mov    %edx,%r9d
  7ed698:	mov    %edx,%esi
  7ed69a:	mov    %r10,%rdx
  7ed69d:	mov    (%rcx),%r10
  7ed6a0:	mov    %r10,0xa0(%rsp)
  7ed6a8:	xor    %ecx,%ecx
  7ed6aa:	cmp    %eax,%r9d
  7ed6ad:	jb     7ed6f0 <MVM_interp_run@@Base+0x3a90>
  7ed6af:	test   %esi,%esi
  7ed6b1:	jne    7ed6f0 <MVM_interp_run@@Base+0x3a90>
  7ed6b3:	test   %di,%di
  7ed6b6:	jne    7ed6f0 <MVM_interp_run@@Base+0x3a90>
  7ed6b8:	mov    %ecx,%eax
  7ed6ba:	movzwl (%r12),%ecx
  7ed6bf:	mov    %rax,(%rbx,%rcx,8)
  7ed6c3:	mov    0x28(%rsp),%rax
  7ed6c8:	lea    0x4(%rax),%rcx
  7ed6cc:	add    $0x6,%rax
  7ed6d0:	mov    %rax,%r12
  7ed6d3:	movzwl (%rcx),%eax
  7ed6d6:	mov    %r12,0x28(%rsp)
  7ed6db:	mov    %eax,%r13d
  7ed6de:	jmp    *0x0(%rbp,%r13,8)
  7ed6e3:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ed6f0:	mov    %r12,0x3a0(%rsp)
  7ed6f8:	mov    %rbx,0x3a8(%rsp)
  7ed700:	movzwl (%r8),%r8d
  7ed704:	mov    %r10,0x268(%rsp)
  7ed70c:	mov    %r10,0x260(%rsp)
  7ed714:	mov    %r10,0x270(%rsp)
  7ed71c:	mov    %ecx,0x6c(%rsp)
  7ed720:	mov    %r8d,%ecx
  7ed723:	mov    %r8w,0x50(%rsp)
  7ed729:	mov    %r9d,0x68(%rsp)
  7ed72e:	mov    %eax,0x64(%rsp)
  7ed732:	mov    %r9d,%ebx
  7ed735:	mov    %esi,%r13d
  7ed738:	mov    %edi,%r11d
  7ed73b:	mov    %rdx,%r8
  7ed73e:	xchg   %ax,%ax
  7ed740:	mov    %eax,0x2ac(%rsp)
  7ed747:	mov    %r8,%r10
  7ed74a:	mov    %r13d,%r15d
  7ed74d:	mov    0x64(%rsp),%r8d
  7ed752:	mov    0x68(%rsp),%eax
  7ed756:	mov    %eax,0x2b0(%rsp)
  7ed75d:	mov    %r11d,%r13d
  7ed760:	movzwl 0x50(%rsp),%r14d
  7ed766:	mov    0x6c(%rsp),%eax
  7ed76a:	mov    %eax,0x2b4(%rsp)
  7ed771:	mov    0x260(%rsp),%r11
  7ed779:	mov    0x268(%rsp),%rax
  7ed781:	mov    0x270(%rsp),%r12
  7ed789:	mov    %rax,0x2c8(%rsp)
  7ed791:	mov    %r11,%rax
  7ed794:	mov    %rdx,0x2c0(%rsp)
  7ed79c:	mov    %di,0x62(%rsp)
  7ed7a1:	mov    %r9d,%r11d
  7ed7a4:	mov    0x2ac(%rsp),%ebp
  7ed7ab:	mov    %ecx,%edi
  7ed7ad:	mov    %esi,%r9d
  7ed7b0:	mov    %r10,%rcx
  7ed7b3:	mov    %r15d,%edx
  7ed7b6:	mov    0x2b0(%rsp),%r10d
  7ed7be:	mov    %r13w,0x52(%rsp)
  7ed7c4:	mov    %edx,%esi
  7ed7c6:	mov    %rcx,0x278(%rsp)
  7ed7ce:	mov    %di,0x54(%rsp)
  7ed7d3:	mov    %ebp,%edi
  7ed7d5:	mov    %r11d,%r15d
  7ed7d8:	movzwl 0x62(%rsp),%ebp
  7ed7dd:	mov    0x2c0(%rsp),%r11
  7ed7e5:	mov    0x2c8(%rsp),%rcx
  7ed7ed:	mov    %r12,0x280(%rsp)
  7ed7f5:	mov    %r9d,%edx
  7ed7f8:	mov    %edi,%r9d
  7ed7fb:	mov    %esi,%edi
  7ed7fd:	mov    %r10d,%esi
  7ed800:	mov    %r8d,%r10d
  7ed803:	mov    0x40(%rsp),%r8
  7ed808:	mov    %r9d,0x80(%rsp)
  7ed810:	mov    %edi,0x98(%rsp)
  7ed817:	mov    %edx,%r12d
  7ed81a:	nopw   0x0(%rax,%rax,1)
  7ed820:	cmp    %r10d,%esi
  7ed823:	jae    7ed845 <MVM_interp_run@@Base+0x3be5>
  7ed825:	cmp    $0x5,%r14w
  7ed82a:	ja     7ed820 <MVM_interp_run@@Base+0x3bc0>
  7ed82c:	movzwl %r14w,%edx
  7ed830:	lea    -0x40c0cf(%rip),%rdi        # 3e1768 <ltm_prime_tab@@Base+0x8d68>
  7ed837:	movslq (%rdi,%rdx,4),%rdx
  7ed83b:	add    %rdi,%rdx
  7ed83e:	movzwl 0x54(%rsp),%edi
  7ed843:	jmp    *%rdx
  7ed845:	mov    0x98(%rsp),%r13d
  7ed84d:	test   %r13d,%r13d
  7ed850:	je     7ed85d <MVM_interp_run@@Base+0x3bfd>
  7ed852:	mov    %r13d,%edx
  7ed855:	dec    %edx
  7ed857:	mov    %edx,%edi
  7ed859:	mov    %ebx,%esi
  7ed85b:	jmp    7ed810 <MVM_interp_run@@Base+0x3bb0>
  7ed85d:	movzwl 0x52(%rsp),%edx
  7ed862:	test   %dx,%dx
  7ed865:	je     7edced <MVM_interp_run@@Base+0x408d>
  7ed86b:	mov    0x278(%rsp),%rsi
  7ed873:	mov    (%rsi),%rax
  7ed876:	mov    0x18(%rax),%rax
  7ed87a:	mov    %rax,0xa0(%rsp)
  7ed882:	mov    (%rsi),%rcx
  7ed885:	movzwl 0x20(%rcx),%edi
  7ed889:	mov    0x8(%rsi),%r11d
  7ed88d:	mov    0xc(%rsi),%ebp
  7ed890:	mov    0x10(%rsi),%r9d
  7ed894:	mov    %edx,%ecx
  7ed896:	dec    %ecx
  7ed898:	mov    %ecx,%edx
  7ed89a:	add    $0x18,%rsi
  7ed89e:	mov    %rax,0x2c8(%rsp)
  7ed8a6:	mov    %rax,%r12
  7ed8a9:	mov    %rsi,%rcx
  7ed8ac:	mov    %rsi,0x2c0(%rsp)
  7ed8b4:	mov    %edx,%r13d
  7ed8b7:	mov    %dx,0x62(%rsp)
  7ed8bc:	mov    %r11d,%ebx
  7ed8bf:	mov    %r11d,%r10d
  7ed8c2:	mov    %ebp,%r8d
  7ed8c5:	mov    %edi,%r14d
  7ed8c8:	mov    %r9d,%edx
  7ed8cb:	jmp    7ed7be <MVM_interp_run@@Base+0x3b5e>
  7ed8d0:	mov    %r12d,0xb8(%rsp)
  7ed8d8:	mov    %di,0xa8(%rsp)
  7ed8e0:	mov    %r9d,0xb0(%rsp)
  7ed8e8:	mov    %r15d,0xb4(%rsp)
  7ed8f0:	mov    %bp,0xaa(%rsp)
  7ed8f8:	mov    %r11,0xc0(%rsp)
  7ed900:	mov    %esi,%edx
  7ed902:	inc    %edx
  7ed904:	mov    %edx,0xac(%rsp)
  7ed90b:	mov    %esi,%esi
  7ed90d:	mov    0xa0(%rsp,%rsi,4),%edi
  7ed914:	jmp    7ed9a1 <MVM_interp_run@@Base+0x3d41>
  7ed919:	mov    %r12d,0xb8(%rsp)
  7ed921:	mov    %di,0xa8(%rsp)
  7ed929:	mov    %r9d,0xb0(%rsp)
  7ed931:	mov    %r15d,0xb4(%rsp)
  7ed939:	mov    %bp,0xaa(%rsp)
  7ed941:	mov    %r11,0xc0(%rsp)
  7ed949:	mov    %esi,%edx
  7ed94b:	inc    %edx
  7ed94d:	mov    %edx,0xac(%rsp)
  7ed954:	mov    %esi,%esi
  7ed956:	movsbl 0xa0(%rsp,%rsi,1),%edi
  7ed95e:	jmp    7ed9a1 <MVM_interp_run@@Base+0x3d41>
  7ed960:	mov    %r12d,0xb8(%rsp)
  7ed968:	mov    %di,0xa8(%rsp)
  7ed970:	mov    %r9d,0xb0(%rsp)
  7ed978:	mov    %r15d,0xb4(%rsp)
  7ed980:	mov    %bp,0xaa(%rsp)
  7ed988:	mov    %r11,0xc0(%rsp)
  7ed990:	mov    %esi,%edx
  7ed992:	inc    %edx
  7ed994:	mov    %edx,0xac(%rsp)
  7ed99b:	mov    %esi,%esi
  7ed99d:	movsbl (%rax,%rsi,1),%edi
  7ed9a1:	mov    %rcx,%r13
  7ed9a4:	jmp    7eda46 <MVM_interp_run@@Base+0x3de6>
  7ed9a9:	mov    %r12d,0xb8(%rsp)
  7ed9b1:	mov    %di,0xa8(%rsp)
  7ed9b9:	mov    %r9d,0xb0(%rsp)
  7ed9c1:	mov    %r15d,0xb4(%rsp)
  7ed9c9:	mov    %bp,0xaa(%rsp)
  7ed9d1:	mov    %r11,0xc0(%rsp)
  7ed9d9:	mov    %esi,%eax
  7ed9db:	lea    0x1(%rax),%ecx
  7ed9de:	mov    %ecx,0xac(%rsp)
  7ed9e5:	mov    %esi,%esi
  7ed9e7:	mov    %esi,%eax
  7ed9e9:	mov    0x280(%rsp),%rdx
  7ed9f1:	mov    (%rdx,%rax,4),%edi
  7ed9f4:	mov    %rdx,%r13
  7ed9f7:	mov    %rdx,%rax
  7ed9fa:	jmp    7eda48 <MVM_interp_run@@Base+0x3de8>
  7ed9fc:	mov    %r12d,0xb8(%rsp)
  7eda04:	mov    %di,0xa8(%rsp)
  7eda0c:	mov    %r9d,0xb0(%rsp)
  7eda14:	mov    %r15d,0xb4(%rsp)
  7eda1c:	mov    %bp,0xaa(%rsp)
  7eda24:	mov    %r11,0xc0(%rsp)
  7eda2c:	mov    %esi,%eax
  7eda2e:	lea    0x1(%rax),%edx
  7eda31:	mov    %edx,0xac(%rsp)
  7eda38:	mov    %esi,%esi
  7eda3a:	mov    %esi,%eax
  7eda3c:	movsbl (%rcx,%rax,1),%edi
  7eda40:	mov    %rcx,%r13
  7eda43:	mov    %rcx,%rax
  7eda46:	mov    %edx,%ecx
  7eda48:	mov    %r12d,0x7c(%rsp)
  7eda4d:	mov    %r15d,0x84(%rsp)
  7eda55:	mov    %bp,0x56(%rsp)
  7eda5a:	mov    %r11,0x290(%rsp)
  7eda62:	mov    0x278(%rsp),%r9
  7eda6a:	mov    %ecx,%r15d
  7eda6d:	mov    %rax,%r11
  7eda70:	mov    $0x1,%eax
  7eda75:	test   %edi,%edi
  7eda77:	mov    0x280(%rsp),%rsi
  7eda7f:	jns    7edaaa <MVM_interp_run@@Base+0x3e4a>
  7eda81:	mov    0x10(%r8),%rax
  7eda85:	mov    0x5b0(%rax),%rax
  7eda8c:	mov    %edi,%edx
  7eda8e:	not    %edx
  7eda90:	mov    0x38(%rax),%ecx
  7eda93:	cmp    %edx,%ecx
  7eda95:	jbe    7edca8 <MVM_interp_run@@Base+0x4048>
  7eda9b:	mov    (%rax),%rax
  7eda9e:	mov    %edx,%edx
  7edaa0:	mov    %edx,%ecx
  7edaa2:	lea    (%rcx,%rcx,8),%rcx
  7edaa6:	mov    0x4(%rax,%rcx,8),%eax
  7edaaa:	mov    0x2b4(%rsp),%ebp
  7edab1:	add    %eax,%ebp
  7edab3:	mov    %rsi,0x270(%rsp)
  7edabb:	mov    %r13,0x268(%rsp)
  7edac3:	mov    %r11,0x260(%rsp)
  7edacb:	mov    %ebp,0x6c(%rsp)
  7edacf:	mov    %r14w,0x50(%rsp)
  7edad5:	mov    %r11,0x380(%rsp)
  7edadd:	movzwl 0x52(%rsp),%r11d
  7edae3:	mov    %r15d,0x68(%rsp)
  7edae8:	mov    %r10d,0x64(%rsp)
  7edaed:	mov    %ebx,0x9c(%rsp)
  7edaf4:	mov    0x98(%rsp),%r12d
  7edafc:	mov    %r13,0x2b8(%rsp)
  7edb04:	mov    %r12d,%r13d
  7edb07:	mov    %r9,%r8
  7edb0a:	mov    0x7c(%rsp),%esi
  7edb0e:	movzwl 0x54(%rsp),%ecx
  7edb13:	mov    0x80(%rsp),%eax
  7edb1a:	mov    0x84(%rsp),%r9d
  7edb22:	movzwl 0x56(%rsp),%edi
  7edb27:	mov    0x290(%rsp),%rdx
  7edb2f:	mov    %r15d,0x94(%rsp)
  7edb37:	cmp    %r10d,%r15d
  7edb3a:	mov    %r10d,%r15d
  7edb3d:	mov    0x380(%rsp),%r10
  7edb45:	jb     7ed740 <MVM_interp_run@@Base+0x3ae0>
  7edb4b:	mov    0x280(%rsp),%rax
  7edb53:	mov    %rax,0x270(%rsp)
  7edb5b:	mov    0x2b8(%rsp),%rax
  7edb63:	mov    %rax,0x268(%rsp)
  7edb6b:	mov    %r10,0x260(%rsp)
  7edb73:	mov    %ebp,0x6c(%rsp)
  7edb77:	mov    %r14w,0x50(%rsp)
  7edb7d:	movzwl 0x52(%rsp),%r11d
  7edb83:	mov    0x94(%rsp),%eax
  7edb8a:	mov    %eax,0x68(%rsp)
  7edb8e:	mov    %r15d,0x64(%rsp)
  7edb93:	mov    0x9c(%rsp),%ebx
  7edb9a:	mov    %r12d,%r13d
  7edb9d:	mov    0x278(%rsp),%r8
  7edba5:	mov    0x7c(%rsp),%esi
  7edba9:	movzwl 0x54(%rsp),%ecx
  7edbae:	mov    0x80(%rsp),%eax
  7edbb5:	mov    0x84(%rsp),%r9d
  7edbbd:	movzwl 0x56(%rsp),%edi
  7edbc2:	mov    0x290(%rsp),%rdx
  7edbca:	test   %r12d,%r12d
  7edbcd:	jne    7ed740 <MVM_interp_run@@Base+0x3ae0>
  7edbd3:	mov    0x280(%rsp),%rax
  7edbdb:	mov    %rax,0x270(%rsp)
  7edbe3:	mov    0x2b8(%rsp),%rax
  7edbeb:	mov    %rax,0x268(%rsp)
  7edbf3:	mov    %r10,0x260(%rsp)
  7edbfb:	mov    %r14w,0x50(%rsp)
  7edc01:	mov    0x94(%rsp),%eax
  7edc08:	mov    %eax,0x68(%rsp)
  7edc0c:	mov    %r15d,0x64(%rsp)
  7edc11:	mov    0x9c(%rsp),%ebx
  7edc18:	mov    %r12d,%r13d
  7edc1b:	mov    0x278(%rsp),%r8
  7edc23:	mov    0x7c(%rsp),%esi
  7edc27:	movzwl 0x54(%rsp),%ecx
  7edc2c:	mov    0x80(%rsp),%eax
  7edc33:	mov    0x84(%rsp),%r9d
  7edc3b:	movzwl 0x56(%rsp),%edi
  7edc40:	mov    0x290(%rsp),%rdx
  7edc48:	mov    %ebp,0x6c(%rsp)
  7edc4c:	movzwl 0x52(%rsp),%r14d
  7edc52:	mov    %r14d,%r11d
  7edc55:	test   %r14w,%r14w
  7edc59:	jne    7ed740 <MVM_interp_run@@Base+0x3ae0>
  7edc5f:	mov    %ebp,%ebp
  7edc61:	mov    %ebp,%eax
  7edc63:	mov    0x40(%rsp),%r15
  7edc68:	lea    0x1e6b21(%rip),%rbp        # 9d4790 <MVM_zig_repr_ops@@Base+0xc48>
  7edc6f:	mov    0x3a8(%rsp),%rbx
  7edc77:	mov    0x3a0(%rsp),%r12
  7edc7f:	movzwl (%r12),%ecx
  7edc84:	mov    %rax,(%rbx,%rcx,8)
  7edc88:	mov    0x28(%rsp),%rax
  7edc8d:	lea    0x4(%rax),%rcx
  7edc91:	add    $0x6,%rax
  7edc95:	mov    %rax,%r12
  7edc98:	movzwl (%rcx),%eax
  7edc9b:	mov    %r12,0x28(%rsp)
  7edca0:	mov    %eax,%r13d
  7edca3:	jmp    *0x0(%rbp,%r13,8)
  7edca8:	mov    %edi,%edx
  7edcaa:	neg    %edx
  7edcac:	lea    -0x4290e3(%rip),%rsi        # 3c4bd0 <MVM_running_threads_context@@Base+0x384ba8>
  7edcb3:	xor    %eax,%eax
  7edcb5:	mov    %r8,%rdi
  7edcb8:	vzeroupper
  7edcbb:	call   9cd220 <MVM_oops@plt>
  7edcc0:	lea    -0x5a23f9(%rip),%rsi        # 24b8ce <MVM_running_threads_context@@Base+0x20b8a6>
  7edcc7:	lea    -0x5a2e21(%rip),%rdx        # 24aead <MVM_running_threads_context@@Base+0x20ae85>
  7edcce:	lea    -0x597b09(%rip),%rcx        # 2561cc <MVM_running_threads_context@@Base+0x2161a4>
  7edcd5:	jmp    7ea1ac <MVM_interp_run@@Base+0x54c>
  7edcda:	lea    -0x5a2413(%rip),%rsi        # 24b8ce <MVM_running_threads_context@@Base+0x20b8a6>
  7edce1:	lea    -0x5a2e3b(%rip),%rdx        # 24aead <MVM_running_threads_context@@Base+0x20ae85>
  7edce8:	jmp    7ea1a5 <MVM_interp_run@@Base+0x545>
  7edced:	lea    -0x5a0464(%rip),%rsi        # 24d890 <MVM_running_threads_context@@Base+0x20d868>
  7edcf4:	xor    %eax,%eax
  7edcf6:	mov    0x40(%rsp),%rdi
  7edcfb:	vzeroupper
  7edcfe:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7edd03:	mov    0x30(%rsp),%rax
  7edd08:	movzwl 0x2(%r12),%ecx
  7edd0e:	mov    (%rax,%rcx,8),%rsi
  7edd12:	test   %rsi,%rsi
  7edd15:	je     7edd61 <MVM_interp_run@@Base+0x4101>
  7edd17:	testb  $0x1,0xc(%rsi)
  7edd1b:	jne    7edd7b <MVM_interp_run@@Base+0x411b>
  7edd1d:	movzwl 0x4(%r12),%ecx
  7edd23:	mov    (%rax,%rcx,8),%rcx
  7edd27:	mov    0x24(%rsi),%edx
  7edd2a:	test   %rcx,%rcx
  7edd2d:	js     7edd4b <MVM_interp_run@@Base+0x40eb>
  7edd2f:	mov    %edx,%eax
  7edd31:	cmp    %rax,%rcx
  7edd34:	jae    7edd4b <MVM_interp_run@@Base+0x40eb>
  7edd36:	mov    %r15,%rdi
  7edd39:	mov    %rcx,%rdx
  7edd3c:	vzeroupper
  7edd3f:	call   91bee0 <MVM_string_substrings_equal_nocheck@@Base+0xb80>
  7edd44:	cltq
  7edd46:	jmp    7f0052 <MVM_interp_run@@Base+0x63f2>
  7edd4b:	dec    %edx
  7edd4d:	lea    -0x58abad(%rip),%rsi        # 2631a7 <MVM_running_threads_context@@Base+0x22317f>
  7edd54:	xor    %eax,%eax
  7edd56:	mov    %r15,%rdi
  7edd59:	vzeroupper
  7edd5c:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7edd61:	lea    -0x5a249a(%rip),%rsi        # 24b8ce <MVM_running_threads_context@@Base+0x20b8a6>
  7edd68:	lea    -0x5a7418(%rip),%rdx        # 246957 <MVM_running_threads_context@@Base+0x20692f>
  7edd6f:	lea    -0x597baa(%rip),%rcx        # 2561cc <MVM_running_threads_context@@Base+0x2161a4>
  7edd76:	jmp    7ea1ac <MVM_interp_run@@Base+0x54c>
  7edd7b:	lea    -0x5a24b4(%rip),%rsi        # 24b8ce <MVM_running_threads_context@@Base+0x20b8a6>
  7edd82:	lea    -0x5a7432(%rip),%rdx        # 246957 <MVM_running_threads_context@@Base+0x20692f>
  7edd89:	jmp    7ea1a5 <MVM_interp_run@@Base+0x545>
  7edd8e:	mov    0x30(%rsp),%rax
  7edd93:	movzwl 0x2(%r12),%ecx
  7edd99:	mov    (%rax,%rcx,8),%rsi
  7edd9d:	movzwl 0x4(%r12),%ecx
  7edda3:	mov    (%rax,%rcx,8),%edx
  7edda6:	mov    %r15,%rdi
  7edda9:	vzeroupper
  7eddac:	call   9cfd80 <MVM_string_index_of_grapheme@plt>
  7eddb1:	jmp    7f0052 <MVM_interp_run@@Base+0x63f2>
  7eddb6:	mov    0x30(%rsp),%rax
  7eddbb:	movzwl 0x2(%r12),%ecx
  7eddc1:	mov    (%rax,%rcx,8),%rsi
  7eddc5:	lea    -0x5876f2(%rip),%rcx        # 2666da <MVM_running_threads_context@@Base+0x2266b2>
  7eddcc:	mov    %r15,%rdi
  7eddcf:	xor    %edx,%edx
  7eddd1:	vzeroupper
  7eddd4:	call   920f00 <MVM_string_equal_at_ignore_case@@Base+0x1d0>
  7eddd9:	jmp    7eef84 <MVM_interp_run@@Base+0x5324>
  7eddde:	mov    0x30(%rsp),%rax
  7edde3:	movzwl 0x2(%r12),%ecx
  7edde9:	mov    (%rax,%rcx,8),%rsi
  7edded:	lea    -0x58733c(%rip),%rcx        # 266ab8 <MVM_running_threads_context@@Base+0x226a90>
  7eddf4:	mov    %r15,%rdi
  7eddf7:	mov    $0x1,%edx
  7eddfc:	vzeroupper
  7eddff:	call   920f00 <MVM_string_equal_at_ignore_case@@Base+0x1d0>
  7ede04:	jmp    7eef84 <MVM_interp_run@@Base+0x5324>
  7ede09:	mov    0x30(%rsp),%rax
  7ede0e:	movzwl 0x2(%r12),%ecx
  7ede14:	mov    (%rax,%rcx,8),%rsi
  7ede18:	lea    -0x5876f7(%rip),%rcx        # 266728 <MVM_running_threads_context@@Base+0x226700>
  7ede1f:	mov    %r15,%rdi
  7ede22:	mov    $0x2,%edx
  7ede27:	vzeroupper
  7ede2a:	call   920f00 <MVM_string_equal_at_ignore_case@@Base+0x1d0>
  7ede2f:	jmp    7eef84 <MVM_interp_run@@Base+0x5324>
  7ede34:	mov    0x30(%rsp),%rax
  7ede39:	movzwl 0x2(%r12),%ecx
  7ede3f:	mov    (%rax,%rcx,8),%rsi
  7ede43:	movzwl 0x4(%r12),%ecx
  7ede49:	mov    (%rax,%rcx,8),%rdx
  7ede4d:	mov    %r15,%rdi
  7ede50:	vzeroupper
  7ede53:	call   9cfd90 <MVM_string_split@plt>
  7ede58:	jmp    7f0052 <MVM_interp_run@@Base+0x63f2>
  7ede5d:	mov    0x30(%rsp),%rax
  7ede62:	movzwl 0x2(%r12),%ecx
  7ede68:	mov    (%rax,%rcx,8),%rsi
  7ede6c:	movzwl 0x4(%r12),%ecx
  7ede72:	mov    (%rax,%rcx,8),%rdx
  7ede76:	mov    %r15,%rdi
  7ede79:	vzeroupper
  7ede7c:	call   9cfda0 <MVM_string_join@plt>
  7ede81:	jmp    7f0052 <MVM_interp_run@@Base+0x63f2>
  7ede86:	mov    0x30(%rsp),%rax
  7ede8b:	movzwl 0x2(%r12),%ecx
  7ede91:	mov    (%rax,%rcx,8),%rsi
  7ede95:	mov    %r15,%rdi
  7ede98:	vzeroupper
  7ede9b:	call   9cfdb0 <MVM_unicode_lookup_by_name@plt>
  7edea0:	cltq
  7edea2:	jmp    7eef84 <MVM_interp_run@@Base+0x5324>
  7edea7:	mov    0x30(%rsp),%rax
  7edeac:	movzwl (%r12),%ecx
  7edeb1:	mov    (%rax,%rcx,8),%r14
  7edeb5:	movzwl 0x2(%r12),%ecx
  7edebb:	mov    (%rax,%rcx,8),%r13
  7edebf:	mov    0x38(%rsp),%rsi
  7edec4:	mov    0x4(%r12),%eax
  7edec9:	mov    0x70(%rsi),%rcx
  7edecd:	mov    (%rcx,%rax,8),%rcx
  7eded1:	test   %rcx,%rcx
  7eded4:	jne    7edee6 <MVM_interp_run@@Base+0x4286>
  7eded6:	mov    %eax,%edx
  7eded8:	mov    %r15,%rdi
  7ededb:	vzeroupper
  7edede:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7edee3:	mov    %rax,%rcx
  7edee6:	mov    %r15,%rdi
  7edee9:	mov    %r14,%rsi
  7edeec:	mov    %r13,%rdx
  7edeef:	vzeroupper
  7edef2:	call   9cfdc0 <MVM_string_char_at_in_string@plt>
  7edef7:	test   %rax,%rax
  7edefa:	js     7edf15 <MVM_interp_run@@Base+0x42b5>
  7edefc:	mov    0x28(%rsp),%rax
  7edf01:	add    $0xc,%rax
  7edf05:	mov    %rax,0x28(%rsp)
  7edf0a:	mov    0x40(%r15),%rax
  7edf0e:	test   %rax,%rax
  7edf11:	jne    7edf30 <MVM_interp_run@@Base+0x42d0>
  7edf13:	jmp    7edf3b <MVM_interp_run@@Base+0x42db>
  7edf15:	mov    0x28(%rsp),%rax
  7edf1a:	mov    0x8(%rax),%eax
  7edf1d:	add    0x48(%rsp),%rax
  7edf22:	mov    %rax,0x28(%rsp)
  7edf27:	mov    0x40(%r15),%rax
  7edf2b:	test   %rax,%rax
  7edf2e:	je     7edf3b <MVM_interp_run@@Base+0x42db>
  7edf30:	mov    %r15,%rdi
  7edf33:	vzeroupper
  7edf36:	call   7ab4b0 <MVMP6str_get_str@@Base+0xf00>
  7edf3b:	mov    0x28(%rsp),%rax
  7edf40:	lea    0x2(%rax),%r12
  7edf44:	movzwl (%rax),%eax
  7edf47:	mov    %r12,0x28(%rsp)
  7edf4c:	mov    %eax,%r13d
  7edf4f:	jmp    *0x0(%rbp,%r13,8)
  7edf54:	mov    0x30(%rsp),%rax
  7edf59:	movzwl (%r12),%ecx
  7edf5e:	mov    (%rax,%rcx,8),%r14
  7edf62:	movzwl 0x2(%r12),%ecx
  7edf68:	mov    (%rax,%rcx,8),%r13
  7edf6c:	mov    0x38(%rsp),%rsi
  7edf71:	mov    0x4(%r12),%eax
  7edf76:	mov    0x70(%rsi),%rcx
  7edf7a:	mov    (%rcx,%rax,8),%rcx
  7edf7e:	test   %rcx,%rcx
  7edf81:	jne    7edf93 <MVM_interp_run@@Base+0x4333>
  7edf83:	mov    %eax,%edx
  7edf85:	mov    %r15,%rdi
  7edf88:	vzeroupper
  7edf8b:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7edf90:	mov    %rax,%rcx
  7edf93:	mov    %r15,%rdi
  7edf96:	mov    %r14,%rsi
  7edf99:	mov    %r13,%rdx
  7edf9c:	vzeroupper
  7edf9f:	call   9cfdc0 <MVM_string_char_at_in_string@plt>
  7edfa4:	cmp    $0xffffffffffffffff,%rax
  7edfa8:	jne    7edf15 <MVM_interp_run@@Base+0x42b5>
  7edfae:	jmp    7edefc <MVM_interp_run@@Base+0x429c>
  7edfb3:	mov    0x30(%rsp),%rax
  7edfb8:	movzwl 0x2(%r12),%ecx
  7edfbe:	mov    (%rax,%rcx,8),%rsi
  7edfc2:	mov    %r15,%rdi
  7edfc5:	vzeroupper
  7edfc8:	call   9cfdd0 <MVM_unicode_name_to_property_code@plt>
  7edfcd:	jmp    7eef84 <MVM_interp_run@@Base+0x5324>
  7edfd2:	mov    0x30(%rsp),%rax
  7edfd7:	movzwl 0x2(%r12),%ecx
  7edfdd:	mov    (%rax,%rcx,8),%r14
  7edfe1:	lea    -0x73(%r14),%rcx
  7edfe5:	cmp    $0xffffffffffffff8e,%rcx
  7edfe9:	jb     7ed135 <MVM_interp_run@@Base+0x34d5>
  7edfef:	movzwl 0x4(%r12),%ecx
  7edff5:	mov    (%rax,%rcx,8),%rsi
  7edff9:	mov    %rsp,%rax
  7edffc:	movl   $0x0,(%rax)
  7ee002:	xor    %eax,%eax
  7ee004:	mov    %eax,%ecx
  7ee006:	lea    0xa0(%rsp),%rdx
  7ee00e:	mov    $0xffffffffffffffff,%r8
  7ee015:	mov    %r15,%rdi
  7ee018:	mov    %rcx,%r9
  7ee01b:	vzeroupper
  7ee01e:	call   9d1bb0 <MVM_string_ascii_encode_substr@plt>
  7ee023:	mov    %rax,%r12
  7ee026:	mov    0xa0(%rsp),%rcx
  7ee02e:	mov    %r15,%rdi
  7ee031:	mov    %r14,%rsi
  7ee034:	mov    %rax,%rdx
  7ee037:	call   92e650 <MVM_unicode_name_to_property_value_code@@Base+0x70>
  7ee03c:	mov    %eax,%ebp
  7ee03e:	mov    %r12,%rdi
  7ee041:	call   9cca80 <mi_free@plt>
  7ee046:	movslq %ebp,%rcx
  7ee049:	lea    0x1e6740(%rip),%rbp        # 9d4790 <MVM_zig_repr_ops@@Base+0xc48>
  7ee050:	mov    0x30(%rsp),%rax
  7ee055:	mov    0x28(%rsp),%r12
  7ee05a:	movzwl (%r12),%edx
  7ee05f:	mov    %rcx,(%rax,%rdx,8)
  7ee063:	mov    0x28(%rsp),%rax
  7ee068:	lea    0x6(%rax),%rcx
  7ee06c:	add    $0x8,%rax
  7ee070:	mov    %rax,%r12
  7ee073:	movzwl (%rcx),%eax
  7ee076:	mov    %r12,0x28(%rsp)
  7ee07b:	mov    %eax,%r13d
  7ee07e:	jmp    *0x0(%rbp,%r13,8)
  7ee083:	mov    0x30(%rsp),%rax
  7ee088:	movzwl 0x2(%r12),%ecx
  7ee08e:	mov    (%rax,%rcx,8),%rsi
  7ee092:	movzwl 0x4(%r12),%ecx
  7ee098:	mov    (%rax,%rcx,8),%rdx
  7ee09c:	movzwl 0x6(%r12),%ecx
  7ee0a2:	mov    (%rax,%rcx,8),%rcx
  7ee0a6:	movzwl 0x8(%r12),%edi
  7ee0ac:	mov    (%rax,%rdi,8),%r8
  7ee0b0:	jmp    7ee0dc <MVM_interp_run@@Base+0x447c>
  7ee0b2:	mov    0x30(%rsp),%rax
  7ee0b7:	movzwl 0x2(%r12),%ecx
  7ee0bd:	mov    (%rax,%rcx,8),%rsi
  7ee0c1:	movzwl 0x4(%r12),%ecx
  7ee0c7:	mov    (%rax,%rcx,8),%rdx
  7ee0cb:	movzwl 0x6(%r12),%eax
  7ee0d1:	mov    %eax,%ecx
  7ee0d3:	movzwl 0x8(%r12),%eax
  7ee0d9:	mov    %eax,%r8d
  7ee0dc:	mov    %r15,%rdi
  7ee0df:	vzeroupper
  7ee0e2:	call   9cfde0 <MVM_string_offset_has_unicode_property_value@plt>
  7ee0e7:	jmp    7f8c85 <MVM_interp_run@@Base+0xf025>
  7ee0ec:	mov    0x30(%rsp),%rax
  7ee0f1:	movzwl 0x2(%r12),%ecx
  7ee0f7:	mov    (%rax,%rcx,8),%rcx
  7ee0fb:	test   %rcx,%rcx
  7ee0fe:	je     7ee136 <MVM_interp_run@@Base+0x44d6>
  7ee100:	testb  $0x1,0xc(%rcx)
  7ee104:	jne    7ea197 <MVM_interp_run@@Base+0x537>
  7ee10a:	mov    0x24(%rcx),%ecx
  7ee10d:	movzwl (%r12),%edx
  7ee112:	mov    %rcx,(%rax,%rdx,8)
  7ee116:	mov    0x28(%rsp),%rax
  7ee11b:	lea    0x4(%rax),%rcx
  7ee11f:	add    $0x6,%rax
  7ee123:	mov    %rax,%r12
  7ee126:	movzwl (%rcx),%eax
  7ee129:	mov    %r12,0x28(%rsp)
  7ee12e:	mov    %eax,%r13d
  7ee131:	jmp    *0x0(%rbp,%r13,8)
  7ee136:	lea    -0x5a286f(%rip),%rsi        # 24b8ce <MVM_running_threads_context@@Base+0x20b8a6>
  7ee13d:	lea    -0x5a635b(%rip),%rdx        # 247de9 <MVM_running_threads_context@@Base+0x207dc1>
  7ee144:	lea    -0x597f7f(%rip),%rcx        # 2561cc <MVM_running_threads_context@@Base+0x2161a4>
  7ee14b:	jmp    7ea1ac <MVM_interp_run@@Base+0x54c>
  7ee150:	mov    0x30(%rsp),%rax
  7ee155:	movzwl 0x2(%r12),%ecx
  7ee15b:	mov    (%rax,%rcx,8),%rsi
  7ee15f:	mov    %r15,%rdi
  7ee162:	vzeroupper
  7ee165:	call   9cfdf0 <MVM_string_chr@plt>
  7ee16a:	jmp    7eef84 <MVM_interp_run@@Base+0x5324>
  7ee16f:	mov    0x30(%rsp),%rax
  7ee174:	movzwl 0x2(%r12),%ecx
  7ee17a:	mov    (%rax,%rcx,8),%rsi
  7ee17e:	test   %rsi,%rsi
  7ee181:	je     7edd61 <MVM_interp_run@@Base+0x4101>
  7ee187:	testb  $0x1,0xc(%rsi)
  7ee18b:	jne    7edd7b <MVM_interp_run@@Base+0x411b>
  7ee191:	cmpl   $0x0,0x24(%rsi)
  7ee195:	je     7ee1e0 <MVM_interp_run@@Base+0x4580>
  7ee197:	xor    %eax,%eax
  7ee199:	mov    %eax,%edx
  7ee19b:	mov    %r15,%rdi
  7ee19e:	vzeroupper
  7ee1a1:	call   91bee0 <MVM_string_substrings_equal_nocheck@@Base+0xb80>
  7ee1a6:	mov    %eax,%ecx
  7ee1a8:	test   %eax,%eax
  7ee1aa:	jns    7ee1d8 <MVM_interp_run@@Base+0x4578>
  7ee1ac:	mov    0x10(%r15),%rcx
  7ee1b0:	mov    0x5b0(%rcx),%rdx
  7ee1b7:	mov    %eax,%esi
  7ee1b9:	not    %esi
  7ee1bb:	mov    0x38(%rdx),%ecx
  7ee1be:	cmp    %esi,%ecx
  7ee1c0:	jbe    7ee26c <MVM_interp_run@@Base+0x460c>
  7ee1c6:	mov    (%rdx),%rax
  7ee1c9:	mov    %esi,%esi
  7ee1cb:	mov    %esi,%ecx
  7ee1cd:	lea    (%rcx,%rcx,8),%rcx
  7ee1d1:	mov    0x8(%rax,%rcx,8),%rax
  7ee1d6:	mov    (%rax),%ecx
  7ee1d8:	movslq %ecx,%rax
  7ee1db:	jmp    7eef84 <MVM_interp_run@@Base+0x5324>
  7ee1e0:	mov    $0xffffffff,%ecx
  7ee1e5:	movslq %ecx,%rax
  7ee1e8:	jmp    7eef84 <MVM_interp_run@@Base+0x5324>
  7ee1ed:	mov    0x30(%rsp),%rax
  7ee1f2:	movzwl 0x2(%r12),%ecx
  7ee1f8:	mov    (%rax,%rcx,8),%rsi
  7ee1fc:	test   %rsi,%rsi
  7ee1ff:	je     7edd61 <MVM_interp_run@@Base+0x4101>
  7ee205:	testb  $0x1,0xc(%rsi)
  7ee209:	jne    7edd7b <MVM_interp_run@@Base+0x411b>
  7ee20f:	movzwl 0x4(%r12),%ecx
  7ee215:	mov    (%rax,%rcx,8),%rdx
  7ee219:	mov    $0xffffffff,%ecx
  7ee21e:	test   %rdx,%rdx
  7ee221:	js     7ee264 <MVM_interp_run@@Base+0x4604>
  7ee223:	mov    0x24(%rsi),%eax
  7ee226:	cmp    %rax,%rdx
  7ee229:	jae    7ee264 <MVM_interp_run@@Base+0x4604>
  7ee22b:	mov    %r15,%rdi
  7ee22e:	vzeroupper
  7ee231:	call   91bee0 <MVM_string_substrings_equal_nocheck@@Base+0xb80>
  7ee236:	mov    %eax,%ecx
  7ee238:	test   %eax,%eax
  7ee23a:	jns    7ee264 <MVM_interp_run@@Base+0x4604>
  7ee23c:	mov    0x10(%r15),%rcx
  7ee240:	mov    0x5b0(%rcx),%rdx
  7ee247:	mov    %eax,%esi
  7ee249:	not    %esi
  7ee24b:	mov    0x38(%rdx),%ecx
  7ee24e:	cmp    %esi,%ecx
  7ee250:	jbe    7ee26c <MVM_interp_run@@Base+0x460c>
  7ee252:	mov    (%rdx),%rax
  7ee255:	mov    %esi,%esi
  7ee257:	mov    %esi,%ecx
  7ee259:	lea    (%rcx,%rcx,8),%rcx
  7ee25d:	mov    0x8(%rax,%rcx,8),%rax
  7ee262:	mov    (%rax),%ecx
  7ee264:	movslq %ecx,%rax
  7ee267:	jmp    7f0052 <MVM_interp_run@@Base+0x63f2>
  7ee26c:	mov    %eax,%edx
  7ee26e:	neg    %edx
  7ee270:	lea    -0x4296a7(%rip),%rsi        # 3c4bd0 <MVM_running_threads_context@@Base+0x384ba8>
  7ee277:	xor    %eax,%eax
  7ee279:	mov    %r15,%rdi
  7ee27c:	call   9cd220 <MVM_oops@plt>
  7ee281:	mov    0x30(%rsp),%rax
  7ee286:	movzwl 0x2(%r12),%ecx
  7ee28c:	mov    (%rax,%rcx,8),%rsi
  7ee290:	movzwl 0x4(%r12),%ecx
  7ee296:	mov    (%rax,%rcx,8),%rdx
  7ee29a:	movzwl 0x6(%r12),%ecx
  7ee2a0:	mov    (%rax,%rcx,8),%rcx
  7ee2a4:	mov    %r15,%rdi
  7ee2a7:	vzeroupper
  7ee2aa:	call   9cfe00 <MVM_string_index_from_end@plt>
  7ee2af:	jmp    7eff11 <MVM_interp_run@@Base+0x62b1>
  7ee2b4:	mov    0x30(%rsp),%rax
  7ee2b9:	movzwl 0x2(%r12),%ecx
  7ee2bf:	mov    (%rax,%rcx,8),%rsi
  7ee2c3:	mov    %r15,%rdi
  7ee2c6:	vzeroupper
  7ee2c9:	call   9cfe10 <MVM_string_escape@plt>
  7ee2ce:	jmp    7eef84 <MVM_interp_run@@Base+0x5324>
  7ee2d3:	mov    0x30(%rsp),%rax
  7ee2d8:	movzwl 0x2(%r12),%ecx
  7ee2de:	mov    (%rax,%rcx,8),%rsi
  7ee2e2:	mov    %r15,%rdi
  7ee2e5:	vzeroupper
  7ee2e8:	call   9cfe20 <MVM_string_flip@plt>
  7ee2ed:	jmp    7eef84 <MVM_interp_run@@Base+0x5324>
  7ee2f2:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ee300:	mov    0x30(%rsp),%rax
  7ee305:	movzwl (%r12),%ecx
  7ee30a:	mov    (%rax,%rcx,8),%rsi
  7ee30e:	movzwl 0x2(%r12),%ecx
  7ee314:	mov    (%rax,%rcx,8),%rdx
  7ee318:	mov    %r15,%rdi
  7ee31b:	vzeroupper
  7ee31e:	call   9cfe30 <MVM_io_set_buffer_size@plt>
  7ee323:	mov    0x28(%rsp),%rax
  7ee328:	lea    0x4(%rax),%rcx
  7ee32c:	add    $0x6,%rax
  7ee330:	mov    %rax,%r12
  7ee333:	movzwl (%rcx),%eax
  7ee336:	mov    %r12,0x28(%rsp)
  7ee33b:	mov    %eax,%r13d
  7ee33e:	jmp    *0x0(%rbp,%r13,8)
  7ee343:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ee350:	mov    0x30(%rsp),%rax
  7ee355:	movzwl 0x4(%r12),%ecx
  7ee35b:	mov    (%rax,%rcx,8),%rsi
  7ee35f:	test   %rsi,%rsi
  7ee362:	je     7ee41f <MVM_interp_run@@Base+0x47bf>
  7ee368:	testb  $0x1,0xc(%rsi)
  7ee36c:	jne    7ee40c <MVM_interp_run@@Base+0x47ac>
  7ee372:	movzwl 0x6(%r12),%ecx
  7ee378:	mov    (%rax,%rcx,8),%rdx
  7ee37c:	test   %rdx,%rdx
  7ee37f:	js     7ee3e1 <MVM_interp_run@@Base+0x4781>
  7ee381:	mov    0x24(%rsi),%ecx
  7ee384:	cmp    %rcx,%rdx
  7ee387:	jae    7ee3e1 <MVM_interp_run@@Base+0x4781>
  7ee389:	movzwl 0x2(%r12),%ecx
  7ee38f:	mov    (%rax,%rcx,8),%r14
  7ee393:	mov    %r15,%rdi
  7ee396:	vzeroupper
  7ee399:	call   91bee0 <MVM_string_substrings_equal_nocheck@@Base+0xb80>
  7ee39e:	mov    %r15,%rdi
  7ee3a1:	mov    %r14,%rsi
  7ee3a4:	mov    %eax,%edx
  7ee3a6:	call   9d1350 <MVM_string_grapheme_is_cclass@plt>
  7ee3ab:	mov    %rax,%rcx
  7ee3ae:	mov    0x30(%rsp),%rax
  7ee3b3:	mov    0x28(%rsp),%r12
  7ee3b8:	movzwl (%r12),%edx
  7ee3bd:	mov    %rcx,(%rax,%rdx,8)
  7ee3c1:	mov    0x28(%rsp),%rax
  7ee3c6:	lea    0x8(%rax),%rcx
  7ee3ca:	add    $0xa,%rax
  7ee3ce:	mov    %rax,%r12
  7ee3d1:	movzwl (%rcx),%eax
  7ee3d4:	mov    %r12,0x28(%rsp)
  7ee3d9:	mov    %eax,%r13d
  7ee3dc:	jmp    *0x0(%rbp,%r13,8)
  7ee3e1:	xor    %ecx,%ecx
  7ee3e3:	movzwl (%r12),%edx
  7ee3e8:	mov    %rcx,(%rax,%rdx,8)
  7ee3ec:	mov    0x28(%rsp),%rax
  7ee3f1:	lea    0x8(%rax),%rcx
  7ee3f5:	add    $0xa,%rax
  7ee3f9:	mov    %rax,%r12
  7ee3fc:	movzwl (%rcx),%eax
  7ee3ff:	mov    %r12,0x28(%rsp)
  7ee404:	mov    %eax,%r13d
  7ee407:	jmp    *0x0(%rbp,%r13,8)
  7ee40c:	lea    -0x5a2b45(%rip),%rsi        # 24b8ce <MVM_running_threads_context@@Base+0x20b8a6>
  7ee413:	lea    -0x5a6f4f(%rip),%rdx        # 2474cb <MVM_running_threads_context@@Base+0x2074a3>
  7ee41a:	jmp    7ea1a5 <MVM_interp_run@@Base+0x545>
  7ee41f:	lea    -0x5a2b58(%rip),%rsi        # 24b8ce <MVM_running_threads_context@@Base+0x20b8a6>
  7ee426:	lea    -0x5a6f62(%rip),%rdx        # 2474cb <MVM_running_threads_context@@Base+0x2074a3>
  7ee42d:	lea    -0x598268(%rip),%rcx        # 2561cc <MVM_running_threads_context@@Base+0x2161a4>
  7ee434:	jmp    7ea1ac <MVM_interp_run@@Base+0x54c>
  7ee439:	mov    0x30(%rsp),%rax
  7ee43e:	movzwl 0x2(%r12),%ecx
  7ee444:	mov    (%rax,%rcx,8),%rsi
  7ee448:	movzwl 0x4(%r12),%ecx
  7ee44e:	mov    (%rax,%rcx,8),%rdx
  7ee452:	movzwl 0x6(%r12),%ecx
  7ee458:	mov    (%rax,%rcx,8),%rcx
  7ee45c:	movzwl 0x8(%r12),%edi
  7ee462:	mov    (%rax,%rdi,8),%r8
  7ee466:	mov    %r15,%rdi
  7ee469:	vzeroupper
  7ee46c:	call   9cfe40 <MVM_string_find_cclass@plt>
  7ee471:	jmp    7f8c85 <MVM_interp_run@@Base+0xf025>
  7ee476:	mov    0x30(%rsp),%rax
  7ee47b:	movzwl 0x2(%r12),%ecx
  7ee481:	mov    (%rax,%rcx,8),%rsi
  7ee485:	movzwl 0x4(%r12),%ecx
  7ee48b:	mov    (%rax,%rcx,8),%rdx
  7ee48f:	movzwl 0x6(%r12),%ecx
  7ee495:	mov    (%rax,%rcx,8),%rcx
  7ee499:	movzwl 0x8(%r12),%edi
  7ee49f:	mov    (%rax,%rdi,8),%r8
  7ee4a3:	mov    %r15,%rdi
  7ee4a6:	vzeroupper
  7ee4a9:	call   9cfe50 <MVM_string_find_not_cclass@plt>
  7ee4ae:	jmp    7f8c85 <MVM_interp_run@@Base+0xf025>
  7ee4b3:	mov    0x30(%rsp),%rax
  7ee4b8:	movzwl 0x2(%r12),%ecx
  7ee4be:	mov    (%rax,%rcx,8),%rsi
  7ee4c2:	movzwl 0x4(%r12),%ecx
  7ee4c8:	mov    (%rax,%rcx,8),%rdx
  7ee4cc:	mov    %r15,%rdi
  7ee4cf:	vzeroupper
  7ee4d2:	call   9cfe60 <MVM_nfa_from_statelist@plt>
  7ee4d7:	jmp    7f0052 <MVM_interp_run@@Base+0x63f2>
  7ee4dc:	nopl   0x0(%rax)
  7ee4e0:	mov    0x30(%rsp),%rax
  7ee4e5:	movzwl 0x2(%r12),%ecx
  7ee4eb:	mov    (%rax,%rcx,8),%rsi
  7ee4ef:	movzwl 0x4(%r12),%ecx
  7ee4f5:	mov    (%rax,%rcx,8),%rdx
  7ee4f9:	movzwl 0x6(%r12),%ecx
  7ee4ff:	mov    (%rax,%rcx,8),%rcx
  7ee503:	add    $0x18,%rsi
  7ee507:	lea    0x2e0(%rsp),%r8
  7ee50f:	mov    %r15,%rdi
  7ee512:	vzeroupper
  7ee515:	call   871d00 <MVM_nfa_run_proto@@Base+0x120>
  7ee51a:	mov    %rax,%r12
  7ee51d:	mov    0x10(%r15),%rax
  7ee521:	mov    0x690(%rax),%rax
  7ee528:	mov    0x10(%rax),%rsi
  7ee52c:	mov    0x10(%rsi),%rax
  7ee530:	mov    %r15,%rdi
  7ee533:	call   *0x8(%rax)
  7ee536:	mov    %rax,0xa0(%rsp)
  7ee53e:	mov    0x10(%rax),%rcx
  7ee542:	mov    0x10(%rcx),%rdx
  7ee546:	mov    0x10(%rdx),%rdx
  7ee54a:	test   %rdx,%rdx
  7ee54d:	je     7ee5b0 <MVM_interp_run@@Base+0x4950>
  7ee54f:	mov    0x60(%r15),%esi
  7ee553:	cmp    $0xf,%rsi
  7ee557:	ja     7ee642 <MVM_interp_run@@Base+0x49e2>
  7ee55d:	mov    0x70(%r15),%r8
  7ee561:	lea    0xa0(%rsp),%r9
  7ee569:	mov    %r9,(%r8,%rsi,8)
  7ee56d:	inc    %esi
  7ee56f:	mov    %esi,0x60(%r15)
  7ee573:	mov    %rdx,%rdi
  7ee576:	mov    %rcx,%rsi
  7ee579:	mov    %rax,%rdx
  7ee57c:	mov    %rdi,%rax
  7ee57f:	lea    0x18(%rdx),%rcx
  7ee583:	mov    %r15,%rdi
  7ee586:	call   *%rax
  7ee588:	decl   0x60(%r15)
  7ee58c:	mov    0xa0(%rsp),%r13
  7ee594:	mov    0x2e0(%rsp),%rbx
  7ee59c:	test   %rbx,%rbx
  7ee59f:	jg     7ee5c0 <MVM_interp_run@@Base+0x4960>
  7ee5a1:	jmp    7ee60c <MVM_interp_run@@Base+0x49ac>
  7ee5a3:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ee5b0:	mov    %rax,%r13
  7ee5b3:	mov    0x2e0(%rsp),%rbx
  7ee5bb:	test   %rbx,%rbx
  7ee5be:	jle    7ee60c <MVM_interp_run@@Base+0x49ac>
  7ee5c0:	mov    %r12,%r15
  7ee5c3:	lea    0x18(%r13),%r14
  7ee5c7:	xor    %eax,%eax
  7ee5c9:	mov    %eax,%r12d
  7ee5cc:	nopl   0x0(%rax)
  7ee5d0:	testb  $0x1,0xc(%r13)
  7ee5d5:	jne    7ee66b <MVM_interp_run@@Base+0x4a0b>
  7ee5db:	mov    (%r15,%r12,8),%r9
  7ee5df:	mov    0x10(%r13),%rsi
  7ee5e3:	mov    0x10(%rsi),%rax
  7ee5e7:	mov    %rsp,%rcx
  7ee5ea:	movl   $0x4,(%rcx)
  7ee5f0:	mov    0x40(%rsp),%rdi
  7ee5f5:	mov    %r13,%rdx
  7ee5f8:	mov    %r14,%rcx
  7ee5fb:	mov    %r12,%r8
  7ee5fe:	call   *0x98(%rax)
  7ee604:	inc    %r12
  7ee607:	cmp    %r12,%rbx
  7ee60a:	jne    7ee5d0 <MVM_interp_run@@Base+0x4970>
  7ee60c:	mov    0x30(%rsp),%rax
  7ee611:	mov    0x28(%rsp),%rcx
  7ee616:	movzwl (%rcx),%ecx
  7ee619:	mov    %r13,(%rax,%rcx,8)
  7ee61d:	mov    0x28(%rsp),%rax
  7ee622:	lea    0x8(%rax),%rcx
  7ee626:	add    $0xa,%rax
  7ee62a:	mov    %rax,%r12
  7ee62d:	mov    0x40(%rsp),%r15
  7ee632:	movzwl (%rcx),%eax
  7ee635:	mov    %r12,0x28(%rsp)
  7ee63a:	mov    %eax,%r13d
  7ee63d:	jmp    *0x0(%rbp,%r13,8)
  7ee642:	lea    0xa0(%rsp),%rsi
  7ee64a:	mov    %r15,%rdi
  7ee64d:	call   7aaf20 <MVMP6str_get_str@@Base+0x970>
  7ee652:	mov    0xa0(%rsp),%rdx
  7ee65a:	mov    0x10(%rdx),%rsi
  7ee65e:	mov    0x10(%rsi),%rax
  7ee662:	mov    0x10(%rax),%rdi
  7ee666:	jmp    7ee57c <MVM_interp_run@@Base+0x491c>
  7ee66b:	lea    -0x594263(%rip),%rsi        # 25a40f <MVM_running_threads_context@@Base+0x21a3e7>
  7ee672:	mov    0x40(%rsp),%rdi
  7ee677:	mov    %r13,%rdx
  7ee67a:	call   9cfa50 <MVM_exception_throw_not_concrete@plt>
  7ee67f:	nop
  7ee680:	mov    0x30(%rsp),%rax
  7ee685:	movzwl (%r12),%ecx
  7ee68a:	mov    (%rax,%rcx,8),%rsi
  7ee68e:	movzwl 0x2(%r12),%ecx
  7ee694:	mov    (%rax,%rcx,8),%rdx
  7ee698:	movzwl 0x4(%r12),%ecx
  7ee69e:	mov    (%rax,%rcx,8),%rcx
  7ee6a2:	movzwl 0x6(%r12),%edi
  7ee6a8:	mov    (%rax,%rdi,8),%r8
  7ee6ac:	movzwl 0x8(%r12),%edi
  7ee6b2:	mov    (%rax,%rdi,8),%r9
  7ee6b6:	movzwl 0xa(%r12),%edi
  7ee6bc:	mov    (%rax,%rdi,8),%rax
  7ee6c0:	mov    %rsp,%rdi
  7ee6c3:	mov    %rax,(%rdi)
  7ee6c6:	mov    %r15,%rdi
  7ee6c9:	vzeroupper
  7ee6cc:	call   9cfe70 <MVM_nfa_run_alt@plt>
  7ee6d1:	mov    0x28(%rsp),%rax
  7ee6d6:	lea    0xc(%rax),%rcx
  7ee6da:	add    $0xe,%rax
  7ee6de:	mov    %rax,%r12
  7ee6e1:	movzwl (%rcx),%eax
  7ee6e4:	mov    %r12,0x28(%rsp)
  7ee6e9:	mov    %eax,%r13d
  7ee6ec:	jmp    *0x0(%rbp,%r13,8)
  7ee6f1:	mov    0x30(%rsp),%rax
  7ee6f6:	movzwl 0x2(%r12),%ecx
  7ee6fc:	mov    (%rax,%rcx,8),%rsi
  7ee700:	movzwl 0x4(%r12),%ecx
  7ee706:	mov    (%rax,%rcx,8),%rdx
  7ee70a:	movzwl 0x6(%r12),%ecx
  7ee710:	mov    (%rax,%rcx,8),%rcx
  7ee714:	movzwl 0x8(%r12),%edi
  7ee71a:	mov    (%rax,%rdi,8),%r8
  7ee71e:	mov    %r15,%rdi
  7ee721:	vzeroupper
  7ee724:	call   9cfe80 <MVM_radix@plt>
  7ee729:	jmp    7f8c85 <MVM_interp_run@@Base+0xf025>
  7ee72e:	mov    0x30(%rsp),%rax
  7ee733:	movzwl 0x2(%r12),%ecx
  7ee739:	mov    (%rax,%rcx,8),%rsi
  7ee73d:	movzwl 0x4(%r12),%ecx
  7ee743:	mov    (%rax,%rcx,8),%rdx
  7ee747:	movzwl 0x6(%r12),%ecx
  7ee74d:	mov    (%rax,%rcx,8),%rcx
  7ee751:	xor    %eax,%eax
  7ee753:	mov    %eax,%r8d
  7ee756:	mov    $0x1,%r9d
  7ee75c:	mov    %r15,%rdi
  7ee75f:	vzeroupper
  7ee762:	call   9d0900 <MVM_string_encode_to_buf_config@plt>
  7ee767:	jmp    7eff11 <MVM_interp_run@@Base+0x62b1>
  7ee76c:	mov    0x30(%rsp),%rax
  7ee771:	movzwl 0x2(%r12),%ecx
  7ee777:	mov    (%rax,%rcx,8),%rsi
  7ee77b:	movzwl 0x4(%r12),%ecx
  7ee781:	mov    (%rax,%rcx,8),%rdx
  7ee785:	xor    %eax,%eax
  7ee787:	mov    %eax,%ecx
  7ee789:	mov    $0x1,%r8d
  7ee78f:	mov    %r15,%rdi
  7ee792:	vzeroupper
  7ee795:	call   9d0910 <MVM_string_decode_from_buf_config@plt>
  7ee79a:	jmp    7f0052 <MVM_interp_run@@Base+0x63f2>
  7ee79f:	mov    0x30(%rsp),%rax
  7ee7a4:	movzwl 0x2(%r12),%ecx
  7ee7aa:	mov    (%rax,%rcx,8),%rcx
  7ee7ae:	test   %rcx,%rcx
  7ee7b1:	je     7ee7ef <MVM_interp_run@@Base+0x4b8f>
  7ee7b3:	testb  $0x1,0xc(%rcx)
  7ee7b7:	jne    7ee7ef <MVM_interp_run@@Base+0x4b8f>
  7ee7b9:	xor    %edx,%edx
  7ee7bb:	cmpl   $0x0,0x24(%rcx)
  7ee7bf:	setne  %cl
  7ee7c2:	mov    %cl,%dl
  7ee7c4:	mov    %edx,%ecx
  7ee7c6:	movzwl (%r12),%edx
  7ee7cb:	mov    %rcx,(%rax,%rdx,8)
  7ee7cf:	mov    0x28(%rsp),%rax
  7ee7d4:	lea    0x4(%rax),%rcx
  7ee7d8:	add    $0x6,%rax
  7ee7dc:	mov    %rax,%r12
  7ee7df:	movzwl (%rcx),%eax
  7ee7e2:	mov    %r12,0x28(%rsp)
  7ee7e7:	mov    %eax,%r13d
  7ee7ea:	jmp    *0x0(%rbp,%r13,8)
  7ee7ef:	xor    %ecx,%ecx
  7ee7f1:	movzwl (%r12),%edx
  7ee7f6:	mov    %rcx,(%rax,%rdx,8)
  7ee7fa:	mov    0x28(%rsp),%rax
  7ee7ff:	lea    0x4(%rax),%rcx
  7ee803:	add    $0x6,%rax
  7ee807:	mov    %rax,%r12
  7ee80a:	movzwl (%rcx),%eax
  7ee80d:	mov    %r12,0x28(%rsp)
  7ee812:	mov    %eax,%r13d
  7ee815:	jmp    *0x0(%rbp,%r13,8)
  7ee81a:	nopw   0x0(%rax,%rax,1)
  7ee820:	mov    0x30(%rsp),%rax
  7ee825:	movzwl 0x2(%r12),%ecx
  7ee82b:	mov    (%rax,%rcx,8),%rcx
  7ee82f:	mov    $0x1,%edx
  7ee834:	test   %rcx,%rcx
  7ee837:	je     7ee84a <MVM_interp_run@@Base+0x4bea>
  7ee839:	testb  $0x1,0xc(%rcx)
  7ee83d:	jne    7ee84a <MVM_interp_run@@Base+0x4bea>
  7ee83f:	xor    %edx,%edx
  7ee841:	cmpl   $0x0,0x24(%rcx)
  7ee845:	sete   %cl
  7ee848:	mov    %cl,%dl
  7ee84a:	movzwl (%r12),%ecx
  7ee84f:	mov    %rdx,(%rax,%rcx,8)
  7ee853:	mov    0x28(%rsp),%rax
  7ee858:	lea    0x4(%rax),%rcx
  7ee85c:	add    $0x6,%rax
  7ee860:	mov    %rax,%r12
  7ee863:	movzwl (%rcx),%eax
  7ee866:	mov    %r12,0x28(%rsp)
  7ee86b:	mov    %eax,%r13d
  7ee86e:	jmp    *0x0(%rbp,%r13,8)
  7ee873:	mov    0x10(%r15),%rax
  7ee877:	mov    0x708(%rax),%rax
  7ee87e:	jmp    7ec6f6 <MVM_interp_run@@Base+0x2a96>
  7ee883:	mov    0x30(%rsp),%rax
  7ee888:	movzwl 0x2(%r12),%ecx
  7ee88e:	mov    (%rax,%rcx,8),%rcx
  7ee892:	test   %rcx,%rcx
  7ee895:	je     7ee8d5 <MVM_interp_run@@Base+0x4c75>
  7ee897:	mov    0x10(%r15),%rdx
  7ee89b:	xor    %esi,%esi
  7ee89d:	cmp    0x708(%rdx),%rcx
  7ee8a4:	sete   %cl
  7ee8a7:	mov    %cl,%sil
  7ee8aa:	mov    %esi,%ecx
  7ee8ac:	movzwl (%r12),%edx
  7ee8b1:	mov    %rcx,(%rax,%rdx,8)
  7ee8b5:	mov    0x28(%rsp),%rax
  7ee8ba:	lea    0x4(%rax),%rcx
  7ee8be:	add    $0x6,%rax
  7ee8c2:	mov    %rax,%r12
  7ee8c5:	movzwl (%rcx),%eax
  7ee8c8:	mov    %r12,0x28(%rsp)
  7ee8cd:	mov    %eax,%r13d
  7ee8d0:	jmp    *0x0(%rbp,%r13,8)
  7ee8d5:	mov    $0x1,%ecx
  7ee8da:	movzwl (%r12),%edx
  7ee8df:	mov    %rcx,(%rax,%rdx,8)
  7ee8e3:	mov    0x28(%rsp),%rax
  7ee8e8:	lea    0x4(%rax),%rcx
  7ee8ec:	add    $0x6,%rax
  7ee8f0:	mov    %rax,%r12
  7ee8f3:	movzwl (%rcx),%eax
  7ee8f6:	mov    %r12,0x28(%rsp)
  7ee8fb:	mov    %eax,%r13d
  7ee8fe:	jmp    *0x0(%rbp,%r13,8)
  7ee903:	mov    0x30(%rsp),%rax
  7ee908:	movzwl (%r12),%ecx
  7ee90d:	mov    (%rax,%rcx,8),%rax
  7ee911:	test   %rax,%rax
  7ee914:	je     7ee92d <MVM_interp_run@@Base+0x4ccd>
  7ee916:	mov    0x10(%r15),%rcx
  7ee91a:	cmp    0x708(%rcx),%rax
  7ee921:	je     7ee92d <MVM_interp_run@@Base+0x4ccd>
  7ee923:	mov    0x2(%r12),%eax
  7ee928:	jmp    7edf1d <MVM_interp_run@@Base+0x42bd>
  7ee92d:	add    $0x6,%r12
  7ee931:	mov    %r12,%rax
  7ee934:	mov    %rax,0x28(%rsp)
  7ee939:	mov    0x40(%r15),%rax
  7ee93d:	test   %rax,%rax
  7ee940:	jne    7edf30 <MVM_interp_run@@Base+0x42d0>
  7ee946:	jmp    7edf3b <MVM_interp_run@@Base+0x42db>
  7ee94b:	nopl   0x0(%rax,%rax,1)
  7ee950:	mov    0x30(%rsp),%rax
  7ee955:	movzwl 0x2(%r12),%ecx
  7ee95b:	mov    (%rax,%rcx,8),%rax
  7ee95f:	mov    0x10(%rax),%rsi
  7ee963:	mov    0x10(%rsi),%rax
  7ee967:	mov    %r15,%rdi
  7ee96a:	vzeroupper
  7ee96d:	call   *0x8(%rax)
  7ee970:	mov    0x30(%rsp),%rcx
  7ee975:	mov    0x28(%rsp),%rdx
  7ee97a:	movzwl (%rdx),%edx
  7ee97d:	mov    %rax,(%rcx,%rdx,8)
  7ee981:	mov    0x10(%rax),%rsi
  7ee985:	mov    0x10(%rsi),%rcx
  7ee989:	mov    0x10(%rcx),%r8
  7ee98d:	test   %r8,%r8
  7ee990:	je     7ee9a2 <MVM_interp_run@@Base+0x4d42>
  7ee992:	mov    %rax,%rdx
  7ee995:	mov    %rax,%rcx
  7ee998:	add    $0x18,%rcx
  7ee99c:	mov    %r15,%rdi
  7ee99f:	call   *%r8
  7ee9a2:	mov    0x28(%rsp),%rax
  7ee9a7:	lea    0x4(%rax),%rcx
  7ee9ab:	add    $0x6,%rax
  7ee9af:	mov    %rax,%r12
  7ee9b2:	movzwl (%rcx),%eax
  7ee9b5:	mov    %r12,0x28(%rsp)
  7ee9ba:	mov    %eax,%r13d
  7ee9bd:	jmp    *0x0(%rbp,%r13,8)
  7ee9c2:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ee9d0:	mov    0x30(%rsp),%rcx
  7ee9d5:	movzwl 0x2(%r12),%eax
  7ee9db:	mov    (%rcx,%rax,8),%rax
  7ee9df:	mov    %rax,0x288(%rsp)
  7ee9e7:	testb  $0x1,0xc(%rax)
  7ee9eb:	jne    7eea99 <MVM_interp_run@@Base+0x4e39>
  7ee9f1:	mov    0x60(%r15),%ecx
  7ee9f5:	cmp    $0xf,%rcx
  7ee9f9:	ja     7eea79 <MVM_interp_run@@Base+0x4e19>
  7ee9fb:	mov    0x70(%r15),%rsi
  7ee9ff:	lea    0x288(%rsp),%rdi
  7eea07:	mov    %rdi,(%rsi,%rcx,8)
  7eea0b:	inc    %ecx
  7eea0d:	mov    %ecx,0x60(%r15)
  7eea11:	mov    0x10(%rax),%rsi
  7eea15:	mov    0x10(%rsi),%rax
  7eea19:	mov    %r15,%rdi
  7eea1c:	vzeroupper
  7eea1f:	call   *0x8(%rax)
  7eea22:	mov    0x30(%rsp),%rcx
  7eea27:	mov    0x28(%rsp),%rdx
  7eea2c:	movzwl (%rdx),%edx
  7eea2f:	mov    %rax,(%rcx,%rdx,8)
  7eea33:	mov    0x288(%rsp),%rdx
  7eea3b:	mov    0x10(%rdx),%rsi
  7eea3f:	mov    0x10(%rsi),%r9
  7eea43:	add    $0x18,%rdx
  7eea47:	lea    0x18(%rax),%r8
  7eea4b:	mov    %r15,%rdi
  7eea4e:	mov    %rax,%rcx
  7eea51:	call   *0x18(%r9)
  7eea55:	decl   0x60(%r15)
  7eea59:	mov    0x28(%rsp),%rax
  7eea5e:	lea    0x4(%rax),%rcx
  7eea62:	add    $0x6,%rax
  7eea66:	mov    %rax,%r12
  7eea69:	movzwl (%rcx),%eax
  7eea6c:	mov    %r12,0x28(%rsp)
  7eea71:	mov    %eax,%r13d
  7eea74:	jmp    *0x0(%rbp,%r13,8)
  7eea79:	lea    0x288(%rsp),%rsi
  7eea81:	mov    %r15,%rdi
  7eea84:	vzeroupper
  7eea87:	call   7aaf20 <MVMP6str_get_str@@Base+0x970>
  7eea8c:	mov    0x288(%rsp),%rax
  7eea94:	jmp    7eea11 <MVM_interp_run@@Base+0x4db1>
  7eea99:	movzwl (%r12),%edx
  7eea9e:	jmp    7eef91 <MVM_interp_run@@Base+0x5331>
  7eeaa3:	mov    0x30(%rsp),%rax
  7eeaa8:	movzwl 0x2(%r12),%ecx
  7eeaae:	mov    (%rax,%rcx,8),%rcx
  7eeab2:	test   %rcx,%rcx
  7eeab5:	jne    7eeae2 <MVM_interp_run@@Base+0x4e82>
  7eeab7:	xor    %ecx,%ecx
  7eeab9:	movzwl (%r12),%edx
  7eeabe:	mov    %rcx,(%rax,%rdx,8)
  7eeac2:	mov    0x28(%rsp),%rax
  7eeac7:	lea    0x4(%rax),%rcx
  7eeacb:	add    $0x6,%rax
  7eeacf:	mov    %rax,%r12
  7eead2:	movzwl (%rcx),%eax
  7eead5:	mov    %r12,0x28(%rsp)
  7eeada:	mov    %eax,%r13d
  7eeadd:	jmp    *0x0(%rbp,%r13,8)
  7eeae2:	mov    0xc(%rcx),%ecx
  7eeae5:	not    %ecx
  7eeae7:	and    $0x1,%ecx
  7eeaea:	movzwl (%r12),%edx
  7eeaef:	mov    %rcx,(%rax,%rdx,8)
  7eeaf3:	mov    0x28(%rsp),%rax
  7eeaf8:	lea    0x4(%rax),%rcx
  7eeafc:	add    $0x6,%rax
  7eeb00:	mov    %rax,%r12
  7eeb03:	movzwl (%rcx),%eax
  7eeb06:	mov    %r12,0x28(%rsp)
  7eeb0b:	mov    %eax,%r13d
  7eeb0e:	jmp    *0x0(%rbp,%r13,8)
  7eeb13:	mov    0x30(%rsp),%rax
  7eeb18:	movzwl 0x2(%r12),%ecx
  7eeb1e:	mov    (%rax,%rcx,8),%rsi
  7eeb22:	mov    0x10(%rsi),%rcx
  7eeb26:	mov    0x10(%rcx),%rcx
  7eeb2a:	mov    0x158(%rcx),%rcx
  7eeb31:	test   %rcx,%rcx
  7eeb34:	je     7eec48 <MVM_interp_run@@Base+0x4fe8>
  7eeb3a:	movzwl 0x4(%r12),%edx
  7eeb40:	mov    (%rax,%rdx,8),%rdx
  7eeb44:	mov    %r15,%rdi
  7eeb47:	vzeroupper
  7eeb4a:	call   *%rcx
  7eeb4c:	mov    0x30(%rsp),%rax
  7eeb51:	mov    0x28(%rsp),%rcx
  7eeb56:	movzwl 0x2(%rcx),%edx
  7eeb5a:	mov    (%rax,%rdx,8),%rdx
  7eeb5e:	movzwl (%rcx),%ecx
  7eeb61:	mov    %rdx,(%rax,%rcx,8)
  7eeb65:	mov    0x30(%rsp),%rcx
  7eeb6a:	mov    0x28(%rsp),%rax
  7eeb6f:	movzwl (%rax),%edx
  7eeb72:	mov    (%rcx,%rdx,8),%rsi
  7eeb76:	cmpl   $0x0,(%rsi)
  7eeb79:	je     7eeb92 <MVM_interp_run@@Base+0x4f32>
  7eeb7b:	mov    0x10(%rsi),%rcx
  7eeb7f:	testb  $0x40,0x26(%rcx)
  7eeb83:	jne    7eeb92 <MVM_interp_run@@Base+0x4f32>
  7eeb85:	mov    %r15,%rdi
  7eeb88:	call   9d1540 <MVM_sc_wb_hit_obj@plt>
  7eeb8d:	mov    0x28(%rsp),%rax
  7eeb92:	add    $0x6,%rax
  7eeb96:	mov    %rax,0x28(%rsp)
  7eeb9b:	mov    0x10(%r15),%rax
  7eeb9f:	cmpl   $0x0,0xadc(%rax)
  7eeba6:	je     7eebb0 <MVM_interp_run@@Base+0x4f50>
  7eeba8:	mov    %r15,%rdi
  7eebab:	call   9d1a20 <MVM_profiler_log_deopt_all@plt>
  7eebb0:	mov    0x298(%rsp),%rcx
  7eebb8:	nopl   0x0(%rax,%rax,1)
  7eebc0:	mov    (%rcx),%rax
  7eebc3:	test   %rax,%rax
  7eebc6:	je     7edf3b <MVM_interp_run@@Base+0x42db>
  7eebcc:	mov    0x8(%rax),%ecx
  7eebcf:	mov    $0x3c,%edx
  7eebd4:	bt     %ecx,%edx
  7eebd7:	mov    %rax,%rcx
  7eebda:	jae    7eebc0 <MVM_interp_run@@Base+0x4f60>
  7eebdc:	jmp    7eec43 <MVM_interp_run@@Base+0x4fe3>
  7eebde:	xchg   %ax,%ax
  7eebe0:	mov    (%rdx),%rax
  7eebe3:	test   %rax,%rax
  7eebe6:	je     7edf3b <MVM_interp_run@@Base+0x42db>
  7eebec:	movzbl 0x8(%rax),%ecx
  7eebf0:	mov    $0x3c,%edx
  7eebf5:	bt     %ecx,%edx
  7eebf8:	mov    %rax,%rdx
  7eebfb:	jae    7eebe0 <MVM_interp_run@@Base+0x4f80>
  7eebfd:	mov    %ecx,%edx
  7eebff:	add    $0xfffffffe,%edx
  7eec02:	cmp    $0x3,%edx
  7eec05:	ja     7fd529 <MVM_interp_run@@Base+0x138c9>
  7eec0b:	lea    -0x40d4ba(%rip),%rsi        # 3e1758 <ltm_prime_tab@@Base+0x8d58>
  7eec12:	movslq (%rsi,%rdx,4),%rdi
  7eec16:	add    %rsi,%rdi
  7eec19:	mov    %rax,%rdx
  7eec1c:	jmp    *%rdi
  7eec1e:	mov    0x10(%rax),%rdx
  7eec22:	cmpq   $0x0,0x70(%rdx)
  7eec27:	mov    %rax,%rdx
  7eec2a:	jne    7eec3c <MVM_interp_run@@Base+0x4fdc>
  7eec2c:	jmp    7eebe0 <MVM_interp_run@@Base+0x4f80>
  7eec2e:	lea    0x10(%rax),%rdx
  7eec32:	cmpq   $0x0,0x70(%rdx)
  7eec37:	mov    %rax,%rdx
  7eec3a:	je     7eebe0 <MVM_interp_run@@Base+0x4f80>
  7eec3c:	mov    %cl,0x9(%rax)
  7eec3f:	movb   $0x5,0x8(%rax)
  7eec43:	mov    %rax,%rdx
  7eec46:	jmp    7eebe0 <MVM_interp_run@@Base+0x4f80>
  7eec48:	lea    -0x58ee40(%rip),%rsi        # 25fe0f <MVM_running_threads_context@@Base+0x21fde7>
  7eec4f:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7eec54:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7eec60:	mov    0x30(%rsp),%rsi
  7eec65:	movzwl 0x2(%r12),%eax
  7eec6b:	mov    (%rsi,%rax,8),%rcx
  7eec6f:	movzwl (%r12),%eax
  7eec74:	lea    (%rsi,%rax,8),%rax
  7eec78:	test   %rcx,%rcx
  7eec7b:	je     7eedce <MVM_interp_run@@Base+0x516e>
  7eec81:	mov    0x10(%r15),%rdx
  7eec85:	cmp    0x708(%rdx),%rcx
  7eec8c:	je     7eedce <MVM_interp_run@@Base+0x516e>
  7eec92:	mov    0x10(%rcx),%rcx
  7eec96:	mov    0x28(%rcx),%rdx
  7eec9a:	test   %rdx,%rdx
  7eec9d:	je     7eecf0 <MVM_interp_run@@Base+0x5090>
  7eec9f:	movzwl 0x4(%r12),%edi
  7eeca5:	mov    (%rsi,%rdi,8),%rsi
  7eeca9:	movzwl 0x24(%rcx),%edi
  7eecad:	test   %rdi,%rdi
  7eecb0:	je     7eecd2 <MVM_interp_run@@Base+0x5072>
  7eecb2:	xor    %r8d,%r8d
  7eecb5:	data16 cs nopw 0x0(%rax,%rax,1)
  7eecc0:	cmp    %rsi,(%rdx,%r8,8)
  7eecc4:	je     7eeddc <MVM_interp_run@@Base+0x517c>
  7eecca:	inc    %r8
  7eeccd:	cmp    %r8,%rdi
  7eecd0:	jne    7eecc0 <MVM_interp_run@@Base+0x5060>
  7eecd2:	testb  $0x1,0x26(%rcx)
  7eecd6:	jne    7eecf0 <MVM_interp_run@@Base+0x5090>
  7eecd8:	mov    0x10(%rsi),%rcx
  7eecdc:	testb  $0x2,0x26(%rcx)
  7eece0:	je     7eedce <MVM_interp_run@@Base+0x516e>
  7eece6:	cs nopw 0x0(%rax,%rax,1)
  7eecf0:	mov    0x1a8(%r15),%r8
  7eecf7:	mov    0x30(%r8),%rdi
  7eecfb:	mov    0x20(%rdi),%rcx
  7eecff:	mov    0xc8(%rcx),%rcx
  7eed06:	test   %rcx,%rcx
  7eed09:	je     7eedaa <MVM_interp_run@@Base+0x514a>
  7eed0f:	mov    0x130(%rcx),%rcx
  7eed16:	test   %rcx,%rcx
  7eed19:	je     7eedaa <MVM_interp_run@@Base+0x514a>
  7eed1f:	lea    0x2(%r12),%r9
  7eed24:	mov    0x48(%rsp),%r10
  7eed29:	mov    %r12,%rdx
  7eed2c:	sub    %r10,%rdx
  7eed2f:	add    $0xfffffffffffffffe,%rdx
  7eed33:	movzbl 0x34(%rdi),%esi
  7eed37:	sarx   %rsi,%rdx,%rdx
  7eed3c:	mov    0x28(%rdi),%r11
  7eed40:	mov    %edx,%edx
  7eed42:	lea    (%r11,%rdx,8),%rsi
  7eed46:	mov    (%r11,%rdx,8),%rdx
  7eed4a:	mov    %r12d,%r11d
  7eed4d:	sub    %r10d,%r11d
  7eed50:	add    $0xfffffffe,%r11d
  7eed54:	mov    %rax,0x80(%r8)
  7eed5b:	movb   $0x2,0x88(%r8)
  7eed63:	add    $0x6,%r12
  7eed67:	mov    %r12,0x28(%rsp)
  7eed6c:	mov    %r12,0x78(%r8)
  7eed70:	mov    0x18(%r8),%rax
  7eed74:	mov    %rsp,%r8
  7eed77:	mov    %r11d,0x10(%r8)
  7eed7b:	mov    %rdi,0x8(%r8)
  7eed7f:	mov    %rax,(%r8)
  7eed82:	lea    0x2d59b7(%rip),%r8        # ac4740 <s_mp_rand_source@@Base+0x4bb0>
  7eed89:	mov    %r15,%rdi
  7eed8c:	vzeroupper
  7eed8f:	call   *(%rdx)
  7eed91:	mov    0x28(%rsp),%rax
  7eed96:	lea    0x2(%rax),%r12
  7eed9a:	movzwl (%rax),%eax
  7eed9d:	mov    %r12,0x28(%rsp)
  7eeda2:	mov    %eax,%r13d
  7eeda5:	jmp    *0x0(%rbp,%r13,8)
  7eedaa:	movq   $0x0,(%rax)
  7eedb1:	mov    0x28(%rsp),%rax
  7eedb6:	add    $0x6,%rax
  7eedba:	lea    0x2(%rax),%r12
  7eedbe:	movzwl (%rax),%eax
  7eedc1:	mov    %r12,0x28(%rsp)
  7eedc6:	mov    %eax,%r13d
  7eedc9:	jmp    *0x0(%rbp,%r13,8)
  7eedce:	xor    %ecx,%ecx
  7eedd0:	mov    %rcx,(%rax)
  7eedd3:	add    $0x6,%r12
  7eedd7:	jmp    7f5f0f <MVM_interp_run@@Base+0xc2af>
  7eeddc:	mov    $0x1,%ecx
  7eede1:	jmp    7eedd0 <MVM_interp_run@@Base+0x5170>
  7eede3:	mov    0x30(%rsp),%rax
  7eede8:	movzwl 0x2(%r12),%ecx
  7eedee:	mov    (%rax,%rcx,8),%rcx
  7eedf2:	test   %rcx,%rcx
  7eedf5:	je     7ee7ef <MVM_interp_run@@Base+0x4b8f>
  7eedfb:	mov    0x10(%rcx),%rsi
  7eedff:	mov    0x10(%rsi),%rax
  7eee03:	mov    %r15,%rdi
  7eee06:	vzeroupper
  7eee09:	call   *0x150(%rax)
  7eee0f:	movzwl 0x6(%rax),%eax
  7eee13:	mov    %eax,%ecx
  7eee15:	mov    0x30(%rsp),%rax
  7eee1a:	mov    0x28(%rsp),%r12
  7eee1f:	movzwl (%r12),%edx
  7eee24:	mov    %rcx,(%rax,%rdx,8)
  7eee28:	mov    0x28(%rsp),%rax
  7eee2d:	lea    0x4(%rax),%rcx
  7eee31:	add    $0x6,%rax
  7eee35:	mov    %rax,%r12
  7eee38:	movzwl (%rcx),%eax
  7eee3b:	mov    %r12,0x28(%rsp)
  7eee40:	mov    %eax,%r13d
  7eee43:	jmp    *0x0(%rbp,%r13,8)
  7eee48:	mov    0x30(%rsp),%rax
  7eee4d:	movzwl 0x2(%r12),%ecx
  7eee53:	mov    (%rax,%rcx,8),%rax
  7eee57:	mov    0x10(%rax),%r12
  7eee5b:	mov    0x70(%r12),%rax
  7eee60:	test   %rax,%rax
  7eee63:	jne    7eef84 <MVM_interp_run@@Base+0x5324>
  7eee69:	mov    0x88(%r12),%rsi
  7eee71:	test   %rsi,%rsi
  7eee74:	je     7eef16 <MVM_interp_run@@Base+0x52b6>
  7eee7a:	mov    0x90(%r12),%eax
  7eee82:	mov    %eax,%edx
  7eee84:	mov    0x18(%rsi),%rcx
  7eee88:	cmp    %rdx,0x10(%rcx)
  7eee8c:	jle    7eef29 <MVM_interp_run@@Base+0x52c9>
  7eee92:	mov    0x20(%rcx),%rax
  7eee96:	mov    (%rax,%rdx,8),%rbx
  7eee9a:	test   %rbx,%rbx
  7eee9d:	je     7eeeb7 <MVM_interp_run@@Base+0x5257>
  7eee9f:	mov    0x90(%rcx),%rcx
  7eeea6:	test   %rcx,%rcx
  7eeea9:	je     7eeec5 <MVM_interp_run@@Base+0x5265>
  7eeeab:	mov    0xf0(%rcx),%rcx
  7eeeb2:	test   %rcx,%rcx
  7eeeb5:	je     7eef23 <MVM_interp_run@@Base+0x52c3>
  7eeeb7:	mov    %r15,%rdi
  7eeeba:	vzeroupper
  7eeebd:	call   9d1550 <MVM_serialization_demand_object@plt>
  7eeec2:	mov    %rax,%rbx
  7eeec5:	movzbl 0xd(%r12),%eax
  7eeecb:	test   $0x2,%al
  7eeecd:	sete   %cl
  7eeed0:	test   %rbx,%rbx
  7eeed3:	sete   %dl
  7eeed6:	or     %cl,%dl
  7eeed8:	jne    7eef09 <MVM_interp_run@@Base+0x52a9>
  7eeeda:	movzbl 0xd(%rbx),%ecx
  7eeede:	test   $0x2,%cl
  7eeee1:	jne    7eeeff <MVM_interp_run@@Base+0x529f>
  7eeee3:	test   $0x4,%al
  7eeee5:	jne    7eeef9 <MVM_interp_run@@Base+0x5299>
  7eeee7:	mov    %r15,%rdi
  7eeeea:	mov    %r12,%rsi
  7eeeed:	vzeroupper
  7eeef0:	call   7aaca0 <MVMP6str_get_str@@Base+0x6f0>
  7eeef5:	movzbl 0xd(%rbx),%ecx
  7eeef9:	or     $0x20,%cl
  7eeefc:	mov    %cl,0xd(%rbx)
  7eeeff:	mov    %rbx,0x70(%r12)
  7eef04:	mov    %rbx,%rax
  7eef07:	jmp    7eef84 <MVM_interp_run@@Base+0x5324>
  7eef09:	mov    %rbx,0x70(%r12)
  7eef0e:	mov    %rbx,%rax
  7eef11:	test   %rbx,%rbx
  7eef14:	jne    7eef84 <MVM_interp_run@@Base+0x5324>
  7eef16:	mov    0x10(%r15),%rax
  7eef1a:	mov    0x708(%rax),%rax
  7eef21:	jmp    7eef84 <MVM_interp_run@@Base+0x5324>
  7eef23:	mov    (%rax,%rdx,8),%rbx
  7eef27:	jmp    7eeec5 <MVM_interp_run@@Base+0x5265>
  7eef29:	mov    0x8(%rcx),%rsi
  7eef2d:	mov    %r15,%rdi
  7eef30:	mov    %rdx,%r14
  7eef33:	vzeroupper
  7eef36:	call   9cd280 <MVM_string_utf8_encode_C_string@plt>
  7eef3b:	mov    %rax,0xa0(%rsp)
  7eef43:	movq   $0x0,0xa8(%rsp)
  7eef4f:	lea    -0x41f88d(%rip),%rdx        # 3cf6c9 <MVM_running_threads_context@@Base+0x38f6a1>
  7eef56:	xor    %ecx,%ecx
  7eef58:	mov    %ecx,%r8d
  7eef5b:	lea    0xa0(%rsp),%rsi
  7eef63:	jmp    7f2eeb <MVM_interp_run@@Base+0x928b>
  7eef68:	mov    0x1a8(%r15),%rsi
  7eef6f:	add    $0x40,%rsi
  7eef73:	movzwl 0x2(%r12),%edx
  7eef79:	mov    %r15,%rdi
  7eef7c:	vzeroupper
  7eef7f:	call   9cf6f0 <MVM_args_get_required_pos_int@plt>
  7eef84:	mov    0x30(%rsp),%rcx
  7eef89:	mov    0x28(%rsp),%rdx
  7eef8e:	movzwl (%rdx),%edx
  7eef91:	mov    %rax,(%rcx,%rdx,8)
  7eef95:	mov    0x28(%rsp),%rax
  7eef9a:	lea    0x4(%rax),%rcx
  7eef9e:	add    $0x6,%rax
  7eefa2:	mov    %rax,%r12
  7eefa5:	movzwl (%rcx),%eax
  7eefa8:	mov    %r12,0x28(%rsp)
  7eefad:	mov    %eax,%r13d
  7eefb0:	jmp    *0x0(%rbp,%r13,8)
  7eefb5:	mov    0x30(%rsp),%rax
  7eefba:	movzwl 0x2(%r12),%ecx
  7eefc0:	mov    (%rax,%rcx,8),%rcx
  7eefc4:	mov    0x10(%rcx),%rcx
  7eefc8:	mov    0x60(%rcx),%rcx
  7eefcc:	movzwl (%r12),%edx
  7eefd1:	mov    %rcx,(%rax,%rdx,8)
  7eefd5:	mov    0x28(%rsp),%rax
  7eefda:	lea    0x4(%rax),%rcx
  7eefde:	add    $0x6,%rax
  7eefe2:	mov    %rax,%r12
  7eefe5:	movzwl (%rcx),%eax
  7eefe8:	mov    %r12,0x28(%rsp)
  7eefed:	mov    %eax,%r13d
  7eeff0:	jmp    *0x0(%rbp,%r13,8)
  7eeff5:	mov    0x30(%rsp),%rax
  7eeffa:	movzwl 0x2(%r12),%ecx
  7ef000:	mov    (%rax,%rcx,8),%rcx
  7ef004:	mov    0x10(%rcx),%rcx
  7ef008:	mov    0x68(%rcx),%rcx
  7ef00c:	test   %rcx,%rcx
  7ef00f:	jne    7ec9b0 <MVM_interp_run@@Base+0x2d50>
  7ef015:	mov    0x10(%r15),%rcx
  7ef019:	mov    0x708(%rcx),%rcx
  7ef020:	movzwl (%r12),%edx
  7ef025:	mov    %rcx,(%rax,%rdx,8)
  7ef029:	mov    0x28(%rsp),%rax
  7ef02e:	lea    0x4(%rax),%rcx
  7ef032:	add    $0x6,%rax
  7ef036:	mov    %rax,%r12
  7ef039:	movzwl (%rcx),%eax
  7ef03c:	mov    %r12,0x28(%rsp)
  7ef041:	mov    %eax,%r13d
  7ef044:	jmp    *0x0(%rbp,%r13,8)
  7ef049:	mov    0x30(%rsp),%rax
  7ef04e:	movzwl 0x2(%r12),%ecx
  7ef054:	mov    (%rax,%rcx,8),%rdx
  7ef058:	mov    0x10(%rdx),%r13
  7ef05c:	movzwl 0x4(%r12),%edx
  7ef062:	mov    (%rax,%rdx,8),%rbx
  7ef066:	test   %rbx,%rbx
  7ef069:	je     7ef0b1 <MVM_interp_run@@Base+0x5451>
  7ef06b:	movzbl 0xd(%r13),%edx
  7ef070:	mov    %edx,%esi
  7ef072:	and    $0x2,%sil
  7ef076:	je     7ef0b1 <MVM_interp_run@@Base+0x5451>
  7ef078:	movzbl 0xd(%rbx),%esi
  7ef07c:	test   $0x2,%sil
  7ef080:	jne    7ef0b1 <MVM_interp_run@@Base+0x5451>
  7ef082:	test   $0x4,%dl
  7ef085:	jne    7ef0a3 <MVM_interp_run@@Base+0x5443>
  7ef087:	mov    %r15,%rdi
  7ef08a:	mov    %r13,%rsi
  7ef08d:	vzeroupper
  7ef090:	call   7aaca0 <MVMP6str_get_str@@Base+0x6f0>
  7ef095:	movzbl 0xd(%rbx),%esi
  7ef099:	mov    0x30(%rsp),%rax
  7ef09e:	mov    0x28(%rsp),%r12
  7ef0a3:	or     $0x20,%sil
  7ef0a7:	mov    %sil,0xd(%rbx)
  7ef0ab:	movzwl 0x2(%r12),%ecx
  7ef0b1:	mov    %rbx,0x68(%r13)
  7ef0b5:	mov    (%rax,%rcx,8),%rcx
  7ef0b9:	movzwl (%r12),%edx
  7ef0be:	mov    %rcx,(%rax,%rdx,8)
  7ef0c2:	mov    0x28(%rsp),%rax
  7ef0c7:	lea    0x6(%rax),%rcx
  7ef0cb:	add    $0x8,%rax
  7ef0cf:	mov    %rax,%r12
  7ef0d2:	movzwl (%rcx),%eax
  7ef0d5:	mov    %r12,0x28(%rsp)
  7ef0da:	mov    %eax,%r13d
  7ef0dd:	jmp    *0x0(%rbp,%r13,8)
  7ef0e2:	mov    0x30(%rsp),%rax
  7ef0e7:	movzwl 0x2(%r12),%ecx
  7ef0ed:	mov    (%rax,%rcx,8),%rcx
  7ef0f1:	mov    0x10(%rcx),%rcx
  7ef0f5:	mov    0x10(%rcx),%rcx
  7ef0f9:	mov    0x10(%r15),%rdx
  7ef0fd:	mov    0x258(%rdx),%rdx
  7ef104:	mov    0x1c8(%rcx),%ecx
  7ef10a:	mov    (%rdx,%rcx,8),%rcx
  7ef10e:	movzwl (%r12),%edx
  7ef113:	mov    %rcx,(%rax,%rdx,8)
  7ef117:	mov    0x28(%rsp),%rax
  7ef11c:	lea    0x4(%rax),%rcx
  7ef120:	add    $0x6,%rax
  7ef124:	mov    %rax,%r12
  7ef127:	movzwl (%rcx),%eax
  7ef12a:	mov    %r12,0x28(%rsp)
  7ef12f:	mov    %eax,%r13d
  7ef132:	jmp    *0x0(%rbp,%r13,8)
  7ef137:	mov    0x30(%rsp),%rax
  7ef13c:	movzwl 0x2(%r12),%ecx
  7ef142:	mov    (%rax,%rcx,8),%rcx
  7ef146:	movzwl (%r12),%edx
  7ef14b:	mov    %rcx,(%rax,%rdx,8)
  7ef14f:	mov    0x28(%rsp),%rax
  7ef154:	lea    0x4(%rax),%rcx
  7ef158:	add    $0x6,%rax
  7ef15c:	mov    %rax,%r12
  7ef15f:	movzwl (%rcx),%eax
  7ef162:	mov    %r12,0x28(%rsp)
  7ef167:	mov    %eax,%r13d
  7ef16a:	jmp    *0x0(%rbp,%r13,8)
  7ef16f:	mov    0x30(%rsp),%rax
  7ef174:	movzwl 0x2(%r12),%ecx
  7ef17a:	mov    (%rax,%rcx,8),%rcx
  7ef17e:	movzwl 0x4(%r12),%edx
  7ef184:	xor    %esi,%esi
  7ef186:	cmp    (%rax,%rdx,8),%rcx
  7ef18a:	sete   %cl
  7ef18d:	mov    %cl,%sil
  7ef190:	mov    %esi,%ecx
  7ef192:	movzwl (%r12),%edx
  7ef197:	mov    %rcx,(%rax,%rdx,8)
  7ef19b:	mov    0x28(%rsp),%rax
  7ef1a0:	lea    0x6(%rax),%rcx
  7ef1a4:	add    $0x8,%rax
  7ef1a8:	mov    %rax,%r12
  7ef1ab:	movzwl (%rcx),%eax
  7ef1ae:	mov    %r12,0x28(%rsp)
  7ef1b3:	mov    %eax,%r13d
  7ef1b6:	jmp    *0x0(%rbp,%r13,8)
  7ef1bb:	mov    0x30(%rsp),%rcx
  7ef1c0:	movzwl (%r12),%eax
  7ef1c5:	mov    (%rcx,%rax,8),%r13
  7ef1c9:	testb  $0x1,0xc(%r13)
  7ef1ce:	mov    0x10(%r13),%rsi
  7ef1d2:	jne    7ef29c <MVM_interp_run@@Base+0x563c>
  7ef1d8:	mov    0x10(%rsi),%rax
  7ef1dc:	mov    0x28(%rax),%rbx
  7ef1e0:	movzwl 0x2(%r12),%eax
  7ef1e6:	mov    (%rcx,%rax,8),%r8
  7ef1ea:	mov    0x38(%rsp),%rax
  7ef1ef:	mov    0x4(%r12),%edx
  7ef1f4:	mov    0x70(%rax),%rdi
  7ef1f8:	mov    (%rdi,%rdx,8),%r9
  7ef1fc:	test   %r9,%r9
  7ef1ff:	jne    7ef22d <MVM_interp_run@@Base+0x55cd>
  7ef201:	mov    %r15,%rdi
  7ef204:	mov    %rsi,%r14
  7ef207:	mov    %rax,%rsi
  7ef20a:	mov    %r8,%r15
  7ef20d:	vzeroupper
  7ef210:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7ef215:	mov    %r15,%r8
  7ef218:	mov    0x40(%rsp),%r15
  7ef21d:	mov    %r14,%rsi
  7ef220:	mov    0x28(%rsp),%r12
  7ef225:	mov    0x30(%rsp),%rcx
  7ef22a:	mov    %rax,%r9
  7ef22d:	mov    %rcx,%rax
  7ef230:	lea    0x18(%r13),%rcx
  7ef234:	movswq 0xa(%r12),%rdx
  7ef23a:	movzwl 0x8(%r12),%edi
  7ef240:	mov    (%rax,%rdi,8),%rax
  7ef244:	mov    %rsp,%rdi
  7ef247:	mov    %rax,0x8(%rdi)
  7ef24b:	mov    %rdx,(%rdi)
  7ef24e:	movl   $0x4,0x10(%rdi)
  7ef255:	mov    %r15,%rdi
  7ef258:	mov    %r13,%rdx
  7ef25b:	vzeroupper
  7ef25e:	call   *%rbx
  7ef260:	cmpl   $0x0,0x0(%r13)
  7ef265:	je     7ef27c <MVM_interp_run@@Base+0x561c>
  7ef267:	mov    0x10(%r13),%rax
  7ef26b:	testb  $0x40,0x26(%rax)
  7ef26f:	jne    7ef27c <MVM_interp_run@@Base+0x561c>
  7ef271:	mov    %r15,%rdi
  7ef274:	mov    %r13,%rsi
  7ef277:	call   9d1540 <MVM_sc_wb_hit_obj@plt>
  7ef27c:	mov    0x28(%rsp),%rax
  7ef281:	lea    0xc(%rax),%rcx
  7ef285:	add    $0xe,%rax
  7ef289:	mov    %rax,%r12
  7ef28c:	movzwl (%rcx),%eax
  7ef28f:	mov    %r12,0x28(%rsp)
  7ef294:	mov    %eax,%r13d
  7ef297:	jmp    *0x0(%rbp,%r13,8)
  7ef29c:	mov    0x98(%rsi),%rax
  7ef2a3:	test   %rax,%rax
  7ef2a6:	lea    -0x419b5e(%rip),%rdx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7ef2ad:	cmovne %rax,%rdx
  7ef2b1:	lea    -0x463b2f(%rip),%rsi        # 38b789 <MVM_running_threads_context@@Base+0x34b761>
  7ef2b8:	xor    %eax,%eax
  7ef2ba:	mov    %r15,%rdi
  7ef2bd:	vzeroupper
  7ef2c0:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7ef2c5:	data16 cs nopw 0x0(%rax,%rax,1)
  7ef2d0:	mov    0x30(%rsp),%rcx
  7ef2d5:	movzwl (%r12),%eax
  7ef2da:	mov    (%rcx,%rax,8),%r13
  7ef2de:	testb  $0x1,0xc(%r13)
  7ef2e3:	mov    0x10(%r13),%rsi
  7ef2e7:	jne    7ef29c <MVM_interp_run@@Base+0x563c>
  7ef2e9:	mov    0x10(%rsi),%rax
  7ef2ed:	mov    0x28(%rax),%rbx
  7ef2f1:	movzwl 0x2(%r12),%eax
  7ef2f7:	mov    (%rcx,%rax,8),%r8
  7ef2fb:	mov    0x38(%rsp),%rax
  7ef300:	mov    0x4(%r12),%edx
  7ef305:	mov    0x70(%rax),%rdi
  7ef309:	mov    (%rdi,%rdx,8),%r9
  7ef30d:	test   %r9,%r9
  7ef310:	jne    7ef33e <MVM_interp_run@@Base+0x56de>
  7ef312:	mov    %r15,%rdi
  7ef315:	mov    %rsi,%r14
  7ef318:	mov    %rax,%rsi
  7ef31b:	mov    %r8,%r15
  7ef31e:	vzeroupper
  7ef321:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7ef326:	mov    %r15,%r8
  7ef329:	mov    0x40(%rsp),%r15
  7ef32e:	mov    %r14,%rsi
  7ef331:	mov    0x28(%rsp),%r12
  7ef336:	mov    0x30(%rsp),%rcx
  7ef33b:	mov    %rax,%r9
  7ef33e:	mov    %rcx,%rax
  7ef341:	lea    0x18(%r13),%rcx
  7ef345:	movswq 0xa(%r12),%rdx
  7ef34b:	movzwl 0x8(%r12),%edi
  7ef351:	mov    (%rax,%rdi,8),%rax
  7ef355:	mov    %rsp,%rdi
  7ef358:	mov    %rax,0x8(%rdi)
  7ef35c:	mov    %rdx,(%rdi)
  7ef35f:	movl   $0x14,0x10(%rdi)
  7ef366:	mov    %r15,%rdi
  7ef369:	mov    %r13,%rdx
  7ef36c:	vzeroupper
  7ef36f:	call   *%rbx
  7ef371:	cmpl   $0x0,0x0(%r13)
  7ef376:	je     7ef38d <MVM_interp_run@@Base+0x572d>
  7ef378:	mov    0x10(%r13),%rax
  7ef37c:	testb  $0x40,0x26(%rax)
  7ef380:	jne    7ef38d <MVM_interp_run@@Base+0x572d>
  7ef382:	mov    %r15,%rdi
  7ef385:	mov    %r13,%rsi
  7ef388:	call   9d1540 <MVM_sc_wb_hit_obj@plt>
  7ef38d:	mov    0x28(%rsp),%rax
  7ef392:	lea    0xc(%rax),%rcx
  7ef396:	add    $0xe,%rax
  7ef39a:	mov    %rax,%r12
  7ef39d:	movzwl (%rcx),%eax
  7ef3a0:	mov    %r12,0x28(%rsp)
  7ef3a5:	mov    %eax,%r13d
  7ef3a8:	jmp    *0x0(%rbp,%r13,8)
  7ef3ad:	mov    0x30(%rsp),%rcx
  7ef3b2:	movzwl (%r12),%eax
  7ef3b7:	mov    (%rcx,%rax,8),%r13
  7ef3bb:	testb  $0x1,0xc(%r13)
  7ef3c0:	mov    0x10(%r13),%rsi
  7ef3c4:	jne    7ef29c <MVM_interp_run@@Base+0x563c>
  7ef3ca:	mov    0x10(%rsi),%rax
  7ef3ce:	mov    0x28(%rax),%rbx
  7ef3d2:	movzwl 0x2(%r12),%eax
  7ef3d8:	mov    (%rcx,%rax,8),%r8
  7ef3dc:	mov    0x38(%rsp),%rax
  7ef3e1:	mov    0x4(%r12),%edx
  7ef3e6:	mov    0x70(%rax),%rdi
  7ef3ea:	mov    (%rdi,%rdx,8),%r9
  7ef3ee:	test   %r9,%r9
  7ef3f1:	jne    7ef41f <MVM_interp_run@@Base+0x57bf>
  7ef3f3:	mov    %r15,%rdi
  7ef3f6:	mov    %rsi,%r14
  7ef3f9:	mov    %rax,%rsi
  7ef3fc:	mov    %r8,%r15
  7ef3ff:	vzeroupper
  7ef402:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7ef407:	mov    %r15,%r8
  7ef40a:	mov    0x40(%rsp),%r15
  7ef40f:	mov    %r14,%rsi
  7ef412:	mov    0x28(%rsp),%r12
  7ef417:	mov    0x30(%rsp),%rcx
  7ef41c:	mov    %rax,%r9
  7ef41f:	mov    %rcx,%rax
  7ef422:	lea    0x18(%r13),%rcx
  7ef426:	movswq 0xa(%r12),%rdx
  7ef42c:	movzwl 0x8(%r12),%edi
  7ef432:	mov    (%rax,%rdi,8),%rax
  7ef436:	mov    %rsp,%rdi
  7ef439:	mov    %rax,0x8(%rdi)
  7ef43d:	mov    %rdx,(%rdi)
  7ef440:	movl   $0x6,0x10(%rdi)
  7ef447:	jmp    7ef255 <MVM_interp_run@@Base+0x55f5>
  7ef44c:	mov    0x30(%rsp),%rax
  7ef451:	movzwl (%r12),%ecx
  7ef456:	mov    (%rax,%rcx,8),%r13
  7ef45a:	testb  $0x1,0xc(%r13)
  7ef45f:	mov    0x10(%r13),%rbp
  7ef463:	jne    7ef5d2 <MVM_interp_run@@Base+0x5972>
  7ef469:	mov    0x10(%rbp),%rcx
  7ef46d:	mov    0x28(%rcx),%rbx
  7ef471:	movzwl 0x2(%r12),%ecx
  7ef477:	mov    (%rax,%rcx,8),%r14
  7ef47b:	mov    0x38(%rsp),%rsi
  7ef480:	mov    0x4(%r12),%ecx
  7ef485:	mov    0x70(%rsi),%rdx
  7ef489:	mov    (%rdx,%rcx,8),%r9
  7ef48d:	test   %r9,%r9
  7ef490:	jne    7ef4ac <MVM_interp_run@@Base+0x584c>
  7ef492:	mov    %ecx,%edx
  7ef494:	mov    %r15,%rdi
  7ef497:	vzeroupper
  7ef49a:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7ef49f:	mov    %rax,%r9
  7ef4a2:	mov    0x28(%rsp),%r12
  7ef4a7:	mov    0x30(%rsp),%rax
  7ef4ac:	lea    0x18(%r13),%rcx
  7ef4b0:	movswq 0xa(%r12),%rdx
  7ef4b6:	movzwl 0x8(%r12),%esi
  7ef4bc:	mov    (%rax,%rsi,8),%rax
  7ef4c0:	mov    %rsp,%rsi
  7ef4c3:	mov    %rax,0x8(%rsi)
  7ef4c7:	mov    %rdx,(%rsi)
  7ef4ca:	movl   $0x7,0x10(%rsi)
  7ef4d1:	mov    %r15,%rdi
  7ef4d4:	mov    %rbp,%rsi
  7ef4d7:	mov    %r13,%rdx
  7ef4da:	mov    %r14,%r8
  7ef4dd:	vzeroupper
  7ef4e0:	call   *%rbx
  7ef4e2:	cmpl   $0x0,0x0(%r13)
  7ef4e7:	je     7ef525 <MVM_interp_run@@Base+0x58c5>
  7ef4e9:	mov    0x10(%r13),%rax
  7ef4ed:	testb  $0x40,0x26(%rax)
  7ef4f1:	jne    7ef525 <MVM_interp_run@@Base+0x58c5>
  7ef4f3:	mov    %r15,%rdi
  7ef4f6:	mov    %r13,%rsi
  7ef4f9:	call   9d1540 <MVM_sc_wb_hit_obj@plt>
  7ef4fe:	mov    0x28(%rsp),%rax
  7ef503:	lea    0xc(%rax),%rcx
  7ef507:	add    $0xe,%rax
  7ef50b:	mov    %rax,%r12
  7ef50e:	lea    0x1e527b(%rip),%rbp        # 9d4790 <MVM_zig_repr_ops@@Base+0xc48>
  7ef515:	movzwl (%rcx),%eax
  7ef518:	mov    %r12,0x28(%rsp)
  7ef51d:	mov    %eax,%r13d
  7ef520:	jmp    *0x0(%rbp,%r13,8)
  7ef525:	mov    0x28(%rsp),%rax
  7ef52a:	lea    0xc(%rax),%rcx
  7ef52e:	add    $0xe,%rax
  7ef532:	mov    %rax,%r12
  7ef535:	lea    0x1e5254(%rip),%rbp        # 9d4790 <MVM_zig_repr_ops@@Base+0xc48>
  7ef53c:	movzwl (%rcx),%eax
  7ef53f:	mov    %r12,0x28(%rsp)
  7ef544:	mov    %eax,%r13d
  7ef547:	jmp    *0x0(%rbp,%r13,8)
  7ef54c:	mov    0x30(%rsp),%rax
  7ef551:	movzwl (%r12),%ecx
  7ef556:	mov    (%rax,%rcx,8),%r13
  7ef55a:	testb  $0x1,0xc(%r13)
  7ef55f:	mov    0x10(%r13),%rbp
  7ef563:	jne    7ef5d2 <MVM_interp_run@@Base+0x5972>
  7ef565:	mov    0x10(%rbp),%rcx
  7ef569:	mov    0x28(%rcx),%rbx
  7ef56d:	movzwl 0x2(%r12),%ecx
  7ef573:	mov    (%rax,%rcx,8),%r14
  7ef577:	mov    0x38(%rsp),%rsi
  7ef57c:	mov    0x4(%r12),%ecx
  7ef581:	mov    0x70(%rsi),%rdx
  7ef585:	mov    (%rdx,%rcx,8),%r9
  7ef589:	test   %r9,%r9
  7ef58c:	jne    7ef5a8 <MVM_interp_run@@Base+0x5948>
  7ef58e:	mov    %ecx,%edx
  7ef590:	mov    %r15,%rdi
  7ef593:	vzeroupper
  7ef596:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7ef59b:	mov    %rax,%r9
  7ef59e:	mov    0x28(%rsp),%r12
  7ef5a3:	mov    0x30(%rsp),%rax
  7ef5a8:	lea    0x18(%r13),%rcx
  7ef5ac:	movswq 0xa(%r12),%rdx
  7ef5b2:	movzwl 0x8(%r12),%esi
  7ef5b8:	mov    (%rax,%rsi,8),%rax
  7ef5bc:	mov    %rsp,%rsi
  7ef5bf:	mov    %rax,0x8(%rsi)
  7ef5c3:	mov    %rdx,(%rsi)
  7ef5c6:	movl   $0x8,0x10(%rsi)
  7ef5cd:	jmp    7ef4d1 <MVM_interp_run@@Base+0x5871>
  7ef5d2:	mov    0x98(%rbp),%rax
  7ef5d9:	jmp    7ef2a3 <MVM_interp_run@@Base+0x5643>
  7ef5de:	mov    0x30(%rsp),%rax
  7ef5e3:	movzwl (%r12),%ecx
  7ef5e8:	mov    (%rax,%rcx,8),%r14
  7ef5ec:	testb  $0x1,0xc(%r14)
  7ef5f1:	mov    0x10(%r14),%rsi
  7ef5f5:	jne    7ef29c <MVM_interp_run@@Base+0x563c>
  7ef5fb:	mov    0x10(%rsi),%r10
  7ef5ff:	lea    0x18(%r14),%rcx
  7ef603:	movzwl 0x2(%r12),%edx
  7ef609:	mov    (%rax,%rdx,8),%r8
  7ef60d:	movzwl 0x4(%r12),%edx
  7ef613:	mov    (%rax,%rdx,8),%r9
  7ef617:	movzwl 0x6(%r12),%edx
  7ef61d:	mov    (%rax,%rdx,8),%rax
  7ef621:	mov    %rsp,%rdx
  7ef624:	mov    %rax,0x8(%rdx)
  7ef628:	movl   $0x4,0x10(%rdx)
  7ef62f:	movq   $0xffffffffffffffff,(%rdx)
  7ef636:	mov    %r15,%rdi
  7ef639:	mov    %r14,%rdx
  7ef63c:	vzeroupper
  7ef63f:	call   *0x28(%r10)
  7ef643:	cmpl   $0x0,(%r14)
  7ef647:	je     7ef65e <MVM_interp_run@@Base+0x59fe>
  7ef649:	mov    0x10(%r14),%rax
  7ef64d:	testb  $0x40,0x26(%rax)
  7ef651:	jne    7ef65e <MVM_interp_run@@Base+0x59fe>
  7ef653:	mov    %r15,%rdi
  7ef656:	mov    %r14,%rsi
  7ef659:	call   9d1540 <MVM_sc_wb_hit_obj@plt>
  7ef65e:	mov    0x28(%rsp),%rax
  7ef663:	lea    0x8(%rax),%rcx
  7ef667:	add    $0xa,%rax
  7ef66b:	mov    %rax,%r12
  7ef66e:	movzwl (%rcx),%eax
  7ef671:	mov    %r12,0x28(%rsp)
  7ef676:	mov    %eax,%r13d
  7ef679:	jmp    *0x0(%rbp,%r13,8)
  7ef67e:	xchg   %ax,%ax
  7ef680:	mov    0x30(%rsp),%rax
  7ef685:	movzwl (%r12),%ecx
  7ef68a:	mov    (%rax,%rcx,8),%r14
  7ef68e:	testb  $0x1,0xc(%r14)
  7ef693:	mov    0x10(%r14),%rsi
  7ef697:	jne    7ef29c <MVM_interp_run@@Base+0x563c>
  7ef69d:	mov    0x10(%rsi),%r10
  7ef6a1:	lea    0x18(%r14),%rcx
  7ef6a5:	movzwl 0x2(%r12),%edx
  7ef6ab:	mov    (%rax,%rdx,8),%r8
  7ef6af:	movzwl 0x4(%r12),%edx
  7ef6b5:	mov    (%rax,%rdx,8),%r9
  7ef6b9:	movzwl 0x6(%r12),%edx
  7ef6bf:	mov    (%rax,%rdx,8),%rax
  7ef6c3:	mov    %rsp,%rdx
  7ef6c6:	mov    %rax,0x8(%rdx)
  7ef6ca:	movl   $0x14,0x10(%rdx)
  7ef6d1:	movq   $0xffffffffffffffff,(%rdx)
  7ef6d8:	mov    %r15,%rdi
  7ef6db:	mov    %r14,%rdx
  7ef6de:	vzeroupper
  7ef6e1:	call   *0x28(%r10)
  7ef6e5:	cmpl   $0x0,(%r14)
  7ef6e9:	je     7ef700 <MVM_interp_run@@Base+0x5aa0>
  7ef6eb:	mov    0x10(%r14),%rax
  7ef6ef:	testb  $0x40,0x26(%rax)
  7ef6f3:	jne    7ef700 <MVM_interp_run@@Base+0x5aa0>
  7ef6f5:	mov    %r15,%rdi
  7ef6f8:	mov    %r14,%rsi
  7ef6fb:	call   9d1540 <MVM_sc_wb_hit_obj@plt>
  7ef700:	mov    0x28(%rsp),%rax
  7ef705:	lea    0x8(%rax),%rcx
  7ef709:	add    $0xa,%rax
  7ef70d:	mov    %rax,%r12
  7ef710:	movzwl (%rcx),%eax
  7ef713:	mov    %r12,0x28(%rsp)
  7ef718:	mov    %eax,%r13d
  7ef71b:	jmp    *0x0(%rbp,%r13,8)
  7ef720:	mov    0x30(%rsp),%rax
  7ef725:	movzwl (%r12),%ecx
  7ef72a:	mov    (%rax,%rcx,8),%r14
  7ef72e:	testb  $0x1,0xc(%r14)
  7ef733:	mov    0x10(%r14),%rsi
  7ef737:	jne    7ef29c <MVM_interp_run@@Base+0x563c>
  7ef73d:	mov    0x10(%rsi),%r10
  7ef741:	lea    0x18(%r14),%rcx
  7ef745:	movzwl 0x2(%r12),%edx
  7ef74b:	mov    (%rax,%rdx,8),%r8
  7ef74f:	movzwl 0x4(%r12),%edx
  7ef755:	mov    (%rax,%rdx,8),%r9
  7ef759:	movzwl 0x6(%r12),%edx
  7ef75f:	mov    (%rax,%rdx,8),%rax
  7ef763:	mov    %rsp,%rdx
  7ef766:	mov    %rax,0x8(%rdx)
  7ef76a:	movl   $0x6,0x10(%rdx)
  7ef771:	jmp    7ef62f <MVM_interp_run@@Base+0x59cf>
  7ef776:	mov    0x30(%rsp),%rax
  7ef77b:	movzwl (%r12),%ecx
  7ef780:	mov    (%rax,%rcx,8),%r14
  7ef784:	testb  $0x1,0xc(%r14)
  7ef789:	mov    0x10(%r14),%rsi
  7ef78d:	jne    7ef29c <MVM_interp_run@@Base+0x563c>
  7ef793:	mov    0x10(%rsi),%r10
  7ef797:	lea    0x18(%r14),%rcx
  7ef79b:	movzwl 0x2(%r12),%edx
  7ef7a1:	mov    (%rax,%rdx,8),%r8
  7ef7a5:	movzwl 0x4(%r12),%edx
  7ef7ab:	mov    (%rax,%rdx,8),%r9
  7ef7af:	movzwl 0x6(%r12),%edx
  7ef7b5:	mov    (%rax,%rdx,8),%rax
  7ef7b9:	mov    %rsp,%rdx
  7ef7bc:	mov    %rax,0x8(%rdx)
  7ef7c0:	movl   $0x7,0x10(%rdx)
  7ef7c7:	jmp    7ef62f <MVM_interp_run@@Base+0x59cf>
  7ef7cc:	mov    0x30(%rsp),%rax
  7ef7d1:	movzwl (%r12),%ecx
  7ef7d6:	mov    (%rax,%rcx,8),%r14
  7ef7da:	testb  $0x1,0xc(%r14)
  7ef7df:	mov    0x10(%r14),%rsi
  7ef7e3:	jne    7ef29c <MVM_interp_run@@Base+0x563c>
  7ef7e9:	mov    0x10(%rsi),%r10
  7ef7ed:	lea    0x18(%r14),%rcx
  7ef7f1:	movzwl 0x2(%r12),%edx
  7ef7f7:	mov    (%rax,%rdx,8),%r8
  7ef7fb:	movzwl 0x4(%r12),%edx
  7ef801:	mov    (%rax,%rdx,8),%r9
  7ef805:	movzwl 0x6(%r12),%edx
  7ef80b:	mov    (%rax,%rdx,8),%rax
  7ef80f:	mov    %rsp,%rdx
  7ef812:	mov    %rax,0x8(%rdx)
  7ef816:	movl   $0x8,0x10(%rdx)
  7ef81d:	jmp    7ef62f <MVM_interp_run@@Base+0x59cf>
  7ef822:	mov    0x30(%rsp),%rax
  7ef827:	movzwl 0x2(%r12),%ecx
  7ef82d:	mov    (%rax,%rcx,8),%r13
  7ef831:	testb  $0x1,0xc(%r13)
  7ef836:	mov    0x10(%r13),%rbp
  7ef83a:	jne    7ef8df <MVM_interp_run@@Base+0x5c7f>
  7ef840:	mov    0x10(%rbp),%rcx
  7ef844:	mov    0x20(%rcx),%rbx
  7ef848:	movzwl 0x4(%r12),%ecx
  7ef84e:	mov    (%rax,%rcx,8),%r14
  7ef852:	mov    0x38(%rsp),%rsi
  7ef857:	mov    0x6(%r12),%ecx
  7ef85c:	mov    0x70(%rsi),%rdx
  7ef860:	mov    (%rdx,%rcx,8),%r9
  7ef864:	test   %r9,%r9
  7ef867:	jne    7ef883 <MVM_interp_run@@Base+0x5c23>
  7ef869:	mov    %ecx,%edx
  7ef86b:	mov    %r15,%rdi
  7ef86e:	vzeroupper
  7ef871:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7ef876:	mov    %rax,%r9
  7ef879:	mov    0x28(%rsp),%r12
  7ef87e:	mov    0x30(%rsp),%rax
  7ef883:	lea    0x18(%r13),%rcx
  7ef887:	movswq 0xa(%r12),%rdx
  7ef88d:	movzwl (%r12),%esi
  7ef892:	lea    (%rax,%rsi,8),%rax
  7ef896:	mov    %rsp,%rsi
  7ef899:	mov    %rax,0x8(%rsi)
  7ef89d:	mov    %rdx,(%rsi)
  7ef8a0:	movl   $0x4,0x10(%rsi)
  7ef8a7:	mov    %r15,%rdi
  7ef8aa:	mov    %rbp,%rsi
  7ef8ad:	mov    %r13,%rdx
  7ef8b0:	mov    %r14,%r8
  7ef8b3:	vzeroupper
  7ef8b6:	call   *%rbx
  7ef8b8:	mov    0x28(%rsp),%rax
  7ef8bd:	lea    0xc(%rax),%rcx
  7ef8c1:	add    $0xe,%rax
  7ef8c5:	mov    %rax,%r12
  7ef8c8:	lea    0x1e4ec1(%rip),%rbp        # 9d4790 <MVM_zig_repr_ops@@Base+0xc48>
  7ef8cf:	movzwl (%rcx),%eax
  7ef8d2:	mov    %r12,0x28(%rsp)
  7ef8d7:	mov    %eax,%r13d
  7ef8da:	jmp    *0x0(%rbp,%r13,8)
  7ef8df:	mov    0x98(%rbp),%rax
  7ef8e6:	test   %rax,%rax
  7ef8e9:	lea    -0x41a1a1(%rip),%rdx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7ef8f0:	cmovne %rax,%rdx
  7ef8f4:	lea    -0x4641ba(%rip),%rsi        # 38b741 <MVM_running_threads_context@@Base+0x34b719>
  7ef8fb:	jmp    7ef2b8 <MVM_interp_run@@Base+0x5658>
  7ef900:	mov    0x30(%rsp),%rax
  7ef905:	movzwl 0x2(%r12),%ecx
  7ef90b:	mov    (%rax,%rcx,8),%r13
  7ef90f:	testb  $0x1,0xc(%r13)
  7ef914:	mov    0x10(%r13),%rbp
  7ef918:	jne    7ef8df <MVM_interp_run@@Base+0x5c7f>
  7ef91a:	mov    0x10(%rbp),%rcx
  7ef91e:	mov    0x20(%rcx),%rbx
  7ef922:	movzwl 0x4(%r12),%ecx
  7ef928:	mov    (%rax,%rcx,8),%r14
  7ef92c:	mov    0x38(%rsp),%rsi
  7ef931:	mov    0x6(%r12),%ecx
  7ef936:	mov    0x70(%rsi),%rdx
  7ef93a:	mov    (%rdx,%rcx,8),%r9
  7ef93e:	test   %r9,%r9
  7ef941:	jne    7ef95d <MVM_interp_run@@Base+0x5cfd>
  7ef943:	mov    %ecx,%edx
  7ef945:	mov    %r15,%rdi
  7ef948:	vzeroupper
  7ef94b:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7ef950:	mov    %rax,%r9
  7ef953:	mov    0x28(%rsp),%r12
  7ef958:	mov    0x30(%rsp),%rax
  7ef95d:	lea    0x18(%r13),%rcx
  7ef961:	movswq 0xa(%r12),%rdx
  7ef967:	movzwl (%r12),%esi
  7ef96c:	lea    (%rax,%rsi,8),%rax
  7ef970:	mov    %rsp,%rsi
  7ef973:	mov    %rax,0x8(%rsi)
  7ef977:	mov    %rdx,(%rsi)
  7ef97a:	movl   $0x14,0x10(%rsi)
  7ef981:	mov    %r15,%rdi
  7ef984:	mov    %rbp,%rsi
  7ef987:	mov    %r13,%rdx
  7ef98a:	mov    %r14,%r8
  7ef98d:	vzeroupper
  7ef990:	call   *%rbx
  7ef992:	mov    0x28(%rsp),%rax
  7ef997:	lea    0xc(%rax),%rcx
  7ef99b:	add    $0xe,%rax
  7ef99f:	mov    %rax,%r12
  7ef9a2:	lea    0x1e4de7(%rip),%rbp        # 9d4790 <MVM_zig_repr_ops@@Base+0xc48>
  7ef9a9:	movzwl (%rcx),%eax
  7ef9ac:	mov    %r12,0x28(%rsp)
  7ef9b1:	mov    %eax,%r13d
  7ef9b4:	jmp    *0x0(%rbp,%r13,8)
  7ef9b9:	nopl   0x0(%rax)
  7ef9c0:	mov    0x30(%rsp),%rcx
  7ef9c5:	movzwl 0x2(%r12),%eax
  7ef9cb:	mov    (%rcx,%rax,8),%rdx
  7ef9cf:	testb  $0x1,0xc(%rdx)
  7ef9d3:	mov    0x10(%rdx),%rsi
  7ef9d7:	jne    7efa8c <MVM_interp_run@@Base+0x5e2c>
  7ef9dd:	mov    0x10(%rsi),%rax
  7ef9e1:	mov    0x20(%rax),%rbx
  7ef9e5:	movzwl 0x4(%r12),%eax
  7ef9eb:	mov    (%rcx,%rax,8),%r8
  7ef9ef:	mov    0x38(%rsp),%rax
  7ef9f4:	mov    0x6(%r12),%edi
  7ef9f9:	mov    0x70(%rax),%r9
  7ef9fd:	mov    (%r9,%rdi,8),%r9
  7efa01:	test   %r9,%r9
  7efa04:	jne    7efa3c <MVM_interp_run@@Base+0x5ddc>
  7efa06:	mov    %edi,%ecx
  7efa08:	mov    %r15,%rdi
  7efa0b:	mov    %rsi,%r14
  7efa0e:	mov    %rax,%rsi
  7efa11:	mov    %rdx,%r15
  7efa14:	mov    %ecx,%edx
  7efa16:	mov    %r8,%r12
  7efa19:	vzeroupper
  7efa1c:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7efa21:	mov    %r12,%r8
  7efa24:	mov    %r14,%rsi
  7efa27:	mov    %r15,%rdx
  7efa2a:	mov    0x40(%rsp),%r15
  7efa2f:	mov    0x28(%rsp),%r12
  7efa34:	mov    0x30(%rsp),%rcx
  7efa39:	mov    %rax,%r9
  7efa3c:	mov    %rcx,%rax
  7efa3f:	lea    0x18(%rdx),%rcx
  7efa43:	movswq 0xa(%r12),%rdi
  7efa49:	movzwl (%r12),%r10d
  7efa4e:	lea    (%rax,%r10,8),%rax
  7efa52:	mov    %rsp,%r10
  7efa55:	mov    %rax,0x8(%r10)
  7efa59:	mov    %rdi,(%r10)
  7efa5c:	movl   $0x6,0x10(%r10)
  7efa64:	mov    %r15,%rdi
  7efa67:	vzeroupper
  7efa6a:	call   *%rbx
  7efa6c:	mov    0x28(%rsp),%rax
  7efa71:	lea    0xc(%rax),%rcx
  7efa75:	add    $0xe,%rax
  7efa79:	mov    %rax,%r12
  7efa7c:	movzwl (%rcx),%eax
  7efa7f:	mov    %r12,0x28(%rsp)
  7efa84:	mov    %eax,%r13d
  7efa87:	jmp    *0x0(%rbp,%r13,8)
  7efa8c:	mov    0x98(%rsi),%rax
  7efa93:	jmp    7ef8e6 <MVM_interp_run@@Base+0x5c86>
  7efa98:	mov    0x30(%rsp),%rax
  7efa9d:	movzwl 0x2(%r12),%ecx
  7efaa3:	mov    (%rax,%rcx,8),%r13
  7efaa7:	testb  $0x1,0xc(%r13)
  7efaac:	mov    0x10(%r13),%rbp
  7efab0:	jne    7ef8df <MVM_interp_run@@Base+0x5c7f>
  7efab6:	mov    0x10(%rbp),%rcx
  7efaba:	mov    0x20(%rcx),%rbx
  7efabe:	movzwl 0x4(%r12),%ecx
  7efac4:	mov    (%rax,%rcx,8),%r14
  7efac8:	mov    0x38(%rsp),%rsi
  7efacd:	mov    0x6(%r12),%ecx
  7efad2:	mov    0x70(%rsi),%rdx
  7efad6:	mov    (%rdx,%rcx,8),%r9
  7efada:	test   %r9,%r9
  7efadd:	jne    7efaf9 <MVM_interp_run@@Base+0x5e99>
  7efadf:	mov    %ecx,%edx
  7efae1:	mov    %r15,%rdi
  7efae4:	vzeroupper
  7efae7:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7efaec:	mov    %rax,%r9
  7efaef:	mov    0x28(%rsp),%r12
  7efaf4:	mov    0x30(%rsp),%rax
  7efaf9:	lea    0x18(%r13),%rcx
  7efafd:	movswq 0xa(%r12),%rdx
  7efb03:	movzwl (%r12),%esi
  7efb08:	lea    (%rax,%rsi,8),%rax
  7efb0c:	mov    %rsp,%rsi
  7efb0f:	mov    %rax,0x8(%rsi)
  7efb13:	mov    %rdx,(%rsi)
  7efb16:	movl   $0x7,0x10(%rsi)
  7efb1d:	jmp    7ef8a7 <MVM_interp_run@@Base+0x5c47>
  7efb22:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7efb30:	mov    0x30(%rsp),%rcx
  7efb35:	movzwl 0x2(%r12),%eax
  7efb3b:	mov    (%rcx,%rax,8),%rdx
  7efb3f:	testb  $0x1,0xc(%rdx)
  7efb43:	mov    0x10(%rdx),%rsi
  7efb47:	jne    7efa8c <MVM_interp_run@@Base+0x5e2c>
  7efb4d:	mov    0x10(%rsi),%rax
  7efb51:	mov    0x20(%rax),%rbx
  7efb55:	movzwl 0x4(%r12),%eax
  7efb5b:	mov    (%rcx,%rax,8),%r8
  7efb5f:	mov    0x38(%rsp),%rax
  7efb64:	mov    0x6(%r12),%edi
  7efb69:	mov    0x70(%rax),%r9
  7efb6d:	mov    (%r9,%rdi,8),%r9
  7efb71:	test   %r9,%r9
  7efb74:	jne    7efbac <MVM_interp_run@@Base+0x5f4c>
  7efb76:	mov    %edi,%ecx
  7efb78:	mov    %r15,%rdi
  7efb7b:	mov    %rsi,%r14
  7efb7e:	mov    %rax,%rsi
  7efb81:	mov    %rdx,%r15
  7efb84:	mov    %ecx,%edx
  7efb86:	mov    %r8,%r12
  7efb89:	vzeroupper
  7efb8c:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7efb91:	mov    %r12,%r8
  7efb94:	mov    %r14,%rsi
  7efb97:	mov    %r15,%rdx
  7efb9a:	mov    0x40(%rsp),%r15
  7efb9f:	mov    0x28(%rsp),%r12
  7efba4:	mov    0x30(%rsp),%rcx
  7efba9:	mov    %rax,%r9
  7efbac:	mov    %rcx,%rax
  7efbaf:	lea    0x18(%rdx),%rcx
  7efbb3:	movswq 0xa(%r12),%rdi
  7efbb9:	movzwl (%r12),%r10d
  7efbbe:	lea    (%rax,%r10,8),%rax
  7efbc2:	mov    %rsp,%r10
  7efbc5:	mov    %rax,0x8(%r10)
  7efbc9:	mov    %rdi,(%r10)
  7efbcc:	movl   $0x8,0x10(%r10)
  7efbd4:	mov    %r15,%rdi
  7efbd7:	vzeroupper
  7efbda:	call   *%rbx
  7efbdc:	mov    0x1a8(%r15),%rax
  7efbe3:	cmpq   $0x0,0x70(%rax)
  7efbe8:	jne    7ef27c <MVM_interp_run@@Base+0x561c>
  7efbee:	cmpl   $0x0,0x94(%rax)
  7efbf5:	je     7ef27c <MVM_interp_run@@Base+0x561c>
  7efbfb:	cmpq   $0x0,0x1f0(%r15)
  7efc03:	je     7ef27c <MVM_interp_run@@Base+0x561c>
  7efc09:	mov    0x30(%rsp),%rax
  7efc0e:	mov    0x28(%rsp),%rcx
  7efc13:	movzwl (%rcx),%ecx
  7efc16:	mov    (%rax,%rcx,8),%rsi
  7efc1a:	mov    %r15,%rdi
  7efc1d:	call   9cfba0 <MVM_spesh_log_type@plt>
  7efc22:	mov    0x28(%rsp),%rax
  7efc27:	lea    0xc(%rax),%rcx
  7efc2b:	add    $0xe,%rax
  7efc2f:	mov    %rax,%r12
  7efc32:	movzwl (%rcx),%eax
  7efc35:	mov    %r12,0x28(%rsp)
  7efc3a:	mov    %eax,%r13d
  7efc3d:	jmp    *0x0(%rbp,%r13,8)
  7efc42:	mov    0x30(%rsp),%rax
  7efc47:	movzwl 0x2(%r12),%ecx
  7efc4d:	mov    (%rax,%rcx,8),%rdx
  7efc51:	testb  $0x1,0xc(%rdx)
  7efc55:	mov    0x10(%rdx),%rsi
  7efc59:	jne    7efa8c <MVM_interp_run@@Base+0x5e2c>
  7efc5f:	mov    0x10(%rsi),%r10
  7efc63:	lea    0x18(%rdx),%rcx
  7efc67:	movzwl 0x4(%r12),%edi
  7efc6d:	mov    (%rax,%rdi,8),%r8
  7efc71:	movzwl 0x6(%r12),%edi
  7efc77:	mov    (%rax,%rdi,8),%r9
  7efc7b:	movzwl (%r12),%edi
  7efc80:	lea    (%rax,%rdi,8),%rax
  7efc84:	mov    %rsp,%rdi
  7efc87:	mov    %rax,0x8(%rdi)
  7efc8b:	movl   $0x4,0x10(%rdi)
  7efc92:	movq   $0xffffffffffffffff,(%rdi)
  7efc99:	mov    %r15,%rdi
  7efc9c:	vzeroupper
  7efc9f:	call   *0x20(%r10)
  7efca3:	mov    0x28(%rsp),%rax
  7efca8:	lea    0x8(%rax),%rcx
  7efcac:	add    $0xa,%rax
  7efcb0:	mov    %rax,%r12
  7efcb3:	movzwl (%rcx),%eax
  7efcb6:	mov    %r12,0x28(%rsp)
  7efcbb:	mov    %eax,%r13d
  7efcbe:	jmp    *0x0(%rbp,%r13,8)
  7efcc3:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7efcd0:	mov    0x30(%rsp),%rax
  7efcd5:	movzwl 0x2(%r12),%ecx
  7efcdb:	mov    (%rax,%rcx,8),%rdx
  7efcdf:	testb  $0x1,0xc(%rdx)
  7efce3:	mov    0x10(%rdx),%rsi
  7efce7:	jne    7efa8c <MVM_interp_run@@Base+0x5e2c>
  7efced:	mov    0x10(%rsi),%r10
  7efcf1:	lea    0x18(%rdx),%rcx
  7efcf5:	movzwl 0x4(%r12),%edi
  7efcfb:	mov    (%rax,%rdi,8),%r8
  7efcff:	movzwl 0x6(%r12),%edi
  7efd05:	mov    (%rax,%rdi,8),%r9
  7efd09:	movzwl (%r12),%edi
  7efd0e:	lea    (%rax,%rdi,8),%rax
  7efd12:	mov    %rsp,%rdi
  7efd15:	mov    %rax,0x8(%rdi)
  7efd19:	movl   $0x14,0x10(%rdi)
  7efd20:	movq   $0xffffffffffffffff,(%rdi)
  7efd27:	mov    %r15,%rdi
  7efd2a:	vzeroupper
  7efd2d:	call   *0x20(%r10)
  7efd31:	mov    0x28(%rsp),%rax
  7efd36:	lea    0x8(%rax),%rcx
  7efd3a:	add    $0xa,%rax
  7efd3e:	mov    %rax,%r12
  7efd41:	movzwl (%rcx),%eax
  7efd44:	mov    %r12,0x28(%rsp)
  7efd49:	mov    %eax,%r13d
  7efd4c:	jmp    *0x0(%rbp,%r13,8)
  7efd51:	mov    0x30(%rsp),%rax
  7efd56:	movzwl 0x2(%r12),%ecx
  7efd5c:	mov    (%rax,%rcx,8),%rdx
  7efd60:	testb  $0x1,0xc(%rdx)
  7efd64:	mov    0x10(%rdx),%rsi
  7efd68:	jne    7efa8c <MVM_interp_run@@Base+0x5e2c>
  7efd6e:	mov    0x10(%rsi),%r10
  7efd72:	lea    0x18(%rdx),%rcx
  7efd76:	movzwl 0x4(%r12),%edi
  7efd7c:	mov    (%rax,%rdi,8),%r8
  7efd80:	movzwl 0x6(%r12),%edi
  7efd86:	mov    (%rax,%rdi,8),%r9
  7efd8a:	movzwl (%r12),%edi
  7efd8f:	lea    (%rax,%rdi,8),%rax
  7efd93:	mov    %rsp,%rdi
  7efd96:	mov    %rax,0x8(%rdi)
  7efd9a:	movl   $0x6,0x10(%rdi)
  7efda1:	jmp    7efc92 <MVM_interp_run@@Base+0x6032>
  7efda6:	mov    0x30(%rsp),%rax
  7efdab:	movzwl 0x2(%r12),%ecx
  7efdb1:	mov    (%rax,%rcx,8),%rdx
  7efdb5:	testb  $0x1,0xc(%rdx)
  7efdb9:	mov    0x10(%rdx),%rsi
  7efdbd:	jne    7efa8c <MVM_interp_run@@Base+0x5e2c>
  7efdc3:	mov    0x10(%rsi),%r10
  7efdc7:	lea    0x18(%rdx),%rcx
  7efdcb:	movzwl 0x4(%r12),%edi
  7efdd1:	mov    (%rax,%rdi,8),%r8
  7efdd5:	movzwl 0x6(%r12),%edi
  7efddb:	mov    (%rax,%rdi,8),%r9
  7efddf:	movzwl (%r12),%edi
  7efde4:	lea    (%rax,%rdi,8),%rax
  7efde8:	mov    %rsp,%rdi
  7efdeb:	mov    %rax,0x8(%rdi)
  7efdef:	movl   $0x7,0x10(%rdi)
  7efdf6:	jmp    7efc92 <MVM_interp_run@@Base+0x6032>
  7efdfb:	nopl   0x0(%rax,%rax,1)
  7efe00:	mov    0x30(%rsp),%rax
  7efe05:	movzwl 0x2(%r12),%ecx
  7efe0b:	mov    (%rax,%rcx,8),%rdx
  7efe0f:	testb  $0x1,0xc(%rdx)
  7efe13:	mov    0x10(%rdx),%rsi
  7efe17:	jne    7efa8c <MVM_interp_run@@Base+0x5e2c>
  7efe1d:	mov    0x10(%rsi),%r10
  7efe21:	lea    0x18(%rdx),%rcx
  7efe25:	movzwl 0x4(%r12),%edi
  7efe2b:	mov    (%rax,%rdi,8),%r8
  7efe2f:	movzwl 0x6(%r12),%edi
  7efe35:	mov    (%rax,%rdi,8),%r9
  7efe39:	movzwl (%r12),%edi
  7efe3e:	lea    (%rax,%rdi,8),%rax
  7efe42:	mov    %rsp,%rdi
  7efe45:	mov    %rax,0x8(%rdi)
  7efe49:	movl   $0x8,0x10(%rdi)
  7efe50:	movq   $0xffffffffffffffff,(%rdi)
  7efe57:	mov    %r15,%rdi
  7efe5a:	vzeroupper
  7efe5d:	call   *0x20(%r10)
  7efe61:	mov    0x1a8(%r15),%rax
  7efe68:	cmpq   $0x0,0x70(%rax)
  7efe6d:	jne    7ef65e <MVM_interp_run@@Base+0x59fe>
  7efe73:	cmpl   $0x0,0x94(%rax)
  7efe7a:	je     7ef65e <MVM_interp_run@@Base+0x59fe>
  7efe80:	cmpq   $0x0,0x1f0(%r15)
  7efe88:	je     7ef65e <MVM_interp_run@@Base+0x59fe>
  7efe8e:	mov    0x30(%rsp),%rax
  7efe93:	mov    0x28(%rsp),%rcx
  7efe98:	movzwl (%rcx),%ecx
  7efe9b:	mov    (%rax,%rcx,8),%rsi
  7efe9f:	mov    %r15,%rdi
  7efea2:	call   9cfba0 <MVM_spesh_log_type@plt>
  7efea7:	mov    0x28(%rsp),%rax
  7efeac:	lea    0x8(%rax),%rcx
  7efeb0:	add    $0xa,%rax
  7efeb4:	mov    %rax,%r12
  7efeb7:	movzwl (%rcx),%eax
  7efeba:	mov    %r12,0x28(%rsp)
  7efebf:	mov    %eax,%r13d
  7efec2:	jmp    *0x0(%rbp,%r13,8)
  7efec7:	mov    0x30(%rsp),%rax
  7efecc:	movzwl 0x2(%r12),%ecx
  7efed2:	mov    (%rax,%rcx,8),%rdx
  7efed6:	testb  $0x1,0xc(%rdx)
  7efeda:	mov    0x10(%rdx),%rsi
  7efede:	jne    7efa8c <MVM_interp_run@@Base+0x5e2c>
  7efee4:	mov    0x10(%rsi),%r10
  7efee8:	add    $0x18,%rdx
  7efeec:	movzwl 0x4(%r12),%ecx
  7efef2:	mov    (%rax,%rcx,8),%rcx
  7efef6:	movzwl 0x6(%r12),%edi
  7efefc:	mov    (%rax,%rdi,8),%r8
  7eff00:	mov    $0xffffffffffffffff,%r9
  7eff07:	mov    %r15,%rdi
  7eff0a:	vzeroupper
  7eff0d:	call   *0x38(%r10)
  7eff11:	mov    0x30(%rsp),%rcx
  7eff16:	mov    0x28(%rsp),%rdx
  7eff1b:	movzwl (%rdx),%edx
  7eff1e:	mov    %rax,(%rcx,%rdx,8)
  7eff22:	mov    0x28(%rsp),%rax
  7eff27:	lea    0x8(%rax),%rcx
  7eff2b:	add    $0xa,%rax
  7eff2f:	mov    %rax,%r12
  7eff32:	movzwl (%rcx),%eax
  7eff35:	mov    %r12,0x28(%rsp)
  7eff3a:	mov    %eax,%r13d
  7eff3d:	jmp    *0x0(%rbp,%r13,8)
  7eff42:	mov    0x30(%rsp),%rax
  7eff47:	movzwl 0x4(%r12),%ecx
  7eff4d:	mov    (%rax,%rcx,8),%r14
  7eff51:	movzwl 0x2(%r12),%ecx
  7eff57:	mov    (%rax,%rcx,8),%r12
  7eff5b:	mov    %r15,%rdi
  7eff5e:	mov    %r14,%rsi
  7eff61:	mov    %r12,%rdx
  7eff64:	vzeroupper
  7eff67:	call   9cc930 <MVM_intcache_get@plt>
  7eff6c:	test   %rax,%rax
  7eff6f:	jne    7f0052 <MVM_interp_run@@Base+0x63f2>
  7eff75:	mov    0x10(%r14),%rsi
  7eff79:	mov    0x10(%rsi),%rax
  7eff7d:	mov    %r15,%rdi
  7eff80:	call   *0x8(%rax)
  7eff83:	mov    %rax,0xa0(%rsp)
  7eff8b:	mov    0x10(%rax),%rcx
  7eff8f:	mov    0x10(%rcx),%rsi
  7eff93:	mov    0x10(%rsi),%rdx
  7eff97:	test   %rdx,%rdx
  7eff9a:	je     7effe7 <MVM_interp_run@@Base+0x6387>
  7eff9c:	mov    0x60(%r15),%esi
  7effa0:	cmp    $0xf,%rsi
  7effa4:	ja     7f0008 <MVM_interp_run@@Base+0x63a8>
  7effa6:	mov    0x70(%r15),%r8
  7effaa:	lea    0xa0(%rsp),%r9
  7effb2:	mov    %r9,(%r8,%rsi,8)
  7effb6:	inc    %esi
  7effb8:	mov    %esi,0x60(%r15)
  7effbc:	mov    %rdx,%rdi
  7effbf:	mov    %rcx,%rsi
  7effc2:	mov    %rax,%rdx
  7effc5:	mov    %rdi,%rax
  7effc8:	lea    0x18(%rdx),%rcx
  7effcc:	mov    %r15,%rdi
  7effcf:	call   *%rax
  7effd1:	decl   0x60(%r15)
  7effd5:	mov    0xa0(%rsp),%r14
  7effdd:	mov    0x10(%r14),%rsi
  7effe1:	mov    0x10(%rsi),%rdx
  7effe5:	jmp    7efff0 <MVM_interp_run@@Base+0x6390>
  7effe7:	mov    %rsi,%rdx
  7effea:	mov    %rcx,%rsi
  7effed:	mov    %rax,%r14
  7efff0:	mov    %rdx,%rax
  7efff3:	lea    0x18(%r14),%rcx
  7efff7:	mov    %r15,%rdi
  7efffa:	mov    %r14,%rdx
  7efffd:	mov    %r12,%r8
  7f0000:	call   *0x48(%rax)
  7f0003:	mov    %r14,%rax
  7f0006:	jmp    7f0052 <MVM_interp_run@@Base+0x63f2>
  7f0008:	lea    0xa0(%rsp),%rsi
  7f0010:	mov    %r15,%rdi
  7f0013:	call   7aaf20 <MVMP6str_get_str@@Base+0x970>
  7f0018:	mov    0xa0(%rsp),%rdx
  7f0020:	mov    0x10(%rdx),%rsi
  7f0024:	mov    0x10(%rsi),%rax
  7f0028:	mov    0x10(%rax),%rdi
  7f002c:	jmp    7effc5 <MVM_interp_run@@Base+0x6365>
  7f002e:	mov    0x30(%rsp),%rax
  7f0033:	movzwl 0x2(%r12),%ecx
  7f0039:	mov    (%rax,%rcx,8),%rsi
  7f003d:	movzwl 0x4(%r12),%ecx
  7f0043:	mov    (%rax,%rcx,8),%rdx
  7f0047:	mov    %r15,%rdi
  7f004a:	vzeroupper
  7f004d:	call   9cf6a0 <MVM_string_equal@plt>
  7f0052:	mov    0x30(%rsp),%rcx
  7f0057:	mov    0x28(%rsp),%rdx
  7f005c:	movzwl (%rdx),%edx
  7f005f:	mov    %rax,(%rcx,%rdx,8)
  7f0063:	mov    0x28(%rsp),%rax
  7f0068:	lea    0x6(%rax),%rcx
  7f006c:	add    $0x8,%rax
  7f0070:	mov    %rax,%r12
  7f0073:	movzwl (%rcx),%eax
  7f0076:	mov    %r12,0x28(%rsp)
  7f007b:	mov    %eax,%r13d
  7f007e:	jmp    *0x0(%rbp,%r13,8)
  7f0083:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f0090:	mov    0x30(%rsp),%rax
  7f0095:	movzwl 0x4(%r12),%ecx
  7f009b:	mov    (%rax,%rcx,8),%rcx
  7f009f:	movzwl 0x2(%r12),%edx
  7f00a5:	vmovsd (%rax,%rdx,8),%xmm0
  7f00aa:	vmovsd %xmm0,0x390(%rsp)
  7f00b3:	mov    0x10(%rcx),%rsi
  7f00b7:	mov    0x10(%rsi),%rax
  7f00bb:	mov    %r15,%rdi
  7f00be:	vzeroupper
  7f00c1:	call   *0x8(%rax)
  7f00c4:	mov    %rax,0xa0(%rsp)
  7f00cc:	mov    0x10(%rax),%rcx
  7f00d0:	mov    0x10(%rcx),%rsi
  7f00d4:	mov    0x10(%rsi),%rdx
  7f00d8:	test   %rdx,%rdx
  7f00db:	je     7f0130 <MVM_interp_run@@Base+0x64d0>
  7f00dd:	mov    0x60(%r15),%esi
  7f00e1:	cmp    $0xf,%rsi
  7f00e5:	ja     7f0183 <MVM_interp_run@@Base+0x6523>
  7f00eb:	mov    0x70(%r15),%r8
  7f00ef:	lea    0xa0(%rsp),%r9
  7f00f7:	mov    %r9,(%r8,%rsi,8)
  7f00fb:	inc    %esi
  7f00fd:	mov    %esi,0x60(%r15)
  7f0101:	mov    %rdx,%rdi
  7f0104:	mov    %rcx,%rsi
  7f0107:	mov    %rax,%rdx
  7f010a:	mov    %rdi,%rax
  7f010d:	lea    0x18(%rdx),%rcx
  7f0111:	mov    %r15,%rdi
  7f0114:	call   *%rax
  7f0116:	decl   0x60(%r15)
  7f011a:	mov    0xa0(%rsp),%r14
  7f0122:	mov    0x10(%r14),%rsi
  7f0126:	mov    0x10(%rsi),%rdx
  7f012a:	jmp    7f0139 <MVM_interp_run@@Base+0x64d9>
  7f012c:	nopl   0x0(%rax)
  7f0130:	mov    %rsi,%rdx
  7f0133:	mov    %rcx,%rsi
  7f0136:	mov    %rax,%r14
  7f0139:	mov    %rdx,%rax
  7f013c:	lea    0x18(%r14),%rcx
  7f0140:	mov    %r15,%rdi
  7f0143:	mov    %r14,%rdx
  7f0146:	vmovsd 0x390(%rsp),%xmm0
  7f014f:	call   *0x58(%rax)
  7f0152:	mov    0x30(%rsp),%rax
  7f0157:	mov    0x28(%rsp),%rcx
  7f015c:	movzwl (%rcx),%ecx
  7f015f:	mov    %r14,(%rax,%rcx,8)
  7f0163:	mov    0x28(%rsp),%rax
  7f0168:	lea    0x6(%rax),%rcx
  7f016c:	add    $0x8,%rax
  7f0170:	mov    %rax,%r12
  7f0173:	movzwl (%rcx),%eax
  7f0176:	mov    %r12,0x28(%rsp)
  7f017b:	mov    %eax,%r13d
  7f017e:	jmp    *0x0(%rbp,%r13,8)
  7f0183:	lea    0xa0(%rsp),%rsi
  7f018b:	mov    %r15,%rdi
  7f018e:	call   7aaf20 <MVMP6str_get_str@@Base+0x970>
  7f0193:	mov    0xa0(%rsp),%rdx
  7f019b:	mov    0x10(%rdx),%rsi
  7f019f:	mov    0x10(%rsi),%rax
  7f01a3:	mov    0x10(%rax),%rdi
  7f01a7:	jmp    7f010a <MVM_interp_run@@Base+0x64aa>
  7f01ac:	mov    0x30(%rsp),%rax
  7f01b1:	movzwl 0x4(%r12),%ecx
  7f01b7:	mov    (%rax,%rcx,8),%rsi
  7f01bb:	movzwl 0x2(%r12),%ecx
  7f01c1:	mov    (%rax,%rcx,8),%rdx
  7f01c5:	mov    %r15,%rdi
  7f01c8:	vzeroupper
  7f01cb:	call   9cf980 <MVM_repr_box_str@plt>
  7f01d0:	jmp    7f0052 <MVM_interp_run@@Base+0x63f2>
  7f01d5:	mov    0x30(%rsp),%rax
  7f01da:	movzwl 0x2(%r12),%ecx
  7f01e0:	mov    (%rax,%rcx,8),%rdx
  7f01e4:	testb  $0x1,0xc(%rdx)
  7f01e8:	mov    0x10(%rdx),%rsi
  7f01ec:	jne    7f0204 <MVM_interp_run@@Base+0x65a4>
  7f01ee:	mov    0x10(%rsi),%rax
  7f01f2:	lea    0x18(%rdx),%rcx
  7f01f6:	mov    %r15,%rdi
  7f01f9:	vzeroupper
  7f01fc:	call   *0x50(%rax)
  7f01ff:	jmp    7eef84 <MVM_interp_run@@Base+0x5324>
  7f0204:	mov    0x98(%rsi),%rax
  7f020b:	test   %rax,%rax
  7f020e:	lea    -0x41aac6(%rip),%rdx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7f0215:	cmovne %rax,%rdx
  7f0219:	lea    -0x42c44c(%rip),%rsi        # 3c3dd4 <MVM_running_threads_context@@Base+0x383dac>
  7f0220:	jmp    7ef2b8 <MVM_interp_run@@Base+0x5658>
  7f0225:	mov    0x30(%rsp),%rax
  7f022a:	movzwl 0x2(%r12),%ecx
  7f0230:	mov    (%rax,%rcx,8),%rdx
  7f0234:	testb  $0x1,0xc(%rdx)
  7f0238:	mov    0x10(%rdx),%rsi
  7f023c:	jne    7f0281 <MVM_interp_run@@Base+0x6621>
  7f023e:	mov    0x10(%rsi),%rax
  7f0242:	lea    0x18(%rdx),%rcx
  7f0246:	mov    %r15,%rdi
  7f0249:	vzeroupper
  7f024c:	call   *0x60(%rax)
  7f024f:	mov    0x30(%rsp),%rax
  7f0254:	mov    0x28(%rsp),%rcx
  7f0259:	movzwl (%rcx),%ecx
  7f025c:	vmovsd %xmm0,(%rax,%rcx,8)
  7f0261:	mov    0x28(%rsp),%rax
  7f0266:	lea    0x4(%rax),%rcx
  7f026a:	add    $0x6,%rax
  7f026e:	mov    %rax,%r12
  7f0271:	movzwl (%rcx),%eax
  7f0274:	mov    %r12,0x28(%rsp)
  7f0279:	mov    %eax,%r13d
  7f027c:	jmp    *0x0(%rbp,%r13,8)
  7f0281:	mov    0x98(%rsi),%rax
  7f0288:	test   %rax,%rax
  7f028b:	lea    -0x41ab43(%rip),%rdx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7f0292:	cmovne %rax,%rdx
  7f0296:	lea    -0x42c21c(%rip),%rsi        # 3c4081 <MVM_running_threads_context@@Base+0x384059>
  7f029d:	jmp    7ef2b8 <MVM_interp_run@@Base+0x5658>
  7f02a2:	mov    0x30(%rsp),%rax
  7f02a7:	movzwl 0x2(%r12),%ecx
  7f02ad:	mov    (%rax,%rcx,8),%rdx
  7f02b1:	testb  $0x1,0xc(%rdx)
  7f02b5:	mov    0x10(%rdx),%rsi
  7f02b9:	jne    7f02d1 <MVM_interp_run@@Base+0x6671>
  7f02bb:	mov    0x10(%rsi),%rax
  7f02bf:	lea    0x18(%rdx),%rcx
  7f02c3:	mov    %r15,%rdi
  7f02c6:	vzeroupper
  7f02c9:	call   *0x70(%rax)
  7f02cc:	jmp    7eef84 <MVM_interp_run@@Base+0x5324>
  7f02d1:	mov    0x98(%rsi),%rax
  7f02d8:	test   %rax,%rax
  7f02db:	lea    -0x41ab93(%rip),%rdx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7f02e2:	cmovne %rax,%rdx
  7f02e6:	lea    -0x42c3eb(%rip),%rsi        # 3c3f02 <MVM_running_threads_context@@Base+0x383eda>
  7f02ed:	jmp    7ef2b8 <MVM_interp_run@@Base+0x5658>
  7f02f2:	mov    0x30(%rsp),%rax
  7f02f7:	movzwl 0x2(%r12),%ecx
  7f02fd:	mov    (%rax,%rcx,8),%rdx
  7f0301:	testb  $0x1,0xc(%rdx)
  7f0305:	jne    7fccfa <MVM_interp_run@@Base+0x1309a>
  7f030b:	mov    0x10(%rdx),%rsi
  7f030f:	mov    0x10(%rsi),%r10
  7f0313:	lea    0x18(%rdx),%rcx
  7f0317:	movzwl 0x4(%r12),%edi
  7f031d:	mov    (%rax,%rdi,8),%r8
  7f0321:	movzwl (%r12),%edi
  7f0326:	lea    (%rax,%rdi,8),%r9
  7f032a:	mov    %rsp,%rax
  7f032d:	movl   $0x4,(%rax)
  7f0333:	mov    %r15,%rdi
  7f0336:	vzeroupper
  7f0339:	call   *0x90(%r10)
  7f0340:	mov    0x28(%rsp),%rax
  7f0345:	lea    0x6(%rax),%rcx
  7f0349:	add    $0x8,%rax
  7f034d:	mov    %rax,%r12
  7f0350:	movzwl (%rcx),%eax
  7f0353:	mov    %r12,0x28(%rsp)
  7f0358:	mov    %eax,%r13d
  7f035b:	jmp    *0x0(%rbp,%r13,8)
  7f0360:	mov    0x30(%rsp),%rax
  7f0365:	movzwl 0x2(%r12),%ecx
  7f036b:	mov    (%rax,%rcx,8),%rdx
  7f036f:	testb  $0x1,0xc(%rdx)
  7f0373:	jne    7fccfa <MVM_interp_run@@Base+0x1309a>
  7f0379:	mov    0x10(%rdx),%rsi
  7f037d:	mov    0x10(%rsi),%r10
  7f0381:	lea    0x18(%rdx),%rcx
  7f0385:	movzwl 0x4(%r12),%edi
  7f038b:	mov    (%rax,%rdi,8),%r8
  7f038f:	movzwl (%r12),%edi
  7f0394:	lea    (%rax,%rdi,8),%r9
  7f0398:	mov    %rsp,%rax
  7f039b:	movl   $0x6,(%rax)
  7f03a1:	mov    %r15,%rdi
  7f03a4:	vzeroupper
  7f03a7:	call   *0x90(%r10)
  7f03ae:	mov    0x28(%rsp),%rax
  7f03b3:	lea    0x6(%rax),%rcx
  7f03b7:	add    $0x8,%rax
  7f03bb:	mov    %rax,%r12
  7f03be:	movzwl (%rcx),%eax
  7f03c1:	mov    %r12,0x28(%rsp)
  7f03c6:	mov    %eax,%r13d
  7f03c9:	jmp    *0x0(%rbp,%r13,8)
  7f03ce:	mov    0x30(%rsp),%rax
  7f03d3:	movzwl 0x2(%r12),%ecx
  7f03d9:	mov    (%rax,%rcx,8),%rdx
  7f03dd:	testb  $0x1,0xc(%rdx)
  7f03e1:	jne    7fccfa <MVM_interp_run@@Base+0x1309a>
  7f03e7:	mov    0x10(%rdx),%rsi
  7f03eb:	mov    0x10(%rsi),%r10
  7f03ef:	lea    0x18(%rdx),%rcx
  7f03f3:	movzwl 0x4(%r12),%edi
  7f03f9:	mov    (%rax,%rdi,8),%r8
  7f03fd:	movzwl (%r12),%edi
  7f0402:	lea    (%rax,%rdi,8),%r9
  7f0406:	mov    %rsp,%rax
  7f0409:	movl   $0x7,(%rax)
  7f040f:	mov    %r15,%rdi
  7f0412:	vzeroupper
  7f0415:	call   *0x90(%r10)
  7f041c:	mov    0x28(%rsp),%rax
  7f0421:	lea    0x6(%rax),%rcx
  7f0425:	add    $0x8,%rax
  7f0429:	mov    %rax,%r12
  7f042c:	movzwl (%rcx),%eax
  7f042f:	mov    %r12,0x28(%rsp)
  7f0434:	mov    %eax,%r13d
  7f0437:	jmp    *0x0(%rbp,%r13,8)
  7f043c:	mov    0x30(%rsp),%rax
  7f0441:	movzwl 0x2(%r12),%ecx
  7f0447:	mov    (%rax,%rcx,8),%rdx
  7f044b:	testb  $0x1,0xc(%rdx)
  7f044f:	jne    7f04a6 <MVM_interp_run@@Base+0x6846>
  7f0451:	mov    0x10(%rdx),%rsi
  7f0455:	mov    0x10(%rsi),%r10
  7f0459:	lea    0x18(%rdx),%rcx
  7f045d:	movzwl 0x4(%r12),%edi
  7f0463:	mov    (%rax,%rdi,8),%r8
  7f0467:	movzwl (%r12),%edi
  7f046c:	lea    (%rax,%rdi,8),%r9
  7f0470:	mov    %rsp,%rax
  7f0473:	movl   $0x8,(%rax)
  7f0479:	mov    %r15,%rdi
  7f047c:	vzeroupper
  7f047f:	call   *0x90(%r10)
  7f0486:	mov    0x28(%rsp),%rax
  7f048b:	lea    0x6(%rax),%rcx
  7f048f:	add    $0x8,%rax
  7f0493:	mov    %rax,%r12
  7f0496:	movzwl (%rcx),%eax
  7f0499:	mov    %r12,0x28(%rsp)
  7f049e:	mov    %eax,%r13d
  7f04a1:	jmp    *0x0(%rbp,%r13,8)
  7f04a6:	mov    0x10(%r15),%rcx
  7f04aa:	mov    0x708(%rcx),%rcx
  7f04b1:	movzwl (%r12),%edx
  7f04b6:	mov    %rcx,(%rax,%rdx,8)
  7f04ba:	mov    0x28(%rsp),%rax
  7f04bf:	lea    0x6(%rax),%rcx
  7f04c3:	add    $0x8,%rax
  7f04c7:	mov    %rax,%r12
  7f04ca:	movzwl (%rcx),%eax
  7f04cd:	mov    %r12,0x28(%rsp)
  7f04d2:	mov    %eax,%r13d
  7f04d5:	jmp    *0x0(%rbp,%r13,8)
  7f04da:	nopw   0x0(%rax,%rax,1)
  7f04e0:	mov    0x30(%rsp),%rax
  7f04e5:	movzwl (%r12),%ecx
  7f04ea:	mov    (%rax,%rcx,8),%r14
  7f04ee:	testb  $0x1,0xc(%r14)
  7f04f3:	jne    7fcc69 <MVM_interp_run@@Base+0x13009>
  7f04f9:	mov    0x10(%r14),%rsi
  7f04fd:	mov    0x10(%rsi),%r10
  7f0501:	lea    0x18(%r14),%rcx
  7f0505:	movzwl 0x2(%r12),%edx
  7f050b:	mov    (%rax,%rdx,8),%r8
  7f050f:	movzwl 0x4(%r12),%edx
  7f0515:	mov    (%rax,%rdx,8),%r9
  7f0519:	mov    %rsp,%rax
  7f051c:	movl   $0x4,(%rax)
  7f0522:	mov    %r15,%rdi
  7f0525:	mov    %r14,%rdx
  7f0528:	vzeroupper
  7f052b:	call   *0x98(%r10)
  7f0532:	cmpl   $0x0,(%r14)
  7f0536:	je     7f04ba <MVM_interp_run@@Base+0x685a>
  7f0538:	mov    0x10(%r14),%rax
  7f053c:	testb  $0x40,0x26(%rax)
  7f0540:	jne    7f04ba <MVM_interp_run@@Base+0x685a>
  7f0546:	mov    %r15,%rdi
  7f0549:	mov    %r14,%rsi
  7f054c:	call   9d1540 <MVM_sc_wb_hit_obj@plt>
  7f0551:	mov    0x28(%rsp),%rax
  7f0556:	lea    0x6(%rax),%rcx
  7f055a:	add    $0x8,%rax
  7f055e:	mov    %rax,%r12
  7f0561:	movzwl (%rcx),%eax
  7f0564:	mov    %r12,0x28(%rsp)
  7f0569:	mov    %eax,%r13d
  7f056c:	jmp    *0x0(%rbp,%r13,8)
  7f0571:	mov    0x30(%rsp),%rax
  7f0576:	movzwl (%r12),%ecx
  7f057b:	mov    (%rax,%rcx,8),%r14
  7f057f:	testb  $0x1,0xc(%r14)
  7f0584:	jne    7fcc69 <MVM_interp_run@@Base+0x13009>
  7f058a:	mov    0x10(%r14),%rsi
  7f058e:	mov    0x10(%rsi),%r10
  7f0592:	lea    0x18(%r14),%rcx
  7f0596:	movzwl 0x2(%r12),%edx
  7f059c:	mov    (%rax,%rdx,8),%r8
  7f05a0:	movzwl 0x4(%r12),%edx
  7f05a6:	mov    (%rax,%rdx,8),%r9
  7f05aa:	mov    %rsp,%rax
  7f05ad:	movl   $0x6,(%rax)
  7f05b3:	mov    %r15,%rdi
  7f05b6:	mov    %r14,%rdx
  7f05b9:	vzeroupper
  7f05bc:	call   *0x98(%r10)
  7f05c3:	cmpl   $0x0,(%r14)
  7f05c7:	je     7f05de <MVM_interp_run@@Base+0x697e>
  7f05c9:	mov    0x10(%r14),%rax
  7f05cd:	testb  $0x40,0x26(%rax)
  7f05d1:	jne    7f05de <MVM_interp_run@@Base+0x697e>
  7f05d3:	mov    %r15,%rdi
  7f05d6:	mov    %r14,%rsi
  7f05d9:	call   9d1540 <MVM_sc_wb_hit_obj@plt>
  7f05de:	mov    0x28(%rsp),%rax
  7f05e3:	lea    0x6(%rax),%rcx
  7f05e7:	add    $0x8,%rax
  7f05eb:	mov    %rax,%r12
  7f05ee:	movzwl (%rcx),%eax
  7f05f1:	mov    %r12,0x28(%rsp)
  7f05f6:	mov    %eax,%r13d
  7f05f9:	jmp    *0x0(%rbp,%r13,8)
  7f05fe:	mov    0x30(%rsp),%rax
  7f0603:	movzwl (%r12),%ecx
  7f0608:	mov    (%rax,%rcx,8),%r14
  7f060c:	testb  $0x1,0xc(%r14)
  7f0611:	jne    7fcc69 <MVM_interp_run@@Base+0x13009>
  7f0617:	mov    0x10(%r14),%rsi
  7f061b:	mov    0x10(%rsi),%r10
  7f061f:	lea    0x18(%r14),%rcx
  7f0623:	movzwl 0x2(%r12),%edx
  7f0629:	mov    (%rax,%rdx,8),%r8
  7f062d:	movzwl 0x4(%r12),%edx
  7f0633:	mov    (%rax,%rdx,8),%r9
  7f0637:	mov    %rsp,%rax
  7f063a:	movl   $0x7,(%rax)
  7f0640:	jmp    7f05b3 <MVM_interp_run@@Base+0x6953>
  7f0645:	mov    0x30(%rsp),%rax
  7f064a:	movzwl (%r12),%ecx
  7f064f:	mov    (%rax,%rcx,8),%r14
  7f0653:	testb  $0x1,0xc(%r14)
  7f0658:	jne    7fcc69 <MVM_interp_run@@Base+0x13009>
  7f065e:	mov    0x10(%r14),%rsi
  7f0662:	mov    0x10(%rsi),%r10
  7f0666:	lea    0x18(%r14),%rcx
  7f066a:	movzwl 0x2(%r12),%edx
  7f0670:	mov    (%rax,%rdx,8),%r8
  7f0674:	movzwl 0x4(%r12),%edx
  7f067a:	mov    (%rax,%rdx,8),%r9
  7f067e:	mov    %rsp,%rax
  7f0681:	movl   $0x8,(%rax)
  7f0687:	jmp    7f05b3 <MVM_interp_run@@Base+0x6953>
  7f068c:	mov    0x30(%rsp),%rax
  7f0691:	movzwl (%r12),%ecx
  7f0696:	mov    (%rax,%rcx,8),%rdx
  7f069a:	testb  $0x1,0xc(%rdx)
  7f069e:	jne    7fccfa <MVM_interp_run@@Base+0x1309a>
  7f06a4:	mov    0x10(%rdx),%rsi
  7f06a8:	mov    0x10(%rsi),%r10
  7f06ac:	lea    0x18(%rdx),%rcx
  7f06b0:	movzwl 0x2(%r12),%edi
  7f06b6:	mov    (%rax,%rdi,8),%r8
  7f06ba:	mov    %r15,%rdi
  7f06bd:	mov    $0x4,%r9d
  7f06c3:	vzeroupper
  7f06c6:	call   *0xa8(%r10)
  7f06cd:	mov    0x30(%rsp),%rcx
  7f06d2:	mov    0x28(%rsp),%rax
  7f06d7:	movzwl (%rax),%edx
  7f06da:	mov    (%rcx,%rdx,8),%rsi
  7f06de:	cmpl   $0x0,(%rsi)
  7f06e1:	je     7f0715 <MVM_interp_run@@Base+0x6ab5>
  7f06e3:	mov    0x10(%rsi),%rcx
  7f06e7:	testb  $0x40,0x26(%rcx)
  7f06eb:	jne    7f0715 <MVM_interp_run@@Base+0x6ab5>
  7f06ed:	mov    %r15,%rdi
  7f06f0:	call   9d1540 <MVM_sc_wb_hit_obj@plt>
  7f06f5:	mov    0x28(%rsp),%rax
  7f06fa:	lea    0x4(%rax),%rcx
  7f06fe:	add    $0x6,%rax
  7f0702:	mov    %rax,%r12
  7f0705:	movzwl (%rcx),%eax
  7f0708:	mov    %r12,0x28(%rsp)
  7f070d:	mov    %eax,%r13d
  7f0710:	jmp    *0x0(%rbp,%r13,8)
  7f0715:	lea    0x4(%rax),%rcx
  7f0719:	add    $0x6,%rax
  7f071d:	mov    %rax,%r12
  7f0720:	movzwl (%rcx),%eax
  7f0723:	mov    %r12,0x28(%rsp)
  7f0728:	mov    %eax,%r13d
  7f072b:	jmp    *0x0(%rbp,%r13,8)
  7f0730:	mov    0x30(%rsp),%rax
  7f0735:	movzwl (%r12),%ecx
  7f073a:	mov    (%rax,%rcx,8),%rdx
  7f073e:	testb  $0x1,0xc(%rdx)
  7f0742:	jne    7fccfa <MVM_interp_run@@Base+0x1309a>
  7f0748:	mov    0x10(%rdx),%rsi
  7f074c:	mov    0x10(%rsi),%r10
  7f0750:	lea    0x18(%rdx),%rcx
  7f0754:	movzwl 0x2(%r12),%edi
  7f075a:	mov    (%rax,%rdi,8),%r8
  7f075e:	mov    %r15,%rdi
  7f0761:	mov    $0x6,%r9d
  7f0767:	jmp    7f06c3 <MVM_interp_run@@Base+0x6a63>
  7f076c:	mov    0x30(%rsp),%rax
  7f0771:	movzwl (%r12),%ecx
  7f0776:	mov    (%rax,%rcx,8),%rdx
  7f077a:	testb  $0x1,0xc(%rdx)
  7f077e:	jne    7fccfa <MVM_interp_run@@Base+0x1309a>
  7f0784:	mov    0x10(%rdx),%rsi
  7f0788:	mov    0x10(%rsi),%r10
  7f078c:	lea    0x18(%rdx),%rcx
  7f0790:	movzwl 0x2(%r12),%edi
  7f0796:	mov    (%rax,%rdi,8),%r8
  7f079a:	mov    %r15,%rdi
  7f079d:	mov    $0x7,%r9d
  7f07a3:	jmp    7f06c3 <MVM_interp_run@@Base+0x6a63>
  7f07a8:	mov    0x30(%rsp),%rax
  7f07ad:	movzwl (%r12),%ecx
  7f07b2:	mov    (%rax,%rcx,8),%rdx
  7f07b6:	testb  $0x1,0xc(%rdx)
  7f07ba:	jne    7fccfa <MVM_interp_run@@Base+0x1309a>
  7f07c0:	mov    0x10(%rdx),%rsi
  7f07c4:	mov    0x10(%rsi),%r10
  7f07c8:	lea    0x18(%rdx),%rcx
  7f07cc:	movzwl 0x2(%r12),%edi
  7f07d2:	mov    (%rax,%rdi,8),%r8
  7f07d6:	mov    %r15,%rdi
  7f07d9:	mov    $0x8,%r9d
  7f07df:	jmp    7f06c3 <MVM_interp_run@@Base+0x6a63>
  7f07e4:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f07f0:	mov    0x30(%rsp),%rax
  7f07f5:	movzwl 0x2(%r12),%ecx
  7f07fb:	mov    (%rax,%rcx,8),%rdx
  7f07ff:	testb  $0x1,0xc(%rdx)
  7f0803:	jne    7fccfa <MVM_interp_run@@Base+0x1309a>
  7f0809:	mov    0x10(%rdx),%rsi
  7f080d:	mov    0x10(%rsi),%r10
  7f0811:	lea    0x18(%rdx),%rcx
  7f0815:	movzwl (%r12),%edi
  7f081a:	lea    (%rax,%rdi,8),%r8
  7f081e:	mov    %r15,%rdi
  7f0821:	mov    $0x4,%r9d
  7f0827:	vzeroupper
  7f082a:	call   *0xb0(%r10)
  7f0831:	mov    0x28(%rsp),%rax
  7f0836:	lea    0x4(%rax),%rcx
  7f083a:	add    $0x6,%rax
  7f083e:	mov    %rax,%r12
  7f0841:	movzwl (%rcx),%eax
  7f0844:	mov    %r12,0x28(%rsp)
  7f0849:	mov    %eax,%r13d
  7f084c:	jmp    *0x0(%rbp,%r13,8)
  7f0851:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f0860:	mov    0x30(%rsp),%rax
  7f0865:	movzwl 0x2(%r12),%ecx
  7f086b:	mov    (%rax,%rcx,8),%rdx
  7f086f:	testb  $0x1,0xc(%rdx)
  7f0873:	jne    7fccfa <MVM_interp_run@@Base+0x1309a>
  7f0879:	mov    0x10(%rdx),%rsi
  7f087d:	mov    0x10(%rsi),%r10
  7f0881:	lea    0x18(%rdx),%rcx
  7f0885:	movzwl (%r12),%edi
  7f088a:	lea    (%rax,%rdi,8),%r8
  7f088e:	mov    %r15,%rdi
  7f0891:	mov    $0x6,%r9d
  7f0897:	vzeroupper
  7f089a:	call   *0xb0(%r10)
  7f08a1:	mov    0x28(%rsp),%rax
  7f08a6:	lea    0x4(%rax),%rcx
  7f08aa:	add    $0x6,%rax
  7f08ae:	mov    %rax,%r12
  7f08b1:	movzwl (%rcx),%eax
  7f08b4:	mov    %r12,0x28(%rsp)
  7f08b9:	mov    %eax,%r13d
  7f08bc:	jmp    *0x0(%rbp,%r13,8)
  7f08c1:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f08d0:	mov    0x30(%rsp),%rax
  7f08d5:	movzwl 0x2(%r12),%ecx
  7f08db:	mov    (%rax,%rcx,8),%rdx
  7f08df:	testb  $0x1,0xc(%rdx)
  7f08e3:	jne    7fccfa <MVM_interp_run@@Base+0x1309a>
  7f08e9:	mov    0x10(%rdx),%rsi
  7f08ed:	mov    0x10(%rsi),%r10
  7f08f1:	lea    0x18(%rdx),%rcx
  7f08f5:	movzwl (%r12),%edi
  7f08fa:	lea    (%rax,%rdi,8),%r8
  7f08fe:	mov    %r15,%rdi
  7f0901:	mov    $0x7,%r9d
  7f0907:	vzeroupper
  7f090a:	call   *0xb0(%r10)
  7f0911:	mov    0x28(%rsp),%rax
  7f0916:	lea    0x4(%rax),%rcx
  7f091a:	add    $0x6,%rax
  7f091e:	mov    %rax,%r12
  7f0921:	movzwl (%rcx),%eax
  7f0924:	mov    %r12,0x28(%rsp)
  7f0929:	mov    %eax,%r13d
  7f092c:	jmp    *0x0(%rbp,%r13,8)
  7f0931:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f0940:	mov    0x30(%rsp),%rax
  7f0945:	movzwl 0x2(%r12),%ecx
  7f094b:	mov    (%rax,%rcx,8),%rdx
  7f094f:	testb  $0x1,0xc(%rdx)
  7f0953:	jne    7fccfa <MVM_interp_run@@Base+0x1309a>
  7f0959:	mov    0x10(%rdx),%rsi
  7f095d:	mov    0x10(%rsi),%r10
  7f0961:	lea    0x18(%rdx),%rcx
  7f0965:	movzwl (%r12),%edi
  7f096a:	lea    (%rax,%rdi,8),%r8
  7f096e:	mov    %r15,%rdi
  7f0971:	mov    $0x8,%r9d
  7f0977:	vzeroupper
  7f097a:	call   *0xb0(%r10)
  7f0981:	mov    0x28(%rsp),%rax
  7f0986:	lea    0x4(%rax),%rcx
  7f098a:	add    $0x6,%rax
  7f098e:	mov    %rax,%r12
  7f0991:	movzwl (%rcx),%eax
  7f0994:	mov    %r12,0x28(%rsp)
  7f0999:	mov    %eax,%r13d
  7f099c:	jmp    *0x0(%rbp,%r13,8)
  7f09a1:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f09b0:	mov    0x30(%rsp),%rax
  7f09b5:	movzwl 0x2(%r12),%ecx
  7f09bb:	mov    (%rax,%rcx,8),%rdx
  7f09bf:	testb  $0x1,0xc(%rdx)
  7f09c3:	jne    7fccfa <MVM_interp_run@@Base+0x1309a>
  7f09c9:	mov    0x10(%rdx),%rsi
  7f09cd:	mov    0x10(%rsi),%r10
  7f09d1:	lea    0x18(%rdx),%rcx
  7f09d5:	movzwl (%r12),%edi
  7f09da:	lea    (%rax,%rdi,8),%r8
  7f09de:	mov    %r15,%rdi
  7f09e1:	mov    $0x4,%r9d
  7f09e7:	vzeroupper
  7f09ea:	call   *0xc0(%r10)
  7f09f1:	mov    0x28(%rsp),%rax
  7f09f6:	lea    0x4(%rax),%rcx
  7f09fa:	add    $0x6,%rax
  7f09fe:	mov    %rax,%r12
  7f0a01:	movzwl (%rcx),%eax
  7f0a04:	mov    %r12,0x28(%rsp)
  7f0a09:	mov    %eax,%r13d
  7f0a0c:	jmp    *0x0(%rbp,%r13,8)
  7f0a11:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f0a20:	mov    0x30(%rsp),%rax
  7f0a25:	movzwl 0x2(%r12),%ecx
  7f0a2b:	mov    (%rax,%rcx,8),%rdx
  7f0a2f:	testb  $0x1,0xc(%rdx)
  7f0a33:	jne    7fccfa <MVM_interp_run@@Base+0x1309a>
  7f0a39:	mov    0x10(%rdx),%rsi
  7f0a3d:	mov    0x10(%rsi),%r10
  7f0a41:	lea    0x18(%rdx),%rcx
  7f0a45:	movzwl (%r12),%edi
  7f0a4a:	lea    (%rax,%rdi,8),%r8
  7f0a4e:	mov    %r15,%rdi
  7f0a51:	mov    $0x6,%r9d
  7f0a57:	vzeroupper
  7f0a5a:	call   *0xc0(%r10)
  7f0a61:	mov    0x28(%rsp),%rax
  7f0a66:	lea    0x4(%rax),%rcx
  7f0a6a:	add    $0x6,%rax
  7f0a6e:	mov    %rax,%r12
  7f0a71:	movzwl (%rcx),%eax
  7f0a74:	mov    %r12,0x28(%rsp)
  7f0a79:	mov    %eax,%r13d
  7f0a7c:	jmp    *0x0(%rbp,%r13,8)
  7f0a81:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f0a90:	mov    0x30(%rsp),%rax
  7f0a95:	movzwl 0x2(%r12),%ecx
  7f0a9b:	mov    (%rax,%rcx,8),%rdx
  7f0a9f:	testb  $0x1,0xc(%rdx)
  7f0aa3:	jne    7fccfa <MVM_interp_run@@Base+0x1309a>
  7f0aa9:	mov    0x10(%rdx),%rsi
  7f0aad:	mov    0x10(%rsi),%r10
  7f0ab1:	lea    0x18(%rdx),%rcx
  7f0ab5:	movzwl (%r12),%edi
  7f0aba:	lea    (%rax,%rdi,8),%r8
  7f0abe:	mov    %r15,%rdi
  7f0ac1:	mov    $0x7,%r9d
  7f0ac7:	vzeroupper
  7f0aca:	call   *0xc0(%r10)
  7f0ad1:	mov    0x28(%rsp),%rax
  7f0ad6:	lea    0x4(%rax),%rcx
  7f0ada:	add    $0x6,%rax
  7f0ade:	mov    %rax,%r12
  7f0ae1:	movzwl (%rcx),%eax
  7f0ae4:	mov    %r12,0x28(%rsp)
  7f0ae9:	mov    %eax,%r13d
  7f0aec:	jmp    *0x0(%rbp,%r13,8)
  7f0af1:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f0b00:	mov    0x30(%rsp),%rax
  7f0b05:	movzwl 0x2(%r12),%ecx
  7f0b0b:	mov    (%rax,%rcx,8),%rdx
  7f0b0f:	testb  $0x1,0xc(%rdx)
  7f0b13:	jne    7fccfa <MVM_interp_run@@Base+0x1309a>
  7f0b19:	mov    0x10(%rdx),%rsi
  7f0b1d:	mov    0x10(%rsi),%r10
  7f0b21:	lea    0x18(%rdx),%rcx
  7f0b25:	movzwl (%r12),%edi
  7f0b2a:	lea    (%rax,%rdi,8),%r8
  7f0b2e:	mov    %r15,%rdi
  7f0b31:	mov    $0x8,%r9d
  7f0b37:	vzeroupper
  7f0b3a:	call   *0xc0(%r10)
  7f0b41:	mov    0x28(%rsp),%rax
  7f0b46:	lea    0x4(%rax),%rcx
  7f0b4a:	add    $0x6,%rax
  7f0b4e:	mov    %rax,%r12
  7f0b51:	movzwl (%rcx),%eax
  7f0b54:	mov    %r12,0x28(%rsp)
  7f0b59:	mov    %eax,%r13d
  7f0b5c:	jmp    *0x0(%rbp,%r13,8)
  7f0b61:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f0b70:	mov    0x30(%rsp),%rax
  7f0b75:	movzwl (%r12),%ecx
  7f0b7a:	mov    (%rax,%rcx,8),%rdx
  7f0b7e:	testb  $0x1,0xc(%rdx)
  7f0b82:	jne    7fccfa <MVM_interp_run@@Base+0x1309a>
  7f0b88:	mov    0x10(%rdx),%rsi
  7f0b8c:	mov    0x10(%rsi),%r10
  7f0b90:	lea    0x18(%rdx),%rcx
  7f0b94:	movzwl 0x2(%r12),%edi
  7f0b9a:	mov    (%rax,%rdi,8),%r8
  7f0b9e:	mov    %r15,%rdi
  7f0ba1:	mov    $0x4,%r9d
  7f0ba7:	vzeroupper
  7f0baa:	call   *0xb8(%r10)
  7f0bb1:	mov    0x28(%rsp),%rax
  7f0bb6:	lea    0x4(%rax),%rcx
  7f0bba:	add    $0x6,%rax
  7f0bbe:	mov    %rax,%r12
  7f0bc1:	movzwl (%rcx),%eax
  7f0bc4:	mov    %r12,0x28(%rsp)
  7f0bc9:	mov    %eax,%r13d
  7f0bcc:	jmp    *0x0(%rbp,%r13,8)
  7f0bd1:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f0be0:	mov    0x30(%rsp),%rax
  7f0be5:	movzwl (%r12),%ecx
  7f0bea:	mov    (%rax,%rcx,8),%rdx
  7f0bee:	testb  $0x1,0xc(%rdx)
  7f0bf2:	jne    7fccfa <MVM_interp_run@@Base+0x1309a>
  7f0bf8:	mov    0x10(%rdx),%rsi
  7f0bfc:	mov    0x10(%rsi),%r10
  7f0c00:	lea    0x18(%rdx),%rcx
  7f0c04:	movzwl 0x2(%r12),%edi
  7f0c0a:	mov    (%rax,%rdi,8),%r8
  7f0c0e:	mov    %r15,%rdi
  7f0c11:	mov    $0x6,%r9d
  7f0c17:	vzeroupper
  7f0c1a:	call   *0xb8(%r10)
  7f0c21:	mov    0x28(%rsp),%rax
  7f0c26:	lea    0x4(%rax),%rcx
  7f0c2a:	add    $0x6,%rax
  7f0c2e:	mov    %rax,%r12
  7f0c31:	movzwl (%rcx),%eax
  7f0c34:	mov    %r12,0x28(%rsp)
  7f0c39:	mov    %eax,%r13d
  7f0c3c:	jmp    *0x0(%rbp,%r13,8)
  7f0c41:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f0c50:	mov    0x30(%rsp),%rax
  7f0c55:	movzwl (%r12),%ecx
  7f0c5a:	mov    (%rax,%rcx,8),%rdx
  7f0c5e:	testb  $0x1,0xc(%rdx)
  7f0c62:	jne    7fccfa <MVM_interp_run@@Base+0x1309a>
  7f0c68:	mov    0x10(%rdx),%rsi
  7f0c6c:	mov    0x10(%rsi),%r10
  7f0c70:	lea    0x18(%rdx),%rcx
  7f0c74:	movzwl 0x2(%r12),%edi
  7f0c7a:	mov    (%rax,%rdi,8),%r8
  7f0c7e:	mov    %r15,%rdi
  7f0c81:	mov    $0x7,%r9d
  7f0c87:	vzeroupper
  7f0c8a:	call   *0xb8(%r10)
  7f0c91:	mov    0x28(%rsp),%rax
  7f0c96:	lea    0x4(%rax),%rcx
  7f0c9a:	add    $0x6,%rax
  7f0c9e:	mov    %rax,%r12
  7f0ca1:	movzwl (%rcx),%eax
  7f0ca4:	mov    %r12,0x28(%rsp)
  7f0ca9:	mov    %eax,%r13d
  7f0cac:	jmp    *0x0(%rbp,%r13,8)
  7f0cb1:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f0cc0:	mov    0x30(%rsp),%rax
  7f0cc5:	movzwl (%r12),%ecx
  7f0cca:	mov    (%rax,%rcx,8),%rdx
  7f0cce:	testb  $0x1,0xc(%rdx)
  7f0cd2:	jne    7fccfa <MVM_interp_run@@Base+0x1309a>
  7f0cd8:	mov    0x10(%rdx),%rsi
  7f0cdc:	mov    0x10(%rsi),%r10
  7f0ce0:	lea    0x18(%rdx),%rcx
  7f0ce4:	movzwl 0x2(%r12),%edi
  7f0cea:	mov    (%rax,%rdi,8),%r8
  7f0cee:	mov    %r15,%rdi
  7f0cf1:	mov    $0x8,%r9d
  7f0cf7:	vzeroupper
  7f0cfa:	call   *0xb8(%r10)
  7f0d01:	mov    0x28(%rsp),%rax
  7f0d06:	lea    0x4(%rax),%rcx
  7f0d0a:	add    $0x6,%rax
  7f0d0e:	mov    %rax,%r12
  7f0d11:	movzwl (%rcx),%eax
  7f0d14:	mov    %r12,0x28(%rsp)
  7f0d19:	mov    %eax,%r13d
  7f0d1c:	jmp    *0x0(%rbp,%r13,8)
  7f0d21:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f0d30:	mov    0x30(%rsp),%rax
  7f0d35:	movzwl (%r12),%ecx
  7f0d3a:	mov    (%rax,%rcx,8),%rdx
  7f0d3e:	testb  $0x1,0xc(%rdx)
  7f0d42:	jne    7fccfa <MVM_interp_run@@Base+0x1309a>
  7f0d48:	mov    0x10(%rdx),%rsi
  7f0d4c:	mov    0x10(%rsi),%r10
  7f0d50:	lea    0x18(%rdx),%rcx
  7f0d54:	movzwl 0x2(%r12),%edi
  7f0d5a:	mov    (%rax,%rdi,8),%r8
  7f0d5e:	movzwl 0x4(%r12),%edi
  7f0d64:	mov    (%rax,%rdi,8),%r9
  7f0d68:	movzwl 0x6(%r12),%edi
  7f0d6e:	mov    (%rax,%rdi,8),%rax
  7f0d72:	mov    %rsp,%rdi
  7f0d75:	mov    %rax,(%rdi)
  7f0d78:	mov    %r15,%rdi
  7f0d7b:	vzeroupper
  7f0d7e:	call   *0xd0(%r10)
  7f0d85:	mov    0x28(%rsp),%rax
  7f0d8a:	lea    0x8(%rax),%rcx
  7f0d8e:	add    $0xa,%rax
  7f0d92:	mov    %rax,%r12
  7f0d95:	movzwl (%rcx),%eax
  7f0d98:	mov    %r12,0x28(%rsp)
  7f0d9d:	mov    %eax,%r13d
  7f0da0:	jmp    *0x0(%rbp,%r13,8)
  7f0da5:	data16 cs nopw 0x0(%rax,%rax,1)
  7f0db0:	mov    0x30(%rsp),%rax
  7f0db5:	movzwl (%r12),%ecx
  7f0dba:	mov    (%rax,%rcx,8),%rdx
  7f0dbe:	testb  $0x1,0xc(%rdx)
  7f0dc2:	jne    7fccfa <MVM_interp_run@@Base+0x1309a>
  7f0dc8:	mov    0x10(%rdx),%rsi
  7f0dcc:	mov    0x10(%rsi),%r9
  7f0dd0:	lea    0x18(%rdx),%rcx
  7f0dd4:	movzwl 0x2(%r12),%edi
  7f0dda:	mov    (%rax,%rdi,8),%r8
  7f0dde:	mov    %r15,%rdi
  7f0de1:	vzeroupper
  7f0de4:	call   *0xa0(%r9)
  7f0deb:	mov    0x28(%rsp),%rax
  7f0df0:	lea    0x4(%rax),%rcx
  7f0df4:	add    $0x6,%rax
  7f0df8:	mov    %rax,%r12
  7f0dfb:	movzwl (%rcx),%eax
  7f0dfe:	mov    %r12,0x28(%rsp)
  7f0e03:	mov    %eax,%r13d
  7f0e06:	jmp    *0x0(%rbp,%r13,8)
  7f0e0b:	mov    0x30(%rsp),%rax
  7f0e10:	movzwl 0x2(%r12),%ecx
  7f0e16:	mov    (%rax,%rcx,8),%rsi
  7f0e1a:	testb  $0x1,0xc(%rsi)
  7f0e1e:	jne    7f0e3a <MVM_interp_run@@Base+0x71da>
  7f0e20:	movzwl 0x4(%r12),%ecx
  7f0e26:	mov    (%rax,%rcx,8),%rdx
  7f0e2a:	mov    %r15,%rdi
  7f0e2d:	vzeroupper
  7f0e30:	call   9cfeb0 <MVM_repr_exists_pos@plt>
  7f0e35:	jmp    7f2f39 <MVM_interp_run@@Base+0x92d9>
  7f0e3a:	mov    %r13d,%eax
  7f0e3d:	shl    $0x5,%eax
  7f0e40:	lea    0x1e79e9(%rip),%rcx        # 9d8830 <MVM_zig_repr_ops@@Base+0x4ce8>
  7f0e47:	mov    %rsi,%rdx
  7f0e4a:	mov    0x8(%rax,%rcx,1),%rsi
  7f0e4f:	mov    %r15,%rdi
  7f0e52:	vzeroupper
  7f0e55:	call   9cfa50 <MVM_exception_throw_not_concrete@plt>
  7f0e5a:	mov    0x30(%rsp),%rax
  7f0e5f:	movzwl 0x2(%r12),%ecx
  7f0e65:	mov    (%rax,%rcx,8),%rdx
  7f0e69:	testb  $0x1,0xc(%rdx)
  7f0e6d:	jne    7fccfa <MVM_interp_run@@Base+0x1309a>
  7f0e73:	mov    0x10(%rdx),%rsi
  7f0e77:	mov    0x10(%rsi),%r10
  7f0e7b:	lea    0x18(%rdx),%rcx
  7f0e7f:	movzwl 0x4(%r12),%edi
  7f0e85:	mov    (%rax,%rdi,8),%r8
  7f0e89:	movzwl (%r12),%edi
  7f0e8e:	lea    (%rax,%rdi,8),%r9
  7f0e92:	mov    %rsp,%rax
  7f0e95:	movl   $0x4,(%rax)
  7f0e9b:	mov    %r15,%rdi
  7f0e9e:	vzeroupper
  7f0ea1:	call   *0x120(%r10)
  7f0ea8:	mov    0x28(%rsp),%rax
  7f0ead:	lea    0x6(%rax),%rcx
  7f0eb1:	add    $0x8,%rax
  7f0eb5:	mov    %rax,%r12
  7f0eb8:	movzwl (%rcx),%eax
  7f0ebb:	mov    %r12,0x28(%rsp)
  7f0ec0:	mov    %eax,%r13d
  7f0ec3:	jmp    *0x0(%rbp,%r13,8)
  7f0ec8:	mov    0x30(%rsp),%rax
  7f0ecd:	movzwl 0x2(%r12),%ecx
  7f0ed3:	mov    (%rax,%rcx,8),%rdx
  7f0ed7:	testb  $0x1,0xc(%rdx)
  7f0edb:	jne    7fccfa <MVM_interp_run@@Base+0x1309a>
  7f0ee1:	mov    0x10(%rdx),%rsi
  7f0ee5:	mov    0x10(%rsi),%r10
  7f0ee9:	lea    0x18(%rdx),%rcx
  7f0eed:	movzwl 0x4(%r12),%edi
  7f0ef3:	mov    (%rax,%rdi,8),%r8
  7f0ef7:	movzwl (%r12),%edi
  7f0efc:	lea    (%rax,%rdi,8),%r9
  7f0f00:	mov    %rsp,%rax
  7f0f03:	movl   $0x6,(%rax)
  7f0f09:	mov    %r15,%rdi
  7f0f0c:	vzeroupper
  7f0f0f:	call   *0x120(%r10)
  7f0f16:	mov    0x28(%rsp),%rax
  7f0f1b:	lea    0x6(%rax),%rcx
  7f0f1f:	add    $0x8,%rax
  7f0f23:	mov    %rax,%r12
  7f0f26:	movzwl (%rcx),%eax
  7f0f29:	mov    %r12,0x28(%rsp)
  7f0f2e:	mov    %eax,%r13d
  7f0f31:	jmp    *0x0(%rbp,%r13,8)
  7f0f36:	mov    0x30(%rsp),%rax
  7f0f3b:	movzwl 0x2(%r12),%ecx
  7f0f41:	mov    (%rax,%rcx,8),%rdx
  7f0f45:	testb  $0x1,0xc(%rdx)
  7f0f49:	jne    7fccfa <MVM_interp_run@@Base+0x1309a>
  7f0f4f:	mov    0x10(%rdx),%rsi
  7f0f53:	mov    0x10(%rsi),%r10
  7f0f57:	lea    0x18(%rdx),%rcx
  7f0f5b:	movzwl 0x4(%r12),%edi
  7f0f61:	mov    (%rax,%rdi,8),%r8
  7f0f65:	movzwl (%r12),%edi
  7f0f6a:	lea    (%rax,%rdi,8),%r9
  7f0f6e:	mov    %rsp,%rax
  7f0f71:	movl   $0x7,(%rax)
  7f0f77:	mov    %r15,%rdi
  7f0f7a:	vzeroupper
  7f0f7d:	call   *0x120(%r10)
  7f0f84:	mov    0x28(%rsp),%rax
  7f0f89:	lea    0x6(%rax),%rcx
  7f0f8d:	add    $0x8,%rax
  7f0f91:	mov    %rax,%r12
  7f0f94:	movzwl (%rcx),%eax
  7f0f97:	mov    %r12,0x28(%rsp)
  7f0f9c:	mov    %eax,%r13d
  7f0f9f:	jmp    *0x0(%rbp,%r13,8)
  7f0fa4:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f0fb0:	mov    0x30(%rsp),%rax
  7f0fb5:	movzwl 0x2(%r12),%ecx
  7f0fbb:	mov    (%rax,%rcx,8),%rdx
  7f0fbf:	testb  $0x1,0xc(%rdx)
  7f0fc3:	je     7f0ff9 <MVM_interp_run@@Base+0x7399>
  7f0fc5:	mov    0x10(%r15),%rcx
  7f0fc9:	mov    0x708(%rcx),%rcx
  7f0fd0:	movzwl (%r12),%edx
  7f0fd5:	mov    %rcx,(%rax,%rdx,8)
  7f0fd9:	mov    0x28(%rsp),%rax
  7f0fde:	lea    0x6(%rax),%rcx
  7f0fe2:	add    $0x8,%rax
  7f0fe6:	mov    %rax,%r12
  7f0fe9:	movzwl (%rcx),%eax
  7f0fec:	mov    %r12,0x28(%rsp)
  7f0ff1:	mov    %eax,%r13d
  7f0ff4:	jmp    *0x0(%rbp,%r13,8)
  7f0ff9:	mov    0x10(%rdx),%rsi
  7f0ffd:	mov    0x10(%rsi),%r10
  7f1001:	lea    0x18(%rdx),%rcx
  7f1005:	movzwl 0x4(%r12),%edi
  7f100b:	mov    (%rax,%rdi,8),%r8
  7f100f:	movzwl (%r12),%edi
  7f1014:	lea    (%rax,%rdi,8),%r9
  7f1018:	mov    %rsp,%rax
  7f101b:	movl   $0x8,(%rax)
  7f1021:	mov    %r15,%rdi
  7f1024:	vzeroupper
  7f1027:	call   *0x120(%r10)
  7f102e:	mov    0x28(%rsp),%rax
  7f1033:	lea    0x6(%rax),%rcx
  7f1037:	add    $0x8,%rax
  7f103b:	mov    %rax,%r12
  7f103e:	movzwl (%rcx),%eax
  7f1041:	mov    %r12,0x28(%rsp)
  7f1046:	mov    %eax,%r13d
  7f1049:	jmp    *0x0(%rbp,%r13,8)
  7f104e:	mov    0x30(%rsp),%rax
  7f1053:	movzwl (%r12),%ecx
  7f1058:	mov    (%rax,%rcx,8),%rdx
  7f105c:	testb  $0x1,0xc(%rdx)
  7f1060:	jne    7fccfa <MVM_interp_run@@Base+0x1309a>
  7f1066:	mov    0x10(%rdx),%rsi
  7f106a:	mov    0x10(%rsi),%r10
  7f106e:	lea    0x18(%rdx),%rcx
  7f1072:	movzwl 0x2(%r12),%edi
  7f1078:	mov    (%rax,%rdi,8),%r8
  7f107c:	movzwl 0x4(%r12),%edi
  7f1082:	mov    (%rax,%rdi,8),%r9
  7f1086:	mov    %rsp,%rax
  7f1089:	movl   $0x4,(%rax)
  7f108f:	mov    %r15,%rdi
  7f1092:	vzeroupper
  7f1095:	call   *0x128(%r10)
  7f109c:	mov    0x30(%rsp),%rcx
  7f10a1:	mov    0x28(%rsp),%rax
  7f10a6:	movzwl (%rax),%edx
  7f10a9:	mov    (%rcx,%rdx,8),%rsi
  7f10ad:	cmpl   $0x0,(%rsi)
  7f10b0:	je     7f10e4 <MVM_interp_run@@Base+0x7484>
  7f10b2:	mov    0x10(%rsi),%rcx
  7f10b6:	testb  $0x40,0x26(%rcx)
  7f10ba:	jne    7f10e4 <MVM_interp_run@@Base+0x7484>
  7f10bc:	mov    %r15,%rdi
  7f10bf:	call   9d1540 <MVM_sc_wb_hit_obj@plt>
  7f10c4:	mov    0x28(%rsp),%rax
  7f10c9:	lea    0x6(%rax),%rcx
  7f10cd:	add    $0x8,%rax
  7f10d1:	mov    %rax,%r12
  7f10d4:	movzwl (%rcx),%eax
  7f10d7:	mov    %r12,0x28(%rsp)
  7f10dc:	mov    %eax,%r13d
  7f10df:	jmp    *0x0(%rbp,%r13,8)
  7f10e4:	lea    0x6(%rax),%rcx
  7f10e8:	add    $0x8,%rax
  7f10ec:	mov    %rax,%r12
  7f10ef:	movzwl (%rcx),%eax
  7f10f2:	mov    %r12,0x28(%rsp)
  7f10f7:	mov    %eax,%r13d
  7f10fa:	jmp    *0x0(%rbp,%r13,8)
  7f10ff:	mov    0x30(%rsp),%rax
  7f1104:	movzwl (%r12),%ecx
  7f1109:	mov    (%rax,%rcx,8),%rdx
  7f110d:	testb  $0x1,0xc(%rdx)
  7f1111:	jne    7fccfa <MVM_interp_run@@Base+0x1309a>
  7f1117:	mov    0x10(%rdx),%rsi
  7f111b:	mov    0x10(%rsi),%r10
  7f111f:	lea    0x18(%rdx),%rcx
  7f1123:	movzwl 0x2(%r12),%edi
  7f1129:	mov    (%rax,%rdi,8),%r8
  7f112d:	movzwl 0x4(%r12),%edi
  7f1133:	mov    (%rax,%rdi,8),%r9
  7f1137:	mov    %rsp,%rax
  7f113a:	movl   $0x6,(%rax)
  7f1140:	jmp    7f108f <MVM_interp_run@@Base+0x742f>
  7f1145:	mov    0x30(%rsp),%rax
  7f114a:	movzwl (%r12),%ecx
  7f114f:	mov    (%rax,%rcx,8),%rdx
  7f1153:	testb  $0x1,0xc(%rdx)
  7f1157:	jne    7fccfa <MVM_interp_run@@Base+0x1309a>
  7f115d:	mov    0x10(%rdx),%rsi
  7f1161:	mov    0x10(%rsi),%r10
  7f1165:	lea    0x18(%rdx),%rcx
  7f1169:	movzwl 0x2(%r12),%edi
  7f116f:	mov    (%rax,%rdi,8),%r8
  7f1173:	movzwl 0x4(%r12),%edi
  7f1179:	mov    (%rax,%rdi,8),%r9
  7f117d:	mov    %rsp,%rax
  7f1180:	movl   $0x7,(%rax)
  7f1186:	jmp    7f108f <MVM_interp_run@@Base+0x742f>
  7f118b:	mov    0x30(%rsp),%rax
  7f1190:	movzwl (%r12),%ecx
  7f1195:	mov    (%rax,%rcx,8),%rdx
  7f1199:	testb  $0x1,0xc(%rdx)
  7f119d:	jne    7fccfa <MVM_interp_run@@Base+0x1309a>
  7f11a3:	mov    0x10(%rdx),%rsi
  7f11a7:	mov    0x10(%rsi),%r10
  7f11ab:	lea    0x18(%rdx),%rcx
  7f11af:	movzwl 0x2(%r12),%edi
  7f11b5:	mov    (%rax,%rdi,8),%r8
  7f11b9:	movzwl 0x4(%r12),%edi
  7f11bf:	mov    (%rax,%rdi,8),%r9
  7f11c3:	mov    %rsp,%rax
  7f11c6:	movl   $0x8,(%rax)
  7f11cc:	jmp    7f108f <MVM_interp_run@@Base+0x742f>
  7f11d1:	mov    0x30(%rsp),%rax
  7f11d6:	movzwl 0x2(%r12),%ecx
  7f11dc:	mov    (%rax,%rcx,8),%rdx
  7f11e0:	testb  $0x1,0xc(%rdx)
  7f11e4:	jne    7fccfa <MVM_interp_run@@Base+0x1309a>
  7f11ea:	mov    0x10(%rdx),%rsi
  7f11ee:	mov    0x10(%rsi),%r9
  7f11f2:	lea    0x18(%rdx),%rcx
  7f11f6:	movzwl 0x4(%r12),%edi
  7f11fc:	mov    (%rax,%rdi,8),%r8
  7f1200:	mov    %r15,%rdi
  7f1203:	vzeroupper
  7f1206:	call   *0x130(%r9)
  7f120d:	jmp    7f2f39 <MVM_interp_run@@Base+0x92d9>
  7f1212:	mov    0x30(%rsp),%rax
  7f1217:	movzwl (%r12),%ecx
  7f121c:	mov    (%rax,%rcx,8),%r14
  7f1220:	testb  $0x1,0xc(%r14)
  7f1225:	jne    7fcc69 <MVM_interp_run@@Base+0x13009>
  7f122b:	mov    0x10(%r14),%rsi
  7f122f:	mov    0x10(%rsi),%r9
  7f1233:	lea    0x18(%r14),%rcx
  7f1237:	movzwl 0x2(%r12),%edx
  7f123d:	mov    (%rax,%rdx,8),%r8
  7f1241:	mov    %r15,%rdi
  7f1244:	mov    %r14,%rdx
  7f1247:	vzeroupper
  7f124a:	call   *0x138(%r9)
  7f1251:	cmpl   $0x0,(%r14)
  7f1255:	je     7f126c <MVM_interp_run@@Base+0x760c>
  7f1257:	mov    0x10(%r14),%rax
  7f125b:	testb  $0x40,0x26(%rax)
  7f125f:	jne    7f126c <MVM_interp_run@@Base+0x760c>
  7f1261:	mov    %r15,%rdi
  7f1264:	mov    %r14,%rsi
  7f1267:	call   9d1540 <MVM_sc_wb_hit_obj@plt>
  7f126c:	mov    0x28(%rsp),%rax
  7f1271:	lea    0x4(%rax),%rcx
  7f1275:	add    $0x6,%rax
  7f1279:	mov    %rax,%r12
  7f127c:	movzwl (%rcx),%eax
  7f127f:	mov    %r12,0x28(%rsp)
  7f1284:	mov    %eax,%r13d
  7f1287:	jmp    *0x0(%rbp,%r13,8)
  7f128c:	mov    0x30(%rsp),%rax
  7f1291:	movzwl 0x2(%r12),%ecx
  7f1297:	mov    (%rax,%rcx,8),%rdx
  7f129b:	testb  $0x1,0xc(%rdx)
  7f129f:	jne    7fccfa <MVM_interp_run@@Base+0x1309a>
  7f12a5:	mov    0x10(%rdx),%rsi
  7f12a9:	mov    0x10(%rsi),%rax
  7f12ad:	lea    0x18(%rdx),%rcx
  7f12b1:	mov    %r15,%rdi
  7f12b4:	vzeroupper
  7f12b7:	call   *0x148(%rax)
  7f12bd:	jmp    7f3c92 <MVM_interp_run@@Base+0xa032>
  7f12c2:	mov    0x10(%r15),%rax
  7f12c6:	mov    0x600(%rax),%rax
  7f12cd:	jmp    7ec6f6 <MVM_interp_run@@Base+0x2a96>
  7f12d2:	mov    0x10(%r15),%rax
  7f12d6:	mov    0x608(%rax),%rax
  7f12dd:	jmp    7ec6f6 <MVM_interp_run@@Base+0x2a96>
  7f12e2:	mov    0x30(%rsp),%rax
  7f12e7:	movzwl 0x2(%r12),%ecx
  7f12ed:	mov    (%rax,%rcx,8),%rcx
  7f12f1:	mov    0x10(%rcx),%rsi
  7f12f5:	mov    0x10(%rsi),%rcx
  7f12f9:	movzwl 0x4(%r12),%edx
  7f12ff:	mov    (%rax,%rdx,8),%rdx
  7f1303:	mov    %r15,%rdi
  7f1306:	vzeroupper
  7f1309:	call   *0x1b0(%rcx)
  7f130f:	mov    0x30(%rsp),%rax
  7f1314:	mov    0x28(%rsp),%rcx
  7f1319:	movzwl 0x2(%rcx),%edx
  7f131d:	mov    (%rax,%rdx,8),%rdx
  7f1321:	movzwl (%rcx),%ecx
  7f1324:	mov    %rdx,(%rax,%rcx,8)
  7f1328:	mov    0x28(%rsp),%rax
  7f132d:	lea    0x6(%rax),%rcx
  7f1331:	add    $0x8,%rax
  7f1335:	mov    %rax,%r12
  7f1338:	movzwl (%rcx),%eax
  7f133b:	mov    %r12,0x28(%rsp)
  7f1340:	mov    %eax,%r13d
  7f1343:	jmp    *0x0(%rbp,%r13,8)
  7f1348:	lea    -0x59c1ff(%rip),%rsi        # 255150 <MVM_running_threads_context@@Base+0x215128>
  7f134f:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f1354:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f1360:	mov    0x30(%rsp),%rax
  7f1365:	movzwl (%r12),%ecx
  7f136a:	mov    (%rax,%rcx,8),%rcx
  7f136e:	movzwl 0x2(%r12),%edx
  7f1374:	mov    (%rax,%rdx,8),%rbp
  7f1378:	mov    0x10(%rcx),%r12
  7f137c:	mov    0x10(%rbp),%rsi
  7f1380:	mov    0x10(%rsi),%rax
  7f1384:	lea    0x18(%rbp),%rcx
  7f1388:	mov    %r15,%rdi
  7f138b:	mov    %rbp,%rdx
  7f138e:	vzeroupper
  7f1391:	call   *0x148(%rax)
  7f1397:	mov    %rax,%r13
  7f139a:	lea    0x0(,%rax,8),%r14
  7f13a2:	mov    0x70(%rsp),%rcx
  7f13a7:	mov    (%rcx),%rdi
  7f13aa:	cmp    $0x400,%r14
  7f13b1:	ja     7f14a7 <MVM_interp_run@@Base+0x7847>
  7f13b7:	mov    (%rdi,%rax,8),%rax
  7f13bb:	mov    0x10(%rax),%rcx
  7f13bf:	mov    0x28(%rax),%rdx
  7f13c3:	test   %rcx,%rcx
  7f13c6:	je     7f14a7 <MVM_interp_run@@Base+0x7847>
  7f13cc:	add    $0x10001,%rdx
  7f13d3:	mov    (%rcx),%rsi
  7f13d6:	mov    %rsi,0x10(%rax)
  7f13da:	mov    %rdx,0x28(%rax)
  7f13de:	mov    %rcx,%rbx
  7f13e1:	test   %r13,%r13
  7f13e4:	jle    7f1450 <MVM_interp_run@@Base+0x77f0>
  7f13e6:	xor    %eax,%eax
  7f13e8:	mov    %eax,%r14d
  7f13eb:	jmp    7f1408 <MVM_interp_run@@Base+0x77a8>
  7f13ed:	nopl   (%rax)
  7f13f0:	or     $0x20,%cl
  7f13f3:	mov    %cl,0xd(%r15)
  7f13f7:	mov    %r15,(%rbx,%r14,8)
  7f13fb:	inc    %r14
  7f13fe:	cmp    %r14,%r13
  7f1401:	mov    0x40(%rsp),%r15
  7f1406:	je     7f1450 <MVM_interp_run@@Base+0x77f0>
  7f1408:	mov    %r15,%rdi
  7f140b:	mov    %rbp,%rsi
  7f140e:	mov    %r14,%rdx
  7f1411:	call   9cf920 <MVM_repr_at_pos_o@plt>
  7f1416:	test   %rax,%rax
  7f1419:	mov    %rax,%r15
  7f141c:	je     7f13f7 <MVM_interp_run@@Base+0x7797>
  7f141e:	movzbl 0xd(%r12),%eax
  7f1424:	mov    %eax,%ecx
  7f1426:	and    $0x2,%cl
  7f1429:	je     7f13f7 <MVM_interp_run@@Base+0x7797>
  7f142b:	movzbl 0xd(%r15),%ecx
  7f1430:	test   $0x2,%cl
  7f1433:	jne    7f13f7 <MVM_interp_run@@Base+0x7797>
  7f1435:	test   $0x4,%al
  7f1437:	jne    7f13f0 <MVM_interp_run@@Base+0x7790>
  7f1439:	mov    0x40(%rsp),%rdi
  7f143e:	mov    %r12,%rsi
  7f1441:	call   7aaca0 <MVMP6str_get_str@@Base+0x6f0>
  7f1446:	movzbl 0xd(%r15),%ecx
  7f144b:	jmp    7f13f0 <MVM_interp_run@@Base+0x7790>
  7f144d:	nopl   (%rax)
  7f1450:	mov    0x28(%r12),%rdi
  7f1455:	test   %rdi,%rdi
  7f1458:	je     7f145f <MVM_interp_run@@Base+0x77ff>
  7f145a:	call   9cca80 <mi_free@plt>
  7f145f:	mov    %rbx,0x28(%r12)
  7f1464:	mov    %r13w,0x24(%r12)
  7f146a:	cmpl   $0x0,(%r12)
  7f146f:	lea    0x1e331a(%rip),%rbp        # 9d4790 <MVM_zig_repr_ops@@Base+0xc48>
  7f1476:	je     7f126c <MVM_interp_run@@Base+0x760c>
  7f147c:	mov    %r15,%rdi
  7f147f:	mov    %r12,%rsi
  7f1482:	call   9cccf0 <MVM_sc_wb_hit_st@plt>
  7f1487:	mov    0x28(%rsp),%rax
  7f148c:	lea    0x4(%rax),%rcx
  7f1490:	add    $0x6,%rax
  7f1494:	mov    %rax,%r12
  7f1497:	movzwl (%rcx),%eax
  7f149a:	mov    %r12,0x28(%rsp)
  7f149f:	mov    %eax,%r13d
  7f14a2:	jmp    *0x0(%rbp,%r13,8)
  7f14a7:	xor    %eax,%eax
  7f14a9:	mov    %eax,%ecx
  7f14ab:	mov    %r14,%rsi
  7f14ae:	mov    %rcx,%rdx
  7f14b1:	call   9d2750 <_mi_malloc_generic@plt>
  7f14b6:	test   %rax,%rax
  7f14b9:	mov    %rax,%rbx
  7f14bc:	jne    7f13e1 <MVM_interp_run@@Base+0x7781>
  7f14c2:	mov    %r14,%rdi
  7f14c5:	call   9ccab0 <MVM_malloc_after_null@plt>
  7f14ca:	mov    %rax,%rbx
  7f14cd:	jmp    7f13e1 <MVM_interp_run@@Base+0x7781>
  7f14d2:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f14e0:	mov    0x30(%rsp),%rax
  7f14e5:	movzwl (%r12),%ecx
  7f14ea:	mov    (%rax,%rcx,8),%rcx
  7f14ee:	mov    0x10(%rcx),%rsi
  7f14f2:	movzwl 0x2(%r12),%ecx
  7f14f8:	movzwl 0x26(%rsi),%edx
  7f14fc:	and    $0xfffffffc,%edx
  7f14ff:	or     (%rax,%rcx,8),%dx
  7f1503:	mov    %dx,0x26(%rsi)
  7f1507:	cmpl   $0x0,(%rsi)
  7f150a:	je     7f151c <MVM_interp_run@@Base+0x78bc>
  7f150c:	mov    %r15,%rdi
  7f150f:	vzeroupper
  7f1512:	call   9cccf0 <MVM_sc_wb_hit_st@plt>
  7f1517:	mov    0x28(%rsp),%r12
  7f151c:	lea    0x4(%r12),%rax
  7f1521:	add    $0x6,%r12
  7f1525:	movzwl (%rax),%eax
  7f1528:	mov    %r12,0x28(%rsp)
  7f152d:	mov    %eax,%r13d
  7f1530:	jmp    *0x0(%rbp,%r13,8)
  7f1535:	data16 cs nopw 0x0(%rax,%rax,1)
  7f1540:	mov    0x30(%rsp),%rax
  7f1545:	movzwl (%r12),%ecx
  7f154a:	mov    (%rax,%rcx,8),%rax
  7f154e:	mov    0x10(%rax),%r12
  7f1552:	mov    0x70(%rsp),%rax
  7f1557:	mov    (%rax),%rdi
  7f155a:	mov    0x10(%rdi),%rax
  7f155e:	mov    0x10(%rax),%rcx
  7f1562:	mov    0x28(%rax),%rdx
  7f1566:	test   %rcx,%rcx
  7f1569:	je     7f161c <MVM_interp_run@@Base+0x79bc>
  7f156f:	add    $0x10001,%rdx
  7f1576:	mov    (%rcx),%rsi
  7f1579:	mov    %rsi,0x10(%rax)
  7f157d:	mov    %rdx,0x28(%rax)
  7f1581:	mov    %rcx,%rbx
  7f1584:	mov    0x48(%r12),%rdi
  7f1589:	mov    0x30(%rsp),%rax
  7f158e:	mov    0x28(%rsp),%rcx
  7f1593:	movzwl 0x2(%rcx),%edx
  7f1597:	mov    (%rax,%rdx,8),%edx
  7f159a:	mov    %edx,0x8(%rbx)
  7f159d:	movzwl 0x4(%rcx),%ecx
  7f15a1:	mov    (%rax,%rcx,8),%r14
  7f15a5:	test   %r14,%r14
  7f15a8:	je     7f15ec <MVM_interp_run@@Base+0x798c>
  7f15aa:	movzbl 0xd(%r12),%eax
  7f15b0:	mov    %eax,%ecx
  7f15b2:	and    $0x2,%cl
  7f15b5:	je     7f15ec <MVM_interp_run@@Base+0x798c>
  7f15b7:	movzbl 0xd(%r14),%ecx
  7f15bc:	test   $0x2,%cl
  7f15bf:	jne    7f15ec <MVM_interp_run@@Base+0x798c>
  7f15c1:	test   $0x4,%al
  7f15c3:	jne    7f15e5 <MVM_interp_run@@Base+0x7985>
  7f15c5:	mov    %rdi,%r15
  7f15c8:	mov    0x40(%rsp),%rdi
  7f15cd:	mov    %r12,%rsi
  7f15d0:	vzeroupper
  7f15d3:	call   7aaca0 <MVMP6str_get_str@@Base+0x6f0>
  7f15d8:	mov    %r15,%rdi
  7f15db:	mov    0x40(%rsp),%r15
  7f15e0:	movzbl 0xd(%r14),%ecx
  7f15e5:	or     $0x20,%cl
  7f15e8:	mov    %cl,0xd(%r14)
  7f15ec:	mov    %r14,(%rbx)
  7f15ef:	mov    %rbx,0x48(%r12)
  7f15f4:	vzeroupper
  7f15f7:	call   9cca80 <mi_free@plt>
  7f15fc:	mov    0x28(%rsp),%rax
  7f1601:	lea    0x6(%rax),%rcx
  7f1605:	add    $0x8,%rax
  7f1609:	mov    %rax,%r12
  7f160c:	movzwl (%rcx),%eax
  7f160f:	mov    %r12,0x28(%rsp)
  7f1614:	mov    %eax,%r13d
  7f1617:	jmp    *0x0(%rbp,%r13,8)
  7f161c:	xor    %eax,%eax
  7f161e:	mov    %eax,%ecx
  7f1620:	mov    $0x10,%esi
  7f1625:	mov    %rcx,%rdx
  7f1628:	vzeroupper
  7f162b:	call   9d2750 <_mi_malloc_generic@plt>
  7f1630:	test   %rax,%rax
  7f1633:	mov    %rax,%rbx
  7f1636:	jne    7f1584 <MVM_interp_run@@Base+0x7924>
  7f163c:	mov    $0x10,%edi
  7f1641:	call   9ccab0 <MVM_malloc_after_null@plt>
  7f1646:	mov    %rax,%rbx
  7f1649:	jmp    7f1584 <MVM_interp_run@@Base+0x7924>
  7f164e:	lea    -0x59c43a(%rip),%rsi        # 25521b <MVM_running_threads_context@@Base+0x2151f3>
  7f1655:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f165a:	mov    0x10(%r15),%rax
  7f165e:	mov    0x640(%rax),%rax
  7f1665:	jmp    7ec6f6 <MVM_interp_run@@Base+0x2a96>
  7f166a:	mov    0x10(%r15),%rax
  7f166e:	mov    0x648(%rax),%rax
  7f1675:	jmp    7ec6f6 <MVM_interp_run@@Base+0x2a96>
  7f167a:	mov    0x10(%r15),%rax
  7f167e:	mov    0x650(%rax),%rax
  7f1685:	jmp    7ec6f6 <MVM_interp_run@@Base+0x2a96>
  7f168a:	mov    0x10(%r15),%rax
  7f168e:	mov    0x658(%rax),%rax
  7f1695:	jmp    7ec6f6 <MVM_interp_run@@Base+0x2a96>
  7f169a:	mov    0x10(%r15),%rax
  7f169e:	mov    0x690(%rax),%rax
  7f16a5:	jmp    7ec6f6 <MVM_interp_run@@Base+0x2a96>
  7f16aa:	mov    0x10(%r15),%rax
  7f16ae:	mov    0x698(%rax),%rax
  7f16b5:	jmp    7ec6f6 <MVM_interp_run@@Base+0x2a96>
  7f16ba:	mov    0x10(%r15),%rax
  7f16be:	mov    0x6a0(%rax),%rax
  7f16c5:	jmp    7ec6f6 <MVM_interp_run@@Base+0x2a96>
  7f16ca:	mov    0x10(%r15),%rax
  7f16ce:	mov    0x660(%rax),%rax
  7f16d5:	jmp    7ec6f6 <MVM_interp_run@@Base+0x2a96>
  7f16da:	mov    0x30(%rsp),%rax
  7f16df:	movzwl 0x2(%r12),%ecx
  7f16e5:	mov    (%rax,%rcx,8),%rcx
  7f16e9:	test   %rcx,%rcx
  7f16ec:	je     7f29f9 <MVM_interp_run@@Base+0x8d99>
  7f16f2:	mov    0x10(%rcx),%rcx
  7f16f6:	mov    0x10(%rcx),%rcx
  7f16fa:	xor    %edx,%edx
  7f16fc:	cmpl   $0x8,0x1c8(%rcx)
  7f1703:	sete   %cl
  7f1706:	mov    %cl,%dl
  7f1708:	mov    %edx,%ecx
  7f170a:	movzwl (%r12),%edx
  7f170f:	mov    %rcx,(%rax,%rdx,8)
  7f1713:	mov    0x28(%rsp),%rax
  7f1718:	lea    0x4(%rax),%rcx
  7f171c:	add    $0x6,%rax
  7f1720:	mov    %rax,%r12
  7f1723:	movzwl (%rcx),%eax
  7f1726:	mov    %r12,0x28(%rsp)
  7f172b:	mov    %eax,%r13d
  7f172e:	jmp    *0x0(%rbp,%r13,8)
  7f1733:	mov    0x30(%rsp),%rax
  7f1738:	movzwl 0x2(%r12),%ecx
  7f173e:	mov    (%rax,%rcx,8),%rcx
  7f1742:	test   %rcx,%rcx
  7f1745:	je     7f29f9 <MVM_interp_run@@Base+0x8d99>
  7f174b:	mov    0x10(%rcx),%rcx
  7f174f:	mov    0x10(%rcx),%rcx
  7f1753:	xor    %edx,%edx
  7f1755:	cmpl   $0x9,0x1c8(%rcx)
  7f175c:	jmp    7f1703 <MVM_interp_run@@Base+0x7aa3>
  7f175e:	mov    0x30(%rsp),%rax
  7f1763:	movzwl 0x2(%r12),%ecx
  7f1769:	mov    (%rax,%rcx,8),%rcx
  7f176d:	test   %rcx,%rcx
  7f1770:	je     7f29f9 <MVM_interp_run@@Base+0x8d99>
  7f1776:	mov    0x10(%rcx),%rcx
  7f177a:	mov    0x10(%rcx),%rcx
  7f177e:	xor    %edx,%edx
  7f1780:	cmpl   $0xd,0x1c8(%rcx)
  7f1787:	jmp    7f1703 <MVM_interp_run@@Base+0x7aa3>
  7f178c:	mov    0x30(%rsp),%rax
  7f1791:	movzwl 0x2(%r12),%ecx
  7f1797:	mov    (%rax,%rcx,8),%rcx
  7f179b:	test   %rcx,%rcx
  7f179e:	je     7f29f9 <MVM_interp_run@@Base+0x8d99>
  7f17a4:	mov    0x10(%rcx),%rcx
  7f17a8:	mov    0x10(%rcx),%rcx
  7f17ac:	xor    %edx,%edx
  7f17ae:	cmpl   $0x1,0x1c8(%rcx)
  7f17b5:	jmp    7f1703 <MVM_interp_run@@Base+0x7aa3>
  7f17ba:	mov    0x30(%rsp),%rax
  7f17bf:	movzwl 0x2(%r12),%ecx
  7f17c5:	mov    (%rax,%rcx,8),%rcx
  7f17c9:	test   %rcx,%rcx
  7f17cc:	je     7f29f9 <MVM_interp_run@@Base+0x8d99>
  7f17d2:	mov    0x10(%rcx),%rcx
  7f17d6:	mov    0x10(%rcx),%rcx
  7f17da:	xor    %edx,%edx
  7f17dc:	cmpl   $0x2,0x1c8(%rcx)
  7f17e3:	jmp    7f1703 <MVM_interp_run@@Base+0x7aa3>
  7f17e8:	nopl   0x0(%rax,%rax,1)
  7f17f0:	mov    0x30(%rsp),%rax
  7f17f5:	movzwl (%r12),%ecx
  7f17fa:	mov    (%rax,%rcx,8),%rsi
  7f17fe:	movzwl 0x2(%r12),%ecx
  7f1804:	mov    (%rax,%rcx,8),%rdx
  7f1808:	mov    %r15,%rdi
  7f180b:	vzeroupper
  7f180e:	call   9cfec0 <MVM_hll_set_config@plt>
  7f1813:	mov    0x28(%rsp),%rax
  7f1818:	lea    0x4(%rax),%rcx
  7f181c:	add    $0x6,%rax
  7f1820:	mov    %rax,%r12
  7f1823:	movzwl (%rcx),%eax
  7f1826:	mov    %r12,0x28(%rsp)
  7f182b:	mov    %eax,%r13d
  7f182e:	jmp    *0x0(%rbp,%r13,8)
  7f1833:	mov    0x38(%rsp),%rax
  7f1838:	mov    0xc8(%rax),%rax
  7f183f:	mov    0x8(%rax),%rax
  7f1843:	jmp    7ec6f6 <MVM_interp_run@@Base+0x2a96>
  7f1848:	mov    0x38(%rsp),%rax
  7f184d:	mov    0xc8(%rax),%rax
  7f1854:	mov    0x18(%rax),%rax
  7f1858:	jmp    7ec6f6 <MVM_interp_run@@Base+0x2a96>
  7f185d:	mov    0x38(%rsp),%rax
  7f1862:	mov    0xc8(%rax),%rax
  7f1869:	mov    0x20(%rax),%rax
  7f186d:	jmp    7ec6f6 <MVM_interp_run@@Base+0x2a96>
  7f1872:	mov    0x38(%rsp),%rax
  7f1877:	mov    0xc8(%rax),%rax
  7f187e:	mov    0x28(%rax),%rax
  7f1882:	jmp    7ec6f6 <MVM_interp_run@@Base+0x2a96>
  7f1887:	mov    0x38(%rsp),%rax
  7f188c:	mov    0xc8(%rax),%rax
  7f1893:	mov    0x30(%rax),%rax
  7f1897:	jmp    7ec6f6 <MVM_interp_run@@Base+0x2a96>
  7f189c:	nopl   0x0(%rax)
  7f18a0:	mov    0x10(%r15),%rdi
  7f18a4:	mov    0x9e8(%rdi),%r14
  7f18ab:	add    $0x9f0,%rdi
  7f18b2:	vzeroupper
  7f18b5:	call   9ccb30 <uv_mutex_lock@plt>
  7f18ba:	mov    0x30(%rsp),%rax
  7f18bf:	mov    0x28(%rsp),%rcx
  7f18c4:	testb  $0x1,0xc(%r14)
  7f18c9:	jne    7f1983 <MVM_interp_run@@Base+0x7d23>
  7f18cf:	movzwl 0x2(%rcx),%ecx
  7f18d3:	mov    (%rax,%rcx,8),%r8
  7f18d7:	mov    0x10(%r14),%rsi
  7f18db:	mov    0x10(%rsi),%rax
  7f18df:	cmpl   $0x2,0x1c8(%rax)
  7f18e6:	jne    7f1910 <MVM_interp_run@@Base+0x7cb0>
  7f18e8:	add    $0x18,%r14
  7f18ec:	mov    %r15,%rdi
  7f18ef:	mov    %r14,%rsi
  7f18f2:	mov    %r8,%rdx
  7f18f5:	call   7d9430 <MVM_str_hash_fetch@@Base>
  7f18fa:	test   %rax,%rax
  7f18fd:	je     7f1936 <MVM_interp_run@@Base+0x7cd6>
  7f18ff:	mov    %rax,%r12
  7f1902:	add    $0x8,%r12
  7f1906:	jmp    7f1940 <MVM_interp_run@@Base+0x7ce0>
  7f1908:	nopl   0x0(%rax,%rax,1)
  7f1910:	lea    0x18(%r14),%rcx
  7f1914:	mov    %rsp,%rdx
  7f1917:	movl   $0x8,(%rdx)
  7f191d:	lea    0xa0(%rsp),%r12
  7f1925:	mov    %r15,%rdi
  7f1928:	mov    %r14,%rdx
  7f192b:	mov    %r12,%r9
  7f192e:	call   *0x120(%rax)
  7f1934:	jmp    7f1940 <MVM_interp_run@@Base+0x7ce0>
  7f1936:	mov    $0x708,%r12d
  7f193c:	add    0x10(%r15),%r12
  7f1940:	mov    (%r12),%rdx
  7f1944:	mov    0x30(%rsp),%rax
  7f1949:	mov    0x28(%rsp),%rcx
  7f194e:	movzwl (%rcx),%ecx
  7f1951:	mov    %rdx,(%rax,%rcx,8)
  7f1955:	mov    $0x9f0,%edi
  7f195a:	add    0x10(%r15),%rdi
  7f195e:	call   9ccb40 <uv_mutex_unlock@plt>
  7f1963:	mov    0x28(%rsp),%rax
  7f1968:	lea    0x4(%rax),%rcx
  7f196c:	add    $0x6,%rax
  7f1970:	mov    %rax,%r12
  7f1973:	movzwl (%rcx),%eax
  7f1976:	mov    %r12,0x28(%rsp)
  7f197b:	mov    %eax,%r13d
  7f197e:	jmp    *0x0(%rbp,%r13,8)
  7f1983:	mov    0x10(%r15),%rdx
  7f1987:	mov    0x708(%rdx),%rdx
  7f198e:	jmp    7f194e <MVM_interp_run@@Base+0x7cee>
  7f1990:	mov    0x10(%r15),%rdi
  7f1994:	mov    0x9e8(%rdi),%r14
  7f199b:	add    $0x9f0,%rdi
  7f19a2:	vzeroupper
  7f19a5:	call   9ccb30 <uv_mutex_lock@plt>
  7f19aa:	mov    0x10(%r14),%rsi
  7f19ae:	mov    0x10(%rsi),%rax
  7f19b2:	lea    0x18(%r14),%rcx
  7f19b6:	mov    0x30(%rsp),%rdx
  7f19bb:	mov    0x28(%rsp),%rdi
  7f19c0:	movzwl 0x2(%rdi),%r8d
  7f19c5:	mov    (%rdx,%r8,8),%r8
  7f19c9:	movzwl 0x4(%rdi),%edi
  7f19cd:	mov    (%rdx,%rdi,8),%r9
  7f19d1:	mov    %rsp,%rdx
  7f19d4:	movl   $0x8,(%rdx)
  7f19da:	mov    %r15,%rdi
  7f19dd:	mov    %r14,%rdx
  7f19e0:	call   *0x128(%rax)
  7f19e6:	mov    $0x9f0,%edi
  7f19eb:	add    0x10(%r15),%rdi
  7f19ef:	call   9ccb40 <uv_mutex_unlock@plt>
  7f19f4:	mov    0x30(%rsp),%rax
  7f19f9:	mov    0x28(%rsp),%rcx
  7f19fe:	movzwl 0x4(%rcx),%edx
  7f1a02:	jmp    7f131d <MVM_interp_run@@Base+0x76bd>
  7f1a07:	mov    0x1a8(%r15),%rax
  7f1a0e:	mov    0x30(%rax),%rax
  7f1a12:	mov    0x20(%rax),%rax
  7f1a16:	mov    0xd0(%rax),%rsi
  7f1a1d:	mov    0x30(%rsp),%rax
  7f1a22:	movzwl 0x2(%r12),%ecx
  7f1a28:	mov    (%rax,%rcx,8),%rdx
  7f1a2c:	mov    %r15,%rdi
  7f1a2f:	vzeroupper
  7f1a32:	call   9cfed0 <MVM_hll_sym_get@plt>
  7f1a37:	jmp    7f3c92 <MVM_interp_run@@Base+0xa032>
  7f1a3c:	mov    0x10(%r15),%rdi
  7f1a40:	mov    0x1a8(%r15),%rax
  7f1a47:	mov    0x9b8(%rdi),%r12
  7f1a4e:	mov    0x30(%rax),%rax
  7f1a52:	mov    0x20(%rax),%rax
  7f1a56:	mov    0xd0(%rax),%r14
  7f1a5d:	add    $0x9c0,%rdi
  7f1a64:	vzeroupper
  7f1a67:	call   9ccb30 <uv_mutex_lock@plt>
  7f1a6c:	testb  $0x1,0xc(%r12)
  7f1a72:	jne    7f1c93 <MVM_interp_run@@Base+0x8033>
  7f1a78:	mov    0x10(%r12),%rsi
  7f1a7d:	mov    0x10(%rsi),%rax
  7f1a81:	cmpl   $0x2,0x1c8(%rax)
  7f1a88:	jne    7f1ab7 <MVM_interp_run@@Base+0x7e57>
  7f1a8a:	add    $0x18,%r12
  7f1a8e:	mov    %r15,%rdi
  7f1a91:	mov    %r12,%rsi
  7f1a94:	mov    %r14,%rdx
  7f1a97:	call   7d9430 <MVM_str_hash_fetch@@Base>
  7f1a9c:	test   %rax,%rax
  7f1a9f:	je     7f1aee <MVM_interp_run@@Base+0x7e8e>
  7f1aa1:	mov    %rax,%r13
  7f1aa4:	add    $0x8,%r13
  7f1aa8:	mov    0x0(%r13),%rcx
  7f1aac:	mov    0x10(%r15),%rax
  7f1ab0:	test   %rcx,%rcx
  7f1ab3:	jne    7f1b05 <MVM_interp_run@@Base+0x7ea5>
  7f1ab5:	jmp    7f1b15 <MVM_interp_run@@Base+0x7eb5>
  7f1ab7:	lea    0x18(%r12),%rcx
  7f1abc:	mov    %rsp,%rdx
  7f1abf:	movl   $0x8,(%rdx)
  7f1ac5:	lea    0xa0(%rsp),%r13
  7f1acd:	mov    %r15,%rdi
  7f1ad0:	mov    %r12,%rdx
  7f1ad3:	mov    %r14,%r8
  7f1ad6:	mov    %r13,%r9
  7f1ad9:	call   *0x120(%rax)
  7f1adf:	mov    0x0(%r13),%rcx
  7f1ae3:	mov    0x10(%r15),%rax
  7f1ae7:	test   %rcx,%rcx
  7f1aea:	jne    7f1b05 <MVM_interp_run@@Base+0x7ea5>
  7f1aec:	jmp    7f1b15 <MVM_interp_run@@Base+0x7eb5>
  7f1aee:	mov    $0x708,%r13d
  7f1af4:	add    0x10(%r15),%r13
  7f1af8:	mov    0x0(%r13),%rcx
  7f1afc:	mov    0x10(%r15),%rax
  7f1b00:	test   %rcx,%rcx
  7f1b03:	je     7f1b15 <MVM_interp_run@@Base+0x7eb5>
  7f1b05:	mov    %rcx,%rdx
  7f1b08:	cmp    0x708(%rax),%rcx
  7f1b0f:	jne    7f1c13 <MVM_interp_run@@Base+0x7fb3>
  7f1b15:	mov    0x660(%rax),%rax
  7f1b1c:	mov    0x10(%rax),%rsi
  7f1b20:	mov    0x10(%rsi),%rax
  7f1b24:	mov    %r15,%rdi
  7f1b27:	call   *0x8(%rax)
  7f1b2a:	mov    %rax,0xa0(%rsp)
  7f1b32:	mov    0x10(%rax),%rcx
  7f1b36:	mov    0x10(%rcx),%rdx
  7f1b3a:	mov    0x10(%rdx),%rdx
  7f1b3e:	test   %rdx,%rdx
  7f1b41:	je     7f1b9e <MVM_interp_run@@Base+0x7f3e>
  7f1b43:	mov    0x60(%r15),%esi
  7f1b47:	cmp    $0xf,%rsi
  7f1b4b:	ja     7f1cac <MVM_interp_run@@Base+0x804c>
  7f1b51:	mov    0x70(%r15),%r8
  7f1b55:	lea    0xa0(%rsp),%r9
  7f1b5d:	mov    %r9,(%r8,%rsi,8)
  7f1b61:	inc    %esi
  7f1b63:	mov    %esi,0x60(%r15)
  7f1b67:	mov    %rdx,%rdi
  7f1b6a:	mov    %rcx,%rsi
  7f1b6d:	mov    %rax,%rdx
  7f1b70:	mov    %rdi,%rax
  7f1b73:	lea    0x18(%rdx),%rcx
  7f1b77:	mov    %r15,%rdi
  7f1b7a:	call   *%rax
  7f1b7c:	decl   0x60(%r15)
  7f1b80:	mov    0xa0(%rsp),%r14
  7f1b88:	mov    0x10(%r15),%rax
  7f1b8c:	mov    0x9b8(%rax),%rdx
  7f1b93:	testb  $0x1,0xc(%rdx)
  7f1b97:	je     7f1bb6 <MVM_interp_run@@Base+0x7f56>
  7f1b99:	jmp    7f1cd5 <MVM_interp_run@@Base+0x8075>
  7f1b9e:	mov    %rax,%r14
  7f1ba1:	mov    0x10(%r15),%rax
  7f1ba5:	mov    0x9b8(%rax),%rdx
  7f1bac:	testb  $0x1,0xc(%rdx)
  7f1bb0:	jne    7f1cd5 <MVM_interp_run@@Base+0x8075>
  7f1bb6:	mov    0x1a8(%r15),%rax
  7f1bbd:	mov    0x30(%rax),%rax
  7f1bc1:	mov    0x20(%rax),%rax
  7f1bc5:	mov    0xd0(%rax),%r8
  7f1bcc:	mov    0x10(%rdx),%rsi
  7f1bd0:	mov    0x10(%rsi),%rax
  7f1bd4:	cmpl   $0x2,0x1c8(%rax)
  7f1bdb:	jne    7f1bf7 <MVM_interp_run@@Base+0x7f97>
  7f1bdd:	lea    0x18(%rdx),%rcx
  7f1be1:	mov    %rsp,%rax
  7f1be4:	movl   $0x8,(%rax)
  7f1bea:	mov    %r15,%rdi
  7f1bed:	mov    %r14,%r9
  7f1bf0:	call   9d1230 <MVMHash_bind_key@plt>
  7f1bf5:	jmp    7f1c10 <MVM_interp_run@@Base+0x7fb0>
  7f1bf7:	lea    0x18(%rdx),%rcx
  7f1bfb:	mov    %rsp,%rdi
  7f1bfe:	movl   $0x8,(%rdi)
  7f1c04:	mov    %r15,%rdi
  7f1c07:	mov    %r14,%r9
  7f1c0a:	call   *0x128(%rax)
  7f1c10:	mov    %r14,%rdx
  7f1c13:	testb  $0x1,0xc(%rdx)
  7f1c17:	jne    7f1cd5 <MVM_interp_run@@Base+0x8075>
  7f1c1d:	mov    0x30(%rsp),%rax
  7f1c22:	mov    0x28(%rsp),%rcx
  7f1c27:	movzwl 0x2(%rcx),%esi
  7f1c2b:	mov    (%rax,%rsi,8),%r8
  7f1c2f:	movzwl 0x4(%rcx),%ecx
  7f1c33:	mov    (%rax,%rcx,8),%r9
  7f1c37:	mov    0x10(%rdx),%rsi
  7f1c3b:	mov    0x10(%rsi),%rax
  7f1c3f:	cmpl   $0x2,0x1c8(%rax)
  7f1c46:	jne    7f1c5f <MVM_interp_run@@Base+0x7fff>
  7f1c48:	lea    0x18(%rdx),%rcx
  7f1c4c:	mov    %rsp,%rax
  7f1c4f:	movl   $0x8,(%rax)
  7f1c55:	mov    %r15,%rdi
  7f1c58:	call   9d1230 <MVMHash_bind_key@plt>
  7f1c5d:	jmp    7f1c75 <MVM_interp_run@@Base+0x8015>
  7f1c5f:	lea    0x18(%rdx),%rcx
  7f1c63:	mov    %rsp,%rdi
  7f1c66:	movl   $0x8,(%rdi)
  7f1c6c:	mov    %r15,%rdi
  7f1c6f:	call   *0x128(%rax)
  7f1c75:	mov    0x30(%rsp),%rax
  7f1c7a:	mov    0x28(%rsp),%rcx
  7f1c7f:	movzwl 0x4(%rcx),%edx
  7f1c83:	mov    (%rax,%rdx,8),%rdx
  7f1c87:	movzwl (%rcx),%ecx
  7f1c8a:	mov    %rdx,(%rax,%rcx,8)
  7f1c8e:	jmp    7f1f36 <MVM_interp_run@@Base+0x82d6>
  7f1c93:	mov    0x10(%r15),%rax
  7f1c97:	mov    0x708(%rax),%rcx
  7f1c9e:	test   %rcx,%rcx
  7f1ca1:	jne    7f1b05 <MVM_interp_run@@Base+0x7ea5>
  7f1ca7:	jmp    7f1b15 <MVM_interp_run@@Base+0x7eb5>
  7f1cac:	lea    0xa0(%rsp),%rsi
  7f1cb4:	mov    %r15,%rdi
  7f1cb7:	call   7aaf20 <MVMP6str_get_str@@Base+0x970>
  7f1cbc:	mov    0xa0(%rsp),%rdx
  7f1cc4:	mov    0x10(%rdx),%rsi
  7f1cc8:	mov    0x10(%rsi),%rax
  7f1ccc:	mov    0x10(%rax),%rdi
  7f1cd0:	jmp    7f1b70 <MVM_interp_run@@Base+0x7f10>
  7f1cd5:	lea    -0x5a068b(%rip),%rsi        # 251651 <MVM_running_threads_context@@Base+0x211629>
  7f1cdc:	mov    %r15,%rdi
  7f1cdf:	call   9cfa50 <MVM_exception_throw_not_concrete@plt>
  7f1ce4:	mov    0x30(%rsp),%rax
  7f1ce9:	movzwl 0x2(%r12),%ecx
  7f1cef:	mov    (%rax,%rcx,8),%rsi
  7f1cf3:	movzwl 0x4(%r12),%ecx
  7f1cf9:	mov    (%rax,%rcx,8),%rdx
  7f1cfd:	mov    %r15,%rdi
  7f1d00:	vzeroupper
  7f1d03:	call   9cfed0 <MVM_hll_sym_get@plt>
  7f1d08:	jmp    7f2f39 <MVM_interp_run@@Base+0x92d9>
  7f1d0d:	mov    0x10(%r15),%rdi
  7f1d11:	mov    0x9b8(%rdi),%r13
  7f1d18:	mov    0x30(%rsp),%rax
  7f1d1d:	movzwl (%r12),%ecx
  7f1d22:	mov    (%rax,%rcx,8),%r14
  7f1d26:	add    $0x9c0,%rdi
  7f1d2d:	vzeroupper
  7f1d30:	call   9ccb30 <uv_mutex_lock@plt>
  7f1d35:	testb  $0x1,0xc(%r13)
  7f1d3a:	jne    7f1f64 <MVM_interp_run@@Base+0x8304>
  7f1d40:	mov    0x10(%r13),%rsi
  7f1d44:	mov    0x10(%rsi),%rax
  7f1d48:	cmpl   $0x2,0x1c8(%rax)
  7f1d4f:	jne    7f1d7e <MVM_interp_run@@Base+0x811e>
  7f1d51:	add    $0x18,%r13
  7f1d55:	mov    %r15,%rdi
  7f1d58:	mov    %r13,%rsi
  7f1d5b:	mov    %r14,%rdx
  7f1d5e:	call   7d9430 <MVM_str_hash_fetch@@Base>
  7f1d63:	test   %rax,%rax
  7f1d66:	je     7f1db4 <MVM_interp_run@@Base+0x8154>
  7f1d68:	mov    %rax,%r12
  7f1d6b:	add    $0x8,%r12
  7f1d6f:	mov    (%r12),%rcx
  7f1d73:	mov    0x10(%r15),%rax
  7f1d77:	test   %rcx,%rcx
  7f1d7a:	jne    7f1dcb <MVM_interp_run@@Base+0x816b>
  7f1d7c:	jmp    7f1ddb <MVM_interp_run@@Base+0x817b>
  7f1d7e:	lea    0x18(%r13),%rcx
  7f1d82:	mov    %rsp,%rdx
  7f1d85:	movl   $0x8,(%rdx)
  7f1d8b:	lea    0xa0(%rsp),%r12
  7f1d93:	mov    %r15,%rdi
  7f1d96:	mov    %r13,%rdx
  7f1d99:	mov    %r14,%r8
  7f1d9c:	mov    %r12,%r9
  7f1d9f:	call   *0x120(%rax)
  7f1da5:	mov    (%r12),%rcx
  7f1da9:	mov    0x10(%r15),%rax
  7f1dad:	test   %rcx,%rcx
  7f1db0:	jne    7f1dcb <MVM_interp_run@@Base+0x816b>
  7f1db2:	jmp    7f1ddb <MVM_interp_run@@Base+0x817b>
  7f1db4:	mov    $0x708,%r12d
  7f1dba:	add    0x10(%r15),%r12
  7f1dbe:	mov    (%r12),%rcx
  7f1dc2:	mov    0x10(%r15),%rax
  7f1dc6:	test   %rcx,%rcx
  7f1dc9:	je     7f1ddb <MVM_interp_run@@Base+0x817b>
  7f1dcb:	mov    %rcx,%rdx
  7f1dce:	cmp    0x708(%rax),%rcx
  7f1dd5:	jne    7f1ed4 <MVM_interp_run@@Base+0x8274>
  7f1ddb:	mov    0x660(%rax),%rax
  7f1de2:	mov    0x10(%rax),%rsi
  7f1de6:	mov    0x10(%rsi),%rax
  7f1dea:	mov    %r15,%rdi
  7f1ded:	call   *0x8(%rax)
  7f1df0:	mov    %rax,0xa0(%rsp)
  7f1df8:	mov    0x10(%rax),%rcx
  7f1dfc:	mov    0x10(%rcx),%rdx
  7f1e00:	mov    0x10(%rdx),%rdx
  7f1e04:	test   %rdx,%rdx
  7f1e07:	je     7f1e64 <MVM_interp_run@@Base+0x8204>
  7f1e09:	mov    0x60(%r15),%esi
  7f1e0d:	cmp    $0xf,%rsi
  7f1e11:	ja     7f1f7d <MVM_interp_run@@Base+0x831d>
  7f1e17:	mov    0x70(%r15),%r8
  7f1e1b:	lea    0xa0(%rsp),%r9
  7f1e23:	mov    %r9,(%r8,%rsi,8)
  7f1e27:	inc    %esi
  7f1e29:	mov    %esi,0x60(%r15)
  7f1e2d:	mov    %rdx,%rdi
  7f1e30:	mov    %rcx,%rsi
  7f1e33:	mov    %rax,%rdx
  7f1e36:	mov    %rdi,%rax
  7f1e39:	lea    0x18(%rdx),%rcx
  7f1e3d:	mov    %r15,%rdi
  7f1e40:	call   *%rax
  7f1e42:	decl   0x60(%r15)
  7f1e46:	mov    0xa0(%rsp),%r14
  7f1e4e:	mov    0x10(%r15),%rax
  7f1e52:	mov    0x9b8(%rax),%rdx
  7f1e59:	testb  $0x1,0xc(%rdx)
  7f1e5d:	je     7f1e7c <MVM_interp_run@@Base+0x821c>
  7f1e5f:	jmp    7f1cd5 <MVM_interp_run@@Base+0x8075>
  7f1e64:	mov    %rax,%r14
  7f1e67:	mov    0x10(%r15),%rax
  7f1e6b:	mov    0x9b8(%rax),%rdx
  7f1e72:	testb  $0x1,0xc(%rdx)
  7f1e76:	jne    7f1cd5 <MVM_interp_run@@Base+0x8075>
  7f1e7c:	mov    0x30(%rsp),%rax
  7f1e81:	mov    0x28(%rsp),%rcx
  7f1e86:	movzwl (%rcx),%ecx
  7f1e89:	mov    (%rax,%rcx,8),%r8
  7f1e8d:	mov    0x10(%rdx),%rsi
  7f1e91:	mov    0x10(%rsi),%rax
  7f1e95:	cmpl   $0x2,0x1c8(%rax)
  7f1e9c:	jne    7f1eb8 <MVM_interp_run@@Base+0x8258>
  7f1e9e:	lea    0x18(%rdx),%rcx
  7f1ea2:	mov    %rsp,%rax
  7f1ea5:	movl   $0x8,(%rax)
  7f1eab:	mov    %r15,%rdi
  7f1eae:	mov    %r14,%r9
  7f1eb1:	call   9d1230 <MVMHash_bind_key@plt>
  7f1eb6:	jmp    7f1ed1 <MVM_interp_run@@Base+0x8271>
  7f1eb8:	lea    0x18(%rdx),%rcx
  7f1ebc:	mov    %rsp,%rdi
  7f1ebf:	movl   $0x8,(%rdi)
  7f1ec5:	mov    %r15,%rdi
  7f1ec8:	mov    %r14,%r9
  7f1ecb:	call   *0x128(%rax)
  7f1ed1:	mov    %r14,%rdx
  7f1ed4:	testb  $0x1,0xc(%rdx)
  7f1ed8:	jne    7f1cd5 <MVM_interp_run@@Base+0x8075>
  7f1ede:	mov    0x30(%rsp),%rax
  7f1ee3:	mov    0x28(%rsp),%rcx
  7f1ee8:	movzwl 0x2(%rcx),%esi
  7f1eec:	mov    (%rax,%rsi,8),%r8
  7f1ef0:	movzwl 0x4(%rcx),%ecx
  7f1ef4:	mov    (%rax,%rcx,8),%r9
  7f1ef8:	mov    0x10(%rdx),%rsi
  7f1efc:	mov    0x10(%rsi),%rax
  7f1f00:	cmpl   $0x2,0x1c8(%rax)
  7f1f07:	jne    7f1f20 <MVM_interp_run@@Base+0x82c0>
  7f1f09:	lea    0x18(%rdx),%rcx
  7f1f0d:	mov    %rsp,%rax
  7f1f10:	movl   $0x8,(%rax)
  7f1f16:	mov    %r15,%rdi
  7f1f19:	call   9d1230 <MVMHash_bind_key@plt>
  7f1f1e:	jmp    7f1f36 <MVM_interp_run@@Base+0x82d6>
  7f1f20:	lea    0x18(%rdx),%rcx
  7f1f24:	mov    %rsp,%rdi
  7f1f27:	movl   $0x8,(%rdi)
  7f1f2d:	mov    %r15,%rdi
  7f1f30:	call   *0x128(%rax)
  7f1f36:	mov    $0x9c0,%edi
  7f1f3b:	add    0x10(%r15),%rdi
  7f1f3f:	call   9ccb40 <uv_mutex_unlock@plt>
  7f1f44:	mov    0x28(%rsp),%rax
  7f1f49:	lea    0x6(%rax),%rcx
  7f1f4d:	add    $0x8,%rax
  7f1f51:	mov    %rax,%r12
  7f1f54:	movzwl (%rcx),%eax
  7f1f57:	mov    %r12,0x28(%rsp)
  7f1f5c:	mov    %eax,%r13d
  7f1f5f:	jmp    *0x0(%rbp,%r13,8)
  7f1f64:	mov    0x10(%r15),%rax
  7f1f68:	mov    0x708(%rax),%rcx
  7f1f6f:	test   %rcx,%rcx
  7f1f72:	jne    7f1dcb <MVM_interp_run@@Base+0x816b>
  7f1f78:	jmp    7f1ddb <MVM_interp_run@@Base+0x817b>
  7f1f7d:	lea    0xa0(%rsp),%rsi
  7f1f85:	mov    %r15,%rdi
  7f1f88:	call   7aaf20 <MVMP6str_get_str@@Base+0x970>
  7f1f8d:	mov    0xa0(%rsp),%rdx
  7f1f95:	mov    0x10(%rdx),%rsi
  7f1f99:	mov    0x10(%rsi),%rax
  7f1f9d:	mov    0x10(%rax),%rdi
  7f1fa1:	jmp    7f1e36 <MVM_interp_run@@Base+0x81d6>
  7f1fa6:	cs nopw 0x0(%rax,%rax,1)
  7f1fb0:	mov    0x30(%rsp),%rax
  7f1fb5:	movzwl 0x2(%r12),%ecx
  7f1fbb:	mov    (%rax,%rcx,8),%rsi
  7f1fbf:	mov    %r15,%rdi
  7f1fc2:	vzeroupper
  7f1fc5:	call   9cfee0 <MVM_hll_get_config_for@plt>
  7f1fca:	mov    0x30(%rsp),%rcx
  7f1fcf:	mov    0x28(%rsp),%rdx
  7f1fd4:	movzwl (%rdx),%esi
  7f1fd7:	mov    (%rcx,%rsi,8),%rcx
  7f1fdb:	mov    0x10(%rcx),%rcx
  7f1fdf:	mov    %rax,0x50(%rcx)
  7f1fe3:	lea    0x4(%rdx),%rax
  7f1fe7:	add    $0x6,%rdx
  7f1feb:	mov    %rdx,%r12
  7f1fee:	movzwl (%rax),%eax
  7f1ff1:	mov    %rdx,0x28(%rsp)
  7f1ff6:	mov    %eax,%r13d
  7f1ff9:	jmp    *0x0(%rbp,%r13,8)
  7f1ffe:	xchg   %ax,%ax
  7f2000:	mov    0x30(%rsp),%rax
  7f2005:	movzwl 0x2(%r12),%ecx
  7f200b:	mov    (%rax,%rcx,8),%rcx
  7f200f:	movzwl (%r12),%edx
  7f2014:	mov    (%rax,%rdx,8),%rax
  7f2018:	mov    0x10(%rax),%rax
  7f201c:	mov    %rcx,0x58(%rax)
  7f2020:	lea    0x4(%r12),%rax
  7f2025:	add    $0x6,%r12
  7f2029:	movzwl (%rax),%eax
  7f202c:	mov    %r12,0x28(%rsp)
  7f2031:	mov    %eax,%r13d
  7f2034:	jmp    *0x0(%rbp,%r13,8)
  7f2039:	lea    -0x59cf70(%rip),%rsi        # 2550d0 <MVM_running_threads_context@@Base+0x2150a8>
  7f2040:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f2045:	data16 cs nopw 0x0(%rax,%rax,1)
  7f2050:	mov    $0x990,%edi
  7f2055:	add    0x10(%r15),%rdi
  7f2059:	vzeroupper
  7f205c:	call   9ccb30 <uv_mutex_lock@plt>
  7f2061:	mov    0x10(%r15),%rdi
  7f2065:	incq   0x988(%rdi)
  7f206c:	add    $0x990,%rdi
  7f2073:	call   9ccb40 <uv_mutex_unlock@plt>
  7f2078:	mov    0x28(%rsp),%rax
  7f207d:	lea    0x2(%rax),%r12
  7f2081:	movzwl (%rax),%eax
  7f2084:	mov    %r12,0x28(%rsp)
  7f2089:	mov    %eax,%r13d
  7f208c:	jmp    *0x0(%rbp,%r13,8)
  7f2091:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f20a0:	mov    $0x990,%edi
  7f20a5:	add    0x10(%r15),%rdi
  7f20a9:	vzeroupper
  7f20ac:	call   9ccb30 <uv_mutex_lock@plt>
  7f20b1:	mov    0x10(%r15),%rdi
  7f20b5:	decq   0x988(%rdi)
  7f20bc:	add    $0x990,%rdi
  7f20c3:	call   9ccb40 <uv_mutex_unlock@plt>
  7f20c8:	mov    0x28(%rsp),%rax
  7f20cd:	lea    0x2(%rax),%r12
  7f20d1:	movzwl (%rax),%eax
  7f20d4:	mov    %r12,0x28(%rsp)
  7f20d9:	mov    %eax,%r13d
  7f20dc:	jmp    *0x0(%rbp,%r13,8)
  7f20e1:	mov    0x30(%rsp),%rax
  7f20e6:	movzwl 0x2(%r12),%ecx
  7f20ec:	mov    (%rax,%rcx,8),%rsi
  7f20f0:	mov    %r15,%rdi
  7f20f3:	vzeroupper
  7f20f6:	call   9cfef0 <MVM_iter@plt>
  7f20fb:	jmp    7f3c92 <MVM_interp_run@@Base+0xa032>
  7f2100:	mov    0x30(%rsp),%rbx
  7f2105:	movzwl 0x2(%r12),%eax
  7f210b:	mov    (%rbx,%rax,8),%rdx
  7f210f:	testb  $0x1,0xc(%rdx)
  7f2113:	jne    7fccfa <MVM_interp_run@@Base+0x1309a>
  7f2119:	mov    0x10(%rdx),%rax
  7f211d:	mov    0x10(%rax),%rcx
  7f2121:	cmpl   $0xf,0x1c8(%rcx)
  7f2128:	jne    7f2265 <MVM_interp_run@@Base+0x8605>
  7f212e:	cmpl   $0x4,0x18(%rdx)
  7f2132:	jne    7f2265 <MVM_interp_run@@Base+0x8605>
  7f2138:	mov    0x28(%rdx),%eax
  7f213b:	mov    %eax,%r14d
  7f213e:	test   %r14,%r14
  7f2141:	je     7f22bb <MVM_interp_run@@Base+0x865b>
  7f2147:	mov    0x20(%rdx),%rax
  7f214b:	mov    0x18(%rax),%r13
  7f214f:	test   %r13,%r13
  7f2152:	je     7f22b5 <MVM_interp_run@@Base+0x8655>
  7f2158:	cmpb   $0x0,0x3(%r13)
  7f215d:	jne    7f228d <MVM_interp_run@@Base+0x862d>
  7f2163:	movzbl 0x0(%r13),%ecx
  7f2168:	mov    $0x1,%eax
  7f216d:	test   %cl,%cl
  7f216f:	js     7f2188 <MVM_interp_run@@Base+0x8528>
  7f2171:	movzbl 0x1(%r13),%edx
  7f2176:	test   %dl,%dl
  7f2178:	je     7f21f0 <MVM_interp_run@@Base+0x8590>
  7f217a:	movzbl %dl,%esi
  7f217d:	mov    %r13,%rdi
  7f2180:	vzeroupper
  7f2183:	call   7d6100 <MVM_str_hash_at_start@@Base+0x80>
  7f2188:	cmp    %eax,%r14d
  7f218b:	je     7f22bb <MVM_interp_run@@Base+0x865b>
  7f2191:	test   %r13,%r13
  7f2194:	je     7f22c7 <MVM_interp_run@@Base+0x8667>
  7f219a:	cmpb   $0x0,0x3(%r13)
  7f219f:	jne    7f22a1 <MVM_interp_run@@Base+0x8641>
  7f21a5:	movzbl 0x0(%r13),%eax
  7f21aa:	test   %al,%al
  7f21ac:	js     7f22c7 <MVM_interp_run@@Base+0x8667>
  7f21b2:	movzbl 0x1(%r13),%ecx
  7f21b7:	test   %cl,%cl
  7f21b9:	je     7f21d0 <MVM_interp_run@@Base+0x8570>
  7f21bb:	mov    %r14d,%edx
  7f21be:	movzbl %cl,%esi
  7f21c1:	mov    %r13,%rdi
  7f21c4:	vzeroupper
  7f21c7:	call   7b0eb0 <MVM_ptr_hash_fetch_and_delete@@Base+0x2f20>
  7f21cc:	jmp    7f2230 <MVM_interp_run@@Base+0x85d0>
  7f21ce:	xchg   %ax,%ax
  7f21d0:	test   %al,%al
  7f21d2:	je     7f2217 <MVM_interp_run@@Base+0x85b7>
  7f21d4:	movzbl 0x2(%r13),%eax
  7f21d9:	imul   %rax,%r14
  7f21dd:	sub    %r14,%r13
  7f21e0:	mov    %r13,%rax
  7f21e3:	jmp    7f2230 <MVM_interp_run@@Base+0x85d0>
  7f21e5:	data16 cs nopw 0x0(%rax,%rax,1)
  7f21f0:	mov    0x4(%r13),%edx
  7f21f4:	test   %cl,%cl
  7f21f6:	je     7f225c <MVM_interp_run@@Base+0x85fc>
  7f21f8:	test   %edx,%edx
  7f21fa:	je     7f2188 <MVM_interp_run@@Base+0x8528>
  7f21fc:	movzbl 0x14(%r13),%eax
  7f2201:	movzbl 0x16(%r13),%ecx
  7f2206:	mov    $0x1,%edx
  7f220b:	shlx   %eax,%edx,%eax
  7f2210:	add    %ecx,%eax
  7f2212:	jmp    7f2188 <MVM_interp_run@@Base+0x8528>
  7f2217:	mov    %r14d,%eax
  7f221a:	dec    %eax
  7f221c:	mov    0xc(%r13),%ecx
  7f2220:	add    %r13,%rcx
  7f2223:	movzbl 0x2(%r13),%edx
  7f2228:	imul   %rdx,%rax
  7f222c:	add    %rcx,%rax
  7f222f:	nop
  7f2230:	mov    (%rax),%rax
  7f2233:	movzwl (%r12),%ecx
  7f2238:	mov    %rax,(%rbx,%rcx,8)
  7f223c:	mov    0x28(%rsp),%rax
  7f2241:	lea    0x4(%rax),%rcx
  7f2245:	add    $0x6,%rax
  7f2249:	mov    %rax,%r12
  7f224c:	movzwl (%rcx),%eax
  7f224f:	mov    %r12,0x28(%rsp)
  7f2254:	mov    %eax,%r13d
  7f2257:	jmp    *0x0(%rbp,%r13,8)
  7f225c:	inc    %edx
  7f225e:	mov    %edx,%eax
  7f2260:	jmp    7f2188 <MVM_interp_run@@Base+0x8528>
  7f2265:	mov    0x1c0(%rcx),%rdx
  7f226c:	mov    0x98(%rax),%rax
  7f2273:	test   %rax,%rax
  7f2276:	lea    -0x41cb2e(%rip),%rcx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7f227d:	cmovne %rax,%rcx
  7f2281:	lea    -0x424047(%rip),%rsi        # 3ce241 <MVM_running_threads_context@@Base+0x38e219>
  7f2288:	jmp    7ea1ac <MVM_interp_run@@Base+0x54c>
  7f228d:	lea    -0x5a32fc(%rip),%rsi        # 24ef98 <MVM_running_threads_context@@Base+0x20ef70>
  7f2294:	xor    %eax,%eax
  7f2296:	mov    %r15,%rdi
  7f2299:	vzeroupper
  7f229c:	call   9cd220 <MVM_oops@plt>
  7f22a1:	lea    -0x5a31e3(%rip),%rsi        # 24f0c5 <MVM_running_threads_context@@Base+0x20f09d>
  7f22a8:	xor    %eax,%eax
  7f22aa:	mov    %r15,%rdi
  7f22ad:	vzeroupper
  7f22b0:	call   9cd220 <MVM_oops@plt>
  7f22b5:	cmp    $0x1,%r14d
  7f22b9:	jne    7f22c7 <MVM_interp_run@@Base+0x8667>
  7f22bb:	lea    -0x58f405(%rip),%rsi        # 262ebd <MVM_running_threads_context@@Base+0x222e95>
  7f22c2:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f22c7:	lea    -0x58f37f(%rip),%rsi        # 262f4f <MVM_running_threads_context@@Base+0x222f27>
  7f22ce:	xor    %eax,%eax
  7f22d0:	mov    %r15,%rdi
  7f22d3:	vzeroupper
  7f22d6:	call   9cd220 <MVM_oops@plt>
  7f22db:	mov    0x30(%rsp),%rax
  7f22e0:	movzwl 0x2(%r12),%ecx
  7f22e6:	mov    (%rax,%rcx,8),%rdx
  7f22ea:	testb  $0x1,0xc(%rdx)
  7f22ee:	jne    7fccfa <MVM_interp_run@@Base+0x1309a>
  7f22f4:	mov    %r15,%rdi
  7f22f7:	mov    %rdx,%rsi
  7f22fa:	vzeroupper
  7f22fd:	call   9cff00 <MVM_iterval@plt>
  7f2302:	jmp    7f3c92 <MVM_interp_run@@Base+0xa032>
  7f2307:	mov    0x30(%rsp),%rax
  7f230c:	movzwl 0x2(%r12),%ecx
  7f2312:	mov    (%rax,%rcx,8),%rcx
  7f2316:	mov    0x10(%rcx),%rdx
  7f231a:	mov    0x10(%rdx),%rdx
  7f231e:	cmpl   $0x6,0x1c8(%rdx)
  7f2325:	jne    7f2336 <MVM_interp_run@@Base+0x86d6>
  7f2327:	testb  $0x1,0xc(%rcx)
  7f232b:	jne    7f2336 <MVM_interp_run@@Base+0x86d6>
  7f232d:	mov    0x30(%rcx),%rcx
  7f2331:	jmp    7f170a <MVM_interp_run@@Base+0x7aaa>
  7f2336:	lea    -0x5abe4d(%rip),%rsi        # 2464f0 <MVM_running_threads_context@@Base+0x2064c8>
  7f233d:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f2342:	mov    0x30(%rsp),%rax
  7f2347:	movzwl 0x2(%r12),%ecx
  7f234d:	mov    (%rax,%rcx,8),%rcx
  7f2351:	mov    0x10(%rcx),%rdx
  7f2355:	mov    0x10(%rdx),%rdx
  7f2359:	cmpl   $0x6,0x1c8(%rdx)
  7f2360:	je     7eeae2 <MVM_interp_run@@Base+0x4e82>
  7f2366:	xor    %ecx,%ecx
  7f2368:	movzwl (%r12),%edx
  7f236d:	mov    %rcx,(%rax,%rdx,8)
  7f2371:	mov    0x28(%rsp),%rax
  7f2376:	lea    0x4(%rax),%rcx
  7f237a:	add    $0x6,%rax
  7f237e:	mov    %rax,%r12
  7f2381:	movzwl (%rcx),%eax
  7f2384:	mov    %r12,0x28(%rsp)
  7f2389:	mov    %eax,%r13d
  7f238c:	jmp    *0x0(%rbp,%r13,8)
  7f2391:	mov    0x30(%rsp),%rax
  7f2396:	movzwl 0x2(%r12),%ecx
  7f239c:	mov    (%rax,%rcx,8),%rsi
  7f23a0:	mov    %r15,%rdi
  7f23a3:	vzeroupper
  7f23a6:	call   9cff10 <MVM_frame_get_code_object@plt>
  7f23ab:	jmp    7f3c92 <MVM_interp_run@@Base+0xa032>
  7f23b0:	mov    0x30(%rsp),%rax
  7f23b5:	movzwl (%r12),%ecx
  7f23ba:	mov    (%rax,%rcx,8),%r13
  7f23be:	mov    0x10(%r13),%rcx
  7f23c2:	mov    0x10(%rcx),%rcx
  7f23c6:	cmpl   $0x6,0x1c8(%rcx)
  7f23cd:	jne    7f2431 <MVM_interp_run@@Base+0x87d1>
  7f23cf:	movzwl 0x2(%r12),%ecx
  7f23d5:	mov    (%rax,%rcx,8),%rbx
  7f23d9:	test   %rbx,%rbx
  7f23dc:	je     7f2414 <MVM_interp_run@@Base+0x87b4>
  7f23de:	movzbl 0xd(%r13),%eax
  7f23e3:	mov    %eax,%ecx
  7f23e5:	and    $0x2,%cl
  7f23e8:	je     7f2414 <MVM_interp_run@@Base+0x87b4>
  7f23ea:	movzbl 0xd(%rbx),%ecx
  7f23ee:	test   $0x2,%cl
  7f23f1:	jne    7f2414 <MVM_interp_run@@Base+0x87b4>
  7f23f3:	test   $0x4,%al
  7f23f5:	jne    7f240e <MVM_interp_run@@Base+0x87ae>
  7f23f7:	mov    %r15,%rdi
  7f23fa:	mov    %r13,%rsi
  7f23fd:	vzeroupper
  7f2400:	call   7aaca0 <MVMP6str_get_str@@Base+0x6f0>
  7f2405:	movzbl 0xd(%rbx),%ecx
  7f2409:	mov    0x28(%rsp),%r12
  7f240e:	or     $0x20,%cl
  7f2411:	mov    %cl,0xd(%rbx)
  7f2414:	mov    %rbx,0x28(%r13)
  7f2418:	lea    0x4(%r12),%rax
  7f241d:	add    $0x6,%r12
  7f2421:	movzwl (%rax),%eax
  7f2424:	mov    %r12,0x28(%rsp)
  7f2429:	mov    %eax,%r13d
  7f242c:	jmp    *0x0(%rbp,%r13,8)
  7f2431:	lea    -0x5951d1(%rip),%rsi        # 25d267 <MVM_running_threads_context@@Base+0x21d23f>
  7f2438:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f243d:	nopl   (%rax)
  7f2440:	mov    0x30(%rsp),%rax
  7f2445:	movzwl (%r12),%ecx
  7f244a:	mov    (%rax,%rcx,8),%r13
  7f244e:	mov    0x10(%r13),%rcx
  7f2452:	mov    0x10(%rcx),%rcx
  7f2456:	cmpl   $0x6,0x1c8(%rcx)
  7f245d:	jne    7f24c1 <MVM_interp_run@@Base+0x8861>
  7f245f:	movzwl 0x2(%r12),%ecx
  7f2465:	mov    (%rax,%rcx,8),%rbx
  7f2469:	test   %rbx,%rbx
  7f246c:	je     7f24a4 <MVM_interp_run@@Base+0x8844>
  7f246e:	movzbl 0xd(%r13),%eax
  7f2473:	mov    %eax,%ecx
  7f2475:	and    $0x2,%cl
  7f2478:	je     7f24a4 <MVM_interp_run@@Base+0x8844>
  7f247a:	movzbl 0xd(%rbx),%ecx
  7f247e:	test   $0x2,%cl
  7f2481:	jne    7f24a4 <MVM_interp_run@@Base+0x8844>
  7f2483:	test   $0x4,%al
  7f2485:	jne    7f249e <MVM_interp_run@@Base+0x883e>
  7f2487:	mov    %r15,%rdi
  7f248a:	mov    %r13,%rsi
  7f248d:	vzeroupper
  7f2490:	call   7aaca0 <MVMP6str_get_str@@Base+0x6f0>
  7f2495:	movzbl 0xd(%rbx),%ecx
  7f2499:	mov    0x28(%rsp),%r12
  7f249e:	or     $0x20,%cl
  7f24a1:	mov    %cl,0xd(%rbx)
  7f24a4:	mov    %rbx,0x30(%r13)
  7f24a8:	lea    0x4(%r12),%rax
  7f24ad:	add    $0x6,%r12
  7f24b1:	movzwl (%rax),%eax
  7f24b4:	mov    %r12,0x28(%rsp)
  7f24b9:	mov    %eax,%r13d
  7f24bc:	jmp    *0x0(%rbp,%r13,8)
  7f24c1:	lea    -0x595229(%rip),%rsi        # 25d29f <MVM_running_threads_context@@Base+0x21d277>
  7f24c8:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f24cd:	nopl   (%rax)
  7f24d0:	mov    0x30(%rsp),%rax
  7f24d5:	movzwl (%r12),%ecx
  7f24da:	mov    (%rax,%rcx,8),%r13
  7f24de:	mov    0x10(%r13),%rcx
  7f24e2:	mov    0x10(%rcx),%rcx
  7f24e6:	cmpl   $0x6,0x1c8(%rcx)
  7f24ed:	jne    7f25f7 <MVM_interp_run@@Base+0x8997>
  7f24f3:	testb  $0x1,0xc(%r13)
  7f24f8:	jne    7f25f7 <MVM_interp_run@@Base+0x8997>
  7f24fe:	movzwl 0x2(%r12),%ecx
  7f2504:	mov    (%rax,%rcx,8),%rsi
  7f2508:	mov    0x10(%rsi),%rax
  7f250c:	mov    0x10(%rax),%rax
  7f2510:	cmpl   $0x10,0x1c8(%rax)
  7f2517:	jne    7f2603 <MVM_interp_run@@Base+0x89a3>
  7f251d:	testb  $0x1,0xc(%rsi)
  7f2521:	jne    7f2603 <MVM_interp_run@@Base+0x89a3>
  7f2527:	mov    %r15,%rdi
  7f252a:	vzeroupper
  7f252d:	call   9cff20 <MVM_context_get_frame_or_outer@plt>
  7f2532:	test   %rax,%rax
  7f2535:	je     7f260f <MVM_interp_run@@Base+0x89af>
  7f253b:	mov    %rax,%rbx
  7f253e:	mov    0x18(%r13),%r14
  7f2542:	mov    0x20(%r13),%r15
  7f2546:	mov    0x30(%rax),%r12
  7f254a:	test   %r12,%r12
  7f254d:	je     7f2593 <MVM_interp_run@@Base+0x8933>
  7f254f:	movzbl 0xd(%r14),%ecx
  7f2554:	mov    %ecx,%edx
  7f2556:	and    $0x2,%dl
  7f2559:	je     7f2593 <MVM_interp_run@@Base+0x8933>
  7f255b:	movzbl 0xd(%r12),%edx
  7f2561:	test   $0x2,%dl
  7f2564:	jne    7f2593 <MVM_interp_run@@Base+0x8933>
  7f2566:	test   $0x4,%cl
  7f2569:	jne    7f258b <MVM_interp_run@@Base+0x892b>
  7f256b:	mov    0x40(%rsp),%rdi
  7f2570:	mov    %r14,%rsi
  7f2573:	mov    %rax,%rbp
  7f2576:	call   7aaca0 <MVMP6str_get_str@@Base+0x6f0>
  7f257b:	mov    %rbp,%rax
  7f257e:	lea    0x1e220b(%rip),%rbp        # 9d4790 <MVM_zig_repr_ops@@Base+0xc48>
  7f2585:	movzbl 0xd(%r12),%edx
  7f258b:	or     $0x20,%dl
  7f258e:	mov    %dl,0xd(%r12)
  7f2593:	mov    %r12,0xc0(%r14)
  7f259a:	cmp    %rax,%r15
  7f259d:	mov    0x40(%rsp),%r15
  7f25a2:	je     7f126c <MVM_interp_run@@Base+0x760c>
  7f25a8:	movzbl 0xd(%r13),%eax
  7f25ad:	test   $0x2,%al
  7f25af:	je     7f25d3 <MVM_interp_run@@Base+0x8973>
  7f25b1:	movzbl 0xd(%rbx),%ecx
  7f25b5:	test   $0x2,%cl
  7f25b8:	jne    7f25d3 <MVM_interp_run@@Base+0x8973>
  7f25ba:	test   $0x4,%al
  7f25bc:	jne    7f25cd <MVM_interp_run@@Base+0x896d>
  7f25be:	mov    %r15,%rdi
  7f25c1:	mov    %r13,%rsi
  7f25c4:	call   7aaca0 <MVMP6str_get_str@@Base+0x6f0>
  7f25c9:	movzbl 0xd(%rbx),%ecx
  7f25cd:	or     $0x20,%cl
  7f25d0:	mov    %cl,0xd(%rbx)
  7f25d3:	mov    %rbx,0x20(%r13)
  7f25d7:	mov    0x28(%rsp),%rax
  7f25dc:	lea    0x4(%rax),%rcx
  7f25e0:	add    $0x6,%rax
  7f25e4:	mov    %rax,%r12
  7f25e7:	movzwl (%rcx),%eax
  7f25ea:	mov    %r12,0x28(%rsp)
  7f25ef:	mov    %eax,%r13d
  7f25f2:	jmp    *0x0(%rbp,%r13,8)
  7f25f7:	lea    -0x5953d4(%rip),%rsi        # 25d22a <MVM_running_threads_context@@Base+0x21d202>
  7f25fe:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f2603:	lea    -0x5b00ef(%rip),%rsi        # 24251b <MVM_running_threads_context@@Base+0x2024f3>
  7f260a:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f260f:	lea    -0x5b1946(%rip),%rsi        # 240cd0 <MVM_running_threads_context@@Base+0x200ca8>
  7f2616:	xor    %eax,%eax
  7f2618:	mov    0x40(%rsp),%rdi
  7f261d:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7f2622:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f2630:	lea    0x8(%r12),%rax
  7f2635:	add    $0xa,%r12
  7f2639:	movzwl (%rax),%eax
  7f263c:	mov    %r12,0x28(%rsp)
  7f2641:	mov    %eax,%r13d
  7f2644:	jmp    *0x0(%rbp,%r13,8)
  7f2649:	lea    -0x59d4bf(%rip),%rsi        # 255191 <MVM_running_threads_context@@Base+0x215169>
  7f2650:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f2655:	data16 cs nopw 0x0(%rax,%rax,1)
  7f2660:	mov    0x30(%rsp),%rax
  7f2665:	movzwl 0x2(%r12),%ecx
  7f266b:	mov    (%rax,%rcx,8),%rsi
  7f266f:	mov    0x10(%rsi),%rax
  7f2673:	mov    0x10(%rax),%rax
  7f2677:	cmpl   $0x6,0x1c8(%rax)
  7f267e:	jne    7f2793 <MVM_interp_run@@Base+0x8b33>
  7f2684:	mov    %r15,%rdi
  7f2687:	vzeroupper
  7f268a:	call   9cff30 <MVM_repr_clone@plt>
  7f268f:	mov    0x30(%rsp),%rcx
  7f2694:	mov    0x28(%rsp),%rdx
  7f2699:	movzwl (%rdx),%edx
  7f269c:	mov    %rax,(%rcx,%rdx,8)
  7f26a0:	mov    %rax,0x88(%rsp)
  7f26a8:	mov    0x60(%r15),%ecx
  7f26ac:	cmp    $0xf,%rcx
  7f26b0:	ja     7f26da <MVM_interp_run@@Base+0x8a7a>
  7f26b2:	lea    0x88(%rsp),%rdx
  7f26ba:	mov    0x70(%r15),%rdi
  7f26be:	mov    %rdx,(%rdi,%rcx,8)
  7f26c2:	inc    %ecx
  7f26c4:	mov    %ecx,0x60(%r15)
  7f26c8:	mov    0x18(%rax),%rdx
  7f26cc:	cmpb   $0x0,0xac(%rdx)
  7f26d3:	je     7f2700 <MVM_interp_run@@Base+0x8aa0>
  7f26d5:	mov    %rdx,%rsi
  7f26d8:	jmp    7f271a <MVM_interp_run@@Base+0x8aba>
  7f26da:	lea    0x88(%rsp),%rsi
  7f26e2:	mov    %r15,%rdi
  7f26e5:	call   7aaf20 <MVMP6str_get_str@@Base+0x970>
  7f26ea:	mov    0x88(%rsp),%rax
  7f26f2:	mov    0x18(%rax),%rdx
  7f26f6:	cmpb   $0x0,0xac(%rdx)
  7f26fd:	jne    7f26d5 <MVM_interp_run@@Base+0x8a75>
  7f26ff:	nop
  7f2700:	mov    0x20(%rdx),%rsi
  7f2704:	mov    %r15,%rdi
  7f2707:	xor    %ecx,%ecx
  7f2709:	call   9cfbe0 <MVM_bytecode_finish_frame@plt>
  7f270e:	mov    0x88(%rsp),%rax
  7f2716:	mov    0x18(%rax),%rsi
  7f271a:	mov    %r15,%rdi
  7f271d:	call   9cff30 <MVM_repr_clone@plt>
  7f2722:	mov    0x88(%rsp),%rsi
  7f272a:	test   %rax,%rax
  7f272d:	mov    %rax,%rbx
  7f2730:	je     7f2764 <MVM_interp_run@@Base+0x8b04>
  7f2732:	movzbl 0xd(%rsi),%eax
  7f2736:	mov    %eax,%ecx
  7f2738:	and    $0x2,%cl
  7f273b:	je     7f2764 <MVM_interp_run@@Base+0x8b04>
  7f273d:	movzbl 0xd(%rbx),%ecx
  7f2741:	test   $0x2,%cl
  7f2744:	jne    7f2764 <MVM_interp_run@@Base+0x8b04>
  7f2746:	test   $0x4,%al
  7f2748:	jne    7f275e <MVM_interp_run@@Base+0x8afe>
  7f274a:	mov    %r15,%rdi
  7f274d:	call   7aaca0 <MVMP6str_get_str@@Base+0x6f0>
  7f2752:	movzbl 0xd(%rbx),%ecx
  7f2756:	mov    0x88(%rsp),%rsi
  7f275e:	or     $0x20,%cl
  7f2761:	mov    %cl,0xd(%rbx)
  7f2764:	mov    %rbx,0x18(%rsi)
  7f2768:	mov    %rsi,0xc8(%rbx)
  7f276f:	decl   0x60(%r15)
  7f2773:	mov    0x28(%rsp),%rax
  7f2778:	lea    0x4(%rax),%rcx
  7f277c:	add    $0x6,%rax
  7f2780:	mov    %rax,%r12
  7f2783:	movzwl (%rcx),%eax
  7f2786:	mov    %r12,0x28(%rsp)
  7f278b:	mov    %eax,%r13d
  7f278e:	jmp    *0x0(%rbp,%r13,8)
  7f2793:	lea    -0x59572d(%rip),%rsi        # 25d06d <MVM_running_threads_context@@Base+0x21d045>
  7f279a:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f279f:	nop
  7f27a0:	mov    0x30(%rsp),%rax
  7f27a5:	movzwl (%r12),%ecx
  7f27aa:	mov    (%rax,%rcx,8),%rdx
  7f27ae:	testb  $0x1,0xc(%rdx)
  7f27b2:	jne    7fccfa <MVM_interp_run@@Base+0x1309a>
  7f27b8:	mov    0x10(%rdx),%rax
  7f27bc:	mov    0x10(%rax),%rax
  7f27c0:	cmpl   $0x6,0x1c8(%rax)
  7f27c7:	jne    7f27e8 <MVM_interp_run@@Base+0x8b88>
  7f27c9:	movw   $0x1,0x40(%rdx)
  7f27cf:	lea    0x2(%r12),%rax
  7f27d4:	add    $0x4,%r12
  7f27d8:	movzwl (%rax),%eax
  7f27db:	mov    %r12,0x28(%rsp)
  7f27e0:	mov    %eax,%r13d
  7f27e3:	jmp    *0x0(%rbp,%r13,8)
  7f27e8:	lea    -0x595762(%rip),%rsi        # 25d08d <MVM_running_threads_context@@Base+0x21d065>
  7f27ef:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f27f4:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f2800:	mov    0x30(%rsp),%rax
  7f2805:	movzwl (%r12),%ecx
  7f280a:	mov    (%rax,%rcx,8),%rdx
  7f280e:	testb  $0x1,0xc(%rdx)
  7f2812:	jne    7fccfa <MVM_interp_run@@Base+0x1309a>
  7f2818:	mov    0x10(%rdx),%rax
  7f281c:	mov    0x10(%rax),%rax
  7f2820:	cmpl   $0x6,0x1c8(%rax)
  7f2827:	jne    7f2848 <MVM_interp_run@@Base+0x8be8>
  7f2829:	movw   $0x1,0x42(%rdx)
  7f282f:	lea    0x2(%r12),%rax
  7f2834:	add    $0x4,%r12
  7f2838:	movzwl (%rax),%eax
  7f283b:	mov    %r12,0x28(%rsp)
  7f2840:	mov    %eax,%r13d
  7f2843:	jmp    *0x0(%rbp,%r13,8)
  7f2848:	lea    -0x5957a0(%rip),%rsi        # 25d0af <MVM_running_threads_context@@Base+0x21d087>
  7f284f:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f2854:	mov    0x30(%rsp),%rax
  7f2859:	movzwl 0x2(%r12),%ecx
  7f285f:	mov    (%rax,%rcx,8),%rdx
  7f2863:	testb  $0x1,0xc(%rdx)
  7f2867:	jne    7fccfa <MVM_interp_run@@Base+0x1309a>
  7f286d:	mov    0x10(%rdx),%rcx
  7f2871:	mov    0x10(%rcx),%rcx
  7f2875:	cmpl   $0x6,0x1c8(%rcx)
  7f287c:	jne    7f288e <MVM_interp_run@@Base+0x8c2e>
  7f287e:	mov    0x18(%rdx),%rcx
  7f2882:	mov    0xc8(%rcx),%rcx
  7f2889:	jmp    7f170a <MVM_interp_run@@Base+0x7aaa>
  7f288e:	lea    -0x595876(%rip),%rsi        # 25d01f <MVM_running_threads_context@@Base+0x21cff7>
  7f2895:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f289a:	mov    0x30(%rsp),%rax
  7f289f:	movzwl 0x2(%r12),%ecx
  7f28a5:	mov    (%rax,%rcx,8),%rdx
  7f28a9:	testb  $0x1,0xc(%rdx)
  7f28ad:	jne    7fccfa <MVM_interp_run@@Base+0x1309a>
  7f28b3:	mov    0x10(%rdx),%rcx
  7f28b7:	mov    0x10(%rcx),%rcx
  7f28bb:	cmpl   $0x6,0x1c8(%rcx)
  7f28c2:	jne    7f28d4 <MVM_interp_run@@Base+0x8c74>
  7f28c4:	mov    0x18(%rdx),%rcx
  7f28c8:	mov    0xb0(%rcx),%rcx
  7f28cf:	jmp    7f170a <MVM_interp_run@@Base+0x7aaa>
  7f28d4:	lea    -0x595894(%rip),%rsi        # 25d047 <MVM_running_threads_context@@Base+0x21d01f>
  7f28db:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f28e0:	mov    0x30(%rsp),%rax
  7f28e5:	movzwl (%r12),%ecx
  7f28ea:	mov    (%rax,%rcx,8),%rsi
  7f28ee:	movzwl 0x2(%r12),%ecx
  7f28f4:	mov    (%rax,%rcx,8),%rdx
  7f28f8:	mov    0x10(%rsi),%rax
  7f28fc:	mov    0x38(%rax),%rax
  7f2900:	add    $0x4,%r12
  7f2904:	mov    %r12,0x28(%rsp)
  7f2909:	testb  $0x1,0xc(%rsi)
  7f290d:	jne    7f2996 <MVM_interp_run@@Base+0x8d36>
  7f2913:	test   %rax,%rax
  7f2916:	je     7f29b9 <MVM_interp_run@@Base+0x8d59>
  7f291c:	mov    %r15,%rdi
  7f291f:	vzeroupper
  7f2922:	call   *0x30(%rax)
  7f2925:	mov    0x28(%rsp),%rax
  7f292a:	lea    0x2(%rax),%r12
  7f292e:	movzwl (%rax),%eax
  7f2931:	mov    %r12,0x28(%rsp)
  7f2936:	mov    %eax,%r13d
  7f2939:	jmp    *0x0(%rbp,%r13,8)
  7f293e:	xchg   %ax,%ax
  7f2940:	mov    0x30(%rsp),%rax
  7f2945:	movzwl (%r12),%ecx
  7f294a:	mov    (%rax,%rcx,8),%rsi
  7f294e:	movzwl 0x2(%r12),%ecx
  7f2954:	mov    (%rax,%rcx,8),%rdx
  7f2958:	mov    0x10(%rsi),%rax
  7f295c:	mov    0x38(%rax),%rax
  7f2960:	add    $0x4,%r12
  7f2964:	mov    %r12,0x28(%rsp)
  7f2969:	testb  $0x1,0xc(%rsi)
  7f296d:	jne    7f2996 <MVM_interp_run@@Base+0x8d36>
  7f296f:	test   %rax,%rax
  7f2972:	je     7f29b9 <MVM_interp_run@@Base+0x8d59>
  7f2974:	mov    %r15,%rdi
  7f2977:	vzeroupper
  7f297a:	call   *0x58(%rax)
  7f297d:	mov    0x28(%rsp),%rax
  7f2982:	lea    0x2(%rax),%r12
  7f2986:	movzwl (%rax),%eax
  7f2989:	mov    %r12,0x28(%rsp)
  7f298e:	mov    %eax,%r13d
  7f2991:	jmp    *0x0(%rbp,%r13,8)
  7f2996:	mov    %r13d,%eax
  7f2999:	shl    $0x5,%eax
  7f299c:	lea    0x1e5e8d(%rip),%rcx        # 9d8830 <MVM_zig_repr_ops@@Base+0x4ce8>
  7f29a3:	mov    0x8(%rax,%rcx,1),%rax
  7f29a8:	mov    %r15,%rdi
  7f29ab:	mov    %rsi,%rdx
  7f29ae:	mov    %rax,%rsi
  7f29b1:	vzeroupper
  7f29b4:	call   9cfa50 <MVM_exception_throw_not_concrete@plt>
  7f29b9:	lea    -0x594a8e(%rip),%rsi        # 25df32 <MVM_running_threads_context@@Base+0x21df0a>
  7f29c0:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f29c5:	mov    0x30(%rsp),%rax
  7f29ca:	movzwl 0x2(%r12),%ecx
  7f29d0:	mov    (%rax,%rcx,8),%rcx
  7f29d4:	test   %rcx,%rcx
  7f29d7:	je     7f29f9 <MVM_interp_run@@Base+0x8d99>
  7f29d9:	mov    0x10(%r15),%rdx
  7f29dd:	cmp    0x708(%rdx),%rcx
  7f29e4:	je     7f29f9 <MVM_interp_run@@Base+0x8d99>
  7f29e6:	mov    0x10(%rcx),%rcx
  7f29ea:	xor    %edx,%edx
  7f29ec:	cmpq   $0x0,0x38(%rcx)
  7f29f1:	setne  %cl
  7f29f4:	jmp    7f1706 <MVM_interp_run@@Base+0x7aa6>
  7f29f9:	xor    %ecx,%ecx
  7f29fb:	jmp    7f170a <MVM_interp_run@@Base+0x7aaa>
  7f2a00:	mov    0x30(%rsp),%rax
  7f2a05:	movzwl 0x2(%r12),%ecx
  7f2a0b:	mov    (%rax,%rcx,8),%rsi
  7f2a0f:	movzwl (%r12),%ecx
  7f2a14:	lea    (%rax,%rcx,8),%r14
  7f2a18:	lea    0x4(%r12),%rbx
  7f2a1d:	mov    %rbx,0x28(%rsp)
  7f2a22:	testb  $0x1,0xc(%rsi)
  7f2a26:	jne    7f2a60 <MVM_interp_run@@Base+0x8e00>
  7f2a28:	mov    0x10(%rsi),%rax
  7f2a2c:	mov    0x38(%rax),%rax
  7f2a30:	test   %rax,%rax
  7f2a33:	je     7f2a60 <MVM_interp_run@@Base+0x8e00>
  7f2a35:	mov    %r15,%rdi
  7f2a38:	mov    %r14,%rdx
  7f2a3b:	vzeroupper
  7f2a3e:	call   *0x8(%rax)
  7f2a41:	mov    0x1a8(%r15),%rax
  7f2a48:	cmpq   $0x0,0x70(%rax)
  7f2a4d:	jne    7f2b50 <MVM_interp_run@@Base+0x8ef0>
  7f2a53:	jmp    7f2a75 <MVM_interp_run@@Base+0x8e15>
  7f2a55:	data16 cs nopw 0x0(%rax,%rax,1)
  7f2a60:	mov    %rsi,(%r14)
  7f2a63:	mov    0x1a8(%r15),%rax
  7f2a6a:	cmpq   $0x0,0x70(%rax)
  7f2a6f:	jne    7f2b50 <MVM_interp_run@@Base+0x8ef0>
  7f2a75:	mov    0x94(%rax),%eax
  7f2a7b:	test   %eax,%eax
  7f2a7d:	je     7f2b50 <MVM_interp_run@@Base+0x8ef0>
  7f2a83:	mov    0x1f0(%r15),%rsi
  7f2a8a:	test   %rsi,%rsi
  7f2a8d:	je     7f2b50 <MVM_interp_run@@Base+0x8ef0>
  7f2a93:	mov    0x2d0(%rsp),%rcx
  7f2a9b:	mov    (%rcx),%rcx
  7f2a9e:	cmp    (%rcx),%rbx
  7f2aa1:	jne    7f2b50 <MVM_interp_run@@Base+0x8ef0>
  7f2aa7:	mov    (%r14),%rbx
  7f2aaa:	mov    0x20(%rsi),%r15
  7f2aae:	mov    0x28(%rsi),%ecx
  7f2ab1:	lea    (%rcx,%rcx,2),%r13
  7f2ab5:	movl   $0x3,(%r15,%r13,8)
  7f2abd:	mov    %eax,0x4(%r15,%r13,8)
  7f2ac2:	mov    0x10(%rbx),%rax
  7f2ac6:	mov    0x60(%rax),%rbp
  7f2aca:	test   %rbp,%rbp
  7f2acd:	je     7f2b04 <MVM_interp_run@@Base+0x8ea4>
  7f2acf:	movzbl 0xd(%rsi),%eax
  7f2ad3:	mov    %eax,%ecx
  7f2ad5:	and    $0x2,%cl
  7f2ad8:	je     7f2b04 <MVM_interp_run@@Base+0x8ea4>
  7f2ada:	movzbl 0xd(%rbp),%ecx
  7f2ade:	test   $0x2,%cl
  7f2ae1:	jne    7f2b04 <MVM_interp_run@@Base+0x8ea4>
  7f2ae3:	test   $0x4,%al
  7f2ae5:	jne    7f2afe <MVM_interp_run@@Base+0x8e9e>
  7f2ae7:	mov    0x40(%rsp),%rdi
  7f2aec:	mov    %rsi,%r14
  7f2aef:	vzeroupper
  7f2af2:	call   7aaca0 <MVMP6str_get_str@@Base+0x6f0>
  7f2af7:	mov    %r14,%rsi
  7f2afa:	movzbl 0xd(%rbp),%ecx
  7f2afe:	or     $0x20,%cl
  7f2b01:	mov    %cl,0xd(%rbp)
  7f2b04:	lea    (%r15,%r13,8),%rax
  7f2b08:	mov    %rbp,0x8(%rax)
  7f2b0c:	mov    0xc(%rbx),%ecx
  7f2b0f:	not    %ecx
  7f2b11:	and    $0x1,%ecx
  7f2b14:	mov    %ecx,0x10(%rax)
  7f2b17:	mov    0x40(%rsp),%r15
  7f2b1c:	mov    0xc8(%r15),%rcx
  7f2b23:	mov    %r12d,%edx
  7f2b26:	sub    (%rcx),%edx
  7f2b28:	add    $0xfffffffe,%edx
  7f2b2b:	mov    %edx,0x14(%rax)
  7f2b2e:	mov    0x28(%rsi),%eax
  7f2b31:	inc    %eax
  7f2b33:	mov    %eax,0x28(%rsi)
  7f2b36:	cmp    0x2c(%rsi),%eax
  7f2b39:	lea    0x1e1c50(%rip),%rbp        # 9d4790 <MVM_zig_repr_ops@@Base+0xc48>
  7f2b40:	jne    7f2b50 <MVM_interp_run@@Base+0x8ef0>
  7f2b42:	mov    %r15,%rdi
  7f2b45:	vzeroupper
  7f2b48:	call   8e99e0 <MVM_spesh_log_new_compunit@@Base+0x1a0>
  7f2b4d:	nopl   (%rax)
  7f2b50:	mov    0x28(%rsp),%rax
  7f2b55:	lea    0x2(%rax),%r12
  7f2b59:	movzwl (%rax),%eax
  7f2b5c:	mov    %r12,0x28(%rsp)
  7f2b61:	mov    %eax,%r13d
  7f2b64:	jmp    *0x0(%rbp,%r13,8)
  7f2b69:	nopl   0x0(%rax)
  7f2b70:	mov    0x30(%rsp),%rax
  7f2b75:	movzwl (%r12),%ecx
  7f2b7a:	mov    (%rax,%rcx,8),%rcx
  7f2b7e:	mov    0x10(%rcx),%r14
  7f2b82:	movzwl 0x2(%r12),%ecx
  7f2b88:	mov    (%rax,%rcx,8),%r12
  7f2b8c:	mov    %r15,%rdi
  7f2b8f:	mov    %r12,%rsi
  7f2b92:	vzeroupper
  7f2b95:	call   9cff40 <MVM_6model_get_container_config@plt>
  7f2b9a:	test   %rax,%rax
  7f2b9d:	je     7f2bf9 <MVM_interp_run@@Base+0x8f99>
  7f2b9f:	cmpq   $0x0,0x38(%r14)
  7f2ba4:	jne    7f2bed <MVM_interp_run@@Base+0x8f8d>
  7f2ba6:	mov    %rax,%rbx
  7f2ba9:	mov    %r15,%rdi
  7f2bac:	mov    %r14,%rsi
  7f2baf:	call   *0x8(%rax)
  7f2bb2:	mov    0x30(%rsp),%rax
  7f2bb7:	mov    0x28(%rsp),%rcx
  7f2bbc:	movzwl 0x4(%rcx),%ecx
  7f2bc0:	mov    (%rax,%rcx,8),%rdx
  7f2bc4:	mov    %r15,%rdi
  7f2bc7:	mov    %r14,%rsi
  7f2bca:	call   *0x10(%rbx)
  7f2bcd:	mov    0x28(%rsp),%rax
  7f2bd2:	lea    0x6(%rax),%rcx
  7f2bd6:	add    $0x8,%rax
  7f2bda:	mov    %rax,%r12
  7f2bdd:	movzwl (%rcx),%eax
  7f2be0:	mov    %r12,0x28(%rsp)
  7f2be5:	mov    %eax,%r13d
  7f2be8:	jmp    *0x0(%rbp,%r13,8)
  7f2bed:	lea    -0x59f847(%rip),%rsi        # 2533ad <MVM_running_threads_context@@Base+0x213385>
  7f2bf4:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f2bf9:	mov    %r15,%rdi
  7f2bfc:	mov    %r12,%rsi
  7f2bff:	call   9cd280 <MVM_string_utf8_encode_C_string@plt>
  7f2c04:	mov    %rax,%rcx
  7f2c07:	mov    %rax,0x5a0(%rsp)
  7f2c0f:	movq   $0x0,0x5a8(%rsp)
  7f2c1b:	lea    -0x5a698e(%rip),%rdx        # 24c294 <MVM_running_threads_context@@Base+0x20c26c>
  7f2c22:	xor    %eax,%eax
  7f2c24:	lea    0x5a0(%rsp),%rsi
  7f2c2c:	mov    %r15,%rdi
  7f2c2f:	call   9cd290 <MVM_exception_throw_adhoc_free@plt>
  7f2c34:	mov    0x30(%rsp),%rax
  7f2c39:	movzwl 0x2(%r12),%ecx
  7f2c3f:	mov    (%rax,%rcx,8),%rsi
  7f2c43:	mov    %rsp,%rax
  7f2c46:	movl   $0x0,(%rax)
  7f2c4c:	xor    %eax,%eax
  7f2c4e:	mov    %eax,%ecx
  7f2c50:	lea    0x3d8(%rsp),%rdx
  7f2c58:	mov    $0xffffffffffffffff,%r8
  7f2c5f:	mov    %r15,%rdi
  7f2c62:	mov    %rcx,%r9
  7f2c65:	vzeroupper
  7f2c68:	call   9d1c40 <MVM_string_utf8_encode_substr@plt>
  7f2c6d:	mov    %rax,%r14
  7f2c70:	lea    0xa0(%rsp),%r12
  7f2c78:	mov    %r12,%rdi
  7f2c7b:	call   9cf4a0 <SHA1Init@plt>
  7f2c80:	mov    0x3d8(%rsp),%rdx
  7f2c88:	mov    %r12,%rdi
  7f2c8b:	mov    %r14,%rsi
  7f2c8e:	call   9cf4b0 <SHA1Update@plt>
  7f2c93:	lea    0x2e0(%rsp),%r13
  7f2c9b:	mov    %r12,%rdi
  7f2c9e:	mov    %r13,%rsi
  7f2ca1:	call   9cf4d0 <SHA1Final@plt>
  7f2ca6:	mov    %r14,%rdi
  7f2ca9:	call   9cca80 <mi_free@plt>
  7f2cae:	mov    0x10(%r15),%rax
  7f2cb2:	mov    0x610(%rax),%rsi
  7f2cb9:	mov    $0x28,%ecx
  7f2cbe:	mov    %r15,%rdi
  7f2cc1:	mov    %r13,%rdx
  7f2cc4:	call   9d0f80 <MVM_string_ascii_decode@plt>
  7f2cc9:	jmp    7f3c92 <MVM_interp_run@@Base+0xa032>
  7f2cce:	mov    0x30(%rsp),%rax
  7f2cd3:	movzwl 0x2(%r12),%ecx
  7f2cd9:	mov    (%rax,%rcx,8),%rsi
  7f2cdd:	mov    %r15,%rdi
  7f2ce0:	vzeroupper
  7f2ce3:	call   9cff50 <MVM_sc_create@plt>
  7f2ce8:	jmp    7f3c92 <MVM_interp_run@@Base+0xa032>
  7f2ced:	nopl   (%rax)
  7f2cf0:	mov    0x30(%rsp),%rax
  7f2cf5:	movzwl (%r12),%ecx
  7f2cfa:	mov    (%rax,%rcx,8),%rsi
  7f2cfe:	movzwl 0x2(%r12),%ecx
  7f2d04:	mov    (%rax,%rcx,8),%rdx
  7f2d08:	movzwl 0x4(%r12),%ecx
  7f2d0e:	mov    (%rax,%rcx,8),%rcx
  7f2d12:	mov    %r15,%rdi
  7f2d15:	vzeroupper
  7f2d18:	call   9cff60 <MVM_sc_set_object_op@plt>
  7f2d1d:	mov    0x28(%rsp),%rax
  7f2d22:	lea    0x6(%rax),%rcx
  7f2d26:	add    $0x8,%rax
  7f2d2a:	mov    %rax,%r12
  7f2d2d:	movzwl (%rcx),%eax
  7f2d30:	mov    %r12,0x28(%rsp)
  7f2d35:	mov    %eax,%r13d
  7f2d38:	jmp    *0x0(%rbp,%r13,8)
  7f2d3d:	nopl   (%rax)
  7f2d40:	mov    0x30(%rsp),%rax
  7f2d45:	movzwl (%r12),%ecx
  7f2d4a:	mov    (%rax,%rcx,8),%rbx
  7f2d4e:	mov    0x10(%rbx),%rcx
  7f2d52:	mov    0x10(%rcx),%rcx
  7f2d56:	cmpl   $0x11,0x1c8(%rcx)
  7f2d5d:	jne    7f2e0e <MVM_interp_run@@Base+0x91ae>
  7f2d63:	movzwl 0x2(%r12),%ecx
  7f2d69:	mov    (%rax,%rcx,8),%r14
  7f2d6d:	movzwl 0x4(%r12),%ecx
  7f2d73:	mov    (%rax,%rcx,8),%r12
  7f2d77:	mov    0x18(%rbx),%rax
  7f2d7b:	mov    0x88(%rax),%eax
  7f2d81:	mov    %eax,(%r12)
  7f2d85:	movl   $0xffffffff,0x4(%r12)
  7f2d8e:	mov    0x18(%rbx),%rax
  7f2d92:	mov    0x40(%rax),%rdx
  7f2d96:	testb  $0x1,0xc(%rdx)
  7f2d9a:	jne    7f2dfc <MVM_interp_run@@Base+0x919c>
  7f2d9c:	mov    0x10(%rdx),%rsi
  7f2da0:	mov    0x10(%rsi),%rax
  7f2da4:	lea    0x18(%rdx),%rcx
  7f2da8:	mov    %rsp,%rdi
  7f2dab:	movl   $0x8,(%rdi)
  7f2db1:	mov    %r15,%rdi
  7f2db4:	mov    %r14,%r8
  7f2db7:	mov    %r12,%r9
  7f2dba:	vzeroupper
  7f2dbd:	call   *0x98(%rax)
  7f2dc3:	mov    (%r12),%eax
  7f2dc7:	mov    0x18(%rbx),%rcx
  7f2dcb:	cmp    0x88(%rcx),%eax
  7f2dd1:	jne    7f05de <MVM_interp_run@@Base+0x697e>
  7f2dd7:	mov    %r14d,0x4(%r12)
  7f2ddc:	mov    0x28(%rsp),%rax
  7f2de1:	lea    0x6(%rax),%rcx
  7f2de5:	add    $0x8,%rax
  7f2de9:	mov    %rax,%r12
  7f2dec:	movzwl (%rcx),%eax
  7f2def:	mov    %r12,0x28(%rsp)
  7f2df4:	mov    %eax,%r13d
  7f2df7:	jmp    *0x0(%rbp,%r13,8)
  7f2dfc:	lea    -0x5a1745(%rip),%rsi        # 2516be <MVM_running_threads_context@@Base+0x211696>
  7f2e03:	mov    %r15,%rdi
  7f2e06:	vzeroupper
  7f2e09:	call   9cfa50 <MVM_exception_throw_not_concrete@plt>
  7f2e0e:	lea    -0x590e51(%rip),%rsi        # 261fc4 <MVM_running_threads_context@@Base+0x221f9c>
  7f2e15:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f2e1a:	mov    0x30(%rsp),%rax
  7f2e1f:	movzwl 0x2(%r12),%ecx
  7f2e25:	mov    (%rax,%rcx,8),%rsi
  7f2e29:	mov    0x10(%rsi),%rcx
  7f2e2d:	mov    0x10(%rcx),%rcx
  7f2e31:	cmpl   $0x11,0x1c8(%rcx)
  7f2e38:	jne    7f2ea5 <MVM_interp_run@@Base+0x9245>
  7f2e3a:	movzwl 0x4(%r12),%ecx
  7f2e40:	mov    (%rax,%rcx,8),%rdx
  7f2e44:	mov    0x18(%rsi),%rax
  7f2e48:	cmp    0x10(%rax),%rdx
  7f2e4c:	setl   %cl
  7f2e4f:	test   %rdx,%rdx
  7f2e52:	js     7f2e9d <MVM_interp_run@@Base+0x923d>
  7f2e54:	test   %cl,%cl
  7f2e56:	je     7f2eb1 <MVM_interp_run@@Base+0x9251>
  7f2e58:	mov    0x20(%rax),%rcx
  7f2e5c:	mov    (%rcx,%rdx,8),%rdi
  7f2e60:	test   %rdi,%rdi
  7f2e63:	je     7f2e84 <MVM_interp_run@@Base+0x9224>
  7f2e65:	mov    0x90(%rax),%r8
  7f2e6c:	mov    %rdi,%rax
  7f2e6f:	test   %r8,%r8
  7f2e72:	je     7f2f39 <MVM_interp_run@@Base+0x92d9>
  7f2e78:	mov    0xf0(%r8),%rax
  7f2e7f:	test   %rax,%rax
  7f2e82:	je     7f2e94 <MVM_interp_run@@Base+0x9234>
  7f2e84:	mov    %r15,%rdi
  7f2e87:	vzeroupper
  7f2e8a:	call   9d1550 <MVM_serialization_demand_object@plt>
  7f2e8f:	jmp    7f2f39 <MVM_interp_run@@Base+0x92d9>
  7f2e94:	mov    (%rcx,%rdx,8),%rax
  7f2e98:	jmp    7f2f39 <MVM_interp_run@@Base+0x92d9>
  7f2e9d:	xor    %ecx,%ecx
  7f2e9f:	test   %cl,%cl
  7f2ea1:	jne    7f2e58 <MVM_interp_run@@Base+0x91f8>
  7f2ea3:	jmp    7f2eb1 <MVM_interp_run@@Base+0x9251>
  7f2ea5:	lea    -0x599a20(%rip),%rsi        # 25948c <MVM_running_threads_context@@Base+0x219464>
  7f2eac:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f2eb1:	mov    0x8(%rax),%rsi
  7f2eb5:	mov    %r15,%rdi
  7f2eb8:	mov    %rdx,%r14
  7f2ebb:	vzeroupper
  7f2ebe:	call   9cd280 <MVM_string_utf8_encode_C_string@plt>
  7f2ec3:	mov    %rax,0xa0(%rsp)
  7f2ecb:	movq   $0x0,0xa8(%rsp)
  7f2ed7:	lea    -0x423815(%rip),%rdx        # 3cf6c9 <MVM_running_threads_context@@Base+0x38f6a1>
  7f2ede:	xor    %ecx,%ecx
  7f2ee0:	mov    %ecx,%r8d
  7f2ee3:	lea    0xa0(%rsp),%rsi
  7f2eeb:	mov    %r15,%rdi
  7f2eee:	mov    %rax,%rcx
  7f2ef1:	mov    %r8d,%eax
  7f2ef4:	mov    %r14,%r8
  7f2ef7:	call   9cd290 <MVM_exception_throw_adhoc_free@plt>
  7f2efc:	mov    0x30(%rsp),%rax
  7f2f01:	movzwl 0x2(%r12),%ecx
  7f2f07:	mov    (%rax,%rcx,8),%r14
  7f2f0b:	movzwl 0x4(%r12),%ecx
  7f2f11:	mov    (%rax,%rcx,8),%rsi
  7f2f15:	mov    %r15,%rdi
  7f2f18:	vzeroupper
  7f2f1b:	call   9d11f0 <MVM_repr_name_to_id@plt>
  7f2f20:	mov    0x10(%r15),%rcx
  7f2f24:	mov    0x250(%rcx),%rcx
  7f2f2b:	mov    %eax,%eax
  7f2f2d:	mov    (%rcx,%rax,8),%rax
  7f2f31:	mov    %r15,%rdi
  7f2f34:	mov    %r14,%rsi
  7f2f37:	call   *(%rax)
  7f2f39:	mov    0x30(%rsp),%rcx
  7f2f3e:	mov    0x28(%rsp),%rdx
  7f2f43:	movzwl (%rdx),%edx
  7f2f46:	mov    %rax,(%rcx,%rdx,8)
  7f2f4a:	mov    0x28(%rsp),%rax
  7f2f4f:	lea    0x6(%rax),%rcx
  7f2f53:	add    $0x8,%rax
  7f2f57:	mov    %rax,%r12
  7f2f5a:	movzwl (%rcx),%eax
  7f2f5d:	mov    %r12,0x28(%rsp)
  7f2f62:	mov    %eax,%r13d
  7f2f65:	jmp    *0x0(%rbp,%r13,8)
  7f2f6a:	mov    0x30(%rsp),%rax
  7f2f6f:	movzwl 0x2(%r12),%ecx
  7f2f75:	mov    (%rax,%rcx,8),%rcx
  7f2f79:	mov    0x10(%rcx),%rdx
  7f2f7d:	mov    0x10(%rdx),%rdx
  7f2f81:	cmpl   $0x11,0x1c8(%rdx)
  7f2f88:	jne    7f2f96 <MVM_interp_run@@Base+0x9336>
  7f2f8a:	mov    0x18(%rcx),%rcx
  7f2f8e:	mov    (%rcx),%rcx
  7f2f91:	jmp    7f170a <MVM_interp_run@@Base+0x7aaa>
  7f2f96:	lea    -0x592431(%rip),%rsi        # 260b6c <MVM_running_threads_context@@Base+0x220b44>
  7f2f9d:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f2fa2:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f2fb0:	mov    0x30(%rsp),%rax
  7f2fb5:	movzwl 0x2(%r12),%ecx
  7f2fbb:	mov    (%rax,%rcx,8),%rdx
  7f2fbf:	mov    0x10(%rdx),%rcx
  7f2fc3:	mov    0x10(%rcx),%rcx
  7f2fc7:	cmpl   $0x11,0x1c8(%rcx)
  7f2fce:	jne    7f30b5 <MVM_interp_run@@Base+0x9455>
  7f2fd4:	movzwl 0x4(%r12),%ecx
  7f2fda:	mov    (%rax,%rcx,8),%rcx
  7f2fde:	mov    0x4(%rcx),%esi
  7f2fe1:	mov    $0xffffffff,%edi
  7f2fe6:	cmp    %rdi,%rsi
  7f2fe9:	je     7f300d <MVM_interp_run@@Base+0x93ad>
  7f2feb:	mov    (%rcx),%edi
  7f2fed:	test   %rdi,%rdi
  7f2ff0:	je     7f3070 <MVM_interp_run@@Base+0x9410>
  7f2ff2:	mov    0x10(%r15),%r8
  7f2ff6:	mov    0x2a0(%r8),%r8
  7f2ffd:	mov    (%r8,%rdi,8),%rdi
  7f3001:	mov    0x80(%rdi),%rdi
  7f3008:	cmp    %rdx,%rdi
  7f300b:	je     7f3080 <MVM_interp_run@@Base+0x9420>
  7f300d:	mov    0x18(%rdx),%rsi
  7f3011:	mov    0x10(%rsi),%rdx
  7f3015:	test   %rdx,%rdx
  7f3018:	jle    7f30a9 <MVM_interp_run@@Base+0x9449>
  7f301e:	mov    0x20(%rsi),%rsi
  7f3022:	xor    %edi,%edi
  7f3024:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f3030:	cmp    %rcx,(%rsi,%rdi,8)
  7f3034:	je     7f3040 <MVM_interp_run@@Base+0x93e0>
  7f3036:	inc    %rdi
  7f3039:	cmp    %rdi,%rdx
  7f303c:	jne    7f3030 <MVM_interp_run@@Base+0x93d0>
  7f303e:	jmp    7f30a9 <MVM_interp_run@@Base+0x9449>
  7f3040:	mov    %rdi,%rsi
  7f3043:	movzwl (%r12),%ecx
  7f3048:	mov    %rsi,(%rax,%rcx,8)
  7f304c:	mov    0x28(%rsp),%rax
  7f3051:	lea    0x6(%rax),%rcx
  7f3055:	add    $0x8,%rax
  7f3059:	mov    %rax,%r12
  7f305c:	movzwl (%rcx),%eax
  7f305f:	mov    %r12,0x28(%rsp)
  7f3064:	mov    %eax,%r13d
  7f3067:	jmp    *0x0(%rbp,%r13,8)
  7f306c:	nopl   0x0(%rax)
  7f3070:	xor    %edi,%edi
  7f3072:	cmp    %rdx,%rdi
  7f3075:	jne    7f300d <MVM_interp_run@@Base+0x93ad>
  7f3077:	nopw   0x0(%rax,%rax,1)
  7f3080:	movzwl (%r12),%ecx
  7f3085:	mov    %rsi,(%rax,%rcx,8)
  7f3089:	mov    0x28(%rsp),%rax
  7f308e:	lea    0x6(%rax),%rcx
  7f3092:	add    $0x8,%rax
  7f3096:	mov    %rax,%r12
  7f3099:	movzwl (%rcx),%eax
  7f309c:	mov    %r12,0x28(%rsp)
  7f30a1:	mov    %eax,%r13d
  7f30a4:	jmp    *0x0(%rbp,%r13,8)
  7f30a9:	lea    -0x5b0d08(%rip),%rsi        # 2423a8 <MVM_running_threads_context@@Base+0x202380>
  7f30b0:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f30b5:	lea    -0x5b2029(%rip),%rsi        # 241093 <MVM_running_threads_context@@Base+0x20106b>
  7f30bc:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f30c1:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f30d0:	mov    0x30(%rsp),%rax
  7f30d5:	movzwl (%r12),%ecx
  7f30da:	mov    (%rax,%rcx,8),%r13
  7f30de:	mov    0x10(%r13),%rcx
  7f30e2:	mov    0x10(%rcx),%rcx
  7f30e6:	cmpl   $0x11,0x1c8(%rcx)
  7f30ed:	jne    7f3155 <MVM_interp_run@@Base+0x94f5>
  7f30ef:	movzwl 0x2(%r12),%ecx
  7f30f5:	mov    (%rax,%rcx,8),%rbx
  7f30f9:	test   %rbx,%rbx
  7f30fc:	je     7f3134 <MVM_interp_run@@Base+0x94d4>
  7f30fe:	movzbl 0xd(%r13),%eax
  7f3103:	mov    %eax,%ecx
  7f3105:	and    $0x2,%cl
  7f3108:	je     7f3134 <MVM_interp_run@@Base+0x94d4>
  7f310a:	movzbl 0xd(%rbx),%ecx
  7f310e:	test   $0x2,%cl
  7f3111:	jne    7f3134 <MVM_interp_run@@Base+0x94d4>
  7f3113:	test   $0x4,%al
  7f3115:	jne    7f312e <MVM_interp_run@@Base+0x94ce>
  7f3117:	mov    %r15,%rdi
  7f311a:	mov    %r13,%rsi
  7f311d:	vzeroupper
  7f3120:	call   7aaca0 <MVMP6str_get_str@@Base+0x6f0>
  7f3125:	movzbl 0xd(%rbx),%ecx
  7f3129:	mov    0x28(%rsp),%r12
  7f312e:	or     $0x20,%cl
  7f3131:	mov    %cl,0xd(%rbx)
  7f3134:	mov    0x18(%r13),%rax
  7f3138:	mov    %rbx,0x8(%rax)
  7f313c:	lea    0x4(%r12),%rax
  7f3141:	add    $0x6,%r12
  7f3145:	movzwl (%rax),%eax
  7f3148:	mov    %r12,0x28(%rsp)
  7f314d:	mov    %eax,%r13d
  7f3150:	jmp    *0x0(%rbp,%r13,8)
  7f3155:	lea    -0x58c950(%rip),%rsi        # 26680c <MVM_running_threads_context@@Base+0x2267e4>
  7f315c:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f3161:	mov    0x30(%rsp),%rax
  7f3166:	movzwl 0x2(%r12),%ecx
  7f316c:	mov    (%rax,%rcx,8),%rcx
  7f3170:	mov    0x10(%rcx),%rdx
  7f3174:	mov    0x10(%rdx),%rdx
  7f3178:	cmpl   $0x11,0x1c8(%rdx)
  7f317f:	jne    7f318e <MVM_interp_run@@Base+0x952e>
  7f3181:	mov    0x18(%rcx),%rcx
  7f3185:	mov    0x10(%rcx),%rcx
  7f3189:	jmp    7f170a <MVM_interp_run@@Base+0x7aaa>
  7f318e:	lea    -0x5afef3(%rip),%rsi        # 2432a2 <MVM_running_threads_context@@Base+0x20327a>
  7f3195:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f319a:	nopw   0x0(%rax,%rax,1)
  7f31a0:	mov    0x30(%rsp),%rax
  7f31a5:	movzwl 0x2(%r12),%ecx
  7f31ab:	mov    (%rax,%rcx,8),%rcx
  7f31af:	mov    0x10(%rcx),%rdx
  7f31b3:	mov    0x10(%rdx),%rdx
  7f31b7:	cmpl   $0x11,0x1c8(%rdx)
  7f31be:	jne    7f31fc <MVM_interp_run@@Base+0x959c>
  7f31c0:	movzwl (%r12),%edx
  7f31c5:	mov    (%rax,%rdx,8),%rax
  7f31c9:	mov    0x18(%rcx),%rcx
  7f31cd:	mov    0x88(%rcx),%ecx
  7f31d3:	mov    %ecx,(%rax)
  7f31d5:	movl   $0xffffffff,0x4(%rax)
  7f31dc:	mov    0x28(%rsp),%rax
  7f31e1:	lea    0x4(%rax),%rcx
  7f31e5:	add    $0x6,%rax
  7f31e9:	mov    %rax,%r12
  7f31ec:	movzwl (%rcx),%eax
  7f31ef:	mov    %r12,0x28(%rsp)
  7f31f4:	mov    %eax,%r13d
  7f31f7:	jmp    *0x0(%rbp,%r13,8)
  7f31fc:	lea    -0x58ca7f(%rip),%rsi        # 266784 <MVM_running_threads_context@@Base+0x22675c>
  7f3203:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f3208:	nopl   0x0(%rax,%rax,1)
  7f3210:	mov    0x30(%rsp),%rax
  7f3215:	movzwl 0x2(%r12),%ecx
  7f321b:	mov    (%rax,%rcx,8),%rcx
  7f321f:	mov    (%rcx),%ecx
  7f3221:	mov    %ecx,%edx
  7f3223:	mov    0x10(%r15),%rcx
  7f3227:	test   %rdx,%rdx
  7f322a:	je     7f3270 <MVM_interp_run@@Base+0x9610>
  7f322c:	mov    0x2a0(%rcx),%rsi
  7f3233:	mov    (%rsi,%rdx,8),%rdx
  7f3237:	mov    0x80(%rdx),%rdx
  7f323e:	test   %rdx,%rdx
  7f3241:	je     7f3270 <MVM_interp_run@@Base+0x9610>
  7f3243:	movzwl (%r12),%ecx
  7f3248:	mov    %rdx,(%rax,%rcx,8)
  7f324c:	mov    0x28(%rsp),%rax
  7f3251:	lea    0x4(%rax),%rcx
  7f3255:	add    $0x6,%rax
  7f3259:	mov    %rax,%r12
  7f325c:	movzwl (%rcx),%eax
  7f325f:	mov    %r12,0x28(%rsp)
  7f3264:	mov    %eax,%r13d
  7f3267:	jmp    *0x0(%rbp,%r13,8)
  7f326c:	nopl   0x0(%rax)
  7f3270:	mov    0x708(%rcx),%rdx
  7f3277:	movzwl (%r12),%ecx
  7f327c:	mov    %rdx,(%rax,%rcx,8)
  7f3280:	mov    0x28(%rsp),%rax
  7f3285:	lea    0x4(%rax),%rcx
  7f3289:	add    $0x6,%rax
  7f328d:	mov    %rax,%r12
  7f3290:	movzwl (%rcx),%eax
  7f3293:	mov    %r12,0x28(%rsp)
  7f3298:	mov    %eax,%r13d
  7f329b:	jmp    *0x0(%rbp,%r13,8)
  7f32a0:	mov    0x30(%rsp),%rax
  7f32a5:	movzwl 0x2(%r12),%ecx
  7f32ab:	mov    (%rax,%rcx,8),%rsi
  7f32af:	mov    0x10(%rsi),%rcx
  7f32b3:	mov    0x10(%rcx),%rcx
  7f32b7:	cmpl   $0x11,0x1c8(%rcx)
  7f32be:	jne    7f32de <MVM_interp_run@@Base+0x967e>
  7f32c0:	movzwl 0x4(%r12),%ecx
  7f32c6:	mov    (%rax,%rcx,8),%rdx
  7f32ca:	xor    %eax,%eax
  7f32cc:	mov    %eax,%ecx
  7f32ce:	mov    %r15,%rdi
  7f32d1:	vzeroupper
  7f32d4:	call   9cff70 <MVM_serialization_serialize@plt>
  7f32d9:	jmp    7f2f39 <MVM_interp_run@@Base+0x92d9>
  7f32de:	lea    -0x59594a(%rip),%rsi        # 25d99b <MVM_running_threads_context@@Base+0x21d973>
  7f32e5:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f32ea:	nopw   0x0(%rax,%rax,1)
  7f32f0:	mov    0x30(%rsp),%rax
  7f32f5:	movzwl 0x2(%r12),%ecx
  7f32fb:	mov    (%rax,%rcx,8),%rsi
  7f32ff:	mov    0x10(%rsi),%rcx
  7f3303:	mov    0x10(%rcx),%rcx
  7f3307:	cmpl   $0x11,0x1c8(%rcx)
  7f330e:	jne    7f3362 <MVM_interp_run@@Base+0x9702>
  7f3310:	movzwl 0x8(%r12),%ecx
  7f3316:	mov    (%rax,%rcx,8),%r8
  7f331a:	movzwl 0x6(%r12),%ecx
  7f3320:	mov    (%rax,%rcx,8),%rcx
  7f3324:	movzwl 0x4(%r12),%edx
  7f332a:	mov    (%rax,%rdx,8),%rdx
  7f332e:	movzwl (%r12),%edi
  7f3333:	mov    (%rax,%rdi,8),%r9
  7f3337:	mov    %r15,%rdi
  7f333a:	vzeroupper
  7f333d:	call   9cff80 <MVM_serialization_deserialize@plt>
  7f3342:	mov    0x28(%rsp),%rax
  7f3347:	lea    0xa(%rax),%rcx
  7f334b:	add    $0xc,%rax
  7f334f:	mov    %rax,%r12
  7f3352:	movzwl (%rcx),%eax
  7f3355:	mov    %r12,0x28(%rsp)
  7f335a:	mov    %eax,%r13d
  7f335d:	jmp    *0x0(%rbp,%r13,8)
  7f3362:	lea    -0x5959fb(%rip),%rsi        # 25d96e <MVM_running_threads_context@@Base+0x21d946>
  7f3369:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f336e:	xchg   %ax,%ax
  7f3370:	movswq 0x2(%r12),%r14
  7f3376:	movzwl 0x4(%r12),%ebx
  7f337c:	mov    0x38(%rsp),%r12
  7f3381:	mov    0xa8(%r12),%rax
  7f3389:	mov    (%rax,%r14,8),%rsi
  7f338d:	test   %rsi,%rsi
  7f3390:	jne    7f340c <MVM_interp_run@@Base+0x97ac>
  7f3392:	mov    0xb8(%r12),%rcx
  7f339a:	mov    (%rcx,%r14,8),%r15
  7f339e:	test   %r15,%r15
  7f33a1:	je     7f35da <MVM_interp_run@@Base+0x997a>
  7f33a7:	mov    0x80(%r15),%r13
  7f33ae:	test   %r13,%r13
  7f33b1:	je     7f35c4 <MVM_interp_run@@Base+0x9964>
  7f33b7:	movzbl 0xd(%r12),%ecx
  7f33bd:	test   $0x2,%cl
  7f33c0:	je     7f33f5 <MVM_interp_run@@Base+0x9795>
  7f33c2:	movzbl 0xd(%r13),%edx
  7f33c7:	test   $0x2,%dl
  7f33ca:	jne    7f33f5 <MVM_interp_run@@Base+0x9795>
  7f33cc:	test   $0x4,%cl
  7f33cf:	jne    7f33e6 <MVM_interp_run@@Base+0x9786>
  7f33d1:	mov    0x40(%rsp),%rdi
  7f33d6:	mov    %r12,%rsi
  7f33d9:	vzeroupper
  7f33dc:	call   7aaca0 <MVMP6str_get_str@@Base+0x6f0>
  7f33e1:	movzbl 0xd(%r13),%edx
  7f33e6:	or     $0x20,%dl
  7f33e9:	mov    %dl,0xd(%r13)
  7f33ed:	mov    0xa8(%r12),%rax
  7f33f5:	mov    %r13,(%rax,%r14,8)
  7f33f9:	movl   $0x1,0x8c(%r15)
  7f3404:	mov    %r13,%rsi
  7f3407:	mov    0x40(%rsp),%r15
  7f340c:	mov    %ebx,%edx
  7f340e:	mov    0x18(%rsi),%rcx
  7f3412:	cmp    %rdx,0x10(%rcx)
  7f3416:	jle    7f3485 <MVM_interp_run@@Base+0x9825>
  7f3418:	mov    0x20(%rcx),%rax
  7f341c:	mov    (%rax,%rdx,8),%rdi
  7f3420:	test   %rdi,%rdi
  7f3423:	je     7f3440 <MVM_interp_run@@Base+0x97e0>
  7f3425:	mov    0x90(%rcx),%r8
  7f342c:	mov    %rdi,%rcx
  7f342f:	test   %r8,%r8
  7f3432:	je     7f344e <MVM_interp_run@@Base+0x97ee>
  7f3434:	mov    0xf0(%r8),%rcx
  7f343b:	test   %rcx,%rcx
  7f343e:	je     7f347f <MVM_interp_run@@Base+0x981f>
  7f3440:	mov    %r15,%rdi
  7f3443:	vzeroupper
  7f3446:	call   9d1550 <MVM_serialization_demand_object@plt>
  7f344b:	mov    %rax,%rcx
  7f344e:	mov    0x30(%rsp),%rax
  7f3453:	mov    0x28(%rsp),%rdx
  7f3458:	movzwl (%rdx),%edx
  7f345b:	mov    %rcx,(%rax,%rdx,8)
  7f345f:	mov    0x28(%rsp),%rax
  7f3464:	lea    0x6(%rax),%rcx
  7f3468:	add    $0x8,%rax
  7f346c:	mov    %rax,%r12
  7f346f:	movzwl (%rcx),%eax
  7f3472:	mov    %r12,0x28(%rsp)
  7f3477:	mov    %eax,%r13d
  7f347a:	jmp    *0x0(%rbp,%r13,8)
  7f347f:	mov    (%rax,%rdx,8),%rcx
  7f3483:	jmp    7f344e <MVM_interp_run@@Base+0x97ee>
  7f3485:	mov    0x8(%rcx),%rsi
  7f3489:	jmp    7f2eb5 <MVM_interp_run@@Base+0x9255>
  7f348e:	xchg   %ax,%ax
  7f3490:	movswq 0x2(%r12),%rbx
  7f3496:	mov    0x4(%r12),%rdx
  7f349b:	mov    0x38(%rsp),%r12
  7f34a0:	mov    0xa8(%r12),%rax
  7f34a8:	mov    (%rax,%rbx,8),%rsi
  7f34ac:	test   %rsi,%rsi
  7f34af:	jne    7f3537 <MVM_interp_run@@Base+0x98d7>
  7f34b5:	mov    0xb8(%r12),%rcx
  7f34bd:	mov    (%rcx,%rbx,8),%r14
  7f34c1:	test   %r14,%r14
  7f34c4:	je     7f35da <MVM_interp_run@@Base+0x997a>
  7f34ca:	mov    0x80(%r14),%r15
  7f34d1:	test   %r15,%r15
  7f34d4:	je     7f35c4 <MVM_interp_run@@Base+0x9964>
  7f34da:	movzbl 0xd(%r12),%ecx
  7f34e0:	test   $0x2,%cl
  7f34e3:	je     7f3520 <MVM_interp_run@@Base+0x98c0>
  7f34e5:	movzbl 0xd(%r15),%esi
  7f34ea:	test   $0x2,%sil
  7f34ee:	jne    7f3520 <MVM_interp_run@@Base+0x98c0>
  7f34f0:	test   $0x4,%cl
  7f34f3:	jne    7f3510 <MVM_interp_run@@Base+0x98b0>
  7f34f5:	mov    0x40(%rsp),%rdi
  7f34fa:	mov    %r12,%rsi
  7f34fd:	mov    %rdx,%r13
  7f3500:	vzeroupper
  7f3503:	call   7aaca0 <MVMP6str_get_str@@Base+0x6f0>
  7f3508:	mov    %r13,%rdx
  7f350b:	movzbl 0xd(%r15),%esi
  7f3510:	or     $0x20,%sil
  7f3514:	mov    %sil,0xd(%r15)
  7f3518:	mov    0xa8(%r12),%rax
  7f3520:	mov    %r15,(%rax,%rbx,8)
  7f3524:	movl   $0x1,0x8c(%r14)
  7f352f:	mov    %r15,%rsi
  7f3532:	mov    0x40(%rsp),%r15
  7f3537:	mov    0x18(%rsi),%rax
  7f353b:	cmp    0x10(%rax),%rdx
  7f353f:	setl   %cl
  7f3542:	test   %rdx,%rdx
  7f3545:	js     7f35b9 <MVM_interp_run@@Base+0x9959>
  7f3547:	test   %cl,%cl
  7f3549:	je     7f2eb1 <MVM_interp_run@@Base+0x9251>
  7f354f:	mov    0x20(%rax),%rcx
  7f3553:	mov    (%rcx,%rdx,8),%rdi
  7f3557:	test   %rdi,%rdi
  7f355a:	je     7f3577 <MVM_interp_run@@Base+0x9917>
  7f355c:	mov    0x90(%rax),%r8
  7f3563:	mov    %rdi,%rax
  7f3566:	test   %r8,%r8
  7f3569:	je     7f3582 <MVM_interp_run@@Base+0x9922>
  7f356b:	mov    0xf0(%r8),%rax
  7f3572:	test   %rax,%rax
  7f3575:	je     7f35b3 <MVM_interp_run@@Base+0x9953>
  7f3577:	mov    %r15,%rdi
  7f357a:	vzeroupper
  7f357d:	call   9d1550 <MVM_serialization_demand_object@plt>
  7f3582:	mov    0x30(%rsp),%rcx
  7f3587:	mov    0x28(%rsp),%rdx
  7f358c:	movzwl (%rdx),%edx
  7f358f:	mov    %rax,(%rcx,%rdx,8)
  7f3593:	mov    0x28(%rsp),%rax
  7f3598:	lea    0xc(%rax),%rcx
  7f359c:	add    $0xe,%rax
  7f35a0:	mov    %rax,%r12
  7f35a3:	movzwl (%rcx),%eax
  7f35a6:	mov    %r12,0x28(%rsp)
  7f35ab:	mov    %eax,%r13d
  7f35ae:	jmp    *0x0(%rbp,%r13,8)
  7f35b3:	mov    (%rcx,%rdx,8),%rax
  7f35b7:	jmp    7f3582 <MVM_interp_run@@Base+0x9922>
  7f35b9:	xor    %ecx,%ecx
  7f35bb:	test   %cl,%cl
  7f35bd:	jne    7f354f <MVM_interp_run@@Base+0x98ef>
  7f35bf:	jmp    7f2eb1 <MVM_interp_run@@Base+0x9251>
  7f35c4:	lea    -0x58ea07(%rip),%rsi        # 264bc4 <MVM_running_threads_context@@Base+0x224b9c>
  7f35cb:	xor    %eax,%eax
  7f35cd:	mov    0x40(%rsp),%rdi
  7f35d2:	vzeroupper
  7f35d5:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7f35da:	lea    -0x5a5618(%rip),%rsi        # 24dfc9 <MVM_running_threads_context@@Base+0x20dfa1>
  7f35e1:	xor    %eax,%eax
  7f35e3:	mov    0x40(%rsp),%rdi
  7f35e8:	vzeroupper
  7f35eb:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7f35f0:	mov    0x248(%r15),%eax
  7f35f7:	inc    %eax
  7f35f9:	mov    %eax,0x248(%r15)
  7f3600:	cltq
  7f3602:	jmp    7ec6f6 <MVM_interp_run@@Base+0x2a96>
  7f3607:	mov    0x248(%r15),%eax
  7f360e:	dec    %eax
  7f3610:	jmp    7f35f9 <MVM_interp_run@@Base+0x9999>
  7f3612:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f3620:	mov    0x30(%rsp),%rax
  7f3625:	movzwl (%r12),%ecx
  7f362a:	mov    (%rax,%rcx,8),%rax
  7f362e:	mov    %rax,0x2a0(%rsp)
  7f3636:	mov    0x10(%rax),%rcx
  7f363a:	mov    0x10(%rcx),%rcx
  7f363e:	cmpl   $0x11,0x1c8(%rcx)
  7f3645:	jne    7f37c3 <MVM_interp_run@@Base+0x9b63>
  7f364b:	mov    0x250(%r15),%rcx
  7f3652:	test   %rcx,%rcx
  7f3655:	je     7f366e <MVM_interp_run@@Base+0x9a0e>
  7f3657:	mov    0x10(%r15),%rsi
  7f365b:	mov    %rax,%r8
  7f365e:	mov    %rcx,%rdx
  7f3661:	cmp    0x708(%rsi),%rcx
  7f3668:	jne    7f372c <MVM_interp_run@@Base+0x9acc>
  7f366e:	mov    0x60(%r15),%eax
  7f3672:	cmp    $0xf,%rax
  7f3676:	ja     7f3770 <MVM_interp_run@@Base+0x9b10>
  7f367c:	lea    0x2a0(%rsp),%rcx
  7f3684:	mov    0x70(%r15),%rsi
  7f3688:	mov    %rcx,(%rsi,%rax,8)
  7f368c:	inc    %eax
  7f368e:	mov    %eax,0x60(%r15)
  7f3692:	mov    0x10(%r15),%rax
  7f3696:	mov    0x658(%rax),%rax
  7f369d:	mov    0x10(%rax),%rsi
  7f36a1:	mov    0x10(%rsi),%rax
  7f36a5:	mov    %r15,%rdi
  7f36a8:	vzeroupper
  7f36ab:	call   *0x8(%rax)
  7f36ae:	mov    %rax,0xa0(%rsp)
  7f36b6:	mov    0x10(%rax),%rcx
  7f36ba:	mov    0x10(%rcx),%rdx
  7f36be:	mov    0x10(%rdx),%rdx
  7f36c2:	mov    0x60(%r15),%esi
  7f36c6:	test   %rdx,%rdx
  7f36c9:	je     7f3714 <MVM_interp_run@@Base+0x9ab4>
  7f36cb:	cmp    $0xf,%esi
  7f36ce:	ja     7f3788 <MVM_interp_run@@Base+0x9b28>
  7f36d4:	mov    %esi,%edi
  7f36d6:	mov    0x70(%r15),%r8
  7f36da:	lea    0xa0(%rsp),%r9
  7f36e2:	mov    %r9,(%r8,%rdi,8)
  7f36e6:	inc    %esi
  7f36e8:	mov    %esi,0x60(%r15)
  7f36ec:	mov    %rdx,%rdi
  7f36ef:	mov    %rcx,%rsi
  7f36f2:	mov    %rax,%rdx
  7f36f5:	mov    %rdi,%rax
  7f36f8:	lea    0x18(%rdx),%rcx
  7f36fc:	mov    %r15,%rdi
  7f36ff:	call   *%rax
  7f3701:	mov    0x60(%r15),%eax
  7f3705:	dec    %eax
  7f3707:	mov    0xa0(%rsp),%rcx
  7f370f:	mov    %eax,%esi
  7f3711:	mov    %rcx,%rax
  7f3714:	mov    %rax,0x250(%r15)
  7f371b:	dec    %esi
  7f371d:	mov    %esi,0x60(%r15)
  7f3721:	mov    0x2a0(%rsp),%r8
  7f3729:	mov    %rax,%rdx
  7f372c:	testb  $0x1,0xc(%rdx)
  7f3730:	jne    7f37b1 <MVM_interp_run@@Base+0x9b51>
  7f3732:	mov    0x10(%rdx),%rsi
  7f3736:	mov    0x10(%rsi),%rax
  7f373a:	lea    0x18(%rdx),%rcx
  7f373e:	mov    %r15,%rdi
  7f3741:	mov    $0x8,%r9d
  7f3747:	vzeroupper
  7f374a:	call   *0xb8(%rax)
  7f3750:	mov    0x28(%rsp),%rax
  7f3755:	lea    0x2(%rax),%rcx
  7f3759:	add    $0x4,%rax
  7f375d:	mov    %rax,%r12
  7f3760:	movzwl (%rcx),%eax
  7f3763:	mov    %r12,0x28(%rsp)
  7f3768:	mov    %eax,%r13d
  7f376b:	jmp    *0x0(%rbp,%r13,8)
  7f3770:	lea    0x2a0(%rsp),%rsi
  7f3778:	mov    %r15,%rdi
  7f377b:	vzeroupper
  7f377e:	call   7aaf20 <MVMP6str_get_str@@Base+0x970>
  7f3783:	jmp    7f3692 <MVM_interp_run@@Base+0x9a32>
  7f3788:	lea    0xa0(%rsp),%rsi
  7f3790:	mov    %r15,%rdi
  7f3793:	call   7aaf20 <MVMP6str_get_str@@Base+0x970>
  7f3798:	mov    0xa0(%rsp),%rdx
  7f37a0:	mov    0x10(%rdx),%rsi
  7f37a4:	mov    0x10(%rsi),%rax
  7f37a8:	mov    0x10(%rax),%rdi
  7f37ac:	jmp    7f36f5 <MVM_interp_run@@Base+0x9a95>
  7f37b1:	lea    -0x5a2138(%rip),%rsi        # 251680 <MVM_running_threads_context@@Base+0x211658>
  7f37b8:	mov    %r15,%rdi
  7f37bb:	vzeroupper
  7f37be:	call   9cfa50 <MVM_exception_throw_not_concrete@plt>
  7f37c3:	lea    -0x58d072(%rip),%rsi        # 266758 <MVM_running_threads_context@@Base+0x226730>
  7f37ca:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f37cf:	mov    0x250(%r15),%rdx
  7f37d6:	test   %rdx,%rdx
  7f37d9:	je     7f3871 <MVM_interp_run@@Base+0x9c11>
  7f37df:	mov    0x10(%r15),%rax
  7f37e3:	cmp    0x708(%rax),%rdx
  7f37ea:	je     7f3871 <MVM_interp_run@@Base+0x9c11>
  7f37f0:	testb  $0x1,0xc(%rdx)
  7f37f4:	jne    7f3850 <MVM_interp_run@@Base+0x9bf0>
  7f37f6:	mov    0x10(%rdx),%rsi
  7f37fa:	mov    0x10(%rsi),%rax
  7f37fe:	lea    0x18(%rdx),%rcx
  7f3802:	mov    %r15,%rdi
  7f3805:	vzeroupper
  7f3808:	call   *0x148(%rax)
  7f380e:	test   %rax,%rax
  7f3811:	je     7f3871 <MVM_interp_run@@Base+0x9c11>
  7f3813:	mov    0x250(%r15),%rdx
  7f381a:	testb  $0x1,0xc(%rdx)
  7f381e:	jne    7f3862 <MVM_interp_run@@Base+0x9c02>
  7f3820:	mov    0x10(%rdx),%rsi
  7f3824:	mov    0x10(%rsi),%rax
  7f3828:	lea    0x18(%rdx),%rcx
  7f382c:	lea    0xa0(%rsp),%r8
  7f3834:	mov    %r15,%rdi
  7f3837:	mov    $0x8,%r9d
  7f383d:	call   *0xc0(%rax)
  7f3843:	mov    0xa0(%rsp),%rax
  7f384b:	jmp    7ec563 <MVM_interp_run@@Base+0x2903>
  7f3850:	lea    -0x5ab05e(%rip),%rsi        # 2487f9 <MVM_running_threads_context@@Base+0x2087d1>
  7f3857:	mov    %r15,%rdi
  7f385a:	vzeroupper
  7f385d:	call   9cfa50 <MVM_exception_throw_not_concrete@plt>
  7f3862:	lea    -0x5a21e7(%rip),%rsi        # 251682 <MVM_running_threads_context@@Base+0x21165a>
  7f3869:	mov    %r15,%rdi
  7f386c:	call   9cfa50 <MVM_exception_throw_not_concrete@plt>
  7f3871:	lea    -0x49ab89(%rip),%rsi        # 358cef <MVM_running_threads_context@@Base+0x318cc7>
  7f3878:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f387d:	mov    0x30(%rsp),%rax
  7f3882:	movzwl 0x2(%r12),%ecx
  7f3888:	mov    (%rax,%rcx,8),%rcx
  7f388c:	mov    0x10(%rcx),%rdx
  7f3890:	mov    0x10(%rdx),%rdx
  7f3894:	cmpl   $0x11,0x1c8(%rdx)
  7f389b:	jne    7f38aa <MVM_interp_run@@Base+0x9c4a>
  7f389d:	mov    0x18(%rcx),%rcx
  7f38a1:	mov    0x8(%rcx),%rcx
  7f38a5:	jmp    7f170a <MVM_interp_run@@Base+0x7aaa>
  7f38aa:	lea    -0x58d07a(%rip),%rsi        # 266837 <MVM_running_threads_context@@Base+0x22680f>
  7f38b1:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f38b6:	cs nopw 0x0(%rax,%rax,1)
  7f38c0:	mov    0x30(%rsp),%rax
  7f38c5:	movzwl 0x2(%r12),%ecx
  7f38cb:	mov    (%rax,%rcx,8),%rsi
  7f38cf:	movzwl (%r12),%ecx
  7f38d4:	mov    %rsi,(%rax,%rcx,8)
  7f38d8:	mov    0x28(%rsp),%rax
  7f38dd:	add    $0x4,%rax
  7f38e1:	mov    %rax,0x28(%rsp)
  7f38e6:	mov    0x1a8(%r15),%rcx
  7f38ed:	mov    %rax,0x78(%rcx)
  7f38f1:	mov    %r15,%rdi
  7f38f4:	vzeroupper
  7f38f7:	call   9cff90 <MVM_load_bytecode@plt>
  7f38fc:	mov    0x28(%rsp),%rax
  7f3901:	lea    0x2(%rax),%r12
  7f3905:	movzwl (%rax),%eax
  7f3908:	mov    %r12,0x28(%rsp)
  7f390d:	mov    %eax,%r13d
  7f3910:	jmp    *0x0(%rbp,%r13,8)
  7f3915:	mov    0x30(%rsp),%rax
  7f391a:	movzwl 0x2(%r12),%ecx
  7f3920:	mov    (%rax,%rcx,8),%r14
  7f3924:	movzwl 0x4(%r12),%ecx
  7f392a:	mov    (%rax,%rcx,8),%rsi
  7f392e:	mov    %r15,%rdi
  7f3931:	vzeroupper
  7f3934:	call   9d11f0 <MVM_repr_name_to_id@plt>
  7f3939:	mov    0x10(%r15),%rcx
  7f393d:	mov    0x250(%rcx),%rcx
  7f3944:	mov    %eax,%eax
  7f3946:	mov    (%rcx,%rax,8),%rax
  7f394a:	mov    %r15,%rdi
  7f394d:	mov    %r14,%rsi
  7f3950:	call   *(%rax)
  7f3952:	mov    0x10(%rax),%rcx
  7f3956:	movb   $0x1,0xa1(%rcx)
  7f395d:	jmp    7f2f39 <MVM_interp_run@@Base+0x92d9>
  7f3962:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f3970:	mov    0x30(%rsp),%rax
  7f3975:	movzwl (%r12),%ecx
  7f397a:	mov    (%rax,%rcx,8),%rsi
  7f397e:	movzwl 0x2(%r12),%ecx
  7f3984:	mov    (%rax,%rcx,8),%rdx
  7f3988:	movzwl 0x4(%r12),%ecx
  7f398e:	mov    (%rax,%rcx,8),%rcx
  7f3992:	mov    %r15,%rdi
  7f3995:	vzeroupper
  7f3998:	call   9cffa0 <MVM_confprog_install@plt>
  7f399d:	mov    0x28(%rsp),%rax
  7f39a2:	lea    0x6(%rax),%rcx
  7f39a6:	add    $0x8,%rax
  7f39aa:	mov    %rax,%r12
  7f39ad:	movzwl (%rcx),%eax
  7f39b0:	mov    %r12,0x28(%rsp)
  7f39b5:	mov    %eax,%r13d
  7f39b8:	jmp    *0x0(%rbp,%r13,8)
  7f39bd:	mov    0x30(%rsp),%rax
  7f39c2:	movzwl 0x2(%r12),%ecx
  7f39c8:	mov    (%rax,%rcx,8),%rcx
  7f39cc:	mov    0x10(%rcx),%rcx
  7f39d0:	mov    0x10(%rcx),%rcx
  7f39d4:	xor    %edx,%edx
  7f39d6:	cmpl   $0x17,0x1c8(%rcx)
  7f39dd:	jmp    7f1703 <MVM_interp_run@@Base+0x7aa3>
  7f39e2:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f39f0:	mov    0x30(%rsp),%rax
  7f39f5:	movzwl 0x2(%r12),%ecx
  7f39fb:	mov    (%rax,%rcx,8),%rdx
  7f39ff:	testb  $0x1,0xc(%rdx)
  7f3a03:	jne    7fccfa <MVM_interp_run@@Base+0x1309a>
  7f3a09:	mov    0x10(%rdx),%rcx
  7f3a0d:	mov    0x10(%rcx),%rcx
  7f3a11:	cmpl   $0x17,0x1c8(%rcx)
  7f3a18:	jne    7f3a90 <MVM_interp_run@@Base+0x9e30>
  7f3a1a:	mov    0x38(%rdx),%rcx
  7f3a1e:	test   %rcx,%rcx
  7f3a21:	je     7f3a60 <MVM_interp_run@@Base+0x9e00>
  7f3a23:	mov    0x30(%rdx),%esi
  7f3a26:	mov    0x28(%rdx),%rdx
  7f3a2a:	test   %rsi,%rsi
  7f3a2d:	je     7f3a64 <MVM_interp_run@@Base+0x9e04>
  7f3a2f:	xor    %edi,%edi
  7f3a31:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f3a40:	mov    (%rdx,%rdi,8),%r8
  7f3a44:	cmp    %rcx,0x18(%r8)
  7f3a48:	je     7f3a67 <MVM_interp_run@@Base+0x9e07>
  7f3a4a:	inc    %rdi
  7f3a4d:	cmp    %rdi,%rsi
  7f3a50:	jne    7f3a40 <MVM_interp_run@@Base+0x9de0>
  7f3a52:	jmp    7f3a64 <MVM_interp_run@@Base+0x9e04>
  7f3a54:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f3a60:	mov    0x28(%rdx),%rdx
  7f3a64:	mov    (%rdx),%r8
  7f3a67:	movzwl (%r12),%ecx
  7f3a6c:	mov    %r8,(%rax,%rcx,8)
  7f3a70:	mov    0x28(%rsp),%rax
  7f3a75:	lea    0x4(%rax),%rcx
  7f3a79:	add    $0x6,%rax
  7f3a7d:	mov    %rax,%r12
  7f3a80:	movzwl (%rcx),%eax
  7f3a83:	mov    %r12,0x28(%rsp)
  7f3a88:	mov    %eax,%r13d
  7f3a8b:	jmp    *0x0(%rbp,%r13,8)
  7f3a90:	lea    -0x5aeb7f(%rip),%rsi        # 244f18 <MVM_running_threads_context@@Base+0x204ef0>
  7f3a97:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f3a9c:	nopl   0x0(%rax)
  7f3aa0:	mov    0x1a8(%r15),%rax
  7f3aa7:	mov    0x30(%rax),%rax
  7f3aab:	mov    0x20(%rax),%rax
  7f3aaf:	mov    0xc8(%rax),%rax
  7f3ab6:	mov    0x28(%rax),%rax
  7f3aba:	mov    0x10(%rax),%rsi
  7f3abe:	mov    0x10(%rsi),%rax
  7f3ac2:	mov    %r15,%rdi
  7f3ac5:	vzeroupper
  7f3ac8:	call   *0x8(%rax)
  7f3acb:	mov    %rax,0xa0(%rsp)
  7f3ad3:	mov    0x10(%rax),%rcx
  7f3ad7:	mov    0x10(%rcx),%rdx
  7f3adb:	mov    0x10(%rdx),%rdx
  7f3adf:	test   %rdx,%rdx
  7f3ae2:	je     7f3b30 <MVM_interp_run@@Base+0x9ed0>
  7f3ae4:	mov    0x60(%r15),%esi
  7f3ae8:	cmp    $0xf,%rsi
  7f3aec:	ja     7f3bee <MVM_interp_run@@Base+0x9f8e>
  7f3af2:	mov    0x70(%r15),%r8
  7f3af6:	lea    0xa0(%rsp),%r9
  7f3afe:	mov    %r9,(%r8,%rsi,8)
  7f3b02:	inc    %esi
  7f3b04:	mov    %esi,0x60(%r15)
  7f3b08:	mov    %rdx,%rdi
  7f3b0b:	mov    %rcx,%rsi
  7f3b0e:	mov    %rax,%rdx
  7f3b11:	mov    %rdi,%rax
  7f3b14:	lea    0x18(%rdx),%rcx
  7f3b18:	mov    %r15,%rdi
  7f3b1b:	call   *%rax
  7f3b1d:	decl   0x60(%r15)
  7f3b21:	mov    0xa0(%rsp),%r12
  7f3b29:	jmp    7f3b33 <MVM_interp_run@@Base+0x9ed3>
  7f3b2b:	nopl   0x0(%rax,%rax,1)
  7f3b30:	mov    %rax,%r12
  7f3b33:	mov    0x30(%rsp),%rax
  7f3b38:	mov    0x28(%rsp),%rcx
  7f3b3d:	movzwl 0x2(%rcx),%edx
  7f3b41:	mov    (%rax,%rdx,8),%rdx
  7f3b45:	testb  $0x1,0xc(%rdx)
  7f3b49:	jne    7fccfa <MVM_interp_run@@Base+0x1309a>
  7f3b4f:	mov    0x10(%rdx),%rsi
  7f3b53:	mov    0x10(%rsi),%rsi
  7f3b57:	cmpl   $0x17,0x1c8(%rsi)
  7f3b5e:	jne    7f3c2b <MVM_interp_run@@Base+0x9fcb>
  7f3b64:	mov    0x30(%rdx),%esi
  7f3b67:	mov    %esi,%ebx
  7f3b69:	test   %rbx,%rbx
  7f3b6c:	je     7f3bc7 <MVM_interp_run@@Base+0x9f67>
  7f3b6e:	mov    0x28(%rdx),%r15
  7f3b72:	lea    0x18(%r12),%r14
  7f3b77:	xor    %eax,%eax
  7f3b79:	mov    %eax,%r13d
  7f3b7c:	nopl   0x0(%rax)
  7f3b80:	testb  $0x1,0xc(%r12)
  7f3b86:	jne    7f3c17 <MVM_interp_run@@Base+0x9fb7>
  7f3b8c:	mov    (%r15,%r13,8),%r8
  7f3b90:	mov    0x10(%r12),%rsi
  7f3b95:	mov    0x10(%rsi),%rax
  7f3b99:	mov    0x40(%rsp),%rdi
  7f3b9e:	mov    %r12,%rdx
  7f3ba1:	mov    %r14,%rcx
  7f3ba4:	mov    $0x8,%r9d
  7f3baa:	call   *0xa8(%rax)
  7f3bb0:	inc    %r13
  7f3bb3:	cmp    %r13,%rbx
  7f3bb6:	jne    7f3b80 <MVM_interp_run@@Base+0x9f20>
  7f3bb8:	mov    0x30(%rsp),%rax
  7f3bbd:	mov    0x28(%rsp),%rcx
  7f3bc2:	mov    0x40(%rsp),%r15
  7f3bc7:	movzwl (%rcx),%ecx
  7f3bca:	mov    %r12,(%rax,%rcx,8)
  7f3bce:	mov    0x28(%rsp),%rax
  7f3bd3:	lea    0x4(%rax),%rcx
  7f3bd7:	add    $0x6,%rax
  7f3bdb:	mov    %rax,%r12
  7f3bde:	movzwl (%rcx),%eax
  7f3be1:	mov    %r12,0x28(%rsp)
  7f3be6:	mov    %eax,%r13d
  7f3be9:	jmp    *0x0(%rbp,%r13,8)
  7f3bee:	lea    0xa0(%rsp),%rsi
  7f3bf6:	mov    %r15,%rdi
  7f3bf9:	call   7aaf20 <MVMP6str_get_str@@Base+0x970>
  7f3bfe:	mov    0xa0(%rsp),%rdx
  7f3c06:	mov    0x10(%rdx),%rsi
  7f3c0a:	mov    0x10(%rsi),%rax
  7f3c0e:	mov    0x10(%rax),%rdi
  7f3c12:	jmp    7f3b11 <MVM_interp_run@@Base+0x9eb1>
  7f3c17:	lea    -0x5a24b5(%rip),%rsi        # 251769 <MVM_running_threads_context@@Base+0x211741>
  7f3c1e:	mov    0x40(%rsp),%rdi
  7f3c23:	mov    %r12,%rdx
  7f3c26:	call   9cfa50 <MVM_exception_throw_not_concrete@plt>
  7f3c2b:	lea    -0x5aed40(%rip),%rsi        # 244ef2 <MVM_running_threads_context@@Base+0x204eca>
  7f3c32:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f3c37:	mov    0x1a8(%r15),%rsi
  7f3c3e:	mov    %r15,%rdi
  7f3c41:	vzeroupper
  7f3c44:	call   9cffb0 <MVM_context_from_frame@plt>
  7f3c49:	jmp    7ec563 <MVM_interp_run@@Base+0x2903>
  7f3c4e:	mov    0x30(%rsp),%rax
  7f3c53:	movzwl 0x2(%r12),%ecx
  7f3c59:	mov    (%rax,%rcx,8),%rsi
  7f3c5d:	testb  $0x1,0xc(%rsi)
  7f3c61:	jne    7f3c7e <MVM_interp_run@@Base+0xa01e>
  7f3c63:	mov    0x10(%rsi),%rax
  7f3c67:	mov    0x10(%rax),%rax
  7f3c6b:	cmpl   $0x10,0x1c8(%rax)
  7f3c72:	jne    7f3c7e <MVM_interp_run@@Base+0xa01e>
  7f3c74:	mov    %r15,%rdi
  7f3c77:	mov    $0x1,%edx
  7f3c7c:	jmp    7f3c8a <MVM_interp_run@@Base+0xa02a>
  7f3c7e:	lea    -0x5b16ff(%rip),%rsi        # 242586 <MVM_running_threads_context@@Base+0x20255e>
  7f3c85:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f3c8a:	vzeroupper
  7f3c8d:	call   9cffc0 <MVM_context_apply_traversal@plt>
  7f3c92:	mov    0x30(%rsp),%rcx
  7f3c97:	mov    0x28(%rsp),%rdx
  7f3c9c:	movzwl (%rdx),%edx
  7f3c9f:	mov    %rax,(%rcx,%rdx,8)
  7f3ca3:	mov    0x28(%rsp),%rax
  7f3ca8:	lea    0x4(%rax),%rcx
  7f3cac:	add    $0x6,%rax
  7f3cb0:	mov    %rax,%r12
  7f3cb3:	movzwl (%rcx),%eax
  7f3cb6:	mov    %r12,0x28(%rsp)
  7f3cbb:	mov    %eax,%r13d
  7f3cbe:	jmp    *0x0(%rbp,%r13,8)
  7f3cc3:	mov    0x30(%rsp),%rax
  7f3cc8:	movzwl 0x2(%r12),%ecx
  7f3cce:	mov    (%rax,%rcx,8),%rsi
  7f3cd2:	testb  $0x1,0xc(%rsi)
  7f3cd6:	jne    7f3cf3 <MVM_interp_run@@Base+0xa093>
  7f3cd8:	mov    0x10(%rsi),%rax
  7f3cdc:	mov    0x10(%rax),%rax
  7f3ce0:	cmpl   $0x10,0x1c8(%rax)
  7f3ce7:	jne    7f3cf3 <MVM_interp_run@@Base+0xa093>
  7f3ce9:	mov    %r15,%rdi
  7f3cec:	mov    $0x2,%edx
  7f3cf1:	jmp    7f3c8a <MVM_interp_run@@Base+0xa02a>
  7f3cf3:	lea    -0x5b1757(%rip),%rsi        # 2425a3 <MVM_running_threads_context@@Base+0x20257b>
  7f3cfa:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f3cff:	mov    0x30(%rsp),%rax
  7f3d04:	movzwl 0x2(%r12),%ecx
  7f3d0a:	mov    (%rax,%rcx,8),%rcx
  7f3d0e:	testb  $0x1,0xc(%rcx)
  7f3d12:	jne    7f3d29 <MVM_interp_run@@Base+0xa0c9>
  7f3d14:	mov    0x10(%rcx),%rdx
  7f3d18:	mov    0x10(%rdx),%rdx
  7f3d1c:	cmpl   $0x10,0x1c8(%rdx)
  7f3d23:	je     7f170a <MVM_interp_run@@Base+0x7aaa>
  7f3d29:	lea    -0x5b176f(%rip),%rsi        # 2425c1 <MVM_running_threads_context@@Base+0x202599>
  7f3d30:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f3d35:	mov    0x1a8(%r15),%rax
  7f3d3c:	mov    0x38(%rax),%rax
  7f3d40:	jmp    7ec6f6 <MVM_interp_run@@Base+0x2a96>
  7f3d45:	mov    %r15,%rdi
  7f3d48:	vzeroupper
  7f3d4b:	call   9cffd0 <MVM_frame_caller_code@plt>
  7f3d50:	jmp    7ec563 <MVM_interp_run@@Base+0x2903>
  7f3d55:	mov    0x30(%rsp),%rax
  7f3d5a:	movzwl 0x6(%r12),%ecx
  7f3d60:	mov    (%rax,%rcx,8),%rsi
  7f3d64:	movzwl 0x2(%r12),%ecx
  7f3d6a:	mov    (%rax,%rcx,8),%rdx
  7f3d6e:	movzwl 0x4(%r12),%ecx
  7f3d74:	mov    (%rax,%rcx,8),%rcx
  7f3d78:	mov    %r15,%rdi
  7f3d7b:	vzeroupper
  7f3d7e:	call   9cffe0 <MVM_bigint_add@plt>
  7f3d83:	mov    0x30(%rsp),%rcx
  7f3d88:	mov    0x28(%rsp),%rdx
  7f3d8d:	movzwl (%rdx),%edx
  7f3d90:	mov    %rax,(%rcx,%rdx,8)
  7f3d94:	mov    0x28(%rsp),%rax
  7f3d99:	lea    0x8(%rax),%rcx
  7f3d9d:	add    $0xa,%rax
  7f3da1:	mov    %rax,%r12
  7f3da4:	movzwl (%rcx),%eax
  7f3da7:	mov    %r12,0x28(%rsp)
  7f3dac:	mov    %eax,%r13d
  7f3daf:	jmp    *0x0(%rbp,%r13,8)
  7f3db4:	mov    0x30(%rsp),%rax
  7f3db9:	movzwl 0x6(%r12),%ecx
  7f3dbf:	mov    (%rax,%rcx,8),%rsi
  7f3dc3:	movzwl 0x2(%r12),%ecx
  7f3dc9:	mov    (%rax,%rcx,8),%rdx
  7f3dcd:	movzwl 0x4(%r12),%ecx
  7f3dd3:	mov    (%rax,%rcx,8),%rcx
  7f3dd7:	mov    %r15,%rdi
  7f3dda:	vzeroupper
  7f3ddd:	call   9cfff0 <MVM_bigint_sub@plt>
  7f3de2:	jmp    7f3d83 <MVM_interp_run@@Base+0xa123>
  7f3de4:	mov    0x30(%rsp),%rax
  7f3de9:	movzwl 0x6(%r12),%ecx
  7f3def:	mov    (%rax,%rcx,8),%rsi
  7f3df3:	movzwl 0x2(%r12),%ecx
  7f3df9:	mov    (%rax,%rcx,8),%rdx
  7f3dfd:	movzwl 0x4(%r12),%ecx
  7f3e03:	mov    (%rax,%rcx,8),%rcx
  7f3e07:	mov    %r15,%rdi
  7f3e0a:	vzeroupper
  7f3e0d:	call   9d0000 <MVM_bigint_mul@plt>
  7f3e12:	jmp    7f3d83 <MVM_interp_run@@Base+0xa123>
  7f3e17:	mov    0x30(%rsp),%rax
  7f3e1c:	movzwl 0x6(%r12),%ecx
  7f3e22:	mov    (%rax,%rcx,8),%rsi
  7f3e26:	movzwl 0x2(%r12),%ecx
  7f3e2c:	mov    (%rax,%rcx,8),%rdx
  7f3e30:	movzwl 0x4(%r12),%ecx
  7f3e36:	mov    (%rax,%rcx,8),%rcx
  7f3e3a:	mov    %r15,%rdi
  7f3e3d:	vzeroupper
  7f3e40:	call   9d0010 <MVM_bigint_div@plt>
  7f3e45:	jmp    7f3d83 <MVM_interp_run@@Base+0xa123>
  7f3e4a:	mov    0x30(%rsp),%rax
  7f3e4f:	movzwl 0x6(%r12),%ecx
  7f3e55:	mov    (%rax,%rcx,8),%rsi
  7f3e59:	movzwl 0x2(%r12),%ecx
  7f3e5f:	mov    (%rax,%rcx,8),%rdx
  7f3e63:	movzwl 0x4(%r12),%ecx
  7f3e69:	mov    (%rax,%rcx,8),%rcx
  7f3e6d:	mov    %r15,%rdi
  7f3e70:	vzeroupper
  7f3e73:	call   9d0020 <MVM_bigint_mod@plt>
  7f3e78:	jmp    7f3d83 <MVM_interp_run@@Base+0xa123>
  7f3e7d:	mov    0x30(%rsp),%rax
  7f3e82:	movzwl 0x4(%r12),%ecx
  7f3e88:	mov    (%rax,%rcx,8),%rsi
  7f3e8c:	movzwl 0x2(%r12),%ecx
  7f3e92:	mov    (%rax,%rcx,8),%rdx
  7f3e96:	mov    %r15,%rdi
  7f3e99:	vzeroupper
  7f3e9c:	call   9d0030 <MVM_bigint_neg@plt>
  7f3ea1:	jmp    7f2f39 <MVM_interp_run@@Base+0x92d9>
  7f3ea6:	mov    0x30(%rsp),%rax
  7f3eab:	movzwl 0x4(%r12),%ecx
  7f3eb1:	mov    (%rax,%rcx,8),%rsi
  7f3eb5:	movzwl 0x2(%r12),%ecx
  7f3ebb:	mov    (%rax,%rcx,8),%rdx
  7f3ebf:	mov    %r15,%rdi
  7f3ec2:	vzeroupper
  7f3ec5:	call   9d0040 <MVM_bigint_abs@plt>
  7f3eca:	jmp    7f2f39 <MVM_interp_run@@Base+0x92d9>
  7f3ecf:	mov    0x30(%rsp),%rax
  7f3ed4:	movzwl 0x2(%r12),%ecx
  7f3eda:	mov    (%rax,%rcx,8),%rsi
  7f3ede:	movzwl 0x4(%r12),%ecx
  7f3ee4:	mov    (%rax,%rcx,8),%rdx
  7f3ee8:	mov    %r15,%rdi
  7f3eeb:	vzeroupper
  7f3eee:	call   9d0050 <MVM_bigint_cmp@plt>
  7f3ef3:	jmp    7f2f39 <MVM_interp_run@@Base+0x92d9>
  7f3ef8:	mov    0x30(%rsp),%rax
  7f3efd:	movzwl 0x2(%r12),%ecx
  7f3f03:	mov    (%rax,%rcx,8),%rsi
  7f3f07:	movzwl 0x4(%r12),%ecx
  7f3f0d:	mov    (%rax,%rcx,8),%rdx
  7f3f11:	mov    %r15,%rdi
  7f3f14:	vzeroupper
  7f3f17:	call   9d0050 <MVM_bigint_cmp@plt>
  7f3f1c:	xor    %ecx,%ecx
  7f3f1e:	test   %rax,%rax
  7f3f21:	sete   %al
  7f3f24:	mov    %al,%cl
  7f3f26:	mov    %ecx,%eax
  7f3f28:	jmp    7f2f39 <MVM_interp_run@@Base+0x92d9>
  7f3f2d:	mov    0x30(%rsp),%rax
  7f3f32:	movzwl 0x2(%r12),%ecx
  7f3f38:	mov    (%rax,%rcx,8),%rsi
  7f3f3c:	movzwl 0x4(%r12),%ecx
  7f3f42:	mov    (%rax,%rcx,8),%rdx
  7f3f46:	mov    %r15,%rdi
  7f3f49:	vzeroupper
  7f3f4c:	call   9d0050 <MVM_bigint_cmp@plt>
  7f3f51:	xor    %ecx,%ecx
  7f3f53:	test   %rax,%rax
  7f3f56:	setne  %al
  7f3f59:	jmp    7f3f24 <MVM_interp_run@@Base+0xa2c4>
  7f3f5b:	mov    0x30(%rsp),%rax
  7f3f60:	movzwl 0x2(%r12),%ecx
  7f3f66:	mov    (%rax,%rcx,8),%rsi
  7f3f6a:	movzwl 0x4(%r12),%ecx
  7f3f70:	mov    (%rax,%rcx,8),%rdx
  7f3f74:	mov    %r15,%rdi
  7f3f77:	vzeroupper
  7f3f7a:	call   9d0050 <MVM_bigint_cmp@plt>
  7f3f7f:	xor    %ecx,%ecx
  7f3f81:	cmp    $0xffffffffffffffff,%rax
  7f3f85:	jmp    7f3f21 <MVM_interp_run@@Base+0xa2c1>
  7f3f87:	mov    0x30(%rsp),%rax
  7f3f8c:	movzwl 0x2(%r12),%ecx
  7f3f92:	mov    (%rax,%rcx,8),%rsi
  7f3f96:	movzwl 0x4(%r12),%ecx
  7f3f9c:	mov    (%rax,%rcx,8),%rdx
  7f3fa0:	mov    %r15,%rdi
  7f3fa3:	vzeroupper
  7f3fa6:	call   9d0050 <MVM_bigint_cmp@plt>
  7f3fab:	xor    %ecx,%ecx
  7f3fad:	cmp    $0x1,%rax
  7f3fb1:	setne  %al
  7f3fb4:	jmp    7f3f24 <MVM_interp_run@@Base+0xa2c4>
  7f3fb9:	mov    0x30(%rsp),%rax
  7f3fbe:	movzwl 0x2(%r12),%ecx
  7f3fc4:	mov    (%rax,%rcx,8),%rsi
  7f3fc8:	movzwl 0x4(%r12),%ecx
  7f3fce:	mov    (%rax,%rcx,8),%rdx
  7f3fd2:	mov    %r15,%rdi
  7f3fd5:	vzeroupper
  7f3fd8:	call   9d0050 <MVM_bigint_cmp@plt>
  7f3fdd:	xor    %ecx,%ecx
  7f3fdf:	cmp    $0x1,%rax
  7f3fe3:	jmp    7f3f21 <MVM_interp_run@@Base+0xa2c1>
  7f3fe8:	mov    0x30(%rsp),%rax
  7f3fed:	movzwl 0x2(%r12),%ecx
  7f3ff3:	mov    (%rax,%rcx,8),%rsi
  7f3ff7:	movzwl 0x4(%r12),%ecx
  7f3ffd:	mov    (%rax,%rcx,8),%rdx
  7f4001:	mov    %r15,%rdi
  7f4004:	vzeroupper
  7f4007:	call   9d0050 <MVM_bigint_cmp@plt>
  7f400c:	xor    %ecx,%ecx
  7f400e:	cmp    $0xffffffffffffffff,%rax
  7f4012:	setne  %al
  7f4015:	jmp    7f3f24 <MVM_interp_run@@Base+0xa2c4>
  7f401a:	mov    0x30(%rsp),%rax
  7f401f:	movzwl 0x6(%r12),%ecx
  7f4025:	mov    (%rax,%rcx,8),%rsi
  7f4029:	movzwl 0x2(%r12),%ecx
  7f402f:	mov    (%rax,%rcx,8),%rdx
  7f4033:	movzwl 0x4(%r12),%ecx
  7f4039:	mov    (%rax,%rcx,8),%rcx
  7f403d:	mov    %r15,%rdi
  7f4040:	vzeroupper
  7f4043:	call   9d0060 <MVM_bigint_or@plt>
  7f4048:	jmp    7f3d83 <MVM_interp_run@@Base+0xa123>
  7f404d:	mov    0x30(%rsp),%rax
  7f4052:	movzwl 0x6(%r12),%ecx
  7f4058:	mov    (%rax,%rcx,8),%rsi
  7f405c:	movzwl 0x2(%r12),%ecx
  7f4062:	mov    (%rax,%rcx,8),%rdx
  7f4066:	movzwl 0x4(%r12),%ecx
  7f406c:	mov    (%rax,%rcx,8),%rcx
  7f4070:	mov    %r15,%rdi
  7f4073:	vzeroupper
  7f4076:	call   9d0070 <MVM_bigint_xor@plt>
  7f407b:	jmp    7f3d83 <MVM_interp_run@@Base+0xa123>
  7f4080:	mov    0x30(%rsp),%rax
  7f4085:	movzwl 0x6(%r12),%ecx
  7f408b:	mov    (%rax,%rcx,8),%rsi
  7f408f:	movzwl 0x2(%r12),%ecx
  7f4095:	mov    (%rax,%rcx,8),%rdx
  7f4099:	movzwl 0x4(%r12),%ecx
  7f409f:	mov    (%rax,%rcx,8),%rcx
  7f40a3:	mov    %r15,%rdi
  7f40a6:	vzeroupper
  7f40a9:	call   9d0080 <MVM_bigint_and@plt>
  7f40ae:	jmp    7f3d83 <MVM_interp_run@@Base+0xa123>
  7f40b3:	mov    0x30(%rsp),%rax
  7f40b8:	movzwl 0x4(%r12),%ecx
  7f40be:	mov    (%rax,%rcx,8),%rsi
  7f40c2:	movzwl 0x2(%r12),%ecx
  7f40c8:	mov    (%rax,%rcx,8),%rdx
  7f40cc:	mov    %r15,%rdi
  7f40cf:	vzeroupper
  7f40d2:	call   9d0090 <MVM_bigint_not@plt>
  7f40d7:	jmp    7f2f39 <MVM_interp_run@@Base+0x92d9>
  7f40dc:	mov    0x30(%rsp),%rax
  7f40e1:	movzwl 0x6(%r12),%ecx
  7f40e7:	mov    (%rax,%rcx,8),%rsi
  7f40eb:	movzwl 0x2(%r12),%ecx
  7f40f1:	mov    (%rax,%rcx,8),%rdx
  7f40f5:	movzwl 0x4(%r12),%ecx
  7f40fb:	mov    (%rax,%rcx,8),%rcx
  7f40ff:	mov    %r15,%rdi
  7f4102:	vzeroupper
  7f4105:	call   9d00a0 <MVM_bigint_shl@plt>
  7f410a:	jmp    7f3d83 <MVM_interp_run@@Base+0xa123>
  7f410f:	mov    0x30(%rsp),%rax
  7f4114:	movzwl 0x6(%r12),%ecx
  7f411a:	mov    (%rax,%rcx,8),%rsi
  7f411e:	movzwl 0x2(%r12),%ecx
  7f4124:	mov    (%rax,%rcx,8),%rdx
  7f4128:	movzwl 0x4(%r12),%ecx
  7f412e:	mov    (%rax,%rcx,8),%rcx
  7f4132:	mov    %r15,%rdi
  7f4135:	vzeroupper
  7f4138:	call   9d00b0 <MVM_bigint_shr@plt>
  7f413d:	jmp    7f3d83 <MVM_interp_run@@Base+0xa123>
  7f4142:	mov    0x30(%rsp),%rax
  7f4147:	movzwl 0x2(%r12),%ecx
  7f414d:	mov    (%rax,%rcx,8),%rsi
  7f4151:	movzwl 0x4(%r12),%ecx
  7f4157:	mov    (%rax,%rcx,8),%rdx
  7f415b:	movzwl 0x6(%r12),%ecx
  7f4161:	mov    (%rax,%rcx,8),%rcx
  7f4165:	movzwl 0x8(%r12),%edi
  7f416b:	mov    (%rax,%rdi,8),%r8
  7f416f:	mov    %r15,%rdi
  7f4172:	vzeroupper
  7f4175:	call   9d00c0 <MVM_bigint_pow@plt>
  7f417a:	jmp    7f8c85 <MVM_interp_run@@Base+0xf025>
  7f417f:	mov    0x30(%rsp),%rax
  7f4184:	movzwl 0x6(%r12),%ecx
  7f418a:	mov    (%rax,%rcx,8),%rsi
  7f418e:	movzwl 0x2(%r12),%ecx
  7f4194:	mov    (%rax,%rcx,8),%rdx
  7f4198:	movzwl 0x4(%r12),%ecx
  7f419e:	mov    (%rax,%rcx,8),%rcx
  7f41a2:	mov    %r15,%rdi
  7f41a5:	vzeroupper
  7f41a8:	call   9d00d0 <MVM_bigint_gcd@plt>
  7f41ad:	jmp    7f3d83 <MVM_interp_run@@Base+0xa123>
  7f41b2:	mov    0x30(%rsp),%rax
  7f41b7:	movzwl 0x6(%r12),%ecx
  7f41bd:	mov    (%rax,%rcx,8),%rsi
  7f41c1:	movzwl 0x2(%r12),%ecx
  7f41c7:	mov    (%rax,%rcx,8),%rdx
  7f41cb:	movzwl 0x4(%r12),%ecx
  7f41d1:	mov    (%rax,%rcx,8),%rcx
  7f41d5:	mov    %r15,%rdi
  7f41d8:	vzeroupper
  7f41db:	call   9d00e0 <MVM_bigint_lcm@plt>
  7f41e0:	jmp    7f3d83 <MVM_interp_run@@Base+0xa123>
  7f41e5:	mov    0x30(%rsp),%rax
  7f41ea:	movzwl 0x8(%r12),%ecx
  7f41f0:	mov    (%rax,%rcx,8),%rsi
  7f41f4:	movzwl 0x2(%r12),%ecx
  7f41fa:	mov    (%rax,%rcx,8),%rdx
  7f41fe:	movzwl 0x4(%r12),%ecx
  7f4204:	mov    (%rax,%rcx,8),%rcx
  7f4208:	movzwl 0x6(%r12),%edi
  7f420e:	mov    (%rax,%rdi,8),%r8
  7f4212:	mov    %r15,%rdi
  7f4215:	vzeroupper
  7f4218:	call   9d00f0 <MVM_bigint_expmod@plt>
  7f421d:	jmp    7f8c85 <MVM_interp_run@@Base+0xf025>
  7f4222:	mov    0x30(%rsp),%rax
  7f4227:	movzwl 0x2(%r12),%ecx
  7f422d:	mov    (%rax,%rcx,8),%rsi
  7f4231:	mov    %r15,%rdi
  7f4234:	vzeroupper
  7f4237:	call   9d0100 <MVM_bigint_is_prime@plt>
  7f423c:	jmp    7f3c92 <MVM_interp_run@@Base+0xa032>
  7f4241:	mov    0x30(%rsp),%rax
  7f4246:	movzwl 0x4(%r12),%ecx
  7f424c:	mov    (%rax,%rcx,8),%rsi
  7f4250:	movzwl 0x2(%r12),%ecx
  7f4256:	mov    (%rax,%rcx,8),%rdx
  7f425a:	mov    %r15,%rdi
  7f425d:	vzeroupper
  7f4260:	call   9d0110 <MVM_bigint_rand@plt>
  7f4265:	jmp    7f2f39 <MVM_interp_run@@Base+0x92d9>
  7f426a:	mov    0x30(%rsp),%rax
  7f426f:	movzwl 0x2(%r12),%ecx
  7f4275:	mov    (%rax,%rcx,8),%rdx
  7f4279:	testb  $0x1,0xc(%rdx)
  7f427d:	jne    7f441d <MVM_interp_run@@Base+0xa7bd>
  7f4283:	mov    0x10(%rdx),%rsi
  7f4287:	mov    0x10(%rsi),%rax
  7f428b:	lea    0x18(%rdx),%rcx
  7f428f:	mov    %r15,%rdi
  7f4292:	mov    $0x13,%r8d
  7f4298:	vzeroupper
  7f429b:	call   *0x88(%rax)
  7f42a1:	mov    (%rax),%rdi
  7f42a4:	cmp    $0xffffffff,%edi
  7f42a7:	jne    7f42b8 <MVM_interp_run@@Base+0xa658>
  7f42a9:	shr    $0x20,%rdi
  7f42ad:	vxorps %xmm15,%xmm15,%xmm15
  7f42b2:	vcvtsi2sd %edi,%xmm15,%xmm0
  7f42b6:	jmp    7f42bd <MVM_interp_run@@Base+0xa65d>
  7f42b8:	call   9cec90 <mp_get_double@plt>
  7f42bd:	mov    0x30(%rsp),%rax
  7f42c2:	mov    0x28(%rsp),%rcx
  7f42c7:	movzwl (%rcx),%ecx
  7f42ca:	vmovsd %xmm0,(%rax,%rcx,8)
  7f42cf:	mov    0x28(%rsp),%rax
  7f42d4:	lea    0x4(%rax),%rcx
  7f42d8:	add    $0x6,%rax
  7f42dc:	mov    %rax,%r12
  7f42df:	movzwl (%rcx),%eax
  7f42e2:	mov    %r12,0x28(%rsp)
  7f42e7:	mov    %eax,%r13d
  7f42ea:	jmp    *0x0(%rbp,%r13,8)
  7f42ef:	mov    0x30(%rsp),%rax
  7f42f4:	movzwl 0x2(%r12),%ecx
  7f42fa:	mov    (%rax,%rcx,8),%rsi
  7f42fe:	mov    %r15,%rdi
  7f4301:	mov    $0xa,%edx
  7f4306:	vzeroupper
  7f4309:	call   9d0120 <MVM_bigint_to_str@plt>
  7f430e:	jmp    7f6e8f <MVM_interp_run@@Base+0xd22f>
  7f4313:	mov    0x30(%rsp),%rax
  7f4318:	movzwl 0x2(%r12),%ecx
  7f431e:	mov    (%rax,%rcx,8),%rsi
  7f4322:	movzwl 0x4(%r12),%ecx
  7f4328:	mov    (%rax,%rcx,8),%rdx
  7f432c:	mov    %r15,%rdi
  7f432f:	vzeroupper
  7f4332:	call   9d0140 <MVM_coerce_sI@plt>
  7f4337:	jmp    7f52a4 <MVM_interp_run@@Base+0xb644>
  7f433c:	mov    0x30(%rsp),%rax
  7f4341:	movzwl 0x2(%r12),%ecx
  7f4347:	mov    (%rax,%rcx,8),%rdx
  7f434b:	testb  $0x1,0xc(%rdx)
  7f434f:	jne    7f441d <MVM_interp_run@@Base+0xa7bd>
  7f4355:	mov    0x10(%rdx),%rsi
  7f4359:	mov    0x10(%rsi),%rax
  7f435d:	lea    0x18(%rdx),%rcx
  7f4361:	mov    %r15,%rdi
  7f4364:	mov    $0x13,%r8d
  7f436a:	vzeroupper
  7f436d:	call   *0x88(%rax)
  7f4373:	mov    (%rax),%rax
  7f4376:	cmp    $0xffffffff,%eax
  7f4379:	jne    7f4381 <MVM_interp_run@@Base+0xa721>
  7f437b:	xor    %eax,%eax
  7f437d:	mov    %eax,%ecx
  7f437f:	jmp    7f439d <MVM_interp_run@@Base+0xa73d>
  7f4381:	mov    $0x1,%ecx
  7f4386:	cmpl   $0x1,(%rax)
  7f4389:	jg     7f439d <MVM_interp_run@@Base+0xa73d>
  7f438b:	mov    0x10(%rax),%rax
  7f438f:	xor    %ecx,%ecx
  7f4391:	cmpq   $0x7fffffff,(%rax)
  7f4398:	seta   %al
  7f439b:	mov    %al,%cl
  7f439d:	mov    0x30(%rsp),%rax
  7f43a2:	mov    0x28(%rsp),%rdx
  7f43a7:	movzwl (%rdx),%edx
  7f43aa:	mov    %rcx,(%rax,%rdx,8)
  7f43ae:	mov    0x28(%rsp),%rax
  7f43b3:	lea    0x4(%rax),%rcx
  7f43b7:	add    $0x6,%rax
  7f43bb:	mov    %rax,%r12
  7f43be:	movzwl (%rcx),%eax
  7f43c1:	mov    %r12,0x28(%rsp)
  7f43c6:	mov    %eax,%r13d
  7f43c9:	jmp    *0x0(%rbp,%r13,8)
  7f43ce:	mov    0x30(%rsp),%rax
  7f43d3:	movzwl 0x2(%r12),%ecx
  7f43d9:	mov    (%rax,%rcx,8),%rdx
  7f43dd:	testb  $0x1,0xc(%rdx)
  7f43e1:	jne    7f441d <MVM_interp_run@@Base+0xa7bd>
  7f43e3:	mov    0x10(%rdx),%rsi
  7f43e7:	mov    0x10(%rsi),%rax
  7f43eb:	lea    0x18(%rdx),%rcx
  7f43ef:	mov    %r15,%rdi
  7f43f2:	mov    $0x13,%r8d
  7f43f8:	vzeroupper
  7f43fb:	call   *0x88(%rax)
  7f4401:	mov    (%rax),%rax
  7f4404:	cmp    $0xffffffff,%eax
  7f4407:	jne    7f440f <MVM_interp_run@@Base+0xa7af>
  7f4409:	shr    $0x20,%rax
  7f440d:	jmp    7f4412 <MVM_interp_run@@Base+0xa7b2>
  7f440f:	cmpl   $0x0,(%rax)
  7f4412:	setne  %al
  7f4415:	movzbl %al,%eax
  7f4418:	jmp    7ea992 <MVM_interp_run@@Base+0xd32>
  7f441d:	lea    -0x5ad28c(%rip),%rsi        # 247198 <MVM_running_threads_context@@Base+0x207170>
  7f4424:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f4429:	mov    0x30(%rsp),%rax
  7f442e:	movzwl 0x2(%r12),%ecx
  7f4434:	mov    (%rax,%rcx,8),%rsi
  7f4438:	movzwl 0x4(%r12),%ecx
  7f443e:	mov    (%rax,%rcx,8),%edx
  7f4441:	mov    %r15,%rdi
  7f4444:	vzeroupper
  7f4447:	call   9d0120 <MVM_bigint_to_str@plt>
  7f444c:	jmp    7f52a4 <MVM_interp_run@@Base+0xb644>
  7f4451:	mov    0x30(%rsp),%rax
  7f4456:	movzwl 0x2(%r12),%ecx
  7f445c:	mov    (%rax,%rcx,8),%rsi
  7f4460:	movzwl 0x4(%r12),%ecx
  7f4466:	mov    (%rax,%rcx,8),%rdx
  7f446a:	movzwl 0x6(%r12),%ecx
  7f4470:	mov    (%rax,%rcx,8),%rcx
  7f4474:	movzwl 0x8(%r12),%edi
  7f447a:	mov    (%rax,%rdi,8),%r8
  7f447e:	movzwl 0xa(%r12),%edi
  7f4484:	mov    (%rax,%rdi,8),%r9
  7f4488:	mov    %r15,%rdi
  7f448b:	vzeroupper
  7f448e:	call   9d0150 <MVM_bigint_radix@plt>
  7f4493:	mov    0x30(%rsp),%rcx
  7f4498:	mov    0x28(%rsp),%rdx
  7f449d:	movzwl (%rdx),%edx
  7f44a0:	mov    %rax,(%rcx,%rdx,8)
  7f44a4:	mov    0x28(%rsp),%rax
  7f44a9:	lea    0xc(%rax),%rcx
  7f44ad:	add    $0xe,%rax
  7f44b1:	mov    %rax,%r12
  7f44b4:	movzwl (%rcx),%eax
  7f44b7:	mov    %r12,0x28(%rsp)
  7f44bc:	mov    %eax,%r13d
  7f44bf:	jmp    *0x0(%rbp,%r13,8)
  7f44c4:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f44d0:	mov    0x30(%rsp),%rax
  7f44d5:	movzwl 0x2(%r12),%ecx
  7f44db:	mov    (%rax,%rcx,8),%rsi
  7f44df:	movzwl 0x4(%r12),%ecx
  7f44e5:	mov    (%rax,%rcx,8),%rdx
  7f44e9:	mov    %r15,%rdi
  7f44ec:	vzeroupper
  7f44ef:	call   9d0160 <MVM_bigint_div_num@plt>
  7f44f4:	mov    0x30(%rsp),%rax
  7f44f9:	mov    0x28(%rsp),%rcx
  7f44fe:	movzwl (%rcx),%ecx
  7f4501:	vmovsd %xmm0,(%rax,%rcx,8)
  7f4506:	mov    0x28(%rsp),%rax
  7f450b:	lea    0x6(%rax),%rcx
  7f450f:	add    $0x8,%rax
  7f4513:	mov    %rax,%r12
  7f4516:	movzwl (%rcx),%eax
  7f4519:	mov    %r12,0x28(%rsp)
  7f451e:	mov    %eax,%r13d
  7f4521:	jmp    *0x0(%rbp,%r13,8)
  7f4526:	cs nopw 0x0(%rax,%rax,1)
  7f4530:	mov    0x30(%rsp),%rax
  7f4535:	movzwl (%r12),%ecx
  7f453a:	mov    (%rax,%rcx,8),%rsi
  7f453e:	movzwl 0x2(%r12),%ecx
  7f4544:	mov    (%rax,%rcx,8),%rdx
  7f4548:	mov    %r15,%rdi
  7f454b:	vzeroupper
  7f454e:	call   9d0170 <MVM_file_copy@plt>
  7f4553:	mov    0x28(%rsp),%rax
  7f4558:	lea    0x4(%rax),%rcx
  7f455c:	add    $0x6,%rax
  7f4560:	mov    %rax,%r12
  7f4563:	movzwl (%rcx),%eax
  7f4566:	mov    %r12,0x28(%rsp)
  7f456b:	mov    %eax,%r13d
  7f456e:	jmp    *0x0(%rbp,%r13,8)
  7f4573:	lea    -0x590a0e(%rip),%rsi        # 263b6c <MVM_running_threads_context@@Base+0x223b44>
  7f457a:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f457f:	nop
  7f4580:	mov    0x30(%rsp),%rax
  7f4585:	movzwl (%r12),%ecx
  7f458a:	mov    (%rax,%rcx,8),%rsi
  7f458e:	movzwl 0x2(%r12),%ecx
  7f4594:	mov    (%rax,%rcx,8),%rdx
  7f4598:	mov    %r15,%rdi
  7f459b:	vzeroupper
  7f459e:	call   9d0180 <MVM_file_rename@plt>
  7f45a3:	mov    0x28(%rsp),%rax
  7f45a8:	lea    0x4(%rax),%rcx
  7f45ac:	add    $0x6,%rax
  7f45b0:	mov    %rax,%r12
  7f45b3:	movzwl (%rcx),%eax
  7f45b6:	mov    %r12,0x28(%rsp)
  7f45bb:	mov    %eax,%r13d
  7f45be:	jmp    *0x0(%rbp,%r13,8)
  7f45c3:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f45d0:	mov    0x30(%rsp),%rax
  7f45d5:	movzwl (%r12),%ecx
  7f45da:	mov    (%rax,%rcx,8),%rsi
  7f45de:	mov    %r15,%rdi
  7f45e1:	vzeroupper
  7f45e4:	call   9d0d90 <MVM_string_utf8_c8_encode_C_string@plt>
  7f45e9:	mov    %rax,%r14
  7f45ec:	xor    %ecx,%ecx
  7f45ee:	lea    0xa0(%rsp),%rsi
  7f45f6:	mov    %rcx,%rdi
  7f45f9:	mov    %rax,%rdx
  7f45fc:	call   9ce180 <uv_fs_unlink@plt>
  7f4601:	test   %eax,%eax
  7f4603:	setns  %cl
  7f4606:	cmp    $0xfffffffe,%eax
  7f4609:	sete   %al
  7f460c:	mov    %r14,%rdi
  7f460f:	or     %cl,%al
  7f4611:	je     7f4638 <MVM_interp_run@@Base+0xa9d8>
  7f4613:	call   9cca80 <mi_free@plt>
  7f4618:	mov    0x28(%rsp),%rax
  7f461d:	lea    0x2(%rax),%rcx
  7f4621:	add    $0x4,%rax
  7f4625:	mov    %rax,%r12
  7f4628:	movzwl (%rcx),%eax
  7f462b:	mov    %r12,0x28(%rsp)
  7f4630:	mov    %eax,%r13d
  7f4633:	jmp    *0x0(%rbp,%r13,8)
  7f4638:	call   9cca80 <mi_free@plt>
  7f463d:	mov    0xf8(%rsp),%edi
  7f4644:	call   9cd3c0 <uv_strerror@plt>
  7f4649:	lea    -0x5a77e7(%rip),%rsi        # 24ce69 <MVM_running_threads_context@@Base+0x20ce41>
  7f4650:	jmp    7fa7ca <MVM_interp_run@@Base+0x10b6a>
  7f4655:	data16 cs nopw 0x0(%rax,%rax,1)
  7f4660:	mov    0x30(%rsp),%rax
  7f4665:	movzwl (%r12),%ecx
  7f466a:	mov    (%rax,%rcx,8),%rsi
  7f466e:	movzwl 0x2(%r12),%ecx
  7f4674:	mov    (%rax,%rcx,8),%ebp
  7f4677:	mov    %r15,%rdi
  7f467a:	vzeroupper
  7f467d:	call   9d0d90 <MVM_string_utf8_c8_encode_C_string@plt>
  7f4682:	mov    %rax,%r14
  7f4685:	xor    %ecx,%ecx
  7f4687:	mov    %ecx,%edi
  7f4689:	lea    0xa0(%rsp),%rsi
  7f4691:	mov    %rax,%rdx
  7f4694:	mov    %ebp,%ecx
  7f4696:	mov    %rdi,%r8
  7f4699:	call   9cdff0 <uv_fs_chmod@plt>
  7f469e:	mov    %r14,%rdi
  7f46a1:	test   %eax,%eax
  7f46a3:	js     7f46d1 <MVM_interp_run@@Base+0xaa71>
  7f46a5:	call   9cca80 <mi_free@plt>
  7f46aa:	mov    0x28(%rsp),%rax
  7f46af:	lea    0x4(%rax),%rcx
  7f46b3:	add    $0x6,%rax
  7f46b7:	mov    %rax,%r12
  7f46ba:	lea    0x1e00cf(%rip),%rbp        # 9d4790 <MVM_zig_repr_ops@@Base+0xc48>
  7f46c1:	movzwl (%rcx),%eax
  7f46c4:	mov    %r12,0x28(%rsp)
  7f46c9:	mov    %eax,%r13d
  7f46cc:	jmp    *0x0(%rbp,%r13,8)
  7f46d1:	call   9cca80 <mi_free@plt>
  7f46d6:	mov    0xf8(%rsp),%edi
  7f46dd:	call   9cd3c0 <uv_strerror@plt>
  7f46e2:	lea    -0x5a7b68(%rip),%rsi        # 24cb81 <MVM_running_threads_context@@Base+0x20cb59>
  7f46e9:	jmp    7fa7ca <MVM_interp_run@@Base+0x10b6a>
  7f46ee:	xchg   %ax,%ax
  7f46f0:	mov    0x30(%rsp),%rax
  7f46f5:	movzwl (%r12),%ecx
  7f46fa:	mov    (%rax,%rcx,8),%rsi
  7f46fe:	movzwl 0x2(%r12),%ecx
  7f4704:	mov    (%rax,%rcx,8),%ebp
  7f4707:	movzwl 0x4(%r12),%ecx
  7f470d:	mov    (%rax,%rcx,8),%r12d
  7f4711:	mov    %r15,%rdi
  7f4714:	vzeroupper
  7f4717:	call   9d0d90 <MVM_string_utf8_c8_encode_C_string@plt>
  7f471c:	mov    %rax,%r14
  7f471f:	xor    %ecx,%ecx
  7f4721:	mov    %ecx,%edi
  7f4723:	lea    0xa0(%rsp),%rsi
  7f472b:	mov    %rax,%rdx
  7f472e:	mov    %ebp,%ecx
  7f4730:	mov    %r12d,%r8d
  7f4733:	mov    %rdi,%r9
  7f4736:	call   9ce000 <uv_fs_chown@plt>
  7f473b:	mov    %r14,%rdi
  7f473e:	test   %eax,%eax
  7f4740:	js     7f476e <MVM_interp_run@@Base+0xab0e>
  7f4742:	call   9cca80 <mi_free@plt>
  7f4747:	mov    0x28(%rsp),%rax
  7f474c:	lea    0x6(%rax),%rcx
  7f4750:	add    $0x8,%rax
  7f4754:	mov    %rax,%r12
  7f4757:	lea    0x1e0032(%rip),%rbp        # 9d4790 <MVM_zig_repr_ops@@Base+0xc48>
  7f475e:	movzwl (%rcx),%eax
  7f4761:	mov    %r12,0x28(%rsp)
  7f4766:	mov    %eax,%r13d
  7f4769:	jmp    *0x0(%rbp,%r13,8)
  7f476e:	call   9cca80 <mi_free@plt>
  7f4773:	mov    0xf8(%rsp),%edi
  7f477a:	call   9cd3c0 <uv_strerror@plt>
  7f477f:	lea    -0x5a7bdf(%rip),%rsi        # 24cba7 <MVM_running_threads_context@@Base+0x20cb7f>
  7f4786:	jmp    7fa7ca <MVM_interp_run@@Base+0x10b6a>
  7f478b:	nopl   0x0(%rax,%rax,1)
  7f4790:	mov    0x30(%rsp),%rax
  7f4795:	movzwl 0x2(%r12),%ecx
  7f479b:	mov    (%rax,%rcx,8),%rsi
  7f479f:	mov    %r15,%rdi
  7f47a2:	vzeroupper
  7f47a5:	call   9d0d90 <MVM_string_utf8_c8_encode_C_string@plt>
  7f47aa:	mov    %rax,%r14
  7f47ad:	xor    %eax,%eax
  7f47af:	mov    %eax,%ecx
  7f47b1:	lea    0xa0(%rsp),%rsi
  7f47b9:	mov    %rcx,%rdi
  7f47bc:	mov    %r14,%rdx
  7f47bf:	call   9cdba0 <uv_fs_stat@plt>
  7f47c4:	xor    %ecx,%ecx
  7f47c6:	test   %eax,%eax
  7f47c8:	setns  %al
  7f47cb:	mov    %al,%cl
  7f47cd:	mov    %ecx,%ebx
  7f47cf:	mov    %r14,%rdi
  7f47d2:	call   9cca80 <mi_free@plt>
  7f47d7:	mov    0x30(%rsp),%rax
  7f47dc:	mov    0x28(%rsp),%rcx
  7f47e1:	movzwl (%rcx),%ecx
  7f47e4:	mov    %rbx,(%rax,%rcx,8)
  7f47e8:	mov    0x28(%rsp),%rax
  7f47ed:	lea    0x4(%rax),%rcx
  7f47f1:	add    $0x6,%rax
  7f47f5:	mov    %rax,%r12
  7f47f8:	movzwl (%rcx),%eax
  7f47fb:	mov    %r12,0x28(%rsp)
  7f4800:	mov    %eax,%r13d
  7f4803:	jmp    *0x0(%rbp,%r13,8)
  7f4808:	nopl   0x0(%rax,%rax,1)
  7f4810:	mov    0x30(%rsp),%rax
  7f4815:	movzwl (%r12),%ecx
  7f481a:	mov    (%rax,%rcx,8),%rsi
  7f481e:	movzwl 0x2(%r12),%ecx
  7f4824:	mov    (%rax,%rcx,8),%rdx
  7f4828:	mov    %r15,%rdi
  7f482b:	vzeroupper
  7f482e:	call   9d0190 <MVM_dir_mkdir@plt>
  7f4833:	mov    0x28(%rsp),%rax
  7f4838:	lea    0x4(%rax),%rcx
  7f483c:	add    $0x6,%rax
  7f4840:	mov    %rax,%r12
  7f4843:	movzwl (%rcx),%eax
  7f4846:	mov    %r12,0x28(%rsp)
  7f484b:	mov    %eax,%r13d
  7f484e:	jmp    *0x0(%rbp,%r13,8)
  7f4853:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f4860:	mov    0x30(%rsp),%rax
  7f4865:	movzwl (%r12),%ecx
  7f486a:	mov    (%rax,%rcx,8),%rsi
  7f486e:	mov    %r15,%rdi
  7f4871:	vzeroupper
  7f4874:	call   9d01a0 <MVM_dir_rmdir@plt>
  7f4879:	mov    0x28(%rsp),%rax
  7f487e:	lea    0x2(%rax),%rcx
  7f4882:	add    $0x4,%rax
  7f4886:	mov    %rax,%r12
  7f4889:	movzwl (%rcx),%eax
  7f488c:	mov    %r12,0x28(%rsp)
  7f4891:	mov    %eax,%r13d
  7f4894:	jmp    *0x0(%rbp,%r13,8)
  7f4899:	mov    0x30(%rsp),%rax
  7f489e:	movzwl 0x2(%r12),%ecx
  7f48a4:	mov    (%rax,%rcx,8),%rsi
  7f48a8:	mov    %r15,%rdi
  7f48ab:	vzeroupper
  7f48ae:	call   9d01b0 <MVM_dir_open@plt>
  7f48b3:	jmp    7f6e8f <MVM_interp_run@@Base+0xd22f>
  7f48b8:	mov    0x30(%rsp),%rax
  7f48bd:	movzwl 0x2(%r12),%ecx
  7f48c3:	mov    (%rax,%rcx,8),%rsi
  7f48c7:	mov    %r15,%rdi
  7f48ca:	vzeroupper
  7f48cd:	call   9d01c0 <MVM_dir_read@plt>
  7f48d2:	jmp    7f6e8f <MVM_interp_run@@Base+0xd22f>
  7f48d7:	nopw   0x0(%rax,%rax,1)
  7f48e0:	mov    0x30(%rsp),%rax
  7f48e5:	movzwl (%r12),%ecx
  7f48ea:	mov    (%rax,%rcx,8),%rsi
  7f48ee:	mov    %r15,%rdi
  7f48f1:	vzeroupper
  7f48f4:	call   9d01d0 <MVM_dir_close@plt>
  7f48f9:	mov    0x28(%rsp),%rax
  7f48fe:	lea    0x2(%rax),%rcx
  7f4902:	add    $0x4,%rax
  7f4906:	mov    %rax,%r12
  7f4909:	movzwl (%rcx),%eax
  7f490c:	mov    %r12,0x28(%rsp)
  7f4911:	mov    %eax,%r13d
  7f4914:	jmp    *0x0(%rbp,%r13,8)
  7f4919:	mov    0x30(%rsp),%rax
  7f491e:	movzwl 0x2(%r12),%ecx
  7f4924:	mov    (%rax,%rcx,8),%rsi
  7f4928:	movzwl 0x4(%r12),%ecx
  7f492e:	mov    (%rax,%rcx,8),%rdx
  7f4932:	mov    %r15,%rdi
  7f4935:	vzeroupper
  7f4938:	call   9d01e0 <MVM_file_open_fh@plt>
  7f493d:	jmp    7f52a4 <MVM_interp_run@@Base+0xb644>
  7f4942:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f4950:	mov    0x30(%rsp),%rax
  7f4955:	movzwl (%r12),%ecx
  7f495a:	mov    (%rax,%rcx,8),%rsi
  7f495e:	mov    %r15,%rdi
  7f4961:	vzeroupper
  7f4964:	call   9d01f0 <MVM_io_close@plt>
  7f4969:	mov    0x28(%rsp),%rax
  7f496e:	lea    0x2(%rax),%rcx
  7f4972:	add    $0x4,%rax
  7f4976:	mov    %rax,%r12
  7f4979:	movzwl (%rcx),%eax
  7f497c:	mov    %r12,0x28(%rsp)
  7f4981:	mov    %eax,%r13d
  7f4984:	jmp    *0x0(%rbp,%r13,8)
  7f4989:	nopl   0x0(%rax)
  7f4990:	mov    0x30(%rsp),%rax
  7f4995:	movzwl (%r12),%ecx
  7f499a:	mov    (%rax,%rcx,8),%rsi
  7f499e:	movzwl 0x2(%r12),%ecx
  7f49a4:	mov    (%rax,%rcx,8),%rdx
  7f49a8:	movzwl 0x4(%r12),%ecx
  7f49ae:	mov    (%rax,%rcx,8),%rcx
  7f49b2:	mov    %r15,%rdi
  7f49b5:	vzeroupper
  7f49b8:	call   9d0200 <MVM_io_seek@plt>
  7f49bd:	mov    0x28(%rsp),%rax
  7f49c2:	lea    0x6(%rax),%rcx
  7f49c6:	add    $0x8,%rax
  7f49ca:	mov    %rax,%r12
  7f49cd:	movzwl (%rcx),%eax
  7f49d0:	mov    %r12,0x28(%rsp)
  7f49d5:	mov    %eax,%r13d
  7f49d8:	jmp    *0x0(%rbp,%r13,8)
  7f49dd:	mov    0x30(%rsp),%rax
  7f49e2:	movzwl 0x2(%r12),%ecx
  7f49e8:	mov    (%rax,%rcx,8),%rsi
  7f49ec:	movzwl 0x4(%r12),%ecx
  7f49f2:	mov    (%rax,%rcx,8),%rdx
  7f49f6:	mov    %r15,%rdi
  7f49f9:	vzeroupper
  7f49fc:	call   9d0210 <MVM_io_lock@plt>
  7f4a01:	jmp    7f52a4 <MVM_interp_run@@Base+0xb644>
  7f4a06:	cs nopw 0x0(%rax,%rax,1)
  7f4a10:	mov    0x30(%rsp),%rax
  7f4a15:	movzwl (%r12),%ecx
  7f4a1a:	mov    (%rax,%rcx,8),%rsi
  7f4a1e:	mov    %r15,%rdi
  7f4a21:	vzeroupper
  7f4a24:	call   9d0220 <MVM_io_unlock@plt>
  7f4a29:	mov    0x28(%rsp),%rax
  7f4a2e:	lea    0x2(%rax),%rcx
  7f4a32:	add    $0x4,%rax
  7f4a36:	mov    %rax,%r12
  7f4a39:	movzwl (%rcx),%eax
  7f4a3c:	mov    %r12,0x28(%rsp)
  7f4a41:	mov    %eax,%r13d
  7f4a44:	jmp    *0x0(%rbp,%r13,8)
  7f4a49:	nopl   0x0(%rax)
  7f4a50:	mov    0x30(%rsp),%rax
  7f4a55:	movzwl (%r12),%ecx
  7f4a5a:	mov    (%rax,%rcx,8),%rsi
  7f4a5e:	mov    %r15,%rdi
  7f4a61:	mov    $0x1,%edx
  7f4a66:	vzeroupper
  7f4a69:	call   9d0230 <MVM_io_flush@plt>
  7f4a6e:	mov    0x28(%rsp),%rax
  7f4a73:	lea    0x2(%rax),%rcx
  7f4a77:	add    $0x4,%rax
  7f4a7b:	mov    %rax,%r12
  7f4a7e:	movzwl (%rcx),%eax
  7f4a81:	mov    %r12,0x28(%rsp)
  7f4a86:	mov    %eax,%r13d
  7f4a89:	jmp    *0x0(%rbp,%r13,8)
  7f4a8e:	xchg   %ax,%ax
  7f4a90:	mov    0x30(%rsp),%rax
  7f4a95:	movzwl (%r12),%ecx
  7f4a9a:	mov    (%rax,%rcx,8),%rsi
  7f4a9e:	movzwl 0x2(%r12),%ecx
  7f4aa4:	mov    (%rax,%rcx,8),%rdx
  7f4aa8:	mov    %r15,%rdi
  7f4aab:	vzeroupper
  7f4aae:	call   9d0240 <MVM_io_truncate@plt>
  7f4ab3:	mov    0x28(%rsp),%rax
  7f4ab8:	lea    0x4(%rax),%rcx
  7f4abc:	add    $0x6,%rax
  7f4ac0:	mov    %rax,%r12
  7f4ac3:	movzwl (%rcx),%eax
  7f4ac6:	mov    %r12,0x28(%rsp)
  7f4acb:	mov    %eax,%r13d
  7f4ace:	jmp    *0x0(%rbp,%r13,8)
  7f4ad3:	mov    0x30(%rsp),%rax
  7f4ad8:	movzwl 0x2(%r12),%ecx
  7f4ade:	mov    (%rax,%rcx,8),%rsi
  7f4ae2:	mov    %r15,%rdi
  7f4ae5:	vzeroupper
  7f4ae8:	call   9d0250 <MVM_io_eof@plt>
  7f4aed:	jmp    7f6e8f <MVM_interp_run@@Base+0xd22f>
  7f4af2:	mov    0x10(%r15),%rcx
  7f4af6:	mov    0x498(%rcx),%rax
  7f4afd:	test   %rax,%rax
  7f4b00:	je     7f4b0f <MVM_interp_run@@Base+0xaeaf>
  7f4b02:	cmp    0x708(%rcx),%rax
  7f4b09:	jne    7f63f5 <MVM_interp_run@@Base+0xc795>
  7f4b0f:	lea    -0x591390(%rip),%rsi        # 263786 <MVM_running_threads_context@@Base+0x22375e>
  7f4b16:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f4b1b:	mov    0x10(%r15),%rcx
  7f4b1f:	mov    0x4a0(%rcx),%rax
  7f4b26:	test   %rax,%rax
  7f4b29:	je     7f4b38 <MVM_interp_run@@Base+0xaed8>
  7f4b2b:	cmp    0x708(%rcx),%rax
  7f4b32:	jne    7f63f5 <MVM_interp_run@@Base+0xc795>
  7f4b38:	lea    -0x591409(%rip),%rsi        # 263736 <MVM_running_threads_context@@Base+0x22370e>
  7f4b3f:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f4b44:	mov    0x10(%r15),%rcx
  7f4b48:	mov    0x4a8(%rcx),%rax
  7f4b4f:	test   %rax,%rax
  7f4b52:	je     7f4b61 <MVM_interp_run@@Base+0xaf01>
  7f4b54:	cmp    0x708(%rcx),%rax
  7f4b5b:	jne    7f63f5 <MVM_interp_run@@Base+0xc795>
  7f4b61:	lea    -0x59140a(%rip),%rsi        # 26375e <MVM_running_threads_context@@Base+0x223736>
  7f4b68:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f4b6d:	nopl   (%rax)
  7f4b70:	mov    0x30(%rsp),%rax
  7f4b75:	movzwl (%r12),%ecx
  7f4b7a:	mov    (%rax,%rcx,8),%rsi
  7f4b7e:	movzwl 0x2(%r12),%ecx
  7f4b84:	mov    (%rax,%rcx,8),%rdx
  7f4b88:	movzwl 0x4(%r12),%ecx
  7f4b8e:	mov    (%rax,%rcx,8),%rcx
  7f4b92:	movzwl 0x6(%r12),%edi
  7f4b98:	movzwl (%rax,%rdi,8),%r8d
  7f4b9d:	mov    %r15,%rdi
  7f4ba0:	vzeroupper
  7f4ba3:	call   9d0260 <MVM_io_connect@plt>
  7f4ba8:	mov    0x28(%rsp),%rax
  7f4bad:	lea    0x8(%rax),%rcx
  7f4bb1:	add    $0xa,%rax
  7f4bb5:	mov    %rax,%r12
  7f4bb8:	movzwl (%rcx),%eax
  7f4bbb:	mov    %r12,0x28(%rsp)
  7f4bc0:	mov    %eax,%r13d
  7f4bc3:	jmp    *0x0(%rbp,%r13,8)
  7f4bc8:	mov    %r15,%rdi
  7f4bcb:	vzeroupper
  7f4bce:	call   9d0270 <MVM_io_socket_create@plt>
  7f4bd3:	jmp    7f6e8f <MVM_interp_run@@Base+0xd22f>
  7f4bd8:	nopl   0x0(%rax,%rax,1)
  7f4be0:	mov    0x30(%rsp),%rax
  7f4be5:	movzwl (%r12),%ecx
  7f4bea:	mov    (%rax,%rcx,8),%rsi
  7f4bee:	movzwl 0x2(%r12),%ecx
  7f4bf4:	mov    (%rax,%rcx,8),%rdx
  7f4bf8:	movzwl 0x4(%r12),%ecx
  7f4bfe:	mov    (%rax,%rcx,8),%rcx
  7f4c02:	movzwl 0x6(%r12),%edi
  7f4c08:	movzwl (%rax,%rdi,8),%r8d
  7f4c0d:	movzwl 0x8(%r12),%edi
  7f4c13:	mov    (%rax,%rdi,8),%r9d
  7f4c17:	mov    %r15,%rdi
  7f4c1a:	vzeroupper
  7f4c1d:	call   9d0280 <MVM_io_bind@plt>
  7f4c22:	mov    0x28(%rsp),%rax
  7f4c27:	lea    0xa(%rax),%rcx
  7f4c2b:	add    $0xc,%rax
  7f4c2f:	mov    %rax,%r12
  7f4c32:	movzwl (%rcx),%eax
  7f4c35:	mov    %r12,0x28(%rsp)
  7f4c3a:	mov    %eax,%r13d
  7f4c3d:	jmp    *0x0(%rbp,%r13,8)
  7f4c42:	mov    0x30(%rsp),%rax
  7f4c47:	movzwl 0x2(%r12),%ecx
  7f4c4d:	mov    (%rax,%rcx,8),%rsi
  7f4c51:	mov    %r15,%rdi
  7f4c54:	vzeroupper
  7f4c57:	call   9d0290 <MVM_io_accept@plt>
  7f4c5c:	jmp    7f6e8f <MVM_interp_run@@Base+0xd22f>
  7f4c61:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f4c70:	mov    0x30(%rsp),%rax
  7f4c75:	movzwl (%r12),%ecx
  7f4c7a:	mov    (%rax,%rcx,8),%rsi
  7f4c7e:	test   %rsi,%rsi
  7f4c81:	je     7f4d13 <MVM_interp_run@@Base+0xb0b3>
  7f4c87:	testb  $0x1,0xc(%rsi)
  7f4c8b:	jne    7f4d00 <MVM_interp_run@@Base+0xb0a0>
  7f4c8d:	mov    %rsp,%rax
  7f4c90:	movl   $0x0,(%rax)
  7f4c96:	xor    %eax,%eax
  7f4c98:	mov    %eax,%ecx
  7f4c9a:	lea    0xa0(%rsp),%rdx
  7f4ca2:	mov    $0xffffffffffffffff,%r8
  7f4ca9:	mov    %r15,%rdi
  7f4cac:	mov    %rcx,%r9
  7f4caf:	vzeroupper
  7f4cb2:	call   9d1c40 <MVM_string_utf8_encode_substr@plt>
  7f4cb7:	mov    %rax,%r14
  7f4cba:	mov    0x10(%r15),%rax
  7f4cbe:	mov    0x4a0(%rax),%rsi
  7f4cc5:	mov    0xa0(%rsp),%rcx
  7f4ccd:	mov    %r15,%rdi
  7f4cd0:	mov    %r14,%rdx
  7f4cd3:	call   9d10b0 <MVM_io_write_bytes_c@plt>
  7f4cd8:	mov    %r14,%rdi
  7f4cdb:	call   9cca80 <mi_free@plt>
  7f4ce0:	mov    0x28(%rsp),%rax
  7f4ce5:	lea    0x2(%rax),%rcx
  7f4ce9:	add    $0x4,%rax
  7f4ced:	mov    %rax,%r12
  7f4cf0:	movzwl (%rcx),%eax
  7f4cf3:	mov    %r12,0x28(%rsp)
  7f4cf8:	mov    %eax,%r13d
  7f4cfb:	jmp    *0x0(%rbp,%r13,8)
  7f4d00:	lea    -0x5a9439(%rip),%rsi        # 24b8ce <MVM_running_threads_context@@Base+0x20b8a6>
  7f4d07:	lea    -0x5b18fc(%rip),%rdx        # 243412 <MVM_running_threads_context@@Base+0x2033ea>
  7f4d0e:	jmp    7ea1a5 <MVM_interp_run@@Base+0x545>
  7f4d13:	lea    -0x5a944c(%rip),%rsi        # 24b8ce <MVM_running_threads_context@@Base+0x20b8a6>
  7f4d1a:	lea    -0x5b190f(%rip),%rdx        # 243412 <MVM_running_threads_context@@Base+0x2033ea>
  7f4d21:	lea    -0x59eb5c(%rip),%rcx        # 2561cc <MVM_running_threads_context@@Base+0x2161a4>
  7f4d28:	jmp    7ea1ac <MVM_interp_run@@Base+0x54c>
  7f4d2d:	nopl   (%rax)
  7f4d30:	mov    0x30(%rsp),%rax
  7f4d35:	movzwl (%r12),%ecx
  7f4d3a:	mov    (%rax,%rcx,8),%rsi
  7f4d3e:	mov    %r15,%rdi
  7f4d41:	vzeroupper
  7f4d44:	call   9d02a0 <MVM_string_say@plt>
  7f4d49:	mov    0x28(%rsp),%rax
  7f4d4e:	lea    0x2(%rax),%rcx
  7f4d52:	add    $0x4,%rax
  7f4d56:	mov    %rax,%r12
  7f4d59:	movzwl (%rcx),%eax
  7f4d5c:	mov    %r12,0x28(%rsp)
  7f4d61:	mov    %eax,%r13d
  7f4d64:	jmp    *0x0(%rbp,%r13,8)
  7f4d69:	mov    0x30(%rsp),%rax
  7f4d6e:	movzwl 0x2(%r12),%ecx
  7f4d74:	mov    (%rax,%rcx,8),%rsi
  7f4d78:	mov    %r15,%rdi
  7f4d7b:	vzeroupper
  7f4d7e:	call   9d02b0 <MVM_io_tell@plt>
  7f4d83:	jmp    7f6e8f <MVM_interp_run@@Base+0xd22f>
  7f4d88:	mov    0x30(%rsp),%rax
  7f4d8d:	movzwl 0x2(%r12),%ecx
  7f4d93:	mov    (%rax,%rcx,8),%rsi
  7f4d97:	movzwl 0x4(%r12),%ecx
  7f4d9d:	mov    (%rax,%rcx,8),%rdx
  7f4da1:	mov    %r15,%rdi
  7f4da4:	xor    %ecx,%ecx
  7f4da6:	vzeroupper
  7f4da9:	call   9d02c0 <MVM_file_stat@plt>
  7f4dae:	jmp    7f52a4 <MVM_interp_run@@Base+0xb644>
  7f4db3:	lea    -0x59fa9a(%rip),%rsi        # 255320 <MVM_running_threads_context@@Base+0x2152f8>
  7f4dba:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f4dbf:	nop
  7f4dc0:	mov    0x30(%rsp),%rax
  7f4dc5:	movzwl (%r12),%ecx
  7f4dca:	mov    (%rax,%rcx,8),%rsi
  7f4dce:	mov    %r15,%rdi
  7f4dd1:	vzeroupper
  7f4dd4:	call   9d0d90 <MVM_string_utf8_c8_encode_C_string@plt>
  7f4dd9:	mov    %rax,%r14
  7f4ddc:	mov    %rax,%rdi
  7f4ddf:	call   9cd8e0 <uv_chdir@plt>
  7f4de4:	mov    %eax,%ebp
  7f4de6:	mov    %r14,%rdi
  7f4de9:	call   9cca80 <mi_free@plt>
  7f4dee:	test   %ebp,%ebp
  7f4df0:	jne    7f4e19 <MVM_interp_run@@Base+0xb1b9>
  7f4df2:	mov    0x28(%rsp),%rax
  7f4df7:	lea    0x2(%rax),%rcx
  7f4dfb:	add    $0x4,%rax
  7f4dff:	mov    %rax,%r12
  7f4e02:	lea    0x1df987(%rip),%rbp        # 9d4790 <MVM_zig_repr_ops@@Base+0xc48>
  7f4e09:	movzwl (%rcx),%eax
  7f4e0c:	mov    %r12,0x28(%rsp)
  7f4e11:	mov    %eax,%r13d
  7f4e14:	jmp    *0x0(%rbp,%r13,8)
  7f4e19:	call   83de40 <MVM_dir_mkdir@@Base+0x110>
  7f4e1e:	mov    %rax,%r14
  7f4e21:	mov    $0x400,%edx
  7f4e26:	mov    %ebp,%edi
  7f4e28:	mov    %rax,%rsi
  7f4e2b:	call   9cd3b0 <uv_strerror_r@plt>
  7f4e30:	mov    %r14,0xa0(%rsp)
  7f4e38:	movq   $0x0,0xa8(%rsp)
  7f4e44:	lea    -0x5a7e34(%rip),%rdx        # 24d017 <MVM_running_threads_context@@Base+0x20cfef>
  7f4e4b:	xor    %eax,%eax
  7f4e4d:	lea    0xa0(%rsp),%rsi
  7f4e55:	mov    %r15,%rdi
  7f4e58:	mov    %r14,%rcx
  7f4e5b:	call   9cd290 <MVM_exception_throw_adhoc_free@plt>
  7f4e60:	mov    0x30(%rsp),%rax
  7f4e65:	movzwl (%r12),%ecx
  7f4e6a:	mov    (%rax,%rcx,8),%rsi
  7f4e6e:	mov    %r15,%rdi
  7f4e71:	vzeroupper
  7f4e74:	call   9d02d0 <MVM_proc_seed@plt>
  7f4e79:	lea    0x2(%r12),%rax
  7f4e7e:	add    $0x4,%r12
  7f4e82:	movzwl (%rax),%eax
  7f4e85:	mov    %r12,0x28(%rsp)
  7f4e8a:	mov    %eax,%r13d
  7f4e8d:	jmp    *0x0(%rbp,%r13,8)
  7f4e92:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f4ea0:	mov    0x260(%r15),%rax
  7f4ea7:	mov    0x268(%r15),%rcx
  7f4eae:	rorx   $0x39,%rcx,%rdx
  7f4eb4:	sub    %rdx,%rax
  7f4eb7:	mov    0x270(%r15),%rdx
  7f4ebe:	rorx   $0x33,%rdx,%rsi
  7f4ec4:	xor    %rcx,%rsi
  7f4ec7:	mov    %rsi,0x260(%r15)
  7f4ece:	mov    0x278(%r15),%rcx
  7f4ed5:	rorx   $0x1b,%rcx,%rdi
  7f4edb:	add    %rdx,%rdi
  7f4ede:	mov    %rdi,0x268(%r15)
  7f4ee5:	add    %rax,%rcx
  7f4ee8:	mov    %rcx,0x270(%r15)
  7f4eef:	add    %rax,%rsi
  7f4ef2:	mov    %rsi,0x278(%r15)
  7f4ef9:	mov    0x30(%rsp),%rax
  7f4efe:	movzwl (%r12),%ecx
  7f4f03:	mov    %rsi,(%rax,%rcx,8)
  7f4f07:	mov    0x28(%rsp),%rax
  7f4f0c:	lea    0x2(%rax),%rcx
  7f4f10:	add    $0x4,%rax
  7f4f14:	mov    %rax,%r12
  7f4f17:	movzwl (%rcx),%eax
  7f4f1a:	mov    %r12,0x28(%rsp)
  7f4f1f:	mov    %eax,%r13d
  7f4f22:	jmp    *0x0(%rbp,%r13,8)
  7f4f27:	nopw   0x0(%rax,%rax,1)
  7f4f30:	mov    0x260(%r15),%rax
  7f4f37:	mov    0x268(%r15),%rcx
  7f4f3e:	rorx   $0x39,%rcx,%rdx
  7f4f44:	sub    %rdx,%rax
  7f4f47:	mov    0x270(%r15),%rdx
  7f4f4e:	rorx   $0x33,%rdx,%rsi
  7f4f54:	xor    %rcx,%rsi
  7f4f57:	mov    %rsi,0x260(%r15)
  7f4f5e:	mov    0x278(%r15),%rcx
  7f4f65:	rorx   $0x1b,%rcx,%rdi
  7f4f6b:	add    %rdx,%rdi
  7f4f6e:	mov    %rdi,0x268(%r15)
  7f4f75:	add    %rax,%rcx
  7f4f78:	mov    %rcx,0x270(%r15)
  7f4f7f:	add    %rax,%rsi
  7f4f82:	mov    %rsi,%rax
  7f4f85:	shr    $0xb,%rax
  7f4f89:	vxorps %xmm15,%xmm15,%xmm15
  7f4f8e:	vcvtsi2sd %rax,%xmm15,%xmm0
  7f4f93:	mov    %rsi,0x278(%r15)
  7f4f9a:	vmulsd -0x41eac2(%rip),%xmm0,%xmm0        # 3d64e0 <MVM_running_threads_context@@Base+0x3964b8>
  7f4fa2:	mov    0x30(%rsp),%rax
  7f4fa7:	movzwl (%r12),%ecx
  7f4fac:	vmovsd %xmm0,(%rax,%rcx,8)
  7f4fb1:	mov    0x28(%rsp),%rax
  7f4fb6:	lea    0x2(%rax),%rcx
  7f4fba:	add    $0x4,%rax
  7f4fbe:	mov    %rax,%r12
  7f4fc1:	movzwl (%rcx),%eax
  7f4fc4:	mov    %r12,0x28(%rsp)
  7f4fc9:	mov    %eax,%r13d
  7f4fcc:	jmp    *0x0(%rbp,%r13,8)
  7f4fd1:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f4fe0:	mov    0x30(%rsp),%rax
  7f4fe5:	movzwl (%r12),%ecx
  7f4fea:	vmovsd (%rax,%rcx,8),%xmm0
  7f4fef:	vmovsd %xmm0,0x388(%rsp)
  7f4ff8:	xor    %eax,%eax
  7f4ffa:	mov    $0x2,%ecx
  7f4fff:	lock cmpxchg %rcx,0x40(%r15)
  7f5005:	je     7f504a <MVM_interp_run@@Base+0xb3ea>
  7f5007:	nopw   0x0(%rax,%rax,1)
  7f5010:	mov    $0xe,%ecx
  7f5015:	mov    $0x5,%eax
  7f501a:	lock cmpxchg %rcx,0x40(%r15)
  7f5020:	je     7f504a <MVM_interp_run@@Base+0xb3ea>
  7f5022:	mov    0x40(%r15),%rax
  7f5026:	cmp    $0x1,%rax
  7f502a:	jne    7f65f8 <MVM_interp_run@@Base+0xc998>
  7f5030:	mov    %r15,%rdi
  7f5033:	vzeroupper
  7f5036:	call   7ab4b0 <MVMP6str_get_str@@Base+0xf00>
  7f503b:	xor    %eax,%eax
  7f503d:	mov    $0x2,%ecx
  7f5042:	lock cmpxchg %rcx,0x40(%r15)
  7f5048:	jne    7f5010 <MVM_interp_run@@Base+0xb3b0>
  7f504a:	vmovsd 0x388(%rsp),%xmm0
  7f5053:	vzeroupper
  7f5056:	call   9cc970 <MVM_platform_sleep@plt>
  7f505b:	mov    %r15,%rdi
  7f505e:	call   7b0fc0 <MVM_ptr_hash_fetch_and_delete@@Base+0x3030>
  7f5063:	mov    0x28(%rsp),%rax
  7f5068:	lea    0x2(%rax),%rcx
  7f506c:	add    $0x4,%rax
  7f5070:	mov    %rax,%r12
  7f5073:	movzwl (%rcx),%eax
  7f5076:	mov    %r12,0x28(%rsp)
  7f507b:	mov    %eax,%r13d
  7f507e:	jmp    *0x0(%rbp,%r13,8)
  7f5083:	mov    0x30(%rsp),%rax
  7f5088:	movzwl 0x2(%r12),%ecx
  7f508e:	mov    (%rax,%rcx,8),%rsi
  7f5092:	movzwl 0x4(%r12),%ecx
  7f5098:	mov    (%rax,%rcx,8),%rdx
  7f509c:	mov    %r15,%rdi
  7f509f:	vzeroupper
  7f50a2:	call   9d02e0 <MVM_thread_new@plt>
  7f50a7:	jmp    7f52a4 <MVM_interp_run@@Base+0xb644>
  7f50ac:	nopl   0x0(%rax)
  7f50b0:	mov    0x30(%rsp),%rax
  7f50b5:	movzwl (%r12),%ecx
  7f50ba:	mov    (%rax,%rcx,8),%rsi
  7f50be:	mov    %r15,%rdi
  7f50c1:	vzeroupper
  7f50c4:	call   9d02f0 <MVM_thread_join@plt>
  7f50c9:	mov    0x28(%rsp),%rax
  7f50ce:	lea    0x2(%rax),%rcx
  7f50d2:	add    $0x4,%rax
  7f50d6:	mov    %rax,%r12
  7f50d9:	movzwl (%rcx),%eax
  7f50dc:	mov    %r12,0x28(%rsp)
  7f50e1:	mov    %eax,%r13d
  7f50e4:	jmp    *0x0(%rbp,%r13,8)
  7f50e9:	mov    0x30(%rsp),%rax
  7f50ee:	movzwl (%r12),%ecx
  7f50f3:	mov    (%rax,%rcx,8),%rbx
  7f50f7:	mov    0x10(%r15),%rdi
  7f50fb:	cmpl   $0x0,0x248(%rdi)
  7f5102:	jne    7f5118 <MVM_interp_run@@Base+0xb4b8>
  7f5104:	mov    0x40(%rsp),%rdi
  7f5109:	vzeroupper
  7f510c:	call   9d0310 <MVM_io_flush_standard_handles@plt>
  7f5111:	mov    %ebx,%edi
  7f5113:	call   9cfad0 <exit@plt>
  7f5118:	vzeroupper
  7f511b:	call   9d0300 <MVM_vm_destroy_instance@plt>
  7f5120:	mov    %ebx,%edi
  7f5122:	call   9cfad0 <exit@plt>
  7f5127:	mov    %r15,%rdi
  7f512a:	vzeroupper
  7f512d:	call   9d0330 <MVM_proc_clargs@plt>
  7f5132:	jmp    7f5a39 <MVM_interp_run@@Base+0xbdd9>
  7f5137:	mov    %r15,%rdi
  7f513a:	vzeroupper
  7f513d:	call   9d0340 <MVM_proc_getenvhash@plt>
  7f5142:	jmp    7f5a39 <MVM_interp_run@@Base+0xbdd9>
  7f5147:	nopw   0x0(%rax,%rax,1)
  7f5150:	mov    0x30(%rsp),%rax
  7f5155:	movzwl (%r12),%ecx
  7f515a:	mov    (%rax,%rcx,8),%rsi
  7f515e:	movzwl 0x2(%r12),%ecx
  7f5164:	mov    (%rax,%rcx,8),%rdx
  7f5168:	mov    %r15,%rdi
  7f516b:	vzeroupper
  7f516e:	call   9d0350 <MVM_dll_load@plt>
  7f5173:	mov    0x28(%rsp),%rax
  7f5178:	lea    0x4(%rax),%rcx
  7f517c:	add    $0x6,%rax
  7f5180:	mov    %rax,%r12
  7f5183:	movzwl (%rcx),%eax
  7f5186:	mov    %r12,0x28(%rsp)
  7f518b:	mov    %eax,%r13d
  7f518e:	jmp    *0x0(%rbp,%r13,8)
  7f5193:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f51a0:	mov    0x30(%rsp),%rax
  7f51a5:	movzwl (%r12),%ecx
  7f51aa:	mov    (%rax,%rcx,8),%rsi
  7f51ae:	mov    %r15,%rdi
  7f51b1:	vzeroupper
  7f51b4:	call   9d0360 <MVM_dll_free@plt>
  7f51b9:	mov    0x28(%rsp),%rax
  7f51be:	lea    0x2(%rax),%rcx
  7f51c2:	add    $0x4,%rax
  7f51c6:	mov    %rax,%r12
  7f51c9:	movzwl (%rcx),%eax
  7f51cc:	mov    %r12,0x28(%rsp)
  7f51d1:	mov    %eax,%r13d
  7f51d4:	jmp    *0x0(%rbp,%r13,8)
  7f51d9:	mov    0x30(%rsp),%rax
  7f51de:	movzwl 0x2(%r12),%ecx
  7f51e4:	mov    (%rax,%rcx,8),%rsi
  7f51e8:	movzwl 0x4(%r12),%ecx
  7f51ee:	mov    (%rax,%rcx,8),%rdx
  7f51f2:	mov    %r15,%rdi
  7f51f5:	vzeroupper
  7f51f8:	call   9d0370 <MVM_dll_find_symbol@plt>
  7f51fd:	test   %rax,%rax
  7f5200:	je     7f5213 <MVM_interp_run@@Base+0xb5b3>
  7f5202:	mov    0x10(%r15),%rcx
  7f5206:	cmp    0x708(%rcx),%rax
  7f520d:	jne    7f52a4 <MVM_interp_run@@Base+0xb644>
  7f5213:	mov    0x30(%rsp),%rax
  7f5218:	mov    0x28(%rsp),%rcx
  7f521d:	movzwl 0x2(%rcx),%ecx
  7f5221:	mov    (%rax,%rcx,8),%rsi
  7f5225:	mov    %r15,%rdi
  7f5228:	call   9cd280 <MVM_string_utf8_encode_C_string@plt>
  7f522d:	mov    %rax,%r14
  7f5230:	mov    0x30(%rsp),%rax
  7f5235:	mov    0x28(%rsp),%rcx
  7f523a:	movzwl 0x4(%rcx),%ecx
  7f523e:	mov    (%rax,%rcx,8),%rsi
  7f5242:	mov    %r15,%rdi
  7f5245:	call   9cd280 <MVM_string_utf8_encode_C_string@plt>
  7f524a:	mov    %r14,0x5c0(%rsp)
  7f5252:	mov    %rax,0x5c8(%rsp)
  7f525a:	movq   $0x0,0x5d0(%rsp)
  7f5266:	lea    -0x426f30(%rip),%rdx        # 3ce33d <MVM_running_threads_context@@Base+0x38e315>
  7f526d:	xor    %ecx,%ecx
  7f526f:	mov    %ecx,%r8d
  7f5272:	lea    0x5c0(%rsp),%rsi
  7f527a:	jmp    7f2eeb <MVM_interp_run@@Base+0x928b>
  7f527f:	mov    0x30(%rsp),%rax
  7f5284:	movzwl 0x4(%r12),%ecx
  7f528a:	mov    (%rax,%rcx,8),%rsi
  7f528e:	movzwl 0x2(%r12),%ecx
  7f5294:	vmovsd (%rax,%rcx,8),%xmm0
  7f5299:	mov    %r15,%rdi
  7f529c:	vzeroupper
  7f529f:	call   9d0130 <MVM_bigint_from_num@plt>
  7f52a4:	mov    0x30(%rsp),%rcx
  7f52a9:	mov    0x28(%rsp),%rdx
  7f52ae:	movzwl (%rdx),%edx
  7f52b1:	mov    %rax,(%rcx,%rdx,8)
  7f52b5:	mov    0x28(%rsp),%rax
  7f52ba:	lea    0x6(%rax),%rcx
  7f52be:	add    $0x8,%rax
  7f52c2:	mov    %rax,%r12
  7f52c5:	movzwl (%rcx),%eax
  7f52c8:	mov    %r12,0x28(%rsp)
  7f52cd:	mov    %eax,%r13d
  7f52d0:	jmp    *0x0(%rbp,%r13,8)
  7f52d5:	data16 cs nopw 0x0(%rax,%rax,1)
  7f52e0:	mov    0x30(%rsp),%rax
  7f52e5:	movzwl (%r12),%ecx
  7f52ea:	mov    (%rax,%rcx,8),%rax
  7f52ee:	mov    0x10(%rax),%rcx
  7f52f2:	mov    0x10(%rcx),%rcx
  7f52f6:	cmpl   $0x18,0x1c8(%rcx)
  7f52fd:	jne    7f5334 <MVM_interp_run@@Base+0xb6d4>
  7f52ff:	mov    0x20(%rax),%rcx
  7f5303:	test   %rcx,%rcx
  7f5306:	je     7f531b <MVM_interp_run@@Base+0xb6bb>
  7f5308:	lock decq 0x10(%rcx)
  7f530d:	vxorps %xmm0,%xmm0,%xmm0
  7f5311:	vmovups %xmm0,0x18(%rax)
  7f5316:	mov    0x28(%rsp),%r12
  7f531b:	lea    0x2(%r12),%rax
  7f5320:	add    $0x4,%r12
  7f5324:	movzwl (%rax),%eax
  7f5327:	mov    %r12,0x28(%rsp)
  7f532c:	mov    %eax,%r13d
  7f532f:	jmp    *0x0(%rbp,%r13,8)
  7f5334:	lea    -0x5a0587(%rip),%rsi        # 254db4 <MVM_running_threads_context@@Base+0x214d8c>
  7f533b:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f5340:	mov    0x30(%rsp),%rax
  7f5345:	movzwl (%r12),%ecx
  7f534a:	mov    (%rax,%rcx,8),%rsi
  7f534e:	movzwl 0x2(%r12),%ecx
  7f5354:	mov    (%rax,%rcx,8),%rdx
  7f5358:	mov    %r15,%rdi
  7f535b:	vzeroupper
  7f535e:	call   9d0380 <MVM_ext_load@plt>
  7f5363:	mov    0x28(%rsp),%rax
  7f5368:	lea    0x4(%rax),%rcx
  7f536c:	add    $0x6,%rax
  7f5370:	mov    %rax,%r12
  7f5373:	movzwl (%rcx),%eax
  7f5376:	mov    %r12,0x28(%rsp)
  7f537b:	mov    %eax,%r13d
  7f537e:	jmp    *0x0(%rbp,%r13,8)
  7f5383:	mov    %r15,%rdi
  7f5386:	vzeroupper
  7f5389:	call   9d0390 <MVM_backend_config@plt>
  7f538e:	jmp    7f5a39 <MVM_interp_run@@Base+0xbdd9>
  7f5393:	mov    0x30(%rsp),%rax
  7f5398:	movzwl 0x2(%r12),%ecx
  7f539e:	mov    (%rax,%rcx,8),%rax
  7f53a2:	mov    %rax,0x2e0(%rsp)
  7f53aa:	mov    0x60(%r15),%ecx
  7f53ae:	cmp    $0xf,%rcx
  7f53b2:	ja     7f542c <MVM_interp_run@@Base+0xb7cc>
  7f53b4:	mov    0x70(%r15),%rsi
  7f53b8:	lea    0x2e0(%rsp),%rdi
  7f53c0:	mov    %rdi,(%rsi,%rcx,8)
  7f53c4:	inc    %ecx
  7f53c6:	mov    %ecx,0x60(%r15)
  7f53ca:	mov    %rax,%rsi
  7f53cd:	mov    0x1a8(%r15),%rax
  7f53d4:	mov    0x20(%rax),%rdx
  7f53d8:	mov    %r15,%rdi
  7f53db:	vzeroupper
  7f53de:	call   9d0b20 <MVM_frame_find_lexical_by_name_rel@plt>
  7f53e3:	decl   0x60(%r15)
  7f53e7:	test   %rax,%rax
  7f53ea:	jne    7f5449 <MVM_interp_run@@Base+0xb7e9>
  7f53ec:	mov    0x2e0(%rsp),%rsi
  7f53f4:	mov    %r15,%rdi
  7f53f7:	call   9cd280 <MVM_string_utf8_encode_C_string@plt>
  7f53fc:	mov    %rax,%rcx
  7f53ff:	mov    %rax,0xa0(%rsp)
  7f5407:	movq   $0x0,0xa8(%rsp)
  7f5413:	lea    -0x4248b0(%rip),%rdx        # 3d0b6a <MVM_running_threads_context@@Base+0x390b42>
  7f541a:	xor    %eax,%eax
  7f541c:	lea    0xa0(%rsp),%rsi
  7f5424:	mov    %r15,%rdi
  7f5427:	call   9cd290 <MVM_exception_throw_adhoc_free@plt>
  7f542c:	lea    0x2e0(%rsp),%rsi
  7f5434:	mov    %r15,%rdi
  7f5437:	vzeroupper
  7f543a:	call   7aaf20 <MVMP6str_get_str@@Base+0x970>
  7f543f:	mov    0x2e0(%rsp),%rsi
  7f5447:	jmp    7f53cd <MVM_interp_run@@Base+0xb76d>
  7f5449:	mov    (%rax),%rax
  7f544c:	jmp    7f6e8f <MVM_interp_run@@Base+0xd22f>
  7f5451:	mov    0x30(%rsp),%rax
  7f5456:	movzwl 0x2(%r12),%ecx
  7f545c:	mov    (%rax,%rcx,8),%rsi
  7f5460:	mov    0x10(%rsi),%rcx
  7f5464:	mov    0x10(%rcx),%rdx
  7f5468:	cmpl   $0x10,0x1c8(%rdx)
  7f546f:	jne    7f5491 <MVM_interp_run@@Base+0xb831>
  7f5471:	testb  $0x1,0xc(%rsi)
  7f5475:	jne    7f5491 <MVM_interp_run@@Base+0xb831>
  7f5477:	movzwl 0x4(%r12),%ecx
  7f547d:	mov    (%rax,%rcx,8),%rdx
  7f5481:	mov    %r15,%rdi
  7f5484:	vzeroupper
  7f5487:	call   9d03a0 <MVM_context_lexical_lookup@plt>
  7f548c:	jmp    7f52a4 <MVM_interp_run@@Base+0xb644>
  7f5491:	mov    0x1c0(%rdx),%rdx
  7f5498:	mov    0x98(%rcx),%rax
  7f549f:	test   %rax,%rax
  7f54a2:	lea    -0x41fd5a(%rip),%rcx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7f54a9:	cmovne %rax,%rcx
  7f54ad:	lea    -0x427a95(%rip),%rsi        # 3cda1f <MVM_running_threads_context@@Base+0x38d9f7>
  7f54b4:	jmp    7ea1ac <MVM_interp_run@@Base+0x54c>
  7f54b9:	mov    0x30(%rsp),%rax
  7f54be:	movzwl 0x2(%r12),%ecx
  7f54c4:	mov    (%rax,%rcx,8),%rsi
  7f54c8:	mov    0x10(%rsi),%rcx
  7f54cc:	mov    0x10(%rcx),%rdx
  7f54d0:	cmpl   $0x10,0x1c8(%rdx)
  7f54d7:	jne    7f54f9 <MVM_interp_run@@Base+0xb899>
  7f54d9:	testb  $0x1,0xc(%rsi)
  7f54dd:	jne    7f54f9 <MVM_interp_run@@Base+0xb899>
  7f54df:	movzwl 0x4(%r12),%ecx
  7f54e5:	mov    (%rax,%rcx,8),%rdx
  7f54e9:	mov    %r15,%rdi
  7f54ec:	vzeroupper
  7f54ef:	call   9d03b0 <MVM_context_dynamic_lookup@plt>
  7f54f4:	jmp    7f52a4 <MVM_interp_run@@Base+0xb644>
  7f54f9:	mov    0x1c0(%rdx),%rdx
  7f5500:	mov    0x98(%rcx),%rax
  7f5507:	test   %rax,%rax
  7f550a:	lea    -0x41fdc2(%rip),%rcx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7f5511:	cmovne %rax,%rcx
  7f5515:	lea    -0x427b47(%rip),%rsi        # 3cd9d5 <MVM_running_threads_context@@Base+0x38d9ad>
  7f551c:	xor    %eax,%eax
  7f551e:	mov    %r15,%rdi
  7f5521:	vzeroupper
  7f5524:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7f5529:	mov    0x30(%rsp),%rax
  7f552e:	movzwl 0x2(%r12),%ecx
  7f5534:	mov    (%rax,%rcx,8),%rsi
  7f5538:	mov    0x10(%rsi),%rcx
  7f553c:	mov    0x10(%rcx),%rdx
  7f5540:	cmpl   $0x10,0x1c8(%rdx)
  7f5547:	jne    7f5569 <MVM_interp_run@@Base+0xb909>
  7f5549:	testb  $0x1,0xc(%rsi)
  7f554d:	jne    7f5569 <MVM_interp_run@@Base+0xb909>
  7f554f:	movzwl 0x4(%r12),%ecx
  7f5555:	mov    (%rax,%rcx,8),%rdx
  7f5559:	mov    %r15,%rdi
  7f555c:	vzeroupper
  7f555f:	call   9d03c0 <MVM_context_caller_lookup@plt>
  7f5564:	jmp    7f52a4 <MVM_interp_run@@Base+0xb644>
  7f5569:	mov    0x1c0(%rdx),%rdx
  7f5570:	mov    0x98(%rcx),%rax
  7f5577:	test   %rax,%rax
  7f557a:	lea    -0x41fe32(%rip),%rcx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7f5581:	cmovne %rax,%rcx
  7f5585:	lea    -0x427c04(%rip),%rsi        # 3cd988 <MVM_running_threads_context@@Base+0x38d960>
  7f558c:	xor    %eax,%eax
  7f558e:	mov    %r15,%rdi
  7f5591:	vzeroupper
  7f5594:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7f5599:	mov    0x30(%rsp),%rax
  7f559e:	movzwl 0x2(%r12),%ecx
  7f55a4:	mov    (%rax,%rcx,8),%rdx
  7f55a8:	mov    0x1a8(%r15),%rax
  7f55af:	mov    0x28(%rax),%rax
  7f55b3:	mov    %rax,0xa0(%rsp)
  7f55bb:	movq   $0x0,0xb8(%rsp)
  7f55c7:	movw   $0x0,0xc2(%rsp)
  7f55d1:	movb   $0x0,0xc4(%rsp)
  7f55d9:	movl   $0xfffffffe,0xb4(%rsp)
  7f55e4:	mov    0x60(%r15),%eax
  7f55e8:	cmp    $0xf,%rax
  7f55ec:	ja     7f565d <MVM_interp_run@@Base+0xb9fd>
  7f55ee:	mov    0x70(%r15),%rsi
  7f55f2:	lea    0xa0(%rsp),%rdi
  7f55fa:	mov    %rdi,(%rsi,%rax,8)
  7f55fe:	inc    %eax
  7f5600:	mov    %eax,0x60(%r15)
  7f5604:	cmp    $0xf,%eax
  7f5607:	ja     7f567f <MVM_interp_run@@Base+0xba1f>
  7f5609:	mov    0x70(%r15),%rcx
  7f560d:	mov    %eax,%esi
  7f560f:	lea    0xb8(%rsp),%rdi
  7f5617:	mov    %rdi,(%rcx,%rsi,8)
  7f561b:	inc    %eax
  7f561d:	mov    %eax,0x60(%r15)
  7f5621:	movw   $0x101,0xc0(%rsp)
  7f562b:	lea    0xa0(%rsp),%rsi
  7f5633:	mov    %r15,%rdi
  7f5636:	mov    $0x8,%ecx
  7f563b:	vzeroupper
  7f563e:	call   9d0b10 <MVM_frame_lexical_lookup_using_frame_walker@plt>
  7f5643:	test   %rax,%rax
  7f5646:	jne    7f5449 <MVM_interp_run@@Base+0xb7e9>
  7f564c:	mov    $0x708,%eax
  7f5651:	add    0x10(%r15),%rax
  7f5655:	mov    (%rax),%rax
  7f5658:	jmp    7f6e8f <MVM_interp_run@@Base+0xd22f>
  7f565d:	lea    0xa0(%rsp),%rsi
  7f5665:	mov    %r15,%rdi
  7f5668:	mov    %rdx,%rbx
  7f566b:	vzeroupper
  7f566e:	call   7aaf20 <MVMP6str_get_str@@Base+0x970>
  7f5673:	mov    %rbx,%rdx
  7f5676:	mov    0x60(%r15),%eax
  7f567a:	cmp    $0xf,%eax
  7f567d:	jbe    7f5609 <MVM_interp_run@@Base+0xb9a9>
  7f567f:	mov    %r15,%rdi
  7f5682:	lea    0xb8(%rsp),%rsi
  7f568a:	mov    %rdx,%rbx
  7f568d:	vzeroupper
  7f5690:	call   7aaf20 <MVMP6str_get_str@@Base+0x970>
  7f5695:	mov    %rbx,%rdx
  7f5698:	jmp    7f5621 <MVM_interp_run@@Base+0xb9c1>
  7f569a:	mov    0x30(%rsp),%rax
  7f569f:	movzwl 0x2(%r12),%ecx
  7f56a5:	mov    (%rax,%rcx,8),%rsi
  7f56a9:	movzwl 0x4(%r12),%ecx
  7f56af:	mov    (%rax,%rcx,8),%rdx
  7f56b3:	mov    %r15,%rdi
  7f56b6:	vzeroupper
  7f56b9:	call   9d03d0 <MVM_string_bitand@plt>
  7f56be:	jmp    7f52a4 <MVM_interp_run@@Base+0xb644>
  7f56c3:	mov    0x30(%rsp),%rax
  7f56c8:	movzwl 0x2(%r12),%ecx
  7f56ce:	mov    (%rax,%rcx,8),%rsi
  7f56d2:	movzwl 0x4(%r12),%ecx
  7f56d8:	mov    (%rax,%rcx,8),%rdx
  7f56dc:	mov    %r15,%rdi
  7f56df:	vzeroupper
  7f56e2:	call   9d03e0 <MVM_string_bitor@plt>
  7f56e7:	jmp    7f52a4 <MVM_interp_run@@Base+0xb644>
  7f56ec:	mov    0x30(%rsp),%rax
  7f56f1:	movzwl 0x2(%r12),%ecx
  7f56f7:	mov    (%rax,%rcx,8),%rsi
  7f56fb:	movzwl 0x4(%r12),%ecx
  7f5701:	mov    (%rax,%rcx,8),%rdx
  7f5705:	mov    %r15,%rdi
  7f5708:	vzeroupper
  7f570b:	call   9d03f0 <MVM_string_bitxor@plt>
  7f5710:	jmp    7f52a4 <MVM_interp_run@@Base+0xb644>
  7f5715:	mov    0x30(%rsp),%rax
  7f571a:	movzwl 0x2(%r12),%ecx
  7f5720:	mov    $0x3f,%dl
  7f5722:	bzhi   %rdx,(%rax,%rcx,8),%rcx
  7f5728:	movabs $0x7fefffffffffffff,%rdx
  7f5732:	xor    %esi,%esi
  7f5734:	cmp    %rdx,%rcx
  7f5737:	setg   %cl
  7f573a:	mov    %cl,%sil
  7f573d:	mov    %esi,%ecx
  7f573f:	movzwl (%r12),%edx
  7f5744:	mov    %rcx,(%rax,%rdx,8)
  7f5748:	mov    0x28(%rsp),%rax
  7f574d:	lea    0x4(%rax),%rcx
  7f5751:	add    $0x6,%rax
  7f5755:	mov    %rax,%r12
  7f5758:	movzwl (%rcx),%eax
  7f575b:	mov    %r12,0x28(%rsp)
  7f5760:	mov    %eax,%r13d
  7f5763:	jmp    *0x0(%rbp,%r13,8)
  7f5768:	nopl   0x0(%rax,%rax,1)
  7f5770:	mov    0x30(%rsp),%rax
  7f5775:	movzwl (%r12),%ecx
  7f577a:	movabs $0x7ff0000000000000,%rdx
  7f5784:	mov    %rdx,(%rax,%rcx,8)
  7f5788:	mov    0x28(%rsp),%rax
  7f578d:	lea    0x2(%rax),%rcx
  7f5791:	add    $0x4,%rax
  7f5795:	mov    %rax,%r12
  7f5798:	movzwl (%rcx),%eax
  7f579b:	mov    %r12,0x28(%rsp)
  7f57a0:	mov    %eax,%r13d
  7f57a3:	jmp    *0x0(%rbp,%r13,8)
  7f57a8:	nopl   0x0(%rax,%rax,1)
  7f57b0:	mov    0x30(%rsp),%rax
  7f57b5:	movzwl (%r12),%ecx
  7f57ba:	movabs $0xfff0000000000000,%rdx
  7f57c4:	mov    %rdx,(%rax,%rcx,8)
  7f57c8:	mov    0x28(%rsp),%rax
  7f57cd:	lea    0x2(%rax),%rcx
  7f57d1:	add    $0x4,%rax
  7f57d5:	mov    %rax,%r12
  7f57d8:	movzwl (%rcx),%eax
  7f57db:	mov    %r12,0x28(%rsp)
  7f57e0:	mov    %eax,%r13d
  7f57e3:	jmp    *0x0(%rbp,%r13,8)
  7f57e8:	nopl   0x0(%rax,%rax,1)
  7f57f0:	mov    0x30(%rsp),%rax
  7f57f5:	movzwl (%r12),%ecx
  7f57fa:	movabs $0x7ff8000000000000,%rdx
  7f5804:	mov    %rdx,(%rax,%rcx,8)
  7f5808:	mov    0x28(%rsp),%rax
  7f580d:	lea    0x2(%rax),%rcx
  7f5811:	add    $0x4,%rax
  7f5815:	mov    %rax,%r12
  7f5818:	movzwl (%rcx),%eax
  7f581b:	mov    %r12,0x28(%rsp)
  7f5820:	mov    %eax,%r13d
  7f5823:	jmp    *0x0(%rbp,%r13,8)
  7f5828:	vzeroupper
  7f582b:	call   9ccdc0 <getpid@plt>
  7f5830:	cltq
  7f5832:	jmp    7f5a39 <MVM_interp_run@@Base+0xbdd9>
  7f5837:	mov    0x30(%rsp),%rax
  7f583c:	movzwl 0x2(%r12),%ecx
  7f5842:	mov    (%rax,%rcx,8),%rsi
  7f5846:	mov    %r15,%rdi
  7f5849:	xor    %edx,%edx
  7f584b:	vzeroupper
  7f584e:	call   9d0400 <MVM_file_isreadable@plt>
  7f5853:	jmp    7f6e8f <MVM_interp_run@@Base+0xd22f>
  7f5858:	mov    0x30(%rsp),%rax
  7f585d:	movzwl 0x2(%r12),%ecx
  7f5863:	mov    (%rax,%rcx,8),%rsi
  7f5867:	mov    %r15,%rdi
  7f586a:	xor    %edx,%edx
  7f586c:	vzeroupper
  7f586f:	call   9d0410 <MVM_file_iswritable@plt>
  7f5874:	jmp    7f6e8f <MVM_interp_run@@Base+0xd22f>
  7f5879:	mov    0x30(%rsp),%rax
  7f587e:	movzwl 0x2(%r12),%ecx
  7f5884:	mov    (%rax,%rcx,8),%rsi
  7f5888:	mov    %r15,%rdi
  7f588b:	xor    %edx,%edx
  7f588d:	vzeroupper
  7f5890:	call   9d0420 <MVM_file_isexecutable@plt>
  7f5895:	jmp    7f6e8f <MVM_interp_run@@Base+0xd22f>
  7f589a:	mov    0x30(%rsp),%rax
  7f589f:	movzwl 0x2(%r12),%ecx
  7f58a5:	mov    (%rax,%rcx,8),%rsi
  7f58a9:	mov    %r15,%rdi
  7f58ac:	vzeroupper
  7f58af:	call   9d0430 <MVM_capture_get_nameds@plt>
  7f58b4:	jmp    7f6e8f <MVM_interp_run@@Base+0xd22f>
  7f58b9:	nopl   0x0(%rax)
  7f58c0:	mov    0x30(%rsp),%rax
  7f58c5:	movzwl (%r12),%ecx
  7f58ca:	mov    (%rax,%rcx,8),%rsi
  7f58ce:	movzwl 0x2(%r12),%ecx
  7f58d4:	mov    (%rax,%rcx,8),%rdx
  7f58d8:	movzwl 0x4(%r12),%ecx
  7f58de:	mov    (%rax,%rcx,8),%rcx
  7f58e2:	mov    %r15,%rdi
  7f58e5:	vzeroupper
  7f58e8:	call   9d0440 <MVM_io_read_bytes@plt>
  7f58ed:	mov    0x28(%rsp),%rax
  7f58f2:	lea    0x6(%rax),%rcx
  7f58f6:	add    $0x8,%rax
  7f58fa:	mov    %rax,%r12
  7f58fd:	movzwl (%rcx),%eax
  7f5900:	mov    %r12,0x28(%rsp)
  7f5905:	mov    %eax,%r13d
  7f5908:	jmp    *0x0(%rbp,%r13,8)
  7f590d:	nopl   (%rax)
  7f5910:	mov    0x30(%rsp),%rax
  7f5915:	movzwl (%r12),%ecx
  7f591a:	mov    (%rax,%rcx,8),%rsi
  7f591e:	movzwl 0x2(%r12),%ecx
  7f5924:	mov    (%rax,%rcx,8),%rdx
  7f5928:	mov    %r15,%rdi
  7f592b:	vzeroupper
  7f592e:	call   9d0450 <MVM_io_write_bytes@plt>
  7f5933:	mov    0x28(%rsp),%rax
  7f5938:	lea    0x4(%rax),%rcx
  7f593c:	add    $0x6,%rax
  7f5940:	mov    %rax,%r12
  7f5943:	movzwl (%rcx),%eax
  7f5946:	mov    %r12,0x28(%rsp)
  7f594b:	mov    %eax,%r13d
  7f594e:	jmp    *0x0(%rbp,%r13,8)
  7f5953:	mov    0x30(%rsp),%rax
  7f5958:	movzwl 0x2(%r12),%ecx
  7f595e:	mov    (%rax,%rcx,8),%rsi
  7f5962:	movzwl 0x4(%r12),%ecx
  7f5968:	mov    (%rax,%rcx,8),%rdx
  7f596c:	movzwl 0x6(%r12),%ecx
  7f5972:	mov    (%rax,%rcx,8),%rcx
  7f5976:	movzwl 0x8(%r12),%edi
  7f597c:	mov    (%rax,%rdi,8),%r8
  7f5980:	mov    %r15,%rdi
  7f5983:	vzeroupper
  7f5986:	call   9d0460 <MVM_string_replace@plt>
  7f598b:	jmp    7f71a5 <MVM_interp_run@@Base+0xd545>
  7f5990:	mov    0x10(%r15),%rax
  7f5994:	mov    0x6b0(%rax),%rax
  7f599b:	mov    0x10(%rax),%rsi
  7f599f:	mov    0x10(%rsi),%rax
  7f59a3:	mov    %r15,%rdi
  7f59a6:	vzeroupper
  7f59a9:	call   *0x8(%rax)
  7f59ac:	mov    %rax,0xa0(%rsp)
  7f59b4:	mov    0x10(%rax),%rcx
  7f59b8:	mov    0x10(%rcx),%rdx
  7f59bc:	mov    0x10(%rdx),%rdx
  7f59c0:	test   %rdx,%rdx
  7f59c3:	je     7f5a39 <MVM_interp_run@@Base+0xbdd9>
  7f59c5:	mov    0x60(%r15),%esi
  7f59c9:	cmp    $0xf,%rsi
  7f59cd:	ja     7f5a08 <MVM_interp_run@@Base+0xbda8>
  7f59cf:	mov    0x70(%r15),%r8
  7f59d3:	lea    0xa0(%rsp),%r9
  7f59db:	mov    %r9,(%r8,%rsi,8)
  7f59df:	inc    %esi
  7f59e1:	mov    %esi,0x60(%r15)
  7f59e5:	mov    %rdx,%rdi
  7f59e8:	mov    %rcx,%rsi
  7f59eb:	mov    %rax,%rdx
  7f59ee:	mov    %rdi,%rax
  7f59f1:	lea    0x18(%rdx),%rcx
  7f59f5:	mov    %r15,%rdi
  7f59f8:	call   *%rax
  7f59fa:	decl   0x60(%r15)
  7f59fe:	mov    0xa0(%rsp),%rax
  7f5a06:	jmp    7f5a39 <MVM_interp_run@@Base+0xbdd9>
  7f5a08:	lea    0xa0(%rsp),%rsi
  7f5a10:	mov    %r15,%rdi
  7f5a13:	call   7aaf20 <MVMP6str_get_str@@Base+0x970>
  7f5a18:	mov    0xa0(%rsp),%rdx
  7f5a20:	mov    0x10(%rdx),%rsi
  7f5a24:	mov    0x10(%rsi),%rax
  7f5a28:	mov    0x10(%rax),%rdi
  7f5a2c:	jmp    7f59ee <MVM_interp_run@@Base+0xbd8e>
  7f5a2e:	mov    %r15,%rdi
  7f5a31:	vzeroupper
  7f5a34:	call   9d0320 <MVM_dir_cwd@plt>
  7f5a39:	mov    0x30(%rsp),%rcx
  7f5a3e:	mov    0x28(%rsp),%rdx
  7f5a43:	movzwl (%rdx),%edx
  7f5a46:	mov    %rax,(%rcx,%rdx,8)
  7f5a4a:	mov    0x28(%rsp),%rax
  7f5a4f:	lea    0x2(%rax),%rcx
  7f5a53:	add    $0x4,%rax
  7f5a57:	mov    %rax,%r12
  7f5a5a:	movzwl (%rcx),%eax
  7f5a5d:	mov    %r12,0x28(%rsp)
  7f5a62:	mov    %eax,%r13d
  7f5a65:	jmp    *0x0(%rbp,%r13,8)
  7f5a6a:	nopw   0x0(%rax,%rax,1)
  7f5a70:	mov    0x30(%rsp),%rax
  7f5a75:	movzwl (%r12),%ecx
  7f5a7a:	mov    (%rax,%rcx,8),%rsi
  7f5a7e:	movzwl 0x2(%r12),%ecx
  7f5a84:	mov    (%rax,%rcx,8),%rdx
  7f5a88:	movzwl 0x4(%r12),%ecx
  7f5a8e:	mov    (%rax,%rcx,8),%rcx
  7f5a92:	mov    %r15,%rdi
  7f5a95:	vzeroupper
  7f5a98:	call   9d0470 <MVM_io_eventloop_permit@plt>
  7f5a9d:	mov    0x28(%rsp),%rax
  7f5aa2:	lea    0x6(%rax),%rcx
  7f5aa6:	add    $0x8,%rax
  7f5aaa:	mov    %rax,%r12
  7f5aad:	movzwl (%rcx),%eax
  7f5ab0:	mov    %r12,0x28(%rsp)
  7f5ab5:	mov    %eax,%r13d
  7f5ab8:	jmp    *0x0(%rbp,%r13,8)
  7f5abd:	mov    0x30(%rsp),%rax
  7f5ac2:	movzwl 0x2(%r12),%ecx
  7f5ac8:	mov    (%rax,%rcx,8),%rsi
  7f5acc:	mov    %r15,%rdi
  7f5acf:	vzeroupper
  7f5ad2:	call   9cf9b0 <MVM_exception_backtrace@plt>
  7f5ad7:	jmp    7f6e8f <MVM_interp_run@@Base+0xd22f>
  7f5adc:	nopl   0x0(%rax)
  7f5ae0:	mov    0x30(%rsp),%rax
  7f5ae5:	movzwl (%r12),%ecx
  7f5aea:	mov    (%rax,%rcx,8),%rsi
  7f5aee:	movzwl 0x2(%r12),%ecx
  7f5af4:	mov    (%rax,%rcx,8),%rdx
  7f5af8:	mov    %r15,%rdi
  7f5afb:	vzeroupper
  7f5afe:	call   9d0480 <MVM_file_symlink@plt>
  7f5b03:	mov    0x28(%rsp),%rax
  7f5b08:	lea    0x4(%rax),%rcx
  7f5b0c:	add    $0x6,%rax
  7f5b10:	mov    %rax,%r12
  7f5b13:	movzwl (%rcx),%eax
  7f5b16:	mov    %r12,0x28(%rsp)
  7f5b1b:	mov    %eax,%r13d
  7f5b1e:	jmp    *0x0(%rbp,%r13,8)
  7f5b23:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f5b30:	mov    0x30(%rsp),%rax
  7f5b35:	movzwl (%r12),%ecx
  7f5b3a:	mov    (%rax,%rcx,8),%rsi
  7f5b3e:	movzwl 0x2(%r12),%ecx
  7f5b44:	mov    (%rax,%rcx,8),%rdx
  7f5b48:	mov    %r15,%rdi
  7f5b4b:	vzeroupper
  7f5b4e:	call   9d0490 <MVM_file_link@plt>
  7f5b53:	mov    0x28(%rsp),%rax
  7f5b58:	lea    0x4(%rax),%rcx
  7f5b5c:	add    $0x6,%rax
  7f5b60:	mov    %rax,%r12
  7f5b63:	movzwl (%rcx),%eax
  7f5b66:	mov    %r12,0x28(%rsp)
  7f5b6b:	mov    %eax,%r13d
  7f5b6e:	jmp    *0x0(%rbp,%r13,8)
  7f5b73:	movq   $0x41,0x2e0(%rsp)
  7f5b7f:	lea    0xa0(%rsp),%rdi
  7f5b87:	lea    0x2e0(%rsp),%rsi
  7f5b8f:	vzeroupper
  7f5b92:	call   9cda30 <uv_os_gethostname@plt>
  7f5b97:	test   %eax,%eax
  7f5b99:	js     7f5bcc <MVM_interp_run@@Base+0xbf6c>
  7f5b9b:	mov    0x10(%r15),%rax
  7f5b9f:	mov    0x610(%rax),%r14
  7f5ba6:	lea    0xa0(%rsp),%r12
  7f5bae:	mov    %r12,%rdi
  7f5bb1:	call   7a71e0 <uv_exepath@@Base+0x90>
  7f5bb6:	mov    %r15,%rdi
  7f5bb9:	mov    %r14,%rsi
  7f5bbc:	mov    %r12,%rdx
  7f5bbf:	mov    %rax,%rcx
  7f5bc2:	call   9d0f80 <MVM_string_ascii_decode@plt>
  7f5bc7:	jmp    7f5a39 <MVM_interp_run@@Base+0xbdd9>
  7f5bcc:	mov    %eax,%edx
  7f5bce:	lea    -0x59b419(%rip),%rsi        # 25a7bc <MVM_running_threads_context@@Base+0x21a794>
  7f5bd5:	xor    %eax,%eax
  7f5bd7:	mov    %r15,%rdi
  7f5bda:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7f5bdf:	nop
  7f5be0:	mov    0x30(%rsp),%rax
  7f5be5:	movzwl (%r12),%ecx
  7f5bea:	mov    (%rax,%rcx,8),%rax
  7f5bee:	mov    0x10(%rax),%rcx
  7f5bf2:	mov    0x10(%rcx),%rdx
  7f5bf6:	testb  $0x1,0xc(%rax)
  7f5bfa:	jne    7f5c22 <MVM_interp_run@@Base+0xbfc2>
  7f5bfc:	cmpl   $0x15,0x1c8(%rdx)
  7f5c03:	jne    7f5c22 <MVM_interp_run@@Base+0xbfc2>
  7f5c05:	movb   $0x1,0x2c(%rax)
  7f5c09:	lea    0x2(%r12),%rax
  7f5c0e:	add    $0x4,%r12
  7f5c12:	movzwl (%rax),%eax
  7f5c15:	mov    %r12,0x28(%rsp)
  7f5c1a:	mov    %eax,%r13d
  7f5c1d:	jmp    *0x0(%rbp,%r13,8)
  7f5c22:	mov    0x1c0(%rdx),%rdx
  7f5c29:	mov    0x98(%rcx),%rax
  7f5c30:	test   %rax,%rax
  7f5c33:	lea    -0x4204eb(%rip),%rcx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7f5c3a:	cmovne %rax,%rcx
  7f5c3e:	lea    -0x428123(%rip),%rsi        # 3cdb22 <MVM_running_threads_context@@Base+0x38dafa>
  7f5c45:	xor    %eax,%eax
  7f5c47:	mov    %r15,%rdi
  7f5c4a:	vzeroupper
  7f5c4d:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7f5c52:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f5c60:	mov    0x30(%rsp),%rax
  7f5c65:	movzwl (%r12),%ecx
  7f5c6a:	mov    (%rax,%rcx,8),%rsi
  7f5c6e:	movzwl 0x2(%r12),%ecx
  7f5c74:	mov    (%rax,%rcx,8),%rdx
  7f5c78:	mov    %r15,%rdi
  7f5c7b:	vzeroupper
  7f5c7e:	call   9d04a0 <MVM_vm_event_subscription_configure@plt>
  7f5c83:	mov    0x28(%rsp),%rax
  7f5c88:	lea    0x4(%rax),%rcx
  7f5c8c:	add    $0x6,%rax
  7f5c90:	mov    %rax,%r12
  7f5c93:	movzwl (%rcx),%eax
  7f5c96:	mov    %r12,0x28(%rsp)
  7f5c9b:	mov    %eax,%r13d
  7f5c9e:	jmp    *0x0(%rbp,%r13,8)
  7f5ca3:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f5cb0:	mov    0x30(%rsp),%rax
  7f5cb5:	movzwl (%r12),%ecx
  7f5cba:	lea    (%rax,%rcx,8),%rcx
  7f5cbe:	movzwl 0x2(%r12),%edx
  7f5cc4:	mov    (%rax,%rdx,8),%rsi
  7f5cc8:	movzwl 0x4(%r12),%edx
  7f5cce:	mov    (%rax,%rdx,8),%rdx
  7f5cd2:	add    $0x6,%r12
  7f5cd6:	mov    %r12,0x28(%rsp)
  7f5cdb:	mov    %r15,%rdi
  7f5cde:	vzeroupper
  7f5ce1:	call   9d04b0 <MVM_continuation_reset@plt>
  7f5ce6:	mov    0x28(%rsp),%rax
  7f5ceb:	lea    0x2(%rax),%r12
  7f5cef:	movzwl (%rax),%eax
  7f5cf2:	mov    %r12,0x28(%rsp)
  7f5cf7:	mov    %eax,%r13d
  7f5cfa:	jmp    *0x0(%rbp,%r13,8)
  7f5cff:	nop
  7f5d00:	mov    0x30(%rsp),%rax
  7f5d05:	movzwl (%r12),%ecx
  7f5d0a:	lea    (%rax,%rcx,8),%r8
  7f5d0e:	movzwl 0x2(%r12),%ecx
  7f5d14:	mov    (%rax,%rcx,8),%rsi
  7f5d18:	movzwl 0x4(%r12),%ecx
  7f5d1e:	mov    (%rax,%rcx,8),%rdx
  7f5d22:	movzwl 0x6(%r12),%ecx
  7f5d28:	mov    (%rax,%rcx,8),%rcx
  7f5d2c:	add    $0x8,%r12
  7f5d30:	mov    %r12,0x28(%rsp)
  7f5d35:	mov    %r15,%rdi
  7f5d38:	vzeroupper
  7f5d3b:	call   9d04c0 <MVM_continuation_control@plt>
  7f5d40:	mov    0x28(%rsp),%rax
  7f5d45:	lea    0x2(%rax),%r12
  7f5d49:	movzwl (%rax),%eax
  7f5d4c:	mov    %r12,0x28(%rsp)
  7f5d51:	mov    %eax,%r13d
  7f5d54:	jmp    *0x0(%rbp,%r13,8)
  7f5d59:	nopl   0x0(%rax)
  7f5d60:	mov    0x30(%rsp),%rax
  7f5d65:	movzwl (%r12),%ecx
  7f5d6a:	lea    (%rax,%rcx,8),%rcx
  7f5d6e:	movzwl 0x2(%r12),%edx
  7f5d74:	mov    (%rax,%rdx,8),%rsi
  7f5d78:	movzwl 0x4(%r12),%edx
  7f5d7e:	mov    (%rax,%rdx,8),%rdx
  7f5d82:	add    $0x6,%r12
  7f5d86:	mov    %r12,0x28(%rsp)
  7f5d8b:	xor    %eax,%eax
  7f5d8d:	mov    %eax,%r8d
  7f5d90:	mov    %r15,%rdi
  7f5d93:	vzeroupper
  7f5d96:	call   9d04d0 <MVM_continuation_invoke@plt>
  7f5d9b:	mov    0x28(%rsp),%rax
  7f5da0:	lea    0x2(%rax),%r12
  7f5da4:	movzwl (%rax),%eax
  7f5da7:	mov    %r12,0x28(%rsp)
  7f5dac:	mov    %eax,%r13d
  7f5daf:	jmp    *0x0(%rbp,%r13,8)
  7f5db4:	mov    0x260(%r15),%rax
  7f5dbb:	mov    0x268(%r15),%rcx
  7f5dc2:	rorx   $0x39,%rcx,%rdx
  7f5dc8:	sub    %rdx,%rax
  7f5dcb:	mov    0x270(%r15),%rdx
  7f5dd2:	rorx   $0x33,%rdx,%rsi
  7f5dd8:	xor    %rcx,%rsi
  7f5ddb:	mov    %rsi,0x260(%r15)
  7f5de2:	mov    0x278(%r15),%rcx
  7f5de9:	rorx   $0x1b,%rcx,%rdi
  7f5def:	add    %rdx,%rdi
  7f5df2:	mov    %rdi,0x268(%r15)
  7f5df9:	add    %rax,%rcx
  7f5dfc:	mov    %rcx,0x270(%r15)
  7f5e03:	add    %rax,%rsi
  7f5e06:	mov    %rsi,0x278(%r15)
  7f5e0d:	shr    $0xb,%rsi
  7f5e11:	vxorps %xmm15,%xmm15,%xmm15
  7f5e16:	vcvtsi2sd %rsi,%xmm15,%xmm0
  7f5e1b:	vmulsd -0x41f943(%rip),%xmm0,%xmm0        # 3d64e0 <MVM_running_threads_context@@Base+0x3964b8>
  7f5e23:	mov    0x30(%rsp),%rax
  7f5e28:	movzwl 0x2(%r12),%ecx
  7f5e2e:	vmulsd (%rax,%rcx,8),%xmm0,%xmm0
  7f5e33:	movzwl (%r12),%ecx
  7f5e38:	vmovsd %xmm0,(%rax,%rcx,8)
  7f5e3d:	mov    0x28(%rsp),%rax
  7f5e42:	lea    0x4(%rax),%rcx
  7f5e46:	add    $0x6,%rax
  7f5e4a:	mov    %rax,%r12
  7f5e4d:	movzwl (%rcx),%eax
  7f5e50:	mov    %r12,0x28(%rsp)
  7f5e55:	mov    %eax,%r13d
  7f5e58:	jmp    *0x0(%rbp,%r13,8)
  7f5e5d:	mov    0x30(%rsp),%rax
  7f5e62:	movzwl 0x2(%r12),%ecx
  7f5e68:	mov    (%rax,%rcx,8),%rsi
  7f5e6c:	movzwl 0x4(%r12),%ecx
  7f5e72:	mov    (%rax,%rcx,8),%rdx
  7f5e76:	movzwl 0x6(%r12),%ecx
  7f5e7c:	mov    (%rax,%rcx,8),%rcx
  7f5e80:	mov    %r15,%rdi
  7f5e83:	vzeroupper
  7f5e86:	call   9d04e0 <MVM_unicode_is_in_block@plt>
  7f5e8b:	mov    %eax,%eax
  7f5e8d:	jmp    7f3d83 <MVM_interp_run@@Base+0xa123>
  7f5e92:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f5ea0:	mov    0x30(%rsp),%rax
  7f5ea5:	movzwl (%r12),%ecx
  7f5eaa:	cmpq   $0x0,(%rax,%rcx,8)
  7f5eaf:	jne    7f5f0b <MVM_interp_run@@Base+0xc2ab>
  7f5eb1:	mov    0x1a8(%r15),%rax
  7f5eb8:	mov    0x30(%rax),%rax
  7f5ebc:	mov    %r12,%rcx
  7f5ebf:	sub    0x48(%rsp),%rcx
  7f5ec4:	add    $0xfffffffffffffffe,%rcx
  7f5ec8:	movzbl 0x34(%rax),%edx
  7f5ecc:	sarx   %rdx,%rcx,%rcx
  7f5ed1:	mov    %ecx,%ecx
  7f5ed3:	shl    $0x3,%rcx
  7f5ed7:	mov    %rcx,%rsi
  7f5eda:	add    0x28(%rax),%rsi
  7f5ede:	add    $0x2,%r12
  7f5ee2:	mov    %r12,0x28(%rsp)
  7f5ee7:	mov    %r15,%rdi
  7f5eea:	vzeroupper
  7f5eed:	call   9cf8b0 <MVM_args_bind_failed@plt>
  7f5ef2:	mov    0x28(%rsp),%rax
  7f5ef7:	lea    0x2(%rax),%r12
  7f5efb:	movzwl (%rax),%eax
  7f5efe:	mov    %r12,0x28(%rsp)
  7f5f03:	mov    %eax,%r13d
  7f5f06:	jmp    *0x0(%rbp,%r13,8)
  7f5f0b:	add    $0x2,%r12
  7f5f0f:	lea    0x2(%r12),%rax
  7f5f14:	mov    %r12,%rcx
  7f5f17:	mov    %rax,%r12
  7f5f1a:	movzwl (%rcx),%eax
  7f5f1d:	mov    %r12,0x28(%rsp)
  7f5f22:	mov    %eax,%r13d
  7f5f25:	jmp    *0x0(%rbp,%r13,8)
  7f5f2a:	mov    0x30(%rsp),%rax
  7f5f2f:	movzwl 0x2(%r12),%ecx
  7f5f35:	mov    (%rax,%rcx,8),%rdx
  7f5f39:	mov    0x10(%rdx),%rsi
  7f5f3d:	mov    0x10(%rsi),%r8
  7f5f41:	movzwl 0x4(%r12),%ecx
  7f5f47:	mov    (%rax,%rcx,8),%rcx
  7f5f4b:	mov    %r15,%rdi
  7f5f4e:	vzeroupper
  7f5f51:	call   *0x30(%r8)
  7f5f55:	jmp    7f52a4 <MVM_interp_run@@Base+0xb644>
  7f5f5a:	nopw   0x0(%rax,%rax,1)
  7f5f60:	mov    0x1a8(%r15),%rsi
  7f5f67:	mov    0x40(%rsi),%rax
  7f5f6b:	movzwl 0xc(%rax),%ecx
  7f5f6f:	cmp    0x8(%rax),%cx
  7f5f73:	je     7f5f89 <MVM_interp_run@@Base+0xc329>
  7f5f75:	add    $0x40,%rsi
  7f5f79:	mov    %r15,%rdi
  7f5f7c:	vzeroupper
  7f5f7f:	call   9cf7c0 <MVM_args_assert_nameds_used@plt>
  7f5f84:	mov    0x28(%rsp),%r12
  7f5f89:	mov    %r12,%rax
  7f5f8c:	add    $0x2,%r12
  7f5f90:	movzwl (%rax),%eax
  7f5f93:	mov    %r12,0x28(%rsp)
  7f5f98:	mov    %eax,%r13d
  7f5f9b:	jmp    *0x0(%rbp,%r13,8)
  7f5fa0:	mov    0x30(%rsp),%rax
  7f5fa5:	movzwl 0x2(%r12),%ecx
  7f5fab:	mov    (%rax,%rcx,8),%rsi
  7f5faf:	mov    %r15,%rdi
  7f5fb2:	vzeroupper
  7f5fb5:	call   9d04f0 <MVM_unicode_get_name@plt>
  7f5fba:	jmp    7f6e8f <MVM_interp_run@@Base+0xd22f>
  7f5fbf:	mov    0x30(%rsp),%rax
  7f5fc4:	movzwl 0x4(%r12),%ecx
  7f5fca:	mov    (%rax,%rcx,8),%rdx
  7f5fce:	test   %rdx,%rdx
  7f5fd1:	je     7f6052 <MVM_interp_run@@Base+0xc3f2>
  7f5fd3:	movzwl 0x2(%r12),%ecx
  7f5fd9:	mov    (%rax,%rcx,8),%rsi
  7f5fdd:	mov    %r15,%rdi
  7f5fe0:	vzeroupper
  7f5fe3:	call   92aa50 <MVM_unicode_codepoint_get_property_int@@Base+0x20>
  7f5fe8:	movslq %eax,%rcx
  7f5feb:	mov    0x30(%rsp),%rax
  7f5ff0:	mov    0x28(%rsp),%r12
  7f5ff5:	movzwl (%r12),%edx
  7f5ffa:	mov    %rcx,(%rax,%rdx,8)
  7f5ffe:	mov    0x28(%rsp),%rax
  7f6003:	lea    0x6(%rax),%rcx
  7f6007:	add    $0x8,%rax
  7f600b:	mov    %rax,%r12
  7f600e:	movzwl (%rcx),%eax
  7f6011:	mov    %r12,0x28(%rsp)
  7f6016:	mov    %eax,%r13d
  7f6019:	jmp    *0x0(%rbp,%r13,8)
  7f601e:	mov    0x30(%rsp),%rax
  7f6023:	movzwl 0x4(%r12),%ecx
  7f6029:	mov    (%rax,%rcx,8),%rdx
  7f602d:	test   %rdx,%rdx
  7f6030:	je     7f6052 <MVM_interp_run@@Base+0xc3f2>
  7f6032:	movzwl 0x2(%r12),%ecx
  7f6038:	mov    (%rax,%rcx,8),%rsi
  7f603c:	mov    %r15,%rdi
  7f603f:	vzeroupper
  7f6042:	call   92aa50 <MVM_unicode_codepoint_get_property_int@@Base+0x20>
  7f6047:	xor    %ecx,%ecx
  7f6049:	test   %eax,%eax
  7f604b:	setne  %al
  7f604e:	mov    %al,%cl
  7f6050:	jmp    7f5feb <MVM_interp_run@@Base+0xc38b>
  7f6052:	xor    %ecx,%ecx
  7f6054:	movzwl (%r12),%edx
  7f6059:	mov    %rcx,(%rax,%rdx,8)
  7f605d:	mov    0x28(%rsp),%rax
  7f6062:	lea    0x6(%rax),%rcx
  7f6066:	add    $0x8,%rax
  7f606a:	mov    %rax,%r12
  7f606d:	movzwl (%rcx),%eax
  7f6070:	mov    %r12,0x28(%rsp)
  7f6075:	mov    %eax,%r13d
  7f6078:	jmp    *0x0(%rbp,%r13,8)
  7f607d:	mov    0x30(%rsp),%rax
  7f6082:	movzwl 0x2(%r12),%ecx
  7f6088:	mov    (%rax,%rcx,8),%rsi
  7f608c:	movzwl 0x4(%r12),%ecx
  7f6092:	mov    (%rax,%rcx,8),%rdx
  7f6096:	mov    %r15,%rdi
  7f6099:	vzeroupper
  7f609c:	call   92d8e0 <MVM_unicode_codepoint_get_property_str@@Base+0x50>
  7f60a1:	mov    0x10(%r15),%rcx
  7f60a5:	test   %rax,%rax
  7f60a8:	je     7f60d2 <MVM_interp_run@@Base+0xc472>
  7f60aa:	mov    %rax,%r14
  7f60ad:	mov    0x610(%rcx),%r12
  7f60b4:	mov    %rax,%rdi
  7f60b7:	call   7a71e0 <uv_exepath@@Base+0x90>
  7f60bc:	mov    %r15,%rdi
  7f60bf:	mov    %r12,%rsi
  7f60c2:	mov    %r14,%rdx
  7f60c5:	mov    %rax,%rcx
  7f60c8:	call   9d0f80 <MVM_string_ascii_decode@plt>
  7f60cd:	jmp    7f52a4 <MVM_interp_run@@Base+0xb644>
  7f60d2:	mov    0x710(%rcx),%rax
  7f60d9:	jmp    7f52a4 <MVM_interp_run@@Base+0xb644>
  7f60de:	xchg   %ax,%ax
  7f60e0:	mov    0x30(%rsp),%rax
  7f60e5:	movzwl 0x4(%r12),%ecx
  7f60eb:	mov    (%rax,%rcx,8),%rdx
  7f60ef:	test   %rdx,%rdx
  7f60f2:	je     7f6152 <MVM_interp_run@@Base+0xc4f2>
  7f60f4:	movzwl 0x6(%r12),%ecx
  7f60fa:	mov    (%rax,%rcx,8),%rbx
  7f60fe:	movzwl 0x2(%r12),%ecx
  7f6104:	mov    (%rax,%rcx,8),%rsi
  7f6108:	mov    %r15,%rdi
  7f610b:	vzeroupper
  7f610e:	call   92aa50 <MVM_unicode_codepoint_get_property_int@@Base+0x20>
  7f6113:	cltq
  7f6115:	xor    %ecx,%ecx
  7f6117:	cmp    %rax,%rbx
  7f611a:	sete   %al
  7f611d:	mov    %al,%cl
  7f611f:	mov    0x30(%rsp),%rax
  7f6124:	mov    0x28(%rsp),%r12
  7f6129:	movzwl (%r12),%edx
  7f612e:	mov    %rcx,(%rax,%rdx,8)
  7f6132:	mov    0x28(%rsp),%rax
  7f6137:	lea    0x8(%rax),%rcx
  7f613b:	add    $0xa,%rax
  7f613f:	mov    %rax,%r12
  7f6142:	movzwl (%rcx),%eax
  7f6145:	mov    %r12,0x28(%rsp)
  7f614a:	mov    %eax,%r13d
  7f614d:	jmp    *0x0(%rbp,%r13,8)
  7f6152:	xor    %ecx,%ecx
  7f6154:	movzwl (%r12),%edx
  7f6159:	mov    %rcx,(%rax,%rdx,8)
  7f615d:	mov    0x28(%rsp),%rax
  7f6162:	lea    0x8(%rax),%rcx
  7f6166:	add    $0xa,%rax
  7f616a:	mov    %rax,%r12
  7f616d:	movzwl (%rcx),%eax
  7f6170:	mov    %r12,0x28(%rsp)
  7f6175:	mov    %eax,%r13d
  7f6178:	jmp    *0x0(%rbp,%r13,8)
  7f617d:	nopl   (%rax)
  7f6180:	mov    0x30(%rsp),%rax
  7f6185:	movzwl 0x2(%r12),%ecx
  7f618b:	mov    (%rax,%rcx,8),%rsi
  7f618f:	movzwl 0x4(%r12),%ecx
  7f6195:	mov    (%rax,%rcx,8),%rdx
  7f6199:	movzwl 0x6(%r12),%ecx
  7f619f:	mov    (%rax,%rcx,8),%rcx
  7f61a3:	movzwl 0x8(%r12),%edi
  7f61a9:	mov    (%rax,%rdi,8),%r8
  7f61ad:	movzwl 0xa(%r12),%edi
  7f61b3:	mov    (%rax,%rdi,8),%r9
  7f61b7:	movzwl 0xc(%r12),%edi
  7f61bd:	mov    (%rax,%rdi,8),%rax
  7f61c1:	mov    %rsp,%rdi
  7f61c4:	mov    %rax,(%rdi)
  7f61c7:	mov    %r15,%rdi
  7f61ca:	vzeroupper
  7f61cd:	call   9d0500 <MVM_nativecall_build@plt>
  7f61d2:	mov    0x30(%rsp),%rax
  7f61d7:	mov    0x28(%rsp),%rcx
  7f61dc:	movzwl (%rcx),%ecx
  7f61df:	movq   $0x0,(%rax,%rcx,8)
  7f61e7:	mov    0x28(%rsp),%rax
  7f61ec:	lea    0xe(%rax),%rcx
  7f61f0:	add    $0x10,%rax
  7f61f4:	mov    %rax,%r12
  7f61f7:	movzwl (%rcx),%eax
  7f61fa:	mov    %r12,0x28(%rsp)
  7f61ff:	mov    %eax,%r13d
  7f6202:	jmp    *0x0(%rbp,%r13,8)
  7f6207:	mov    0x30(%rsp),%rax
  7f620c:	movzwl 0x2(%r12),%ecx
  7f6212:	mov    (%rax,%rcx,8),%rsi
  7f6216:	movzwl 0x4(%r12),%ecx
  7f621c:	mov    (%rax,%rcx,8),%rdx
  7f6220:	movzwl 0x6(%r12),%ecx
  7f6226:	mov    (%rax,%rcx,8),%rcx
  7f622a:	mov    %r15,%rdi
  7f622d:	vzeroupper
  7f6230:	call   9d0510 <MVM_nativecall_invoke@plt>
  7f6235:	jmp    7f3d83 <MVM_interp_run@@Base+0xa123>
  7f623a:	mov    0x30(%rsp),%rax
  7f623f:	movzwl (%r12),%ecx
  7f6244:	mov    (%rax,%rcx,8),%rdx
  7f6248:	testb  $0x1,0xc(%rdx)
  7f624c:	jne    7f6309 <MVM_interp_run@@Base+0xc6a9>
  7f6252:	movl   $0x0,0xc0(%rsp)
  7f625d:	vxorps %xmm0,%xmm0,%xmm0
  7f6261:	vmovaps %xmm0,0xa0(%rsp)
  7f626a:	movq   $0x0,0xb0(%rsp)
  7f6276:	cs nopw 0x0(%rax,%rax,1)
  7f6280:	lea    0xa0(%rsp),%rsi
  7f6288:	mov    %r15,%rdi
  7f628b:	vzeroupper
  7f628e:	call   820530 <MVM_nativecall_refresh@@Base+0xd0>
  7f6293:	mov    0xa8(%rsp),%rax
  7f629b:	test   %rax,%rax
  7f629e:	je     7f62bb <MVM_interp_run@@Base+0xc65b>
  7f62a0:	mov    0xa0(%rsp),%rcx
  7f62a8:	lea    -0x1(%rax),%rdx
  7f62ac:	mov    %rdx,0xa8(%rsp)
  7f62b4:	mov    -0x8(%rcx,%rax,8),%rdx
  7f62b9:	jmp    7f6280 <MVM_interp_run@@Base+0xc620>
  7f62bb:	mov    0xa0(%rsp),%rdi
  7f62c3:	call   9cca80 <mi_free@plt>
  7f62c8:	cmpl   $0x0,0xc0(%rsp)
  7f62d0:	je     7f6309 <MVM_interp_run@@Base+0xc6a9>
  7f62d2:	mov    0xb8(%rsp),%rax
  7f62da:	test   %rax,%rax
  7f62dd:	je     7f6309 <MVM_interp_run@@Base+0xc6a9>
  7f62df:	cmpb   $0x0,(%rax)
  7f62e2:	js     7f6301 <MVM_interp_run@@Base+0xc6a1>
  7f62e4:	movzbl 0x14(%rax),%ecx
  7f62e8:	movzbl 0x17(%rax),%edx
  7f62ec:	mov    $0x1,%esi
  7f62f1:	shlx   %ecx,%esi,%ecx
  7f62f6:	add    %edx,%ecx
  7f62f8:	dec    %ecx
  7f62fa:	shl    $0x4,%rcx
  7f62fe:	sub    %rcx,%rax
  7f6301:	mov    %rax,%rdi
  7f6304:	call   9cca80 <mi_free@plt>
  7f6309:	mov    0x28(%rsp),%rax
  7f630e:	lea    0x2(%rax),%rcx
  7f6312:	add    $0x4,%rax
  7f6316:	mov    %rax,%r12
  7f6319:	movzwl (%rcx),%eax
  7f631c:	mov    %r12,0x28(%rsp)
  7f6321:	mov    %eax,%r13d
  7f6324:	jmp    *0x0(%rbp,%r13,8)
  7f6329:	nopl   0x0(%rax)
  7f6330:	mov    0x30(%rsp),%rax
  7f6335:	movzwl (%r12),%ecx
  7f633a:	mov    (%rax,%rcx,8),%rsi
  7f633e:	mov    %r15,%rdi
  7f6341:	vzeroupper
  7f6344:	call   9d0520 <MVM_thread_run@plt>
  7f6349:	mov    0x28(%rsp),%rax
  7f634e:	lea    0x2(%rax),%rcx
  7f6352:	add    $0x4,%rax
  7f6356:	mov    %rax,%r12
  7f6359:	movzwl (%rcx),%eax
  7f635c:	mov    %r12,0x28(%rsp)
  7f6361:	mov    %eax,%r13d
  7f6364:	jmp    *0x0(%rbp,%r13,8)
  7f6369:	mov    0x30(%rsp),%rax
  7f636e:	movzwl 0x2(%r12),%ecx
  7f6374:	mov    (%rax,%rcx,8),%rcx
  7f6378:	mov    0x10(%rcx),%rdx
  7f637c:	mov    0x10(%rdx),%rdx
  7f6380:	cmpl   $0xe,0x1c8(%rdx)
  7f6387:	jne    7f63bb <MVM_interp_run@@Base+0xc75b>
  7f6389:	testb  $0x1,0xc(%rcx)
  7f638d:	jne    7f63bb <MVM_interp_run@@Base+0xc75b>
  7f638f:	mov    0x48(%rcx),%ecx
  7f6392:	movzwl (%r12),%edx
  7f6397:	mov    %rcx,(%rax,%rdx,8)
  7f639b:	mov    0x28(%rsp),%rax
  7f63a0:	lea    0x4(%rax),%rcx
  7f63a4:	add    $0x6,%rax
  7f63a8:	mov    %rax,%r12
  7f63ab:	movzwl (%rcx),%eax
  7f63ae:	mov    %r12,0x28(%rsp)
  7f63b3:	mov    %eax,%r13d
  7f63b6:	jmp    *0x0(%rbp,%r13,8)
  7f63bb:	lea    -0x590a62(%rip),%rsi        # 265960 <MVM_running_threads_context@@Base+0x225938>
  7f63c2:	xor    %eax,%eax
  7f63c4:	mov    %r15,%rdi
  7f63c7:	vzeroupper
  7f63ca:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7f63cf:	nop
  7f63d0:	vzeroupper
  7f63d3:	call   9ccb10 <sched_yield@plt>
  7f63d8:	mov    0x28(%rsp),%rax
  7f63dd:	lea    0x2(%rax),%r12
  7f63e1:	movzwl (%rax),%eax
  7f63e4:	mov    %r12,0x28(%rsp)
  7f63e9:	mov    %eax,%r13d
  7f63ec:	jmp    *0x0(%rbp,%r13,8)
  7f63f1:	mov    0x8(%r15),%rax
  7f63f5:	mov    0x30(%rsp),%rcx
  7f63fa:	movzwl (%r12),%edx
  7f63ff:	mov    %rax,(%rcx,%rdx,8)
  7f6403:	mov    0x28(%rsp),%rax
  7f6408:	lea    0x2(%rax),%rcx
  7f640c:	add    $0x4,%rax
  7f6410:	mov    %rax,%r12
  7f6413:	movzwl (%rcx),%eax
  7f6416:	mov    %r12,0x28(%rsp)
  7f641b:	mov    %eax,%r13d
  7f641e:	jmp    *0x0(%rbp,%r13,8)
  7f6423:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f6430:	mov    0x30(%rsp),%rax
  7f6435:	movzwl (%r12),%ecx
  7f643a:	mov    (%rax,%rcx,8),%rsi
  7f643e:	mov    %r15,%rdi
  7f6441:	vzeroupper
  7f6444:	call   9d0530 <MVM_reentrantmutex_lock_checked@plt>
  7f6449:	mov    0x28(%rsp),%rax
  7f644e:	lea    0x2(%rax),%rcx
  7f6452:	add    $0x4,%rax
  7f6456:	mov    %rax,%r12
  7f6459:	movzwl (%rcx),%eax
  7f645c:	mov    %r12,0x28(%rsp)
  7f6461:	mov    %eax,%r13d
  7f6464:	jmp    *0x0(%rbp,%r13,8)
  7f6469:	nopl   0x0(%rax)
  7f6470:	mov    0x30(%rsp),%rax
  7f6475:	movzwl (%r12),%ecx
  7f647a:	mov    (%rax,%rcx,8),%rax
  7f647e:	mov    0x10(%rax),%rcx
  7f6482:	mov    0x10(%rcx),%rcx
  7f6486:	cmpl   $0x1f,0x1c8(%rcx)
  7f648d:	jne    7f64e2 <MVM_interp_run@@Base+0xc882>
  7f648f:	testb  $0x1,0xc(%rax)
  7f6493:	jne    7f64e2 <MVM_interp_run@@Base+0xc882>
  7f6495:	mov    0x20(%rax),%rcx
  7f6499:	mov    (%r15),%edx
  7f649c:	cmp    %rdx,%rcx
  7f649f:	jne    7f64ee <MVM_interp_run@@Base+0xc88e>
  7f64a1:	lock decq 0x28(%rax)
  7f64a6:	jne    7f6309 <MVM_interp_run@@Base+0xc6a9>
  7f64ac:	xor    %ecx,%ecx
  7f64ae:	xchg   %rcx,0x20(%rax)
  7f64b2:	mov    0x18(%rax),%rdi
  7f64b6:	vzeroupper
  7f64b9:	call   9ccb40 <uv_mutex_unlock@plt>
  7f64be:	decq   0x18(%r15)
  7f64c2:	mov    0x28(%rsp),%rax
  7f64c7:	lea    0x2(%rax),%rcx
  7f64cb:	add    $0x4,%rax
  7f64cf:	mov    %rax,%r12
  7f64d2:	movzwl (%rcx),%eax
  7f64d5:	mov    %r12,0x28(%rsp)
  7f64da:	mov    %eax,%r13d
  7f64dd:	jmp    *0x0(%rbp,%r13,8)
  7f64e2:	lea    -0x5b55d4(%rip),%rsi        # 240f15 <MVM_running_threads_context@@Base+0x200eed>
  7f64e9:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f64ee:	lea    -0x5b1441(%rip),%rsi        # 2450b4 <MVM_running_threads_context@@Base+0x20508c>
  7f64f5:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f64fa:	nopw   0x0(%rax,%rax,1)
  7f6500:	mov    0x30(%rsp),%rax
  7f6505:	movzwl (%r12),%ecx
  7f650a:	mov    (%rax,%rcx,8),%rax
  7f650e:	mov    0x10(%rax),%rcx
  7f6512:	mov    0x10(%rcx),%rdx
  7f6516:	cmpl   $0x21,0x1c8(%rdx)
  7f651d:	jne    7f6612 <MVM_interp_run@@Base+0xc9b2>
  7f6523:	testb  $0x1,0xc(%rax)
  7f6527:	jne    7f6612 <MVM_interp_run@@Base+0xc9b2>
  7f652d:	mov    %rax,0xa0(%rsp)
  7f6535:	mov    0x60(%r15),%eax
  7f6539:	cmp    $0xf,%rax
  7f653d:	ja     7f65e0 <MVM_interp_run@@Base+0xc980>
  7f6543:	mov    0x70(%r15),%rdx
  7f6547:	lea    0xa0(%rsp),%rsi
  7f654f:	mov    %rsi,(%rdx,%rax,8)
  7f6553:	inc    %eax
  7f6555:	mov    %eax,0x60(%r15)
  7f6559:	nopl   0x0(%rax)
  7f6560:	xor    %eax,%eax
  7f6562:	mov    $0x2,%ecx
  7f6567:	lock cmpxchg %rcx,0x40(%r15)
  7f656d:	je     7f65a0 <MVM_interp_run@@Base+0xc940>
  7f656f:	mov    $0xe,%ecx
  7f6574:	mov    $0x5,%eax
  7f6579:	lock cmpxchg %rcx,0x40(%r15)
  7f657f:	je     7f65a0 <MVM_interp_run@@Base+0xc940>
  7f6581:	mov    0x40(%r15),%rax
  7f6585:	cmp    $0x1,%rax
  7f6589:	jne    7f65f8 <MVM_interp_run@@Base+0xc998>
  7f658b:	mov    %r15,%rdi
  7f658e:	vzeroupper
  7f6591:	call   7ab4b0 <MVMP6str_get_str@@Base+0xf00>
  7f6596:	jmp    7f6560 <MVM_interp_run@@Base+0xc900>
  7f6598:	nopl   0x0(%rax,%rax,1)
  7f65a0:	mov    0xa0(%rsp),%rax
  7f65a8:	mov    0x18(%rax),%rdi
  7f65ac:	vzeroupper
  7f65af:	call   9cddc0 <uv_sem_wait@plt>
  7f65b4:	mov    %r15,%rdi
  7f65b7:	call   7b0fc0 <MVM_ptr_hash_fetch_and_delete@@Base+0x3030>
  7f65bc:	decl   0x60(%r15)
  7f65c0:	mov    0x28(%rsp),%rax
  7f65c5:	lea    0x2(%rax),%rcx
  7f65c9:	add    $0x4,%rax
  7f65cd:	mov    %rax,%r12
  7f65d0:	movzwl (%rcx),%eax
  7f65d3:	mov    %r12,0x28(%rsp)
  7f65d8:	mov    %eax,%r13d
  7f65db:	jmp    *0x0(%rbp,%r13,8)
  7f65e0:	lea    0xa0(%rsp),%rsi
  7f65e8:	mov    %r15,%rdi
  7f65eb:	vzeroupper
  7f65ee:	call   7aaf20 <MVMP6str_get_str@@Base+0x970>
  7f65f3:	jmp    7f6560 <MVM_interp_run@@Base+0xc900>
  7f65f8:	mov    0x40(%r15),%rdx
  7f65fc:	lea    -0x59a2e3(%rip),%rsi        # 25c320 <MVM_running_threads_context@@Base+0x21c2f8>
  7f6603:	xor    %eax,%eax
  7f6605:	mov    $0x13,%edi
  7f660a:	vzeroupper
  7f660d:	call   9ccb80 <MVM_panic@plt>
  7f6612:	mov    0x1c0(%rdx),%rdx
  7f6619:	mov    0x98(%rcx),%rax
  7f6620:	test   %rax,%rax
  7f6623:	lea    -0x420edb(%rip),%rcx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7f662a:	cmovne %rax,%rcx
  7f662e:	lea    -0x42896a(%rip),%rsi        # 3cdccb <MVM_running_threads_context@@Base+0x38dca3>
  7f6635:	jmp    7ea1ac <MVM_interp_run@@Base+0x54c>
  7f663a:	mov    0x30(%rsp),%rax
  7f663f:	movzwl 0x2(%r12),%ecx
  7f6645:	mov    (%rax,%rcx,8),%rax
  7f6649:	mov    0x10(%rax),%rcx
  7f664d:	mov    0x10(%rcx),%rdx
  7f6651:	cmpl   $0x21,0x1c8(%rdx)
  7f6658:	jne    7f667c <MVM_interp_run@@Base+0xca1c>
  7f665a:	testb  $0x1,0xc(%rax)
  7f665e:	jne    7f667c <MVM_interp_run@@Base+0xca1c>
  7f6660:	mov    0x18(%rax),%rdi
  7f6664:	vzeroupper
  7f6667:	call   9ce850 <uv_sem_trywait@plt>
  7f666c:	xor    %ecx,%ecx
  7f666e:	test   %eax,%eax
  7f6670:	sete   %al
  7f6673:	mov    %al,%cl
  7f6675:	mov    %ecx,%eax
  7f6677:	jmp    7f6e8f <MVM_interp_run@@Base+0xd22f>
  7f667c:	mov    0x1c0(%rdx),%rdx
  7f6683:	mov    0x98(%rcx),%rax
  7f668a:	test   %rax,%rax
  7f668d:	lea    -0x420f45(%rip),%rcx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7f6694:	cmovne %rax,%rcx
  7f6698:	lea    -0x428a1e(%rip),%rsi        # 3cdc81 <MVM_running_threads_context@@Base+0x38dc59>
  7f669f:	jmp    7ea1ac <MVM_interp_run@@Base+0x54c>
  7f66a4:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f66b0:	mov    0x30(%rsp),%rax
  7f66b5:	movzwl (%r12),%ecx
  7f66ba:	mov    (%rax,%rcx,8),%rax
  7f66be:	mov    0x10(%rax),%rcx
  7f66c2:	mov    0x10(%rcx),%rdx
  7f66c6:	cmpl   $0x21,0x1c8(%rdx)
  7f66cd:	jne    7f6701 <MVM_interp_run@@Base+0xcaa1>
  7f66cf:	testb  $0x1,0xc(%rax)
  7f66d3:	jne    7f6701 <MVM_interp_run@@Base+0xcaa1>
  7f66d5:	mov    0x18(%rax),%rdi
  7f66d9:	vzeroupper
  7f66dc:	call   9cddf0 <uv_sem_post@plt>
  7f66e1:	mov    0x28(%rsp),%rax
  7f66e6:	lea    0x2(%rax),%rcx
  7f66ea:	add    $0x4,%rax
  7f66ee:	mov    %rax,%r12
  7f66f1:	movzwl (%rcx),%eax
  7f66f4:	mov    %r12,0x28(%rsp)
  7f66f9:	mov    %eax,%r13d
  7f66fc:	jmp    *0x0(%rbp,%r13,8)
  7f6701:	mov    0x1c0(%rdx),%rdx
  7f6708:	mov    0x98(%rcx),%rax
  7f670f:	test   %rax,%rax
  7f6712:	lea    -0x420fca(%rip),%rcx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7f6719:	cmovne %rax,%rcx
  7f671d:	lea    -0x428aea(%rip),%rsi        # 3cdc3a <MVM_running_threads_context@@Base+0x38dc12>
  7f6724:	jmp    7ea1ac <MVM_interp_run@@Base+0x54c>
  7f6729:	mov    0x30(%rsp),%rax
  7f672e:	movzwl 0x2(%r12),%ecx
  7f6734:	mov    (%rax,%rcx,8),%rsi
  7f6738:	mov    0x10(%rsi),%rcx
  7f673c:	mov    0x10(%rcx),%rdx
  7f6740:	cmpl   $0x1f,0x1c8(%rdx)
  7f6747:	jne    7f6769 <MVM_interp_run@@Base+0xcb09>
  7f6749:	testb  $0x1,0xc(%rsi)
  7f674d:	jne    7f6769 <MVM_interp_run@@Base+0xcb09>
  7f674f:	movzwl 0x4(%r12),%ecx
  7f6755:	mov    (%rax,%rcx,8),%rdx
  7f6759:	mov    %r15,%rdi
  7f675c:	vzeroupper
  7f675f:	call   9d0540 <MVM_conditionvariable_from_lock@plt>
  7f6764:	jmp    7f52a4 <MVM_interp_run@@Base+0xb644>
  7f6769:	mov    0x1c0(%rdx),%rdx
  7f6770:	mov    0x98(%rcx),%rax
  7f6777:	test   %rax,%rax
  7f677a:	lea    -0x421032(%rip),%rcx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7f6781:	cmovne %rax,%rcx
  7f6785:	lea    -0x428f40(%rip),%rsi        # 3cd84c <MVM_running_threads_context@@Base+0x38d824>
  7f678c:	jmp    7ea1ac <MVM_interp_run@@Base+0x54c>
  7f6791:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f67a0:	mov    0x30(%rsp),%rax
  7f67a5:	movzwl (%r12),%ecx
  7f67aa:	mov    (%rax,%rcx,8),%rsi
  7f67ae:	mov    0x10(%rsi),%rax
  7f67b2:	mov    0x10(%rax),%rcx
  7f67b6:	cmpl   $0x20,0x1c8(%rcx)
  7f67bd:	jne    7f67f0 <MVM_interp_run@@Base+0xcb90>
  7f67bf:	testb  $0x1,0xc(%rsi)
  7f67c3:	jne    7f67f0 <MVM_interp_run@@Base+0xcb90>
  7f67c5:	mov    %r15,%rdi
  7f67c8:	vzeroupper
  7f67cb:	call   9d0550 <MVM_conditionvariable_wait@plt>
  7f67d0:	mov    0x28(%rsp),%rax
  7f67d5:	lea    0x2(%rax),%rcx
  7f67d9:	add    $0x4,%rax
  7f67dd:	mov    %rax,%r12
  7f67e0:	movzwl (%rcx),%eax
  7f67e3:	mov    %r12,0x28(%rsp)
  7f67e8:	mov    %eax,%r13d
  7f67eb:	jmp    *0x0(%rbp,%r13,8)
  7f67f0:	mov    0x1c0(%rcx),%rdx
  7f67f7:	mov    0x98(%rax),%rax
  7f67fe:	test   %rax,%rax
  7f6801:	lea    -0x4210b9(%rip),%rcx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7f6808:	cmovne %rax,%rcx
  7f680c:	lea    -0x428b01(%rip),%rsi        # 3cdd12 <MVM_running_threads_context@@Base+0x38dcea>
  7f6813:	jmp    7ea1ac <MVM_interp_run@@Base+0x54c>
  7f6818:	nopl   0x0(%rax,%rax,1)
  7f6820:	mov    0x30(%rsp),%rax
  7f6825:	movzwl (%r12),%ecx
  7f682a:	mov    (%rax,%rcx,8),%rax
  7f682e:	mov    0x10(%rax),%rcx
  7f6832:	mov    0x10(%rcx),%rdx
  7f6836:	cmpl   $0x20,0x1c8(%rdx)
  7f683d:	jne    7f6871 <MVM_interp_run@@Base+0xcc11>
  7f683f:	testb  $0x1,0xc(%rax)
  7f6843:	jne    7f6871 <MVM_interp_run@@Base+0xcc11>
  7f6845:	mov    0x20(%rax),%rdi
  7f6849:	vzeroupper
  7f684c:	call   9cdd20 <uv_cond_signal@plt>
  7f6851:	mov    0x28(%rsp),%rax
  7f6856:	lea    0x2(%rax),%rcx
  7f685a:	add    $0x4,%rax
  7f685e:	mov    %rax,%r12
  7f6861:	movzwl (%rcx),%eax
  7f6864:	mov    %r12,0x28(%rsp)
  7f6869:	mov    %eax,%r13d
  7f686c:	jmp    *0x0(%rbp,%r13,8)
  7f6871:	mov    0x1c0(%rdx),%rdx
  7f6878:	mov    0x98(%rcx),%rax
  7f687f:	test   %rax,%rax
  7f6882:	lea    -0x42113a(%rip),%rcx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7f6889:	cmovne %rax,%rcx
  7f688d:	lea    -0x428ae3(%rip),%rsi        # 3cddb1 <MVM_running_threads_context@@Base+0x38dd89>
  7f6894:	jmp    7ea1ac <MVM_interp_run@@Base+0x54c>
  7f6899:	nopl   0x0(%rax)
  7f68a0:	mov    0x30(%rsp),%rax
  7f68a5:	movzwl (%r12),%ecx
  7f68aa:	mov    (%rax,%rcx,8),%rax
  7f68ae:	mov    0x10(%rax),%rcx
  7f68b2:	mov    0x10(%rcx),%rdx
  7f68b6:	cmpl   $0x20,0x1c8(%rdx)
  7f68bd:	jne    7f68f1 <MVM_interp_run@@Base+0xcc91>
  7f68bf:	testb  $0x1,0xc(%rax)
  7f68c3:	jne    7f68f1 <MVM_interp_run@@Base+0xcc91>
  7f68c5:	mov    0x20(%rax),%rdi
  7f68c9:	vzeroupper
  7f68cc:	call   9ccb50 <uv_cond_broadcast@plt>
  7f68d1:	mov    0x28(%rsp),%rax
  7f68d6:	lea    0x2(%rax),%rcx
  7f68da:	add    $0x4,%rax
  7f68de:	mov    %rax,%r12
  7f68e1:	movzwl (%rcx),%eax
  7f68e4:	mov    %r12,0x28(%rsp)
  7f68e9:	mov    %eax,%r13d
  7f68ec:	jmp    *0x0(%rbp,%r13,8)
  7f68f1:	mov    0x1c0(%rdx),%rdx
  7f68f8:	mov    0x98(%rcx),%rax
  7f68ff:	test   %rax,%rax
  7f6902:	lea    -0x4211ba(%rip),%rcx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7f6909:	cmovne %rax,%rcx
  7f690d:	lea    -0x428bb5(%rip),%rsi        # 3cdd5f <MVM_running_threads_context@@Base+0x38dd37>
  7f6914:	jmp    7ea1ac <MVM_interp_run@@Base+0x54c>
  7f6919:	mov    0x30(%rsp),%rax
  7f691e:	movzwl 0x2(%r12),%ecx
  7f6924:	mov    (%rax,%rcx,8),%rsi
  7f6928:	mov    0x10(%rsi),%rax
  7f692c:	mov    0x10(%rax),%rcx
  7f6930:	cmpl   $0x22,0x1c8(%rcx)
  7f6937:	jne    7f694f <MVM_interp_run@@Base+0xccef>
  7f6939:	testb  $0x1,0xc(%rsi)
  7f693d:	jne    7f694f <MVM_interp_run@@Base+0xccef>
  7f693f:	mov    %r15,%rdi
  7f6942:	vzeroupper
  7f6945:	call   9d0560 <MVM_concblockingqueue_poll@plt>
  7f694a:	jmp    7f6e8f <MVM_interp_run@@Base+0xd22f>
  7f694f:	mov    0x1c0(%rcx),%rdx
  7f6956:	mov    0x98(%rax),%rax
  7f695d:	test   %rax,%rax
  7f6960:	lea    -0x421218(%rip),%rcx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7f6967:	cmovne %rax,%rcx
  7f696b:	lea    -0x428d86(%rip),%rsi        # 3cdbec <MVM_running_threads_context@@Base+0x38dbc4>
  7f6972:	jmp    7ea1ac <MVM_interp_run@@Base+0x54c>
  7f6977:	lea    -0x5a1877(%rip),%rsi        # 255107 <MVM_running_threads_context@@Base+0x2150df>
  7f697e:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f6983:	mov    0x30(%rsp),%rax
  7f6988:	movzwl 0x2(%r12),%ecx
  7f698e:	mov    (%rax,%rcx,8),%rsi
  7f6992:	mov    0x10(%rsi),%rax
  7f6996:	mov    0x10(%rax),%rcx
  7f699a:	testb  $0x1,0xc(%rsi)
  7f699e:	jne    7f69be <MVM_interp_run@@Base+0xcd5e>
  7f69a0:	cmpl   $0x10,0x1c8(%rcx)
  7f69a7:	jne    7f69be <MVM_interp_run@@Base+0xcd5e>
  7f69a9:	mov    %r15,%rdi
  7f69ac:	mov    $0x3,%edx
  7f69b1:	vzeroupper
  7f69b4:	call   9cffc0 <MVM_context_apply_traversal@plt>
  7f69b9:	jmp    7f6e8f <MVM_interp_run@@Base+0xd22f>
  7f69be:	mov    0x1c0(%rcx),%rdx
  7f69c5:	mov    0x98(%rax),%rax
  7f69cc:	test   %rax,%rax
  7f69cf:	lea    -0x421287(%rip),%rcx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7f69d6:	cmovne %rax,%rcx
  7f69da:	lea    -0x4290ec(%rip),%rsi        # 3cd8f5 <MVM_running_threads_context@@Base+0x38d8cd>
  7f69e1:	xor    %eax,%eax
  7f69e3:	mov    %r15,%rdi
  7f69e6:	vzeroupper
  7f69e9:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7f69ee:	mov    0x30(%rsp),%rax
  7f69f3:	movzwl 0x2(%r12),%ecx
  7f69f9:	mov    (%rax,%rcx,8),%rsi
  7f69fd:	mov    0x10(%rsi),%rax
  7f6a01:	mov    0x10(%rax),%rcx
  7f6a05:	testb  $0x1,0xc(%rsi)
  7f6a09:	jne    7f6a29 <MVM_interp_run@@Base+0xcdc9>
  7f6a0b:	cmpl   $0x10,0x1c8(%rcx)
  7f6a12:	jne    7f6a29 <MVM_interp_run@@Base+0xcdc9>
  7f6a14:	mov    %r15,%rdi
  7f6a17:	mov    $0x4,%edx
  7f6a1c:	vzeroupper
  7f6a1f:	call   9cffc0 <MVM_context_apply_traversal@plt>
  7f6a24:	jmp    7f6e8f <MVM_interp_run@@Base+0xd22f>
  7f6a29:	mov    0x1c0(%rcx),%rdx
  7f6a30:	mov    0x98(%rax),%rax
  7f6a37:	test   %rax,%rax
  7f6a3a:	lea    -0x4212f2(%rip),%rcx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7f6a41:	cmovne %rax,%rcx
  7f6a45:	lea    -0x4291b0(%rip),%rsi        # 3cd89c <MVM_running_threads_context@@Base+0x38d874>
  7f6a4c:	xor    %eax,%eax
  7f6a4e:	mov    %r15,%rdi
  7f6a51:	vzeroupper
  7f6a54:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7f6a59:	mov    0x30(%rsp),%rax
  7f6a5e:	movzwl 0x2(%r12),%ecx
  7f6a64:	mov    (%rax,%rcx,8),%rsi
  7f6a68:	movzwl 0x4(%r12),%ecx
  7f6a6e:	mov    (%rax,%rcx,8),%rdx
  7f6a72:	movzwl 0x6(%r12),%ecx
  7f6a78:	mov    (%rax,%rcx,8),%rcx
  7f6a7c:	movzwl 0x8(%r12),%edi
  7f6a82:	mov    (%rax,%rdi,8),%r8
  7f6a86:	movzwl 0xa(%r12),%edi
  7f6a8c:	mov    (%rax,%rdi,8),%r9
  7f6a90:	mov    %r15,%rdi
  7f6a93:	vzeroupper
  7f6a96:	call   9d0570 <MVM_io_timer_create@plt>
  7f6a9b:	jmp    7f4493 <MVM_interp_run@@Base+0xa833>
  7f6aa0:	mov    0x30(%rsp),%rax
  7f6aa5:	movzwl (%r12),%ecx
  7f6aaa:	mov    (%rax,%rcx,8),%rsi
  7f6aae:	xor    %eax,%eax
  7f6ab0:	mov    %eax,%ecx
  7f6ab2:	mov    %r15,%rdi
  7f6ab5:	mov    %rcx,%rdx
  7f6ab8:	vzeroupper
  7f6abb:	call   9d0580 <MVM_io_eventloop_cancel_work@plt>
  7f6ac0:	mov    0x28(%rsp),%rax
  7f6ac5:	lea    0x2(%rax),%rcx
  7f6ac9:	add    $0x4,%rax
  7f6acd:	mov    %rax,%r12
  7f6ad0:	movzwl (%rcx),%eax
  7f6ad3:	mov    %r12,0x28(%rsp)
  7f6ad8:	mov    %eax,%r13d
  7f6adb:	jmp    *0x0(%rbp,%r13,8)
  7f6ae0:	mov    0x30(%rsp),%rax
  7f6ae5:	movzwl 0x2(%r12),%ecx
  7f6aeb:	mov    (%rax,%rcx,8),%rsi
  7f6aef:	movzwl 0x4(%r12),%ecx
  7f6af5:	mov    (%rax,%rcx,8),%rdx
  7f6af9:	movzwl 0x6(%r12),%ecx
  7f6aff:	mov    (%rax,%rcx,8),%rcx
  7f6b03:	movzwl 0x8(%r12),%edi
  7f6b09:	mov    (%rax,%rdi,8),%r8
  7f6b0d:	movzwl 0xa(%r12),%edi
  7f6b13:	mov    (%rax,%rdi,8),%r9
  7f6b17:	movzwl 0xc(%r12),%edi
  7f6b1d:	mov    (%rax,%rdi,8),%rax
  7f6b21:	mov    %rsp,%rdi
  7f6b24:	mov    %rax,(%rdi)
  7f6b27:	mov    %r15,%rdi
  7f6b2a:	vzeroupper
  7f6b2d:	call   9d0590 <MVM_io_signal_handle@plt>
  7f6b32:	mov    0x30(%rsp),%rcx
  7f6b37:	mov    0x28(%rsp),%rdx
  7f6b3c:	movzwl (%rdx),%edx
  7f6b3f:	mov    %rax,(%rcx,%rdx,8)
  7f6b43:	mov    0x28(%rsp),%rax
  7f6b48:	lea    0xe(%rax),%rcx
  7f6b4c:	add    $0x10,%rax
  7f6b50:	mov    %rax,%r12
  7f6b53:	movzwl (%rcx),%eax
  7f6b56:	mov    %r12,0x28(%rsp)
  7f6b5b:	mov    %eax,%r13d
  7f6b5e:	jmp    *0x0(%rbp,%r13,8)
  7f6b63:	mov    0x30(%rsp),%rax
  7f6b68:	movzwl 0x2(%r12),%ecx
  7f6b6e:	mov    (%rax,%rcx,8),%rsi
  7f6b72:	movzwl 0x4(%r12),%ecx
  7f6b78:	mov    (%rax,%rcx,8),%rdx
  7f6b7c:	movzwl 0x6(%r12),%ecx
  7f6b82:	mov    (%rax,%rcx,8),%rcx
  7f6b86:	movzwl 0x8(%r12),%edi
  7f6b8c:	mov    (%rax,%rdi,8),%r8
  7f6b90:	mov    %r15,%rdi
  7f6b93:	vzeroupper
  7f6b96:	call   9d05a0 <MVM_io_file_watch@plt>
  7f6b9b:	jmp    7f71a5 <MVM_interp_run@@Base+0xd545>
  7f6ba0:	mov    0x30(%rsp),%rax
  7f6ba5:	movzwl 0x2(%r12),%ecx
  7f6bab:	mov    (%rax,%rcx,8),%rsi
  7f6baf:	movzwl 0x4(%r12),%ecx
  7f6bb5:	mov    (%rax,%rcx,8),%rdx
  7f6bb9:	movzwl 0x6(%r12),%ecx
  7f6bbf:	mov    (%rax,%rcx,8),%rcx
  7f6bc3:	movzwl 0x8(%r12),%edi
  7f6bc9:	mov    (%rax,%rdi,8),%r8
  7f6bcd:	movzwl 0xa(%r12),%edi
  7f6bd3:	mov    (%rax,%rdi,8),%r9
  7f6bd7:	mov    %r15,%rdi
  7f6bda:	vzeroupper
  7f6bdd:	call   9d05b0 <MVM_io_socket_connect_async@plt>
  7f6be2:	jmp    7f4493 <MVM_interp_run@@Base+0xa833>
  7f6be7:	mov    0x30(%rsp),%rax
  7f6bec:	movzwl 0x2(%r12),%ecx
  7f6bf2:	mov    (%rax,%rcx,8),%rsi
  7f6bf6:	movzwl 0x4(%r12),%ecx
  7f6bfc:	mov    (%rax,%rcx,8),%rdx
  7f6c00:	movzwl 0x6(%r12),%ecx
  7f6c06:	mov    (%rax,%rcx,8),%rcx
  7f6c0a:	movzwl 0x8(%r12),%edi
  7f6c10:	mov    (%rax,%rdi,8),%r8
  7f6c14:	movzwl 0xa(%r12),%edi
  7f6c1a:	mov    (%rax,%rdi,8),%r9d
  7f6c1e:	movzwl 0xc(%r12),%edi
  7f6c24:	mov    (%rax,%rdi,8),%rax
  7f6c28:	mov    %rsp,%rdi
  7f6c2b:	mov    %rax,(%rdi)
  7f6c2e:	mov    %r15,%rdi
  7f6c31:	vzeroupper
  7f6c34:	call   9d05c0 <MVM_io_socket_listen_async@plt>
  7f6c39:	jmp    7f6b32 <MVM_interp_run@@Base+0xced2>
  7f6c3e:	mov    0x30(%rsp),%rax
  7f6c43:	movzwl 0x2(%r12),%ecx
  7f6c49:	mov    (%rax,%rcx,8),%rsi
  7f6c4d:	movzwl 0x4(%r12),%ecx
  7f6c53:	mov    (%rax,%rcx,8),%rdx
  7f6c57:	movzwl 0x6(%r12),%ecx
  7f6c5d:	mov    (%rax,%rcx,8),%rcx
  7f6c61:	movzwl 0x8(%r12),%edi
  7f6c67:	mov    (%rax,%rdi,8),%r8
  7f6c6b:	movzwl 0xa(%r12),%edi
  7f6c71:	mov    (%rax,%rdi,8),%r9
  7f6c75:	mov    %r15,%rdi
  7f6c78:	vzeroupper
  7f6c7b:	call   9d05d0 <MVM_io_write_bytes_async@plt>
  7f6c80:	jmp    7f4493 <MVM_interp_run@@Base+0xa833>
  7f6c85:	mov    0x30(%rsp),%rax
  7f6c8a:	movzwl 0x2(%r12),%ecx
  7f6c90:	mov    (%rax,%rcx,8),%rsi
  7f6c94:	movzwl 0x4(%r12),%ecx
  7f6c9a:	mov    (%rax,%rcx,8),%rdx
  7f6c9e:	movzwl 0x6(%r12),%ecx
  7f6ca4:	mov    (%rax,%rcx,8),%rcx
  7f6ca8:	movzwl 0x8(%r12),%edi
  7f6cae:	mov    (%rax,%rdi,8),%r8
  7f6cb2:	movzwl 0xa(%r12),%edi
  7f6cb8:	mov    (%rax,%rdi,8),%r9
  7f6cbc:	mov    %r15,%rdi
  7f6cbf:	vzeroupper
  7f6cc2:	call   9d05e0 <MVM_io_read_bytes_async@plt>
  7f6cc7:	jmp    7f4493 <MVM_interp_run@@Base+0xa833>
  7f6ccc:	mov    0x1a8(%r15),%rax
  7f6cd3:	mov    0x30(%rax),%rax
  7f6cd7:	mov    %r12,%rcx
  7f6cda:	sub    0x48(%rsp),%rcx
  7f6cdf:	add    $0xfffffffffffffffe,%rcx
  7f6ce3:	movzbl 0x34(%rax),%edx
  7f6ce7:	sarx   %rdx,%rcx,%rcx
  7f6cec:	mov    0x28(%rax),%rax
  7f6cf0:	mov    %ecx,%ecx
  7f6cf2:	lea    (%rax,%rcx,8),%rsi
  7f6cf6:	mov    (%rax,%rcx,8),%rax
  7f6cfa:	mov    0x30(%rsp),%rcx
  7f6cff:	movzwl 0x2(%r12),%edx
  7f6d05:	mov    (%rcx,%rdx,8),%rdx
  7f6d09:	mov    %r15,%rdi
  7f6d0c:	vzeroupper
  7f6d0f:	call   *(%rax)
  7f6d11:	jmp    7f6e8f <MVM_interp_run@@Base+0xd22f>
  7f6d16:	cs nopw 0x0(%rax,%rax,1)
  7f6d20:	mov    0x30(%rsp),%rax
  7f6d25:	movzwl 0x2(%r12),%ecx
  7f6d2b:	mov    (%rax,%rcx,8),%rdx
  7f6d2f:	mov    0x1a8(%r15),%rax
  7f6d36:	mov    %rax,0xa0(%rsp)
  7f6d3e:	movq   $0x0,0xb8(%rsp)
  7f6d4a:	movw   $0x0,0xc2(%rsp)
  7f6d54:	movb   $0x0,0xc4(%rsp)
  7f6d5c:	movl   $0xfffffffe,0xb4(%rsp)
  7f6d67:	mov    0x60(%r15),%eax
  7f6d6b:	cmp    $0xf,%rax
  7f6d6f:	ja     7f6e40 <MVM_interp_run@@Base+0xd1e0>
  7f6d75:	mov    0x70(%r15),%rsi
  7f6d79:	lea    0xa0(%rsp),%rdi
  7f6d81:	mov    %rdi,(%rsi,%rax,8)
  7f6d85:	inc    %eax
  7f6d87:	mov    %eax,0x60(%r15)
  7f6d8b:	cmp    $0xf,%eax
  7f6d8e:	ja     7f6e66 <MVM_interp_run@@Base+0xd206>
  7f6d94:	mov    0x70(%r15),%rcx
  7f6d98:	mov    %eax,%esi
  7f6d9a:	lea    0xb8(%rsp),%rdi
  7f6da2:	mov    %rdi,(%rcx,%rsi,8)
  7f6da6:	inc    %eax
  7f6da8:	mov    %eax,0x60(%r15)
  7f6dac:	movw   $0x1,0xc0(%rsp)
  7f6db6:	lea    0xa0(%rsp),%rsi
  7f6dbe:	mov    %r15,%rdi
  7f6dc1:	mov    $0x8,%ecx
  7f6dc6:	vzeroupper
  7f6dc9:	call   9d0b10 <MVM_frame_lexical_lookup_using_frame_walker@plt>
  7f6dce:	test   %rax,%rax
  7f6dd1:	je     7f6e84 <MVM_interp_run@@Base+0xd224>
  7f6dd7:	mov    (%rax),%rsi
  7f6dda:	mov    0x30(%rsp),%rax
  7f6ddf:	mov    0x28(%rsp),%rcx
  7f6de4:	movzwl (%rcx),%ecx
  7f6de7:	mov    %rsi,(%rax,%rcx,8)
  7f6deb:	mov    0x1a8(%r15),%rax
  7f6df2:	cmpq   $0x0,0x70(%rax)
  7f6df7:	jne    7f6ea0 <MVM_interp_run@@Base+0xd240>
  7f6dfd:	cmpl   $0x0,0x94(%rax)
  7f6e04:	je     7f6ea0 <MVM_interp_run@@Base+0xd240>
  7f6e0a:	cmpq   $0x0,0x1f0(%r15)
  7f6e12:	je     7f6ea0 <MVM_interp_run@@Base+0xd240>
  7f6e18:	mov    %r15,%rdi
  7f6e1b:	call   9cfba0 <MVM_spesh_log_type@plt>
  7f6e20:	mov    0x28(%rsp),%rax
  7f6e25:	lea    0x4(%rax),%rcx
  7f6e29:	add    $0x6,%rax
  7f6e2d:	mov    %rax,%r12
  7f6e30:	movzwl (%rcx),%eax
  7f6e33:	mov    %r12,0x28(%rsp)
  7f6e38:	mov    %eax,%r13d
  7f6e3b:	jmp    *0x0(%rbp,%r13,8)
  7f6e40:	lea    0xa0(%rsp),%rsi
  7f6e48:	mov    %r15,%rdi
  7f6e4b:	mov    %rdx,%rbx
  7f6e4e:	vzeroupper
  7f6e51:	call   7aaf20 <MVMP6str_get_str@@Base+0x970>
  7f6e56:	mov    %rbx,%rdx
  7f6e59:	mov    0x60(%r15),%eax
  7f6e5d:	cmp    $0xf,%eax
  7f6e60:	jbe    7f6d94 <MVM_interp_run@@Base+0xd134>
  7f6e66:	mov    %r15,%rdi
  7f6e69:	lea    0xb8(%rsp),%rsi
  7f6e71:	mov    %rdx,%rbx
  7f6e74:	vzeroupper
  7f6e77:	call   7aaf20 <MVMP6str_get_str@@Base+0x970>
  7f6e7c:	mov    %rbx,%rdx
  7f6e7f:	jmp    7f6dac <MVM_interp_run@@Base+0xd14c>
  7f6e84:	mov    0x10(%r15),%rax
  7f6e88:	mov    0x708(%rax),%rax
  7f6e8f:	mov    0x30(%rsp),%rcx
  7f6e94:	mov    0x28(%rsp),%rdx
  7f6e99:	movzwl (%rdx),%edx
  7f6e9c:	mov    %rax,(%rcx,%rdx,8)
  7f6ea0:	mov    0x28(%rsp),%rax
  7f6ea5:	lea    0x4(%rax),%rcx
  7f6ea9:	add    $0x6,%rax
  7f6ead:	mov    %rax,%r12
  7f6eb0:	movzwl (%rcx),%eax
  7f6eb3:	mov    %r12,0x28(%rsp)
  7f6eb8:	mov    %eax,%r13d
  7f6ebb:	jmp    *0x0(%rbp,%r13,8)
  7f6ec0:	mov    0x10(%r15),%rax
  7f6ec4:	mov    0x4c0(%rax),%r14
  7f6ecb:	test   %r14,%r14
  7f6ece:	je     7f6efd <MVM_interp_run@@Base+0xd29d>
  7f6ed0:	mov    0x610(%rax),%r12
  7f6ed7:	mov    %r14,%rdi
  7f6eda:	vzeroupper
  7f6edd:	call   7a71e0 <uv_exepath@@Base+0x90>
  7f6ee2:	mov    %r15,%rdi
  7f6ee5:	mov    %r12,%rsi
  7f6ee8:	mov    %r14,%rdx
  7f6eeb:	mov    %rax,%rcx
  7f6eee:	call   9d1170 <MVM_string_utf8_c8_decode@plt>
  7f6ef3:	mov    0x28(%rsp),%r12
  7f6ef8:	jmp    7f63f5 <MVM_interp_run@@Base+0xc795>
  7f6efd:	mov    0x710(%rax),%rax
  7f6f04:	jmp    7f63f5 <MVM_interp_run@@Base+0xc795>
  7f6f09:	movswq 0x2(%r12),%rax
  7f6f0f:	mov    0x30(%rsp),%rcx
  7f6f14:	movzwl (%r12),%edx
  7f6f19:	jmp    7f6e9c <MVM_interp_run@@Base+0xd23c>
  7f6f1b:	movslq 0x2(%r12),%rax
  7f6f20:	mov    0x30(%rsp),%rcx
  7f6f25:	movzwl (%r12),%edx
  7f6f2a:	mov    %rax,(%rcx,%rdx,8)
  7f6f2e:	mov    0x28(%rsp),%rax
  7f6f33:	lea    0x6(%rax),%rcx
  7f6f37:	add    $0x8,%rax
  7f6f3b:	mov    %rax,%r12
  7f6f3e:	movzwl (%rcx),%eax
  7f6f41:	mov    %r12,0x28(%rsp)
  7f6f46:	mov    %eax,%r13d
  7f6f49:	jmp    *0x0(%rbp,%r13,8)
  7f6f4e:	mov    0x30(%rsp),%rax
  7f6f53:	movzwl 0x2(%r12),%ecx
  7f6f59:	mov    (%rax,%rcx,8),%rcx
  7f6f5d:	test   %rcx,%rcx
  7f6f60:	je     7f6fa0 <MVM_interp_run@@Base+0xd340>
  7f6f62:	mov    0x10(%r15),%rdx
  7f6f66:	xor    %esi,%esi
  7f6f68:	cmp    0x708(%rdx),%rcx
  7f6f6f:	setne  %cl
  7f6f72:	mov    %cl,%sil
  7f6f75:	mov    %esi,%ecx
  7f6f77:	movzwl (%r12),%edx
  7f6f7c:	mov    %rcx,(%rax,%rdx,8)
  7f6f80:	mov    0x28(%rsp),%rax
  7f6f85:	lea    0x4(%rax),%rcx
  7f6f89:	add    $0x6,%rax
  7f6f8d:	mov    %rax,%r12
  7f6f90:	movzwl (%rcx),%eax
  7f6f93:	mov    %r12,0x28(%rsp)
  7f6f98:	mov    %eax,%r13d
  7f6f9b:	jmp    *0x0(%rbp,%r13,8)
  7f6fa0:	xor    %ecx,%ecx
  7f6fa2:	movzwl (%r12),%edx
  7f6fa7:	mov    %rcx,(%rax,%rdx,8)
  7f6fab:	mov    0x28(%rsp),%rax
  7f6fb0:	lea    0x4(%rax),%rcx
  7f6fb4:	add    $0x6,%rax
  7f6fb8:	mov    %rax,%r12
  7f6fbb:	movzwl (%rcx),%eax
  7f6fbe:	mov    %r12,0x28(%rsp)
  7f6fc3:	mov    %eax,%r13d
  7f6fc6:	jmp    *0x0(%rbp,%r13,8)
  7f6fcb:	mov    0x1a8(%r15),%rbx
  7f6fd2:	mov    0x38(%rsp),%rsi
  7f6fd7:	mov    0x2(%r12),%eax
  7f6fdc:	mov    0x70(%rsi),%rcx
  7f6fe0:	mov    (%rcx,%rax,8),%rdx
  7f6fe4:	test   %rdx,%rdx
  7f6fe7:	jne    7f6ff9 <MVM_interp_run@@Base+0xd399>
  7f6fe9:	mov    %eax,%edx
  7f6feb:	mov    %r15,%rdi
  7f6fee:	vzeroupper
  7f6ff1:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7f6ff6:	mov    %rax,%rdx
  7f6ff9:	mov    %rbx,%rsi
  7f6ffc:	add    $0x40,%rsi
  7f7000:	mov    %r15,%rdi
  7f7003:	xor    %ecx,%ecx
  7f7005:	vzeroupper
  7f7008:	call   9cf780 <MVM_args_get_named_int@plt>
  7f700d:	mov    0x28(%rsp),%rcx
  7f7012:	test   $0xff00,%edx
  7f7018:	jne    7f705c <MVM_interp_run@@Base+0xd3fc>
  7f701a:	mov    0x1a8(%r15),%rbx
  7f7021:	mov    0x38(%rsp),%rsi
  7f7026:	mov    0x6(%rcx),%eax
  7f7029:	mov    0x70(%rsi),%rcx
  7f702d:	mov    (%rcx,%rax,8),%rdx
  7f7031:	test   %rdx,%rdx
  7f7034:	jne    7f7043 <MVM_interp_run@@Base+0xd3e3>
  7f7036:	mov    %eax,%edx
  7f7038:	mov    %r15,%rdi
  7f703b:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7f7040:	mov    %rax,%rdx
  7f7043:	mov    %rbx,%rsi
  7f7046:	add    $0x40,%rsi
  7f704a:	mov    %r15,%rdi
  7f704d:	mov    $0x1,%ecx
  7f7052:	call   9cf780 <MVM_args_get_named_int@plt>
  7f7057:	mov    0x28(%rsp),%rcx
  7f705c:	mov    0x30(%rsp),%rdx
  7f7061:	movzwl (%rcx),%ecx
  7f7064:	mov    %rax,(%rdx,%rcx,8)
  7f7068:	mov    0x28(%rsp),%rax
  7f706d:	lea    0xa(%rax),%rcx
  7f7071:	add    $0xc,%rax
  7f7075:	mov    %rax,%r12
  7f7078:	movzwl (%rcx),%eax
  7f707b:	mov    %r12,0x28(%rsp)
  7f7080:	mov    %eax,%r13d
  7f7083:	jmp    *0x0(%rbp,%r13,8)
  7f7088:	mov    0x1a8(%r15),%rbx
  7f708f:	mov    0x38(%rsp),%rsi
  7f7094:	mov    0x2(%r12),%eax
  7f7099:	mov    0x70(%rsi),%rcx
  7f709d:	mov    (%rcx,%rax,8),%rdx
  7f70a1:	test   %rdx,%rdx
  7f70a4:	jne    7f70b6 <MVM_interp_run@@Base+0xd456>
  7f70a6:	mov    %eax,%edx
  7f70a8:	mov    %r15,%rdi
  7f70ab:	vzeroupper
  7f70ae:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7f70b3:	mov    %rax,%rdx
  7f70b6:	mov    %rbx,%rsi
  7f70b9:	add    $0x40,%rsi
  7f70bd:	mov    %r15,%rdi
  7f70c0:	xor    %ecx,%ecx
  7f70c2:	vzeroupper
  7f70c5:	call   9cf790 <MVM_args_get_named_num@plt>
  7f70ca:	mov    0x28(%rsp),%rcx
  7f70cf:	test   $0xff00,%edx
  7f70d5:	jne    7f705c <MVM_interp_run@@Base+0xd3fc>
  7f70d7:	mov    0x1a8(%r15),%rbx
  7f70de:	mov    0x38(%rsp),%rsi
  7f70e3:	mov    0x6(%rcx),%eax
  7f70e6:	mov    0x70(%rsi),%rcx
  7f70ea:	mov    (%rcx,%rax,8),%rdx
  7f70ee:	test   %rdx,%rdx
  7f70f1:	jne    7f7100 <MVM_interp_run@@Base+0xd4a0>
  7f70f3:	mov    %eax,%edx
  7f70f5:	mov    %r15,%rdi
  7f70f8:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7f70fd:	mov    %rax,%rdx
  7f7100:	mov    %rbx,%rsi
  7f7103:	add    $0x40,%rsi
  7f7107:	mov    %r15,%rdi
  7f710a:	mov    $0x1,%ecx
  7f710f:	call   9cf790 <MVM_args_get_named_num@plt>
  7f7114:	jmp    7f7057 <MVM_interp_run@@Base+0xd3f7>
  7f7119:	mov    0x1a8(%r15),%rbx
  7f7120:	mov    0x38(%rsp),%rsi
  7f7125:	mov    0x2(%r12),%eax
  7f712a:	mov    0x70(%rsi),%rcx
  7f712e:	mov    (%rcx,%rax,8),%rdx
  7f7132:	test   %rdx,%rdx
  7f7135:	jne    7f7147 <MVM_interp_run@@Base+0xd4e7>
  7f7137:	mov    %eax,%edx
  7f7139:	mov    %r15,%rdi
  7f713c:	vzeroupper
  7f713f:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7f7144:	mov    %rax,%rdx
  7f7147:	mov    %rbx,%rsi
  7f714a:	add    $0x40,%rsi
  7f714e:	mov    %r15,%rdi
  7f7151:	xor    %ecx,%ecx
  7f7153:	vzeroupper
  7f7156:	call   9cf7a0 <MVM_args_get_named_str@plt>
  7f715b:	test   $0xff00,%edx
  7f7161:	jne    7f71a5 <MVM_interp_run@@Base+0xd545>
  7f7163:	mov    0x1a8(%r15),%rbx
  7f716a:	mov    0x38(%rsp),%rsi
  7f716f:	mov    0x28(%rsp),%rax
  7f7174:	mov    0x6(%rax),%eax
  7f7177:	mov    0x70(%rsi),%rcx
  7f717b:	mov    (%rcx,%rax,8),%rdx
  7f717f:	test   %rdx,%rdx
  7f7182:	jne    7f7191 <MVM_interp_run@@Base+0xd531>
  7f7184:	mov    %eax,%edx
  7f7186:	mov    %r15,%rdi
  7f7189:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7f718e:	mov    %rax,%rdx
  7f7191:	mov    %rbx,%rsi
  7f7194:	add    $0x40,%rsi
  7f7198:	mov    %r15,%rdi
  7f719b:	mov    $0x1,%ecx
  7f71a0:	call   9cf7a0 <MVM_args_get_named_str@plt>
  7f71a5:	mov    0x30(%rsp),%rcx
  7f71aa:	mov    0x28(%rsp),%rdx
  7f71af:	movzwl (%rdx),%edx
  7f71b2:	mov    %rax,(%rcx,%rdx,8)
  7f71b6:	mov    0x28(%rsp),%rax
  7f71bb:	lea    0xa(%rax),%rcx
  7f71bf:	add    $0xc,%rax
  7f71c3:	mov    %rax,%r12
  7f71c6:	movzwl (%rcx),%eax
  7f71c9:	mov    %r12,0x28(%rsp)
  7f71ce:	mov    %eax,%r13d
  7f71d1:	jmp    *0x0(%rbp,%r13,8)
  7f71d6:	mov    0x1a8(%r15),%rbx
  7f71dd:	mov    0x38(%rsp),%rsi
  7f71e2:	mov    0x2(%r12),%eax
  7f71e7:	mov    0x70(%rsi),%rcx
  7f71eb:	mov    (%rcx,%rax,8),%rdx
  7f71ef:	test   %rdx,%rdx
  7f71f2:	jne    7f7204 <MVM_interp_run@@Base+0xd5a4>
  7f71f4:	mov    %eax,%edx
  7f71f6:	mov    %r15,%rdi
  7f71f9:	vzeroupper
  7f71fc:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7f7201:	mov    %rax,%rdx
  7f7204:	mov    %rbx,%rsi
  7f7207:	add    $0x40,%rsi
  7f720b:	mov    %r15,%rdi
  7f720e:	xor    %ecx,%ecx
  7f7210:	vzeroupper
  7f7213:	call   9cf770 <MVM_args_get_named_obj@plt>
  7f7218:	test   $0xff00,%edx
  7f721e:	jne    7f71a5 <MVM_interp_run@@Base+0xd545>
  7f7220:	mov    0x1a8(%r15),%rbx
  7f7227:	mov    0x38(%rsp),%rsi
  7f722c:	mov    0x28(%rsp),%rax
  7f7231:	mov    0x6(%rax),%eax
  7f7234:	mov    0x70(%rsi),%rcx
  7f7238:	mov    (%rcx,%rax,8),%rdx
  7f723c:	test   %rdx,%rdx
  7f723f:	jne    7f724e <MVM_interp_run@@Base+0xd5ee>
  7f7241:	mov    %eax,%edx
  7f7243:	mov    %r15,%rdi
  7f7246:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7f724b:	mov    %rax,%rdx
  7f724e:	mov    %rbx,%rsi
  7f7251:	add    $0x40,%rsi
  7f7255:	mov    %r15,%rdi
  7f7258:	mov    $0x1,%ecx
  7f725d:	call   9cf770 <MVM_args_get_named_obj@plt>
  7f7262:	jmp    7f71a5 <MVM_interp_run@@Base+0xd545>
  7f7267:	nopw   0x0(%rax,%rax,1)
  7f7270:	mov    0x1a8(%r15),%rbx
  7f7277:	mov    0x38(%rsp),%rsi
  7f727c:	mov    0x2(%r12),%eax
  7f7281:	mov    0x70(%rsi),%rcx
  7f7285:	mov    (%rcx,%rax,8),%rdx
  7f7289:	test   %rdx,%rdx
  7f728c:	jne    7f729e <MVM_interp_run@@Base+0xd63e>
  7f728e:	mov    %eax,%edx
  7f7290:	mov    %r15,%rdi
  7f7293:	vzeroupper
  7f7296:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7f729b:	mov    %rax,%rdx
  7f729e:	mov    %rbx,%rsi
  7f72a1:	add    $0x40,%rsi
  7f72a5:	mov    %r15,%rdi
  7f72a8:	xor    %ecx,%ecx
  7f72aa:	vzeroupper
  7f72ad:	call   9cf780 <MVM_args_get_named_int@plt>
  7f72b2:	test   $0xff00,%edx
  7f72b8:	jne    7f731e <MVM_interp_run@@Base+0xd6be>
  7f72ba:	mov    0x1a8(%r15),%rbx
  7f72c1:	mov    0x38(%rsp),%rsi
  7f72c6:	mov    0x28(%rsp),%rax
  7f72cb:	mov    0x6(%rax),%eax
  7f72ce:	mov    0x70(%rsi),%rcx
  7f72d2:	mov    (%rcx,%rax,8),%rdx
  7f72d6:	test   %rdx,%rdx
  7f72d9:	jne    7f72e8 <MVM_interp_run@@Base+0xd688>
  7f72db:	mov    %eax,%edx
  7f72dd:	mov    %r15,%rdi
  7f72e0:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7f72e5:	mov    %rax,%rdx
  7f72e8:	mov    %rbx,%rsi
  7f72eb:	add    $0x40,%rsi
  7f72ef:	mov    %r15,%rdi
  7f72f2:	xor    %ecx,%ecx
  7f72f4:	call   9cf780 <MVM_args_get_named_int@plt>
  7f72f9:	test   $0xff00,%edx
  7f72ff:	jne    7f731e <MVM_interp_run@@Base+0xd6be>
  7f7301:	mov    0x28(%rsp),%rax
  7f7306:	add    $0xe,%rax
  7f730a:	lea    0x2(%rax),%r12
  7f730e:	movzwl (%rax),%eax
  7f7311:	mov    %r12,0x28(%rsp)
  7f7316:	mov    %eax,%r13d
  7f7319:	jmp    *0x0(%rbp,%r13,8)
  7f731e:	mov    0x30(%rsp),%rcx
  7f7323:	mov    0x28(%rsp),%rdx
  7f7328:	movzwl (%rdx),%edx
  7f732b:	mov    %rax,(%rcx,%rdx,8)
  7f732f:	mov    0x28(%rsp),%rax
  7f7334:	mov    0xa(%rax),%eax
  7f7337:	add    0x48(%rsp),%rax
  7f733c:	lea    0x2(%rax),%r12
  7f7340:	movzwl (%rax),%eax
  7f7343:	mov    %r12,0x28(%rsp)
  7f7348:	mov    %eax,%r13d
  7f734b:	jmp    *0x0(%rbp,%r13,8)
  7f7350:	mov    0x1a8(%r15),%rbx
  7f7357:	mov    0x38(%rsp),%rsi
  7f735c:	mov    0x2(%r12),%eax
  7f7361:	mov    0x70(%rsi),%rcx
  7f7365:	mov    (%rcx,%rax,8),%rdx
  7f7369:	test   %rdx,%rdx
  7f736c:	jne    7f737e <MVM_interp_run@@Base+0xd71e>
  7f736e:	mov    %eax,%edx
  7f7370:	mov    %r15,%rdi
  7f7373:	vzeroupper
  7f7376:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7f737b:	mov    %rax,%rdx
  7f737e:	mov    %rbx,%rsi
  7f7381:	add    $0x40,%rsi
  7f7385:	mov    %r15,%rdi
  7f7388:	xor    %ecx,%ecx
  7f738a:	vzeroupper
  7f738d:	call   9cf790 <MVM_args_get_named_num@plt>
  7f7392:	test   $0xff00,%edx
  7f7398:	jne    7f731e <MVM_interp_run@@Base+0xd6be>
  7f739a:	mov    0x1a8(%r15),%rbx
  7f73a1:	mov    0x38(%rsp),%rsi
  7f73a6:	mov    0x28(%rsp),%rax
  7f73ab:	mov    0x6(%rax),%eax
  7f73ae:	mov    0x70(%rsi),%rcx
  7f73b2:	mov    (%rcx,%rax,8),%rdx
  7f73b6:	test   %rdx,%rdx
  7f73b9:	jne    7f73c8 <MVM_interp_run@@Base+0xd768>
  7f73bb:	mov    %eax,%edx
  7f73bd:	mov    %r15,%rdi
  7f73c0:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7f73c5:	mov    %rax,%rdx
  7f73c8:	mov    %rbx,%rsi
  7f73cb:	add    $0x40,%rsi
  7f73cf:	mov    %r15,%rdi
  7f73d2:	xor    %ecx,%ecx
  7f73d4:	call   9cf790 <MVM_args_get_named_num@plt>
  7f73d9:	test   $0xff00,%edx
  7f73df:	jne    7f731e <MVM_interp_run@@Base+0xd6be>
  7f73e5:	mov    0x28(%rsp),%rax
  7f73ea:	add    $0xe,%rax
  7f73ee:	lea    0x2(%rax),%r12
  7f73f2:	movzwl (%rax),%eax
  7f73f5:	mov    %r12,0x28(%rsp)
  7f73fa:	mov    %eax,%r13d
  7f73fd:	jmp    *0x0(%rbp,%r13,8)
  7f7402:	mov    0x1a8(%r15),%rbx
  7f7409:	mov    0x38(%rsp),%rsi
  7f740e:	mov    0x2(%r12),%eax
  7f7413:	mov    0x70(%rsi),%rcx
  7f7417:	mov    (%rcx,%rax,8),%rdx
  7f741b:	test   %rdx,%rdx
  7f741e:	jne    7f7430 <MVM_interp_run@@Base+0xd7d0>
  7f7420:	mov    %eax,%edx
  7f7422:	mov    %r15,%rdi
  7f7425:	vzeroupper
  7f7428:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7f742d:	mov    %rax,%rdx
  7f7430:	mov    %rbx,%rsi
  7f7433:	add    $0x40,%rsi
  7f7437:	mov    %r15,%rdi
  7f743a:	xor    %ecx,%ecx
  7f743c:	vzeroupper
  7f743f:	call   9cf7a0 <MVM_args_get_named_str@plt>
  7f7444:	test   $0xff00,%edx
  7f744a:	jne    7f7497 <MVM_interp_run@@Base+0xd837>
  7f744c:	mov    0x1a8(%r15),%rbx
  7f7453:	mov    0x38(%rsp),%rsi
  7f7458:	mov    0x28(%rsp),%rax
  7f745d:	mov    0x6(%rax),%eax
  7f7460:	mov    0x70(%rsi),%rcx
  7f7464:	mov    (%rcx,%rax,8),%rdx
  7f7468:	test   %rdx,%rdx
  7f746b:	jne    7f747a <MVM_interp_run@@Base+0xd81a>
  7f746d:	mov    %eax,%edx
  7f746f:	mov    %r15,%rdi
  7f7472:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7f7477:	mov    %rax,%rdx
  7f747a:	mov    %rbx,%rsi
  7f747d:	add    $0x40,%rsi
  7f7481:	mov    %r15,%rdi
  7f7484:	xor    %ecx,%ecx
  7f7486:	call   9cf7a0 <MVM_args_get_named_str@plt>
  7f748b:	test   $0xff00,%edx
  7f7491:	je     7f73e5 <MVM_interp_run@@Base+0xd785>
  7f7497:	mov    0x30(%rsp),%rcx
  7f749c:	mov    0x28(%rsp),%rdx
  7f74a1:	movzwl (%rdx),%edx
  7f74a4:	mov    %rax,(%rcx,%rdx,8)
  7f74a8:	mov    0x28(%rsp),%rax
  7f74ad:	mov    0xa(%rax),%eax
  7f74b0:	add    0x48(%rsp),%rax
  7f74b5:	lea    0x2(%rax),%r12
  7f74b9:	movzwl (%rax),%eax
  7f74bc:	mov    %r12,0x28(%rsp)
  7f74c1:	mov    %eax,%r13d
  7f74c4:	jmp    *0x0(%rbp,%r13,8)
  7f74c9:	mov    0x1a8(%r15),%rbx
  7f74d0:	mov    0x38(%rsp),%rsi
  7f74d5:	mov    0x2(%r12),%eax
  7f74da:	mov    0x70(%rsi),%rcx
  7f74de:	mov    (%rcx,%rax,8),%rdx
  7f74e2:	test   %rdx,%rdx
  7f74e5:	jne    7f74f7 <MVM_interp_run@@Base+0xd897>
  7f74e7:	mov    %eax,%edx
  7f74e9:	mov    %r15,%rdi
  7f74ec:	vzeroupper
  7f74ef:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7f74f4:	mov    %rax,%rdx
  7f74f7:	mov    %rbx,%rsi
  7f74fa:	add    $0x40,%rsi
  7f74fe:	mov    %r15,%rdi
  7f7501:	xor    %ecx,%ecx
  7f7503:	vzeroupper
  7f7506:	call   9cf770 <MVM_args_get_named_obj@plt>
  7f750b:	test   $0xff00,%edx
  7f7511:	jne    7f7497 <MVM_interp_run@@Base+0xd837>
  7f7513:	mov    0x1a8(%r15),%rbx
  7f751a:	mov    0x38(%rsp),%rsi
  7f751f:	mov    0x28(%rsp),%rax
  7f7524:	mov    0x6(%rax),%eax
  7f7527:	mov    0x70(%rsi),%rcx
  7f752b:	mov    (%rcx,%rax,8),%rdx
  7f752f:	test   %rdx,%rdx
  7f7532:	jne    7f7541 <MVM_interp_run@@Base+0xd8e1>
  7f7534:	mov    %eax,%edx
  7f7536:	mov    %r15,%rdi
  7f7539:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7f753e:	mov    %rax,%rdx
  7f7541:	mov    %rbx,%rsi
  7f7544:	add    $0x40,%rsi
  7f7548:	mov    %r15,%rdi
  7f754b:	xor    %ecx,%ecx
  7f754d:	call   9cf770 <MVM_args_get_named_obj@plt>
  7f7552:	jmp    7f748b <MVM_interp_run@@Base+0xd82b>
  7f7557:	nopw   0x0(%rax,%rax,1)
  7f7560:	mov    0x1a8(%r15),%rax
  7f7567:	cmpq   $0x0,0x70(%rax)
  7f756c:	je     7f75a0 <MVM_interp_run@@Base+0xd940>
  7f756e:	mov    %r15,%rdi
  7f7571:	vzeroupper
  7f7574:	call   9d05f0 <MVM_spesh_osr_poll_for_result@plt>
  7f7579:	mov    0x28(%rsp),%rax
  7f757e:	lea    0x2(%rax),%r12
  7f7582:	movzwl (%rax),%eax
  7f7585:	mov    %r12,0x28(%rsp)
  7f758a:	mov    %eax,%r13d
  7f758d:	jmp    *0x0(%rbp,%r13,8)
  7f7592:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f75a0:	mov    0x94(%rax),%eax
  7f75a6:	test   %eax,%eax
  7f75a8:	je     7f756e <MVM_interp_run@@Base+0xd90e>
  7f75aa:	mov    0x1f0(%r15),%rsi
  7f75b1:	test   %rsi,%rsi
  7f75b4:	je     7f756e <MVM_interp_run@@Base+0xd90e>
  7f75b6:	mov    0x20(%rsi),%rcx
  7f75ba:	mov    0x28(%rsi),%edx
  7f75bd:	lea    (%rdx,%rdx,2),%rdx
  7f75c1:	movl   $0x5,(%rcx,%rdx,8)
  7f75c8:	mov    %eax,0x4(%rcx,%rdx,8)
  7f75cc:	mov    0xc0(%r15),%rax
  7f75d3:	mov    0xc8(%r15),%rdi
  7f75da:	mov    (%rax),%eax
  7f75dc:	sub    (%rdi),%eax
  7f75de:	add    $0xfffffffe,%eax
  7f75e1:	mov    %eax,0x8(%rcx,%rdx,8)
  7f75e5:	mov    0x28(%rsi),%eax
  7f75e8:	inc    %eax
  7f75ea:	mov    %eax,0x28(%rsi)
  7f75ed:	cmp    0x2c(%rsi),%eax
  7f75f0:	jne    7f756e <MVM_interp_run@@Base+0xd90e>
  7f75f6:	mov    %r15,%rdi
  7f75f9:	vzeroupper
  7f75fc:	call   8e99e0 <MVM_spesh_log_new_compunit@@Base+0x1a0>
  7f7601:	jmp    7f756e <MVM_interp_run@@Base+0xd90e>
  7f7606:	mov    0x30(%rsp),%rax
  7f760b:	movzwl 0x2(%r12),%ecx
  7f7611:	mov    (%rax,%rcx,8),%rsi
  7f7615:	movzwl 0x4(%r12),%ecx
  7f761b:	mov    (%rax,%rcx,8),%rdx
  7f761f:	movzwl 0x6(%r12),%ecx
  7f7625:	mov    (%rax,%rcx,8),%rcx
  7f7629:	mov    %r15,%rdi
  7f762c:	vzeroupper
  7f762f:	call   9d0600 <MVM_nativecall_cast@plt>
  7f7634:	jmp    7f3d83 <MVM_interp_run@@Base+0xa123>
  7f7639:	mov    0x30(%rsp),%rax
  7f763e:	movzwl 0x2(%r12),%ecx
  7f7644:	mov    (%rax,%rcx,8),%rsi
  7f7648:	movzwl 0x4(%r12),%ecx
  7f764e:	mov    (%rax,%rcx,8),%rdx
  7f7652:	movzwl 0x6(%r12),%ecx
  7f7658:	mov    (%rax,%rcx,8),%rcx
  7f765c:	movzwl 0x8(%r12),%edi
  7f7662:	mov    (%rax,%rdi,8),%r8
  7f7666:	movzwl 0xa(%r12),%edi
  7f766c:	mov    (%rax,%rdi,8),%r9
  7f7670:	movzwl 0xc(%r12),%edi
  7f7676:	mov    (%rax,%rdi,8),%rax
  7f767a:	mov    %rsp,%rdi
  7f767d:	mov    %rax,(%rdi)
  7f7680:	mov    %r15,%rdi
  7f7683:	vzeroupper
  7f7686:	call   9d0610 <MVM_proc_spawn_async@plt>
  7f768b:	jmp    7f6b32 <MVM_interp_run@@Base+0xced2>
  7f7690:	mov    0x30(%rsp),%rax
  7f7695:	movzwl (%r12),%ecx
  7f769a:	mov    (%rax,%rcx,8),%rcx
  7f769e:	mov    0x10(%rcx),%rdx
  7f76a2:	mov    0x10(%rdx),%rdx
  7f76a6:	cmpl   $0x7,0x1c8(%rdx)
  7f76ad:	jne    7f7704 <MVM_interp_run@@Base+0xdaa4>
  7f76af:	lea    0x1e8dba(%rip),%rdx        # 9e0470 <MVM_zig_repr_ops@@Base+0xc928>
  7f76b6:	cmp    %rdx,0x18(%rcx)
  7f76ba:	jne    7f7704 <MVM_interp_run@@Base+0xdaa4>
  7f76bc:	movzwl 0x2(%r12),%edx
  7f76c2:	mov    (%rax,%rdx,8),%rax
  7f76c6:	mov    0x20(%rcx),%rcx
  7f76ca:	mov    %rax,0x10(%rcx)
  7f76ce:	mov    0x8(%rcx),%rsi
  7f76d2:	xor    %eax,%eax
  7f76d4:	mov    %eax,%ecx
  7f76d6:	mov    %r15,%rdi
  7f76d9:	mov    %rcx,%rdx
  7f76dc:	vzeroupper
  7f76df:	call   9d0580 <MVM_io_eventloop_cancel_work@plt>
  7f76e4:	mov    0x28(%rsp),%rax
  7f76e9:	lea    0x4(%rax),%rcx
  7f76ed:	add    $0x6,%rax
  7f76f1:	mov    %rax,%r12
  7f76f4:	movzwl (%rcx),%eax
  7f76f7:	mov    %r12,0x28(%rsp)
  7f76fc:	mov    %eax,%r13d
  7f76ff:	jmp    *0x0(%rbp,%r13,8)
  7f7704:	lea    -0x596afb(%rip),%rsi        # 260c10 <MVM_running_threads_context@@Base+0x220be8>
  7f770b:	xor    %eax,%eax
  7f770d:	mov    %r15,%rdi
  7f7710:	vzeroupper
  7f7713:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7f7718:	nopl   0x0(%rax,%rax,1)
  7f7720:	mov    0x30(%rsp),%rax
  7f7725:	movzwl (%r12),%ecx
  7f772a:	mov    (%rax,%rcx,8),%rsi
  7f772e:	mov    %r15,%rdi
  7f7731:	vzeroupper
  7f7734:	call   9d0620 <MVM_profile_start@plt>
  7f7739:	mov    0x28(%rsp),%rax
  7f773e:	lea    0x2(%rax),%rcx
  7f7742:	add    $0x4,%rax
  7f7746:	mov    %rax,%r12
  7f7749:	movzwl (%rcx),%eax
  7f774c:	mov    %r12,0x28(%rsp)
  7f7751:	mov    %eax,%r13d
  7f7754:	jmp    *0x0(%rbp,%r13,8)
  7f7759:	mov    0x10(%r15),%rax
  7f775d:	cmpl   $0x0,0xadc(%rax)
  7f7764:	je     7f777e <MVM_interp_run@@Base+0xdb1e>
  7f7766:	mov    %r15,%rdi
  7f7769:	vzeroupper
  7f776c:	call   953760 <MVM_profile_log_exit@@Base+0x10>
  7f7771:	mov    %r15,%rdi
  7f7774:	call   9d1e30 <MVM_profile_instrumented_end@plt>
  7f7779:	jmp    7f5a39 <MVM_interp_run@@Base+0xbdd9>
  7f777e:	cmpq   $0x0,0xae0(%rax)
  7f7786:	je     7f7798 <MVM_interp_run@@Base+0xdb38>
  7f7788:	mov    %r15,%rdi
  7f778b:	vzeroupper
  7f778e:	call   9d1e70 <MVM_profile_heap_end@plt>
  7f7793:	jmp    7f5a39 <MVM_interp_run@@Base+0xbdd9>
  7f7798:	lea    -0x59af85(%rip),%rsi        # 25c81a <MVM_running_threads_context@@Base+0x21c7f2>
  7f779f:	xor    %eax,%eax
  7f77a1:	mov    %r15,%rdi
  7f77a4:	vzeroupper
  7f77a7:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7f77ac:	mov    0x30(%rsp),%rax
  7f77b1:	movzwl 0x2(%r12),%ecx
  7f77b7:	mov    (%rax,%rcx,8),%rsi
  7f77bb:	mov    %r15,%rdi
  7f77be:	vzeroupper
  7f77c1:	call   7b73c0 <MVM_gc_object_id@@Base>
  7f77c6:	jmp    7f6e8f <MVM_interp_run@@Base+0xd22f>
  7f77cb:	nopl   0x0(%rax,%rax,1)
  7f77d0:	mov    0x30(%rsp),%rax
  7f77d5:	movzwl (%r12),%ecx
  7f77da:	movzwl 0x2(%r12),%edx
  7f77e0:	xor    %edi,%edi
  7f77e2:	cmpq   $0x0,(%rax,%rdx,8)
  7f77e7:	mov    (%rax,%rcx,8),%rax
  7f77eb:	setne  %cl
  7f77ee:	mov    0x10(%rax),%rsi
  7f77f2:	movzwl 0x26(%rsi),%eax
  7f77f6:	and    $0xfffffff7,%eax
  7f77f9:	mov    %cl,%dil
  7f77fc:	mov    %edi,%ecx
  7f77fe:	lea    (%rax,%rcx,8),%eax
  7f7801:	mov    %ax,0x26(%rsi)
  7f7805:	cmpl   $0x0,(%rsi)
  7f7808:	je     7f781a <MVM_interp_run@@Base+0xdbba>
  7f780a:	mov    %r15,%rdi
  7f780d:	vzeroupper
  7f7810:	call   9cccf0 <MVM_sc_wb_hit_st@plt>
  7f7815:	mov    0x28(%rsp),%r12
  7f781a:	lea    0x4(%r12),%rax
  7f781f:	add    $0x6,%r12
  7f7823:	movzwl (%rax),%eax
  7f7826:	mov    %r12,0x28(%rsp)
  7f782b:	mov    %eax,%r13d
  7f782e:	jmp    *0x0(%rbp,%r13,8)
  7f7833:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f7840:	mov    %r15,%rdi
  7f7843:	vzeroupper
  7f7846:	call   7ab8b0 <MVMP6str_get_str@@Base+0x1300>
  7f784b:	mov    0x28(%rsp),%rax
  7f7850:	lea    0x2(%rax),%r12
  7f7854:	movzwl (%rax),%eax
  7f7857:	mov    %r12,0x28(%rsp)
  7f785c:	mov    %eax,%r13d
  7f785f:	jmp    *0x0(%rbp,%r13,8)
  7f7864:	mov    0x30(%rsp),%rax
  7f7869:	movzwl 0x2(%r12),%ecx
  7f786f:	mov    (%rax,%rcx,8),%rsi
  7f7873:	movzwl 0x4(%r12),%ecx
  7f7879:	mov    (%rax,%rcx,8),%rdx
  7f787d:	movzwl 0x6(%r12),%ecx
  7f7883:	mov    (%rax,%rcx,8),%rcx
  7f7887:	movzwl 0x8(%r12),%edi
  7f788d:	mov    (%rax,%rdi,8),%r8
  7f7891:	mov    %r15,%rdi
  7f7894:	vzeroupper
  7f7897:	call   9d0630 <MVM_nativecall_global@plt>
  7f789c:	jmp    7f8c85 <MVM_interp_run@@Base+0xf025>
  7f78a1:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f78b0:	mov    0x30(%rsp),%rax
  7f78b5:	movzwl (%r12),%ecx
  7f78ba:	mov    (%rax,%rcx,8),%rsi
  7f78be:	movzwl 0x2(%r12),%ecx
  7f78c4:	mov    (%rax,%rcx,8),%rdx
  7f78c8:	mov    %r15,%rdi
  7f78cb:	vzeroupper
  7f78ce:	call   9d0640 <MVM_6model_parametric_setup@plt>
  7f78d3:	mov    0x28(%rsp),%rax
  7f78d8:	lea    0x4(%rax),%rcx
  7f78dc:	add    $0x6,%rax
  7f78e0:	mov    %rax,%r12
  7f78e3:	movzwl (%rcx),%eax
  7f78e6:	mov    %r12,0x28(%rsp)
  7f78eb:	mov    %eax,%r13d
  7f78ee:	jmp    *0x0(%rbp,%r13,8)
  7f78f3:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f7900:	mov    0x30(%rsp),%rax
  7f7905:	movzwl 0x2(%r12),%ecx
  7f790b:	mov    (%rax,%rcx,8),%rsi
  7f790f:	movzwl 0x4(%r12),%ecx
  7f7915:	mov    (%rax,%rcx,8),%rdx
  7f7919:	movzwl (%r12),%ecx
  7f791e:	lea    (%rax,%rcx,8),%rcx
  7f7922:	add    $0x6,%r12
  7f7926:	mov    %r12,0x28(%rsp)
  7f792b:	mov    %r15,%rdi
  7f792e:	vzeroupper
  7f7931:	call   9d0650 <MVM_6model_parametric_parameterize@plt>
  7f7936:	mov    0x28(%rsp),%rax
  7f793b:	lea    0x2(%rax),%r12
  7f793f:	movzwl (%rax),%eax
  7f7942:	mov    %r12,0x28(%rsp)
  7f7947:	mov    %eax,%r13d
  7f794a:	jmp    *0x0(%rbp,%r13,8)
  7f794f:	mov    0x30(%rsp),%rax
  7f7954:	movzwl 0x2(%r12),%ecx
  7f795a:	mov    (%rax,%rcx,8),%rcx
  7f795e:	mov    0x10(%rcx),%rcx
  7f7962:	testb  $0x20,0x26(%rcx)
  7f7966:	jne    7f799d <MVM_interp_run@@Base+0xdd3d>
  7f7968:	mov    $0x708,%ecx
  7f796d:	add    0x10(%r15),%rcx
  7f7971:	mov    (%rcx),%rcx
  7f7974:	movzwl (%r12),%edx
  7f7979:	mov    %rcx,(%rax,%rdx,8)
  7f797d:	mov    0x28(%rsp),%rax
  7f7982:	lea    0x4(%rax),%rcx
  7f7986:	add    $0x6,%rax
  7f798a:	mov    %rax,%r12
  7f798d:	movzwl (%rcx),%eax
  7f7990:	mov    %r12,0x28(%rsp)
  7f7995:	mov    %eax,%r13d
  7f7998:	jmp    *0x0(%rbp,%r13,8)
  7f799d:	add    $0x78,%rcx
  7f79a1:	mov    (%rcx),%rcx
  7f79a4:	movzwl (%r12),%edx
  7f79a9:	mov    %rcx,(%rax,%rdx,8)
  7f79ad:	mov    0x28(%rsp),%rax
  7f79b2:	lea    0x4(%rax),%rcx
  7f79b6:	add    $0x6,%rax
  7f79ba:	mov    %rax,%r12
  7f79bd:	movzwl (%rcx),%eax
  7f79c0:	mov    %r12,0x28(%rsp)
  7f79c5:	mov    %eax,%r13d
  7f79c8:	jmp    *0x0(%rbp,%r13,8)
  7f79cd:	mov    0x30(%rsp),%rax
  7f79d2:	movzwl 0x2(%r12),%ecx
  7f79d8:	mov    (%rax,%rcx,8),%rcx
  7f79dc:	mov    0x10(%rcx),%rcx
  7f79e0:	testb  $0x20,0x26(%rcx)
  7f79e4:	je     7f7a50 <MVM_interp_run@@Base+0xddf0>
  7f79e6:	mov    0x80(%rcx),%rcx
  7f79ed:	movzwl (%r12),%edx
  7f79f2:	mov    %rcx,(%rax,%rdx,8)
  7f79f6:	mov    0x28(%rsp),%rax
  7f79fb:	lea    0x4(%rax),%rcx
  7f79ff:	add    $0x6,%rax
  7f7a03:	mov    %rax,%r12
  7f7a06:	movzwl (%rcx),%eax
  7f7a09:	mov    %r12,0x28(%rsp)
  7f7a0e:	mov    %eax,%r13d
  7f7a11:	jmp    *0x0(%rbp,%r13,8)
  7f7a16:	mov    0x30(%rsp),%rax
  7f7a1b:	movzwl 0x2(%r12),%ecx
  7f7a21:	mov    (%rax,%rcx,8),%rcx
  7f7a25:	mov    0x10(%rcx),%rcx
  7f7a29:	testb  $0x20,0x26(%rcx)
  7f7a2d:	je     7f7a50 <MVM_interp_run@@Base+0xddf0>
  7f7a2f:	movzwl 0x4(%r12),%edx
  7f7a35:	mov    (%rax,%rdx,8),%rdx
  7f7a39:	mov    0x80(%rcx),%rsi
  7f7a40:	mov    %r15,%rdi
  7f7a43:	vzeroupper
  7f7a46:	call   9cf920 <MVM_repr_at_pos_o@plt>
  7f7a4b:	jmp    7fa0e1 <MVM_interp_run@@Base+0x10481>
  7f7a50:	lea    -0x5944d3(%rip),%rsi        # 263584 <MVM_running_threads_context@@Base+0x22355c>
  7f7a57:	xor    %eax,%eax
  7f7a59:	mov    %r15,%rdi
  7f7a5c:	vzeroupper
  7f7a5f:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7f7a64:	mov    0x30(%rsp),%rax
  7f7a69:	movzwl 0x2(%r12),%ecx
  7f7a6f:	mov    (%rax,%rcx,8),%rsi
  7f7a73:	mov    %r15,%rdi
  7f7a76:	vzeroupper
  7f7a79:	call   9d0660 <MVM_file_readlink@plt>
  7f7a7e:	jmp    7ea992 <MVM_interp_run@@Base+0xd32>
  7f7a83:	mov    0x30(%rsp),%rax
  7f7a88:	movzwl 0x2(%r12),%ecx
  7f7a8e:	mov    (%rax,%rcx,8),%rcx
  7f7a92:	test   %rcx,%rcx
  7f7a95:	je     7fae9d <MVM_interp_run@@Base+0x1123d>
  7f7a9b:	testb  $0x1,0xc(%rcx)
  7f7a9f:	jne    7fae9d <MVM_interp_run@@Base+0x1123d>
  7f7aa5:	mov    0x10(%rcx),%rcx
  7f7aa9:	lea    0x1e8f68(%rip),%rdx        # 9e0a18 <MVM_zig_repr_ops@@Base+0xced0>
  7f7ab0:	cmp    %rdx,0x38(%rcx)
  7f7ab4:	jne    7fae9d <MVM_interp_run@@Base+0x1123d>
  7f7aba:	mov    0x10(%rcx),%rdx
  7f7abe:	cmpl   $0x25,0x1c8(%rdx)
  7f7ac5:	jne    7fae9d <MVM_interp_run@@Base+0x1123d>
  7f7acb:	mov    0x18(%rcx),%rcx
  7f7acf:	cmpw   $0x1,(%rcx)
  7f7ad3:	jne    7fae9d <MVM_interp_run@@Base+0x1123d>
  7f7ad9:	xor    %edx,%edx
  7f7adb:	cmpb   $0x0,0x4(%rcx)
  7f7adf:	sete   %cl
  7f7ae2:	mov    %cl,%dl
  7f7ae4:	mov    %edx,%ecx
  7f7ae6:	movzwl (%r12),%edx
  7f7aeb:	mov    %rcx,(%rax,%rdx,8)
  7f7aef:	mov    0x28(%rsp),%rax
  7f7af4:	lea    0x4(%rax),%rcx
  7f7af8:	add    $0x6,%rax
  7f7afc:	mov    %rax,%r12
  7f7aff:	movzwl (%rcx),%eax
  7f7b02:	mov    %r12,0x28(%rsp)
  7f7b07:	mov    %eax,%r13d
  7f7b0a:	jmp    *0x0(%rbp,%r13,8)
  7f7b0f:	mov    0x30(%rsp),%rax
  7f7b14:	movzwl 0x2(%r12),%ecx
  7f7b1a:	mov    (%rax,%rcx,8),%rcx
  7f7b1e:	test   %rcx,%rcx
  7f7b21:	je     7fae9d <MVM_interp_run@@Base+0x1123d>
  7f7b27:	testb  $0x1,0xc(%rcx)
  7f7b2b:	jne    7fae9d <MVM_interp_run@@Base+0x1123d>
  7f7b31:	mov    0x10(%rcx),%rcx
  7f7b35:	lea    0x1e8edc(%rip),%rdx        # 9e0a18 <MVM_zig_repr_ops@@Base+0xced0>
  7f7b3c:	cmp    %rdx,0x38(%rcx)
  7f7b40:	jne    7fae9d <MVM_interp_run@@Base+0x1123d>
  7f7b46:	mov    0x10(%rcx),%rdx
  7f7b4a:	cmpl   $0x25,0x1c8(%rdx)
  7f7b51:	jne    7fae9d <MVM_interp_run@@Base+0x1123d>
  7f7b57:	mov    0x18(%rcx),%rcx
  7f7b5b:	xor    %edx,%edx
  7f7b5d:	cmpw   $0x2,(%rcx)
  7f7b61:	jmp    7f7adf <MVM_interp_run@@Base+0xde7f>
  7f7b66:	mov    0x30(%rsp),%rax
  7f7b6b:	movzwl 0x2(%r12),%ecx
  7f7b71:	mov    (%rax,%rcx,8),%rcx
  7f7b75:	test   %rcx,%rcx
  7f7b78:	je     7fae9d <MVM_interp_run@@Base+0x1123d>
  7f7b7e:	testb  $0x1,0xc(%rcx)
  7f7b82:	jne    7fae9d <MVM_interp_run@@Base+0x1123d>
  7f7b88:	mov    0x10(%rcx),%rcx
  7f7b8c:	lea    0x1e8e85(%rip),%rdx        # 9e0a18 <MVM_zig_repr_ops@@Base+0xced0>
  7f7b93:	cmp    %rdx,0x38(%rcx)
  7f7b97:	jne    7fae9d <MVM_interp_run@@Base+0x1123d>
  7f7b9d:	mov    0x10(%rcx),%rdx
  7f7ba1:	cmpl   $0x25,0x1c8(%rdx)
  7f7ba8:	jne    7fae9d <MVM_interp_run@@Base+0x1123d>
  7f7bae:	mov    0x18(%rcx),%rcx
  7f7bb2:	xor    %edx,%edx
  7f7bb4:	cmpw   $0x3,(%rcx)
  7f7bb8:	jmp    7f7adf <MVM_interp_run@@Base+0xde7f>
  7f7bbd:	nopl   (%rax)
  7f7bc0:	mov    0x30(%rsp),%rax
  7f7bc5:	movzwl (%r12),%ecx
  7f7bca:	mov    (%rax,%rcx,8),%rsi
  7f7bce:	movzwl 0x2(%r12),%ecx
  7f7bd4:	mov    (%rax,%rcx,8),%rdx
  7f7bd8:	add    $0x4,%r12
  7f7bdc:	mov    %r12,0x28(%rsp)
  7f7be1:	mov    0x10(%rsi),%rax
  7f7be5:	mov    0x38(%rax),%rax
  7f7be9:	test   %rax,%rax
  7f7bec:	je     7fce46 <MVM_interp_run@@Base+0x131e6>
  7f7bf2:	testb  $0x1,0xc(%rsi)
  7f7bf6:	jne    7fce46 <MVM_interp_run@@Base+0x131e6>
  7f7bfc:	mov    %r15,%rdi
  7f7bff:	vzeroupper
  7f7c02:	call   *0x38(%rax)
  7f7c05:	mov    0x28(%rsp),%rax
  7f7c0a:	lea    0x2(%rax),%r12
  7f7c0e:	movzwl (%rax),%eax
  7f7c11:	mov    %r12,0x28(%rsp)
  7f7c16:	mov    %eax,%r13d
  7f7c19:	jmp    *0x0(%rbp,%r13,8)
  7f7c1e:	xchg   %ax,%ax
  7f7c20:	mov    0x30(%rsp),%rax
  7f7c25:	movzwl (%r12),%ecx
  7f7c2a:	mov    (%rax,%rcx,8),%rsi
  7f7c2e:	movzwl 0x2(%r12),%ecx
  7f7c34:	vmovsd (%rax,%rcx,8),%xmm0
  7f7c39:	add    $0x4,%r12
  7f7c3d:	mov    %r12,0x28(%rsp)
  7f7c42:	mov    0x10(%rsi),%rax
  7f7c46:	mov    0x38(%rax),%rax
  7f7c4a:	test   %rax,%rax
  7f7c4d:	je     7fce46 <MVM_interp_run@@Base+0x131e6>
  7f7c53:	testb  $0x1,0xc(%rsi)
  7f7c57:	jne    7fce46 <MVM_interp_run@@Base+0x131e6>
  7f7c5d:	mov    %r15,%rdi
  7f7c60:	vzeroupper
  7f7c63:	call   *0x48(%rax)
  7f7c66:	mov    0x28(%rsp),%rax
  7f7c6b:	lea    0x2(%rax),%r12
  7f7c6f:	movzwl (%rax),%eax
  7f7c72:	mov    %r12,0x28(%rsp)
  7f7c77:	mov    %eax,%r13d
  7f7c7a:	jmp    *0x0(%rbp,%r13,8)
  7f7c7f:	nop
  7f7c80:	mov    0x30(%rsp),%rax
  7f7c85:	movzwl (%r12),%ecx
  7f7c8a:	mov    (%rax,%rcx,8),%rsi
  7f7c8e:	movzwl 0x2(%r12),%ecx
  7f7c94:	mov    (%rax,%rcx,8),%rdx
  7f7c98:	add    $0x4,%r12
  7f7c9c:	mov    %r12,0x28(%rsp)
  7f7ca1:	mov    0x10(%rsi),%rax
  7f7ca5:	mov    0x38(%rax),%rax
  7f7ca9:	test   %rax,%rax
  7f7cac:	je     7fce46 <MVM_interp_run@@Base+0x131e6>
  7f7cb2:	testb  $0x1,0xc(%rsi)
  7f7cb6:	jne    7fce46 <MVM_interp_run@@Base+0x131e6>
  7f7cbc:	mov    %r15,%rdi
  7f7cbf:	vzeroupper
  7f7cc2:	call   *0x50(%rax)
  7f7cc5:	mov    0x28(%rsp),%rax
  7f7cca:	lea    0x2(%rax),%r12
  7f7cce:	movzwl (%rax),%eax
  7f7cd1:	mov    %r12,0x28(%rsp)
  7f7cd6:	mov    %eax,%r13d
  7f7cd9:	jmp    *0x0(%rbp,%r13,8)
  7f7cde:	xchg   %ax,%ax
  7f7ce0:	mov    0x30(%rsp),%rax
  7f7ce5:	movzwl 0x2(%r12),%ecx
  7f7ceb:	mov    (%rax,%rcx,8),%rdx
  7f7cef:	movzwl (%r12),%ecx
  7f7cf4:	lea    (%rax,%rcx,8),%r14
  7f7cf8:	add    $0x4,%r12
  7f7cfc:	mov    %r12,0x28(%rsp)
  7f7d01:	mov    0x10(%rdx),%rsi
  7f7d05:	mov    0x38(%rsi),%rax
  7f7d09:	test   %rax,%rax
  7f7d0c:	setne  %dil
  7f7d10:	movzbl 0xc(%rdx),%ecx
  7f7d14:	test   $0x1,%cl
  7f7d17:	sete   %r8b
  7f7d1b:	and    %dil,%r8b
  7f7d1e:	cmp    $0x1,%r8b
  7f7d22:	jne    7f7d50 <MVM_interp_run@@Base+0xe0f0>
  7f7d24:	mov    %r15,%rdi
  7f7d27:	mov    %rdx,%rsi
  7f7d2a:	mov    %r14,%rdx
  7f7d2d:	vzeroupper
  7f7d30:	call   *0x10(%rax)
  7f7d33:	mov    0x28(%rsp),%rax
  7f7d38:	lea    0x2(%rax),%r12
  7f7d3c:	movzwl (%rax),%eax
  7f7d3f:	mov    %r12,0x28(%rsp)
  7f7d44:	mov    %eax,%r13d
  7f7d47:	jmp    *0x0(%rbp,%r13,8)
  7f7d4c:	nopl   0x0(%rax)
  7f7d50:	test   $0x1,%cl
  7f7d53:	jne    7f7d82 <MVM_interp_run@@Base+0xe122>
  7f7d55:	mov    0x10(%rsi),%rax
  7f7d59:	lea    0x18(%rdx),%rcx
  7f7d5d:	mov    %r15,%rdi
  7f7d60:	vzeroupper
  7f7d63:	call   *0x50(%rax)
  7f7d66:	mov    %rax,(%r14)
  7f7d69:	mov    0x28(%rsp),%rax
  7f7d6e:	lea    0x2(%rax),%r12
  7f7d72:	movzwl (%rax),%eax
  7f7d75:	mov    %r12,0x28(%rsp)
  7f7d7a:	mov    %eax,%r13d
  7f7d7d:	jmp    *0x0(%rbp,%r13,8)
  7f7d82:	mov    0x98(%rsi),%rax
  7f7d89:	test   %rax,%rax
  7f7d8c:	lea    -0x422644(%rip),%rdx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7f7d93:	cmovne %rax,%rdx
  7f7d97:	lea    -0x433ff2(%rip),%rsi        # 3c3dac <MVM_running_threads_context@@Base+0x383d84>
  7f7d9e:	xor    %eax,%eax
  7f7da0:	mov    %r15,%rdi
  7f7da3:	vzeroupper
  7f7da6:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7f7dab:	nopl   0x0(%rax,%rax,1)
  7f7db0:	mov    0x30(%rsp),%rax
  7f7db5:	movzwl 0x2(%r12),%ecx
  7f7dbb:	mov    (%rax,%rcx,8),%rdx
  7f7dbf:	movzwl (%r12),%ecx
  7f7dc4:	lea    (%rax,%rcx,8),%r14
  7f7dc8:	add    $0x4,%r12
  7f7dcc:	mov    %r12,0x28(%rsp)
  7f7dd1:	mov    0x10(%rdx),%rsi
  7f7dd5:	mov    0x38(%rsi),%rax
  7f7dd9:	test   %rax,%rax
  7f7ddc:	setne  %dil
  7f7de0:	movzbl 0xc(%rdx),%ecx
  7f7de4:	test   $0x1,%cl
  7f7de7:	sete   %r8b
  7f7deb:	and    %dil,%r8b
  7f7dee:	cmp    $0x1,%r8b
  7f7df2:	jne    7f7e20 <MVM_interp_run@@Base+0xe1c0>
  7f7df4:	mov    %r15,%rdi
  7f7df7:	mov    %rdx,%rsi
  7f7dfa:	mov    %r14,%rdx
  7f7dfd:	vzeroupper
  7f7e00:	call   *0x20(%rax)
  7f7e03:	mov    0x28(%rsp),%rax
  7f7e08:	lea    0x2(%rax),%r12
  7f7e0c:	movzwl (%rax),%eax
  7f7e0f:	mov    %r12,0x28(%rsp)
  7f7e14:	mov    %eax,%r13d
  7f7e17:	jmp    *0x0(%rbp,%r13,8)
  7f7e1c:	nopl   0x0(%rax)
  7f7e20:	test   $0x1,%cl
  7f7e23:	jne    7f7e54 <MVM_interp_run@@Base+0xe1f4>
  7f7e25:	mov    0x10(%rsi),%rax
  7f7e29:	lea    0x18(%rdx),%rcx
  7f7e2d:	mov    %r15,%rdi
  7f7e30:	vzeroupper
  7f7e33:	call   *0x60(%rax)
  7f7e36:	vmovsd %xmm0,(%r14)
  7f7e3b:	mov    0x28(%rsp),%rax
  7f7e40:	lea    0x2(%rax),%r12
  7f7e44:	movzwl (%rax),%eax
  7f7e47:	mov    %r12,0x28(%rsp)
  7f7e4c:	mov    %eax,%r13d
  7f7e4f:	jmp    *0x0(%rbp,%r13,8)
  7f7e54:	mov    0x98(%rsi),%rax
  7f7e5b:	test   %rax,%rax
  7f7e5e:	lea    -0x422716(%rip),%rdx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7f7e65:	cmovne %rax,%rdx
  7f7e69:	lea    -0x433def(%rip),%rsi        # 3c4081 <MVM_running_threads_context@@Base+0x384059>
  7f7e70:	xor    %eax,%eax
  7f7e72:	mov    %r15,%rdi
  7f7e75:	vzeroupper
  7f7e78:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7f7e7d:	nopl   (%rax)
  7f7e80:	mov    0x30(%rsp),%rax
  7f7e85:	movzwl 0x2(%r12),%ecx
  7f7e8b:	mov    (%rax,%rcx,8),%rdx
  7f7e8f:	movzwl (%r12),%ecx
  7f7e94:	lea    (%rax,%rcx,8),%r14
  7f7e98:	add    $0x4,%r12
  7f7e9c:	mov    %r12,0x28(%rsp)
  7f7ea1:	mov    0x10(%rdx),%rsi
  7f7ea5:	mov    0x38(%rsi),%rax
  7f7ea9:	test   %rax,%rax
  7f7eac:	setne  %dil
  7f7eb0:	movzbl 0xc(%rdx),%ecx
  7f7eb4:	test   $0x1,%cl
  7f7eb7:	sete   %r8b
  7f7ebb:	and    %dil,%r8b
  7f7ebe:	cmp    $0x1,%r8b
  7f7ec2:	jne    7f7ef0 <MVM_interp_run@@Base+0xe290>
  7f7ec4:	mov    %r15,%rdi
  7f7ec7:	mov    %rdx,%rsi
  7f7eca:	mov    %r14,%rdx
  7f7ecd:	vzeroupper
  7f7ed0:	call   *0x28(%rax)
  7f7ed3:	mov    0x28(%rsp),%rax
  7f7ed8:	lea    0x2(%rax),%r12
  7f7edc:	movzwl (%rax),%eax
  7f7edf:	mov    %r12,0x28(%rsp)
  7f7ee4:	mov    %eax,%r13d
  7f7ee7:	jmp    *0x0(%rbp,%r13,8)
  7f7eec:	nopl   0x0(%rax)
  7f7ef0:	test   $0x1,%cl
  7f7ef3:	jne    7f7f22 <MVM_interp_run@@Base+0xe2c2>
  7f7ef5:	mov    0x10(%rsi),%rax
  7f7ef9:	lea    0x18(%rdx),%rcx
  7f7efd:	mov    %r15,%rdi
  7f7f00:	vzeroupper
  7f7f03:	call   *0x70(%rax)
  7f7f06:	mov    %rax,(%r14)
  7f7f09:	mov    0x28(%rsp),%rax
  7f7f0e:	lea    0x2(%rax),%r12
  7f7f12:	movzwl (%rax),%eax
  7f7f15:	mov    %r12,0x28(%rsp)
  7f7f1a:	mov    %eax,%r13d
  7f7f1d:	jmp    *0x0(%rbp,%r13,8)
  7f7f22:	mov    0x98(%rsi),%rax
  7f7f29:	test   %rax,%rax
  7f7f2c:	lea    -0x4227e4(%rip),%rdx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7f7f33:	cmovne %rax,%rdx
  7f7f37:	lea    -0x43403c(%rip),%rsi        # 3c3f02 <MVM_running_threads_context@@Base+0x383eda>
  7f7f3e:	xor    %eax,%eax
  7f7f40:	mov    %r15,%rdi
  7f7f43:	vzeroupper
  7f7f46:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7f7f4b:	nopl   0x0(%rax,%rax,1)
  7f7f50:	mov    0x30(%rsp),%rax
  7f7f55:	movzwl (%r12),%ecx
  7f7f5a:	mov    (%rax,%rcx,8),%rsi
  7f7f5e:	mov    %r15,%rdi
  7f7f61:	vzeroupper
  7f7f64:	call   9d0670 <MVM_proc_getrusage@plt>
  7f7f69:	mov    0x28(%rsp),%rax
  7f7f6e:	lea    0x2(%rax),%rcx
  7f7f72:	add    $0x4,%rax
  7f7f76:	mov    %rax,%r12
  7f7f79:	movzwl (%rcx),%eax
  7f7f7c:	mov    %r12,0x28(%rsp)
  7f7f81:	mov    %eax,%r13d
  7f7f84:	jmp    *0x0(%rbp,%r13,8)
  7f7f89:	mov    0x30(%rsp),%rax
  7f7f8e:	movzwl 0x2(%r12),%ecx
  7f7f94:	mov    (%rax,%rcx,8),%rcx
  7f7f98:	mov    0x10(%rcx),%rdx
  7f7f9c:	mov    0x10(%rdx),%rdx
  7f7fa0:	cmpl   $0xe,0x1c8(%rdx)
  7f7fa7:	jne    7f7fe9 <MVM_interp_run@@Base+0xe389>
  7f7fa9:	testb  $0x1,0xc(%rcx)
  7f7fad:	jne    7f7fe9 <MVM_interp_run@@Base+0xe389>
  7f7faf:	mov    0x28(%rcx),%rcx
  7f7fb3:	test   %rcx,%rcx
  7f7fb6:	je     7fae9d <MVM_interp_run@@Base+0x1123d>
  7f7fbc:	mov    0x18(%rcx),%rcx
  7f7fc0:	movzwl (%r12),%edx
  7f7fc5:	mov    %rcx,(%rax,%rdx,8)
  7f7fc9:	mov    0x28(%rsp),%rax
  7f7fce:	lea    0x4(%rax),%rcx
  7f7fd2:	add    $0x6,%rax
  7f7fd6:	mov    %rax,%r12
  7f7fd9:	movzwl (%rcx),%eax
  7f7fdc:	mov    %r12,0x28(%rsp)
  7f7fe1:	mov    %eax,%r13d
  7f7fe4:	jmp    *0x0(%rbp,%r13,8)
  7f7fe9:	lea    -0x5927a4(%rip),%rsi        # 26584c <MVM_running_threads_context@@Base+0x225824>
  7f7ff0:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f7ff5:	data16 cs nopw 0x0(%rax,%rax,1)
  7f8000:	mov    0x1a8(%r15),%rax
  7f8007:	mov    0x1c8(%r15),%rdi
  7f800e:	mov    0x30(%rax),%rax
  7f8012:	mov    %r12,%rcx
  7f8015:	sub    0x48(%rsp),%rcx
  7f801a:	add    $0xfffffffffffffffe,%rcx
  7f801e:	movzbl 0x34(%rax),%edx
  7f8022:	sarx   %rdx,%rcx,%rcx
  7f8027:	mov    %ecx,%ecx
  7f8029:	shl    $0x3,%rcx
  7f802d:	add    0x28(%rax),%rcx
  7f8031:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f8040:	mov    (%rdi),%rdx
  7f8043:	movzbl 0x8(%rdx),%esi
  7f8047:	mov    %rdx,%rdi
  7f804a:	cmp    $0x1,%esi
  7f804d:	je     7f8040 <MVM_interp_run@@Base+0xe3e0>
  7f804f:	cmp    $0xb,%esi
  7f8052:	jne    7f807b <MVM_interp_run@@Base+0xe41b>
  7f8054:	cmpl   $0x1,0x10(%rdx)
  7f8058:	jne    7f807b <MVM_interp_run@@Base+0xe41b>
  7f805a:	movl   $0x3,0x10(%rdx)
  7f8061:	mov    %rcx,0x28(%rdx)
  7f8065:	mov    %rax,0x30(%rdx)
  7f8069:	mov    %r15,%rdi
  7f806c:	xor    %esi,%esi
  7f806e:	vzeroupper
  7f8071:	call   9d0b90 <MVM_callstack_unwind_frame@plt>
  7f8076:	mov    0x28(%rsp),%r12
  7f807b:	mov    %r12,%rax
  7f807e:	add    $0x2,%r12
  7f8082:	movzwl (%rax),%eax
  7f8085:	mov    %r12,0x28(%rsp)
  7f808a:	mov    %eax,%r13d
  7f808d:	jmp    *0x0(%rbp,%r13,8)
  7f8092:	movzwl 0x4(%r12),%esi
  7f8098:	movzwl 0x2(%r12),%edx
  7f809e:	mov    %r15,%rdi
  7f80a1:	vzeroupper
  7f80a4:	call   9d06a0 <MVM_nativeref_lex_s@plt>
  7f80a9:	jmp    7fa0e1 <MVM_interp_run@@Base+0x10481>
  7f80ae:	mov    0x38(%rsp),%rsi
  7f80b3:	mov    0x2(%r12),%eax
  7f80b8:	mov    0x70(%rsi),%rcx
  7f80bc:	mov    (%rcx,%rax,8),%rcx
  7f80c0:	test   %rcx,%rcx
  7f80c3:	jne    7f80d5 <MVM_interp_run@@Base+0xe475>
  7f80c5:	mov    %eax,%edx
  7f80c7:	mov    %r15,%rdi
  7f80ca:	vzeroupper
  7f80cd:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7f80d2:	mov    %rax,%rcx
  7f80d5:	mov    %rcx,%rsi
  7f80d8:	mov    %r15,%rdi
  7f80db:	vzeroupper
  7f80de:	call   9d06b0 <MVM_nativeref_lex_name_i@plt>
  7f80e3:	jmp    7fa0e1 <MVM_interp_run@@Base+0x10481>
  7f80e8:	mov    0x38(%rsp),%rsi
  7f80ed:	mov    0x2(%r12),%eax
  7f80f2:	mov    0x70(%rsi),%rcx
  7f80f6:	mov    (%rcx,%rax,8),%rcx
  7f80fa:	test   %rcx,%rcx
  7f80fd:	jne    7f810f <MVM_interp_run@@Base+0xe4af>
  7f80ff:	mov    %eax,%edx
  7f8101:	mov    %r15,%rdi
  7f8104:	vzeroupper
  7f8107:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7f810c:	mov    %rax,%rcx
  7f810f:	mov    %rcx,%rsi
  7f8112:	mov    %r15,%rdi
  7f8115:	vzeroupper
  7f8118:	call   9d06c0 <MVM_nativeref_lex_name_u@plt>
  7f811d:	jmp    7fa0e1 <MVM_interp_run@@Base+0x10481>
  7f8122:	mov    0x38(%rsp),%rsi
  7f8127:	mov    0x2(%r12),%eax
  7f812c:	mov    0x70(%rsi),%rcx
  7f8130:	mov    (%rcx,%rax,8),%rcx
  7f8134:	test   %rcx,%rcx
  7f8137:	jne    7f8149 <MVM_interp_run@@Base+0xe4e9>
  7f8139:	mov    %eax,%edx
  7f813b:	mov    %r15,%rdi
  7f813e:	vzeroupper
  7f8141:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7f8146:	mov    %rax,%rcx
  7f8149:	mov    %rcx,%rsi
  7f814c:	mov    %r15,%rdi
  7f814f:	vzeroupper
  7f8152:	call   9d06d0 <MVM_nativeref_lex_name_n@plt>
  7f8157:	jmp    7fa0e1 <MVM_interp_run@@Base+0x10481>
  7f815c:	mov    0x38(%rsp),%rsi
  7f8161:	mov    0x2(%r12),%eax
  7f8166:	mov    0x70(%rsi),%rcx
  7f816a:	mov    (%rcx,%rax,8),%rcx
  7f816e:	test   %rcx,%rcx
  7f8171:	jne    7f8183 <MVM_interp_run@@Base+0xe523>
  7f8173:	mov    %eax,%edx
  7f8175:	mov    %r15,%rdi
  7f8178:	vzeroupper
  7f817b:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7f8180:	mov    %rax,%rcx
  7f8183:	mov    %rcx,%rsi
  7f8186:	mov    %r15,%rdi
  7f8189:	vzeroupper
  7f818c:	call   9d06e0 <MVM_nativeref_lex_name_s@plt>
  7f8191:	jmp    7fa0e1 <MVM_interp_run@@Base+0x10481>
  7f8196:	mov    0x30(%rsp),%rax
  7f819b:	movzwl 0x2(%r12),%ecx
  7f81a1:	mov    (%rax,%rcx,8),%rsi
  7f81a5:	movzwl 0x4(%r12),%ecx
  7f81ab:	mov    (%rax,%rcx,8),%rdx
  7f81af:	mov    %r15,%rdi
  7f81b2:	vzeroupper
  7f81b5:	call   9d06f0 <MVM_nativeref_pos_i@plt>
  7f81ba:	jmp    7fa0e1 <MVM_interp_run@@Base+0x10481>
  7f81bf:	mov    0x30(%rsp),%rax
  7f81c4:	movzwl 0x2(%r12),%ecx
  7f81ca:	mov    (%rax,%rcx,8),%rsi
  7f81ce:	movzwl 0x4(%r12),%ecx
  7f81d4:	mov    (%rax,%rcx,8),%rdx
  7f81d8:	mov    %r15,%rdi
  7f81db:	vzeroupper
  7f81de:	call   9d0700 <MVM_nativeref_pos_n@plt>
  7f81e3:	jmp    7fa0e1 <MVM_interp_run@@Base+0x10481>
  7f81e8:	mov    0x30(%rsp),%rax
  7f81ed:	movzwl 0x2(%r12),%ecx
  7f81f3:	mov    (%rax,%rcx,8),%rsi
  7f81f7:	movzwl 0x4(%r12),%ecx
  7f81fd:	mov    (%rax,%rcx,8),%rdx
  7f8201:	mov    %r15,%rdi
  7f8204:	vzeroupper
  7f8207:	call   9d0710 <MVM_nativeref_pos_s@plt>
  7f820c:	jmp    7fa0e1 <MVM_interp_run@@Base+0x10481>
  7f8211:	mov    0x30(%rsp),%rax
  7f8216:	movzwl 0x2(%r12),%ecx
  7f821c:	mov    (%rax,%rcx,8),%r14
  7f8220:	movzwl 0x4(%r12),%ecx
  7f8226:	mov    (%rax,%rcx,8),%r13
  7f822a:	mov    0x38(%rsp),%rsi
  7f822f:	mov    0x6(%r12),%eax
  7f8234:	mov    0x70(%rsi),%rcx
  7f8238:	mov    (%rcx,%rax,8),%r8
  7f823c:	test   %r8,%r8
  7f823f:	jne    7f8251 <MVM_interp_run@@Base+0xe5f1>
  7f8241:	mov    %eax,%edx
  7f8243:	mov    %r15,%rdi
  7f8246:	vzeroupper
  7f8249:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7f824e:	mov    %rax,%r8
  7f8251:	mov    0x1a8(%r15),%rax
  7f8258:	mov    0x30(%rax),%rax
  7f825c:	mov    0x20(%rax),%rax
  7f8260:	mov    0xc8(%rax),%rax
  7f8267:	mov    0x98(%rax),%rsi
  7f826e:	test   %rsi,%rsi
  7f8271:	je     7f8449 <MVM_interp_run@@Base+0xe7e9>
  7f8277:	mov    %r15,%rdi
  7f827a:	mov    %r14,%rdx
  7f827d:	mov    %r13,%rcx
  7f8280:	vzeroupper
  7f8283:	call   8867b0 <MVM_nativeref_attr_i@@Base+0x40>
  7f8288:	mov    0x30(%rsp),%rcx
  7f828d:	mov    0x28(%rsp),%rdx
  7f8292:	movzwl (%rdx),%edx
  7f8295:	mov    %rax,(%rcx,%rdx,8)
  7f8299:	mov    0x28(%rsp),%rax
  7f829e:	lea    0xc(%rax),%rcx
  7f82a2:	add    $0xe,%rax
  7f82a6:	mov    %rax,%r12
  7f82a9:	movzwl (%rcx),%eax
  7f82ac:	mov    %r12,0x28(%rsp)
  7f82b1:	mov    %eax,%r13d
  7f82b4:	jmp    *0x0(%rbp,%r13,8)
  7f82b9:	mov    0x30(%rsp),%rax
  7f82be:	movzwl 0x2(%r12),%ecx
  7f82c4:	mov    (%rax,%rcx,8),%r14
  7f82c8:	movzwl 0x4(%r12),%ecx
  7f82ce:	mov    (%rax,%rcx,8),%r13
  7f82d2:	mov    0x38(%rsp),%rsi
  7f82d7:	mov    0x6(%r12),%eax
  7f82dc:	mov    0x70(%rsi),%rcx
  7f82e0:	mov    (%rcx,%rax,8),%r8
  7f82e4:	test   %r8,%r8
  7f82e7:	jne    7f82f9 <MVM_interp_run@@Base+0xe699>
  7f82e9:	mov    %eax,%edx
  7f82eb:	mov    %r15,%rdi
  7f82ee:	vzeroupper
  7f82f1:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7f82f6:	mov    %rax,%r8
  7f82f9:	mov    0x1a8(%r15),%rax
  7f8300:	mov    0x30(%rax),%rax
  7f8304:	mov    0x20(%rax),%rax
  7f8308:	mov    0xc8(%rax),%rax
  7f830f:	mov    0xa0(%rax),%rsi
  7f8316:	test   %rsi,%rsi
  7f8319:	jne    7f8277 <MVM_interp_run@@Base+0xe617>
  7f831f:	lea    -0x515507(%rip),%rsi        # 2e2e1f <MVM_running_threads_context@@Base+0x2a2df7>
  7f8326:	xor    %eax,%eax
  7f8328:	mov    %r15,%rdi
  7f832b:	vzeroupper
  7f832e:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7f8333:	mov    0x30(%rsp),%rax
  7f8338:	movzwl 0x2(%r12),%ecx
  7f833e:	mov    (%rax,%rcx,8),%r14
  7f8342:	movzwl 0x4(%r12),%ecx
  7f8348:	mov    (%rax,%rcx,8),%r13
  7f834c:	mov    0x38(%rsp),%rsi
  7f8351:	mov    0x6(%r12),%eax
  7f8356:	mov    0x70(%rsi),%rcx
  7f835a:	mov    (%rcx,%rax,8),%r8
  7f835e:	test   %r8,%r8
  7f8361:	jne    7f8373 <MVM_interp_run@@Base+0xe713>
  7f8363:	mov    %eax,%edx
  7f8365:	mov    %r15,%rdi
  7f8368:	vzeroupper
  7f836b:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7f8370:	mov    %rax,%r8
  7f8373:	mov    0x1a8(%r15),%rax
  7f837a:	mov    0x30(%rax),%rax
  7f837e:	mov    0x20(%rax),%rax
  7f8382:	mov    0xc8(%rax),%rax
  7f8389:	mov    0xa8(%rax),%rsi
  7f8390:	test   %rsi,%rsi
  7f8393:	jne    7f8277 <MVM_interp_run@@Base+0xe617>
  7f8399:	lea    -0x5154cf(%rip),%rsi        # 2e2ed1 <MVM_running_threads_context@@Base+0x2a2ea9>
  7f83a0:	xor    %eax,%eax
  7f83a2:	mov    %r15,%rdi
  7f83a5:	vzeroupper
  7f83a8:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7f83ad:	mov    0x30(%rsp),%rax
  7f83b2:	movzwl 0x2(%r12),%ecx
  7f83b8:	mov    (%rax,%rcx,8),%r14
  7f83bc:	movzwl 0x4(%r12),%ecx
  7f83c2:	mov    (%rax,%rcx,8),%r13
  7f83c6:	mov    0x38(%rsp),%rsi
  7f83cb:	mov    0x6(%r12),%eax
  7f83d0:	mov    0x70(%rsi),%rcx
  7f83d4:	mov    (%rcx,%rax,8),%r8
  7f83d8:	test   %r8,%r8
  7f83db:	jne    7f83ed <MVM_interp_run@@Base+0xe78d>
  7f83dd:	mov    %eax,%edx
  7f83df:	mov    %r15,%rdi
  7f83e2:	vzeroupper
  7f83e5:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7f83ea:	mov    %rax,%r8
  7f83ed:	mov    0x1a8(%r15),%rax
  7f83f4:	mov    0x30(%rax),%rax
  7f83f8:	mov    0x20(%rax),%rax
  7f83fc:	mov    0xc8(%rax),%rax
  7f8403:	mov    0xb0(%rax),%rsi
  7f840a:	test   %rsi,%rsi
  7f840d:	jne    7f8277 <MVM_interp_run@@Base+0xe617>
  7f8413:	lea    -0x515584(%rip),%rsi        # 2e2e96 <MVM_running_threads_context@@Base+0x2a2e6e>
  7f841a:	xor    %eax,%eax
  7f841c:	mov    %r15,%rdi
  7f841f:	vzeroupper
  7f8422:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7f8427:	mov    0x1a8(%r15),%rax
  7f842e:	mov    0x30(%rax),%rax
  7f8432:	mov    0x20(%rax),%rax
  7f8436:	mov    0xc8(%rax),%rax
  7f843d:	mov    0x98(%rax),%rsi
  7f8444:	test   %rsi,%rsi
  7f8447:	jne    7f845d <MVM_interp_run@@Base+0xe7fd>
  7f8449:	lea    -0x5155f5(%rip),%rsi        # 2e2e5b <MVM_running_threads_context@@Base+0x2a2e33>
  7f8450:	xor    %eax,%eax
  7f8452:	mov    %r15,%rdi
  7f8455:	vzeroupper
  7f8458:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7f845d:	mov    0x30(%rsp),%rax
  7f8462:	movzwl 0x6(%r12),%ecx
  7f8468:	mov    (%rax,%rcx,8),%r8
  7f846c:	movzwl 0x4(%r12),%ecx
  7f8472:	mov    (%rax,%rcx,8),%rcx
  7f8476:	movzwl 0x2(%r12),%edx
  7f847c:	mov    (%rax,%rdx,8),%rdx
  7f8480:	mov    %r15,%rdi
  7f8483:	vzeroupper
  7f8486:	call   8867b0 <MVM_nativeref_attr_i@@Base+0x40>
  7f848b:	jmp    7f871f <MVM_interp_run@@Base+0xeabf>
  7f8490:	mov    0x1a8(%r15),%rax
  7f8497:	mov    0x30(%rax),%rax
  7f849b:	mov    0x20(%rax),%rax
  7f849f:	mov    0xc8(%rax),%rax
  7f84a6:	mov    0xa0(%rax),%rsi
  7f84ad:	test   %rsi,%rsi
  7f84b0:	je     7f831f <MVM_interp_run@@Base+0xe6bf>
  7f84b6:	mov    0x30(%rsp),%rax
  7f84bb:	movzwl 0x6(%r12),%ecx
  7f84c1:	mov    (%rax,%rcx,8),%r8
  7f84c5:	movzwl 0x4(%r12),%ecx
  7f84cb:	mov    (%rax,%rcx,8),%rcx
  7f84cf:	movzwl 0x2(%r12),%edx
  7f84d5:	mov    (%rax,%rdx,8),%rdx
  7f84d9:	mov    %r15,%rdi
  7f84dc:	vzeroupper
  7f84df:	call   8867b0 <MVM_nativeref_attr_i@@Base+0x40>
  7f84e4:	jmp    7f3d83 <MVM_interp_run@@Base+0xa123>
  7f84e9:	mov    0x1a8(%r15),%rax
  7f84f0:	mov    0x30(%rax),%rax
  7f84f4:	mov    0x20(%rax),%rax
  7f84f8:	mov    0xc8(%rax),%rax
  7f84ff:	mov    0xa8(%rax),%rsi
  7f8506:	test   %rsi,%rsi
  7f8509:	jne    7f845d <MVM_interp_run@@Base+0xe7fd>
  7f850f:	jmp    7f8399 <MVM_interp_run@@Base+0xe739>
  7f8514:	mov    0x1a8(%r15),%rax
  7f851b:	mov    0x30(%rax),%rax
  7f851f:	mov    0x20(%rax),%rax
  7f8523:	mov    0xc8(%rax),%rax
  7f852a:	mov    0xb0(%rax),%rsi
  7f8531:	test   %rsi,%rsi
  7f8534:	jne    7f845d <MVM_interp_run@@Base+0xe7fd>
  7f853a:	jmp    7f8413 <MVM_interp_run@@Base+0xe7b3>
  7f853f:	mov    0x30(%rsp),%rax
  7f8544:	movzwl 0x2(%r12),%ecx
  7f854a:	mov    (%rax,%rcx,8),%rsi
  7f854e:	mov    %r15,%rdi
  7f8551:	vzeroupper
  7f8554:	call   9d0720 <MVM_nativecall_sizeof@plt>
  7f8559:	jmp    7ea992 <MVM_interp_run@@Base+0xd32>
  7f855e:	lea    -0x500c28(%rip),%rsi        # 2f793d <MVM_running_threads_context@@Base+0x2b7915>
  7f8565:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7f856a:	nopw   0x0(%rax,%rax,1)
  7f8570:	mov    0x30(%rsp),%rcx
  7f8575:	movzwl 0x2(%r12),%eax
  7f857b:	mov    (%rcx,%rax,8),%rax
  7f857f:	lea    -0x1(%rax),%rdx
  7f8583:	cmp    $0x4,%rdx
  7f8587:	jae    7f85d2 <MVM_interp_run@@Base+0xe972>
  7f8589:	movzwl 0x4(%r12),%edx
  7f858f:	mov    (%rcx,%rdx,8),%rdx
  7f8593:	movzwl (%r12),%esi
  7f8598:	mov    (%rcx,%rsi,8),%rsi
  7f859c:	lea    -0x4218b3(%rip),%rcx        # 3d6cf0 <MVM_running_threads_context@@Base+0x396cc8>
  7f85a3:	mov    -0x4(%rcx,%rax,4),%ecx
  7f85a7:	mov    %r15,%rdi
  7f85aa:	vzeroupper
  7f85ad:	call   9d0730 <MVM_unicode_normalize_codepoints@plt>
  7f85b2:	mov    0x28(%rsp),%rax
  7f85b7:	lea    0x6(%rax),%rcx
  7f85bb:	add    $0x8,%rax
  7f85bf:	mov    %rax,%r12
  7f85c2:	movzwl (%rcx),%eax
  7f85c5:	mov    %r12,0x28(%rsp)
  7f85ca:	mov    %eax,%r13d
  7f85cd:	jmp    *0x0(%rbp,%r13,8)
  7f85d2:	mov    %eax,%edx
  7f85d4:	lea    -0x592490(%rip),%rsi        # 26614b <MVM_running_threads_context@@Base+0x226123>
  7f85db:	xor    %eax,%eax
  7f85dd:	mov    %r15,%rdi
  7f85e0:	vzeroupper
  7f85e3:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7f85e8:	mov    0x30(%rsp),%rax
  7f85ed:	movzwl 0x2(%r12),%ecx
  7f85f3:	mov    (%rax,%rcx,8),%rax
  7f85f7:	testb  $0x1,0xc(%rax)
  7f85fb:	jne    7f8643 <MVM_interp_run@@Base+0xe9e3>
  7f85fd:	mov    0x10(%rax),%rcx
  7f8601:	mov    0x10(%rcx),%rdx
  7f8605:	cmpl   $0x1,0x1c8(%rdx)
  7f860c:	jne    7f8643 <MVM_interp_run@@Base+0xe9e3>
  7f860e:	mov    0x18(%rcx),%rcx
  7f8612:	movzbl 0x8(%rcx),%ecx
  7f8616:	cmp    $0x3,%ecx
  7f8619:	je     7f8620 <MVM_interp_run@@Base+0xe9c0>
  7f861b:	cmp    $0x9,%ecx
  7f861e:	jne    7f8643 <MVM_interp_run@@Base+0xe9e3>
  7f8620:	mov    0x18(%rax),%rdx
  7f8624:	mov    0x20(%rax),%rcx
  7f8628:	shl    $0x2,%rcx
  7f862c:	mov    %rcx,%rsi
  7f862f:	add    0x30(%rax),%rsi
  7f8633:	mov    %r15,%rdi
  7f8636:	vzeroupper
  7f8639:	call   9d1d10 <MVM_unicode_codepoints_c_array_to_nfg_string@plt>
  7f863e:	jmp    7ea992 <MVM_interp_run@@Base+0xd32>
  7f8643:	lea    -0x5ab20a(%rip),%rsi        # 24d440 <MVM_running_threads_context@@Base+0x20d418>
  7f864a:	lea    -0x5b0bcb(%rip),%rdx        # 247a86 <MVM_running_threads_context@@Base+0x207a5e>
  7f8651:	xor    %eax,%eax
  7f8653:	mov    %r15,%rdi
  7f8656:	vzeroupper
  7f8659:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7f865e:	xchg   %ax,%ax
  7f8660:	mov    0x30(%rsp),%rax
  7f8665:	movzwl 0x2(%r12),%ecx
  7f866b:	mov    (%rax,%rcx,8),%rcx
  7f866f:	lea    -0x1(%rcx),%rdx
  7f8673:	cmp    $0x4,%rdx
  7f8677:	jae    7f86c2 <MVM_interp_run@@Base+0xea62>
  7f8679:	movzwl (%r12),%edx
  7f867e:	mov    (%rax,%rdx,8),%rsi
  7f8682:	lea    -0x421999(%rip),%rdx        # 3d6cf0 <MVM_running_threads_context@@Base+0x396cc8>
  7f8689:	mov    -0x4(%rdx,%rcx,4),%edx
  7f868d:	movzwl 0x4(%r12),%ecx
  7f8693:	mov    (%rax,%rcx,8),%rcx
  7f8697:	mov    %r15,%rdi
  7f869a:	vzeroupper
  7f869d:	call   9d0740 <MVM_unicode_string_to_codepoints@plt>
  7f86a2:	mov    0x28(%rsp),%rax
  7f86a7:	lea    0x6(%rax),%rcx
  7f86ab:	add    $0x8,%rax
  7f86af:	mov    %rax,%r12
  7f86b2:	movzwl (%rcx),%eax
  7f86b5:	mov    %r12,0x28(%rsp)
  7f86ba:	mov    %eax,%r13d
  7f86bd:	jmp    *0x0(%rbp,%r13,8)
  7f86c2:	mov    %ecx,%edx
  7f86c4:	jmp    7f85d4 <MVM_interp_run@@Base+0xe974>
  7f86c9:	mov    0x30(%rsp),%rax
  7f86ce:	movzwl 0x2(%r12),%ecx
  7f86d4:	mov    (%rax,%rcx,8),%rsi
  7f86d8:	mov    %r15,%rdi
  7f86db:	vzeroupper
  7f86de:	call   9d0750 <MVM_code_location@plt>
  7f86e3:	jmp    7ea992 <MVM_interp_run@@Base+0xd32>
  7f86e8:	mov    0x30(%rsp),%rax
  7f86ed:	movzwl 0x2(%r12),%ecx
  7f86f3:	mov    (%rax,%rcx,8),%rsi
  7f86f7:	movzwl 0x4(%r12),%ecx
  7f86fd:	mov    (%rax,%rcx,8),%rdx
  7f8701:	movzwl 0x6(%r12),%ecx
  7f8707:	mov    (%rax,%rcx,8),%rcx
  7f870b:	mov    %r15,%rdi
  7f870e:	mov    $0x1,%r8d
  7f8714:	xor    %r9d,%r9d
  7f8717:	vzeroupper
  7f871a:	call   920d40 <MVM_string_equal_at_ignore_case@@Base+0x10>
  7f871f:	mov    0x30(%rsp),%rcx
  7f8724:	mov    0x28(%rsp),%rdx
  7f8729:	movzwl (%rdx),%edx
  7f872c:	mov    %rax,(%rcx,%rdx,8)
  7f8730:	mov    0x28(%rsp),%rax
  7f8735:	lea    0x8(%rax),%rcx
  7f8739:	add    $0xa,%rax
  7f873d:	mov    %rax,%r12
  7f8740:	movzwl (%rcx),%eax
  7f8743:	mov    %r12,0x28(%rsp)
  7f8748:	mov    %eax,%r13d
  7f874b:	jmp    *0x0(%rbp,%r13,8)
  7f8750:	mov    0x30(%rsp),%rax
  7f8755:	movzwl 0x2(%r12),%ecx
  7f875b:	mov    (%rax,%rcx,8),%rsi
  7f875f:	test   %rsi,%rsi
  7f8762:	je     7f87d7 <MVM_interp_run@@Base+0xeb77>
  7f8764:	testb  $0x1,0xc(%rsi)
  7f8768:	jne    7f87f9 <MVM_interp_run@@Base+0xeb99>
  7f876e:	movzwl 0x4(%r12),%ecx
  7f8774:	mov    (%rax,%rcx,8),%rdx
  7f8778:	mov    $0xffffffffffffffff,%rcx
  7f877f:	test   %rdx,%rdx
  7f8782:	js     7f87ae <MVM_interp_run@@Base+0xeb4e>
  7f8784:	mov    0x24(%rsi),%edi
  7f8787:	cmp    %rdi,%rdx
  7f878a:	jae    7f87ae <MVM_interp_run@@Base+0xeb4e>
  7f878c:	mov    %r15,%rdi
  7f878f:	vzeroupper
  7f8792:	call   91bee0 <MVM_string_substrings_equal_nocheck@@Base+0xb80>
  7f8797:	mov    %r15,%rdi
  7f879a:	mov    %eax,%esi
  7f879c:	call   9221e0 <MVM_string_equal_at_ignore_case@@Base+0x14b0>
  7f87a1:	movslq %eax,%rcx
  7f87a4:	mov    0x30(%rsp),%rax
  7f87a9:	mov    0x28(%rsp),%r12
  7f87ae:	movzwl (%r12),%edx
  7f87b3:	mov    %rcx,(%rax,%rdx,8)
  7f87b7:	mov    0x28(%rsp),%rax
  7f87bc:	lea    0x6(%rax),%rcx
  7f87c0:	add    $0x8,%rax
  7f87c4:	mov    %rax,%r12
  7f87c7:	movzwl (%rcx),%eax
  7f87ca:	mov    %r12,0x28(%rsp)
  7f87cf:	mov    %eax,%r13d
  7f87d2:	jmp    *0x0(%rbp,%r13,8)
  7f87d7:	lea    -0x5acf10(%rip),%rsi        # 24b8ce <MVM_running_threads_context@@Base+0x20b8a6>
  7f87de:	lea    -0x5b1eaf(%rip),%rdx        # 246936 <MVM_running_threads_context@@Base+0x20690e>
  7f87e5:	lea    -0x5a2620(%rip),%rcx        # 2561cc <MVM_running_threads_context@@Base+0x2161a4>
  7f87ec:	xor    %eax,%eax
  7f87ee:	mov    %r15,%rdi
  7f87f1:	vzeroupper
  7f87f4:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7f87f9:	lea    -0x5acf32(%rip),%rsi        # 24b8ce <MVM_running_threads_context@@Base+0x20b8a6>
  7f8800:	lea    -0x5b1ed1(%rip),%rdx        # 246936 <MVM_running_threads_context@@Base+0x20690e>
  7f8807:	lea    -0x5b234f(%rip),%rcx        # 2464bf <MVM_running_threads_context@@Base+0x206497>
  7f880e:	xor    %eax,%eax
  7f8810:	mov    %r15,%rdi
  7f8813:	vzeroupper
  7f8816:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7f881b:	nopl   0x0(%rax,%rax,1)
  7f8820:	mov    0x30(%rsp),%rax
  7f8825:	movzwl (%r12),%ecx
  7f882a:	mov    (%rax,%rcx,8),%rax
  7f882e:	movzbl 0xc(%rax),%ecx
  7f8832:	test   $0x1,%cl
  7f8835:	jne    7f8860 <MVM_interp_run@@Base+0xec00>
  7f8837:	or     $0x20,%cl
  7f883a:	mov    %cl,0xc(%rax)
  7f883d:	lea    0x2(%r12),%rax
  7f8842:	add    $0x4,%r12
  7f8846:	movzwl (%rax),%eax
  7f8849:	mov    %r12,0x28(%rsp)
  7f884e:	mov    %eax,%r13d
  7f8851:	jmp    *0x0(%rbp,%r13,8)
  7f8856:	cs nopw 0x0(%rax,%rax,1)
  7f8860:	mov    0x10(%rax),%rax
  7f8864:	orw    $0x40,0x26(%rax)
  7f8869:	lea    0x2(%r12),%rax
  7f886e:	add    $0x4,%r12
  7f8872:	movzwl (%rax),%eax
  7f8875:	mov    %r12,0x28(%rsp)
  7f887a:	mov    %eax,%r13d
  7f887d:	jmp    *0x0(%rbp,%r13,8)
  7f8882:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f8890:	mov    0x30(%rsp),%rax
  7f8895:	movzwl (%r12),%ecx
  7f889a:	mov    (%rax,%rcx,8),%rsi
  7f889e:	mov    %r15,%rdi
  7f88a1:	vzeroupper
  7f88a4:	call   9d0760 <MVM_sc_disclaim@plt>
  7f88a9:	mov    0x28(%rsp),%rax
  7f88ae:	lea    0x2(%rax),%rcx
  7f88b2:	add    $0x4,%rax
  7f88b6:	mov    %rax,%r12
  7f88b9:	movzwl (%rcx),%eax
  7f88bc:	mov    %r12,0x28(%rsp)
  7f88c1:	mov    %eax,%r13d
  7f88c4:	jmp    *0x0(%rbp,%r13,8)
  7f88c9:	nopl   0x0(%rax)
  7f88d0:	mov    0x30(%rsp),%rax
  7f88d5:	movzwl (%r12),%ecx
  7f88da:	mov    (%rax,%rcx,8),%rsi
  7f88de:	mov    %r15,%rdi
  7f88e1:	vzeroupper
  7f88e4:	call   9d0770 <MVM_thread_set_self_name@plt>
  7f88e9:	mov    0x28(%rsp),%rax
  7f88ee:	lea    0x2(%rax),%rcx
  7f88f2:	add    $0x4,%rax
  7f88f6:	mov    %rax,%r12
  7f88f9:	movzwl (%rcx),%eax
  7f88fc:	mov    %r12,0x28(%rsp)
  7f8901:	mov    %eax,%r13d
  7f8904:	jmp    *0x0(%rbp,%r13,8)
  7f8909:	mov    0x30(%rsp),%rax
  7f890e:	movzwl 0x2(%r12),%ecx
  7f8914:	mov    (%rax,%rcx,8),%rdx
  7f8918:	movzwl 0x4(%r12),%ecx
  7f891e:	mov    (%rax,%rcx,8),%rcx
  7f8922:	movzwl 0x6(%r12),%esi
  7f8928:	mov    (%rax,%rsi,8),%rax
  7f892c:	mov    %rcx,0xa0(%rsp)
  7f8934:	mov    %rax,0xa8(%rsp)
  7f893c:	testb  $0x1,0xc(%rdx)
  7f8940:	jne    7f8965 <MVM_interp_run@@Base+0xed05>
  7f8942:	mov    0x10(%rdx),%rsi
  7f8946:	mov    0x10(%rsi),%rax
  7f894a:	lea    0x18(%rdx),%rcx
  7f894e:	mov    %rsp,%rdi
  7f8951:	lea    0x2e0(%rsp),%r8
  7f8959:	mov    %r8,(%rdi)
  7f895c:	movl   $0x4,0x8(%rdi)
  7f8963:	jmp    7f8977 <MVM_interp_run@@Base+0xed17>
  7f8965:	lea    -0x59e2d4(%rip),%rsi        # 25a698 <MVM_running_threads_context@@Base+0x21a670>
  7f896c:	mov    %r15,%rdi
  7f896f:	vzeroupper
  7f8972:	call   9cfa50 <MVM_exception_throw_not_concrete@plt>
  7f8977:	lea    0xa0(%rsp),%r9
  7f897f:	mov    $0x2,%r8d
  7f8985:	mov    %r15,%rdi
  7f8988:	vzeroupper
  7f898b:	call   *0xd8(%rax)
  7f8991:	mov    0x2e0(%rsp),%rax
  7f8999:	jmp    7f871f <MVM_interp_run@@Base+0xeabf>
  7f899e:	mov    0x30(%rsp),%rax
  7f89a3:	movzwl 0x2(%r12),%ecx
  7f89a9:	mov    (%rax,%rcx,8),%rdx
  7f89ad:	movzwl 0x4(%r12),%ecx
  7f89b3:	mov    (%rax,%rcx,8),%rcx
  7f89b7:	movzwl 0x6(%r12),%esi
  7f89bd:	mov    (%rax,%rsi,8),%rax
  7f89c1:	mov    %rcx,0xa0(%rsp)
  7f89c9:	mov    %rax,0xa8(%rsp)
  7f89d1:	testb  $0x1,0xc(%rdx)
  7f89d5:	jne    7f8a1f <MVM_interp_run@@Base+0xedbf>
  7f89d7:	mov    0x10(%rdx),%rsi
  7f89db:	mov    0x10(%rsi),%rax
  7f89df:	lea    0x18(%rdx),%rcx
  7f89e3:	mov    %rsp,%rdi
  7f89e6:	lea    0x2e0(%rsp),%r8
  7f89ee:	mov    %r8,(%rdi)
  7f89f1:	movl   $0x14,0x8(%rdi)
  7f89f8:	lea    0xa0(%rsp),%r9
  7f8a00:	mov    $0x2,%r8d
  7f8a06:	mov    %r15,%rdi
  7f8a09:	vzeroupper
  7f8a0c:	call   *0xd8(%rax)
  7f8a12:	mov    0x2e0(%rsp),%rax
  7f8a1a:	jmp    7f3d83 <MVM_interp_run@@Base+0xa123>
  7f8a1f:	lea    -0x5b6ddb(%rip),%rsi        # 241c4b <MVM_running_threads_context@@Base+0x201c23>
  7f8a26:	mov    %r15,%rdi
  7f8a29:	vzeroupper
  7f8a2c:	call   9cfa50 <MVM_exception_throw_not_concrete@plt>
  7f8a31:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f8a40:	mov    0x30(%rsp),%rax
  7f8a45:	movzwl 0x2(%r12),%ecx
  7f8a4b:	mov    (%rax,%rcx,8),%rdx
  7f8a4f:	movzwl 0x4(%r12),%ecx
  7f8a55:	mov    (%rax,%rcx,8),%rcx
  7f8a59:	movzwl 0x6(%r12),%esi
  7f8a5f:	mov    (%rax,%rsi,8),%rax
  7f8a63:	mov    %rcx,0xa0(%rsp)
  7f8a6b:	mov    %rax,0xa8(%rsp)
  7f8a73:	testb  $0x1,0xc(%rdx)
  7f8a77:	jne    7f8aef <MVM_interp_run@@Base+0xee8f>
  7f8a79:	mov    0x10(%rdx),%rsi
  7f8a7d:	mov    0x10(%rsi),%rax
  7f8a81:	lea    0x18(%rdx),%rcx
  7f8a85:	mov    %rsp,%rdi
  7f8a88:	lea    0x2e0(%rsp),%r8
  7f8a90:	mov    %r8,(%rdi)
  7f8a93:	movl   $0x6,0x8(%rdi)
  7f8a9a:	lea    0xa0(%rsp),%r9
  7f8aa2:	mov    $0x2,%r8d
  7f8aa8:	mov    %r15,%rdi
  7f8aab:	vzeroupper
  7f8aae:	call   *0xd8(%rax)
  7f8ab4:	vmovsd 0x2e0(%rsp),%xmm0
  7f8abd:	mov    0x30(%rsp),%rax
  7f8ac2:	mov    0x28(%rsp),%rcx
  7f8ac7:	movzwl (%rcx),%ecx
  7f8aca:	vmovsd %xmm0,(%rax,%rcx,8)
  7f8acf:	mov    0x28(%rsp),%rax
  7f8ad4:	lea    0x8(%rax),%rcx
  7f8ad8:	add    $0xa,%rax
  7f8adc:	mov    %rax,%r12
  7f8adf:	movzwl (%rcx),%eax
  7f8ae2:	mov    %r12,0x28(%rsp)
  7f8ae7:	mov    %eax,%r13d
  7f8aea:	jmp    *0x0(%rbp,%r13,8)
  7f8aef:	lea    -0x5a3e25(%rip),%rsi        # 254cd1 <MVM_running_threads_context@@Base+0x214ca9>
  7f8af6:	mov    %r15,%rdi
  7f8af9:	vzeroupper
  7f8afc:	call   9cfa50 <MVM_exception_throw_not_concrete@plt>
  7f8b01:	mov    0x30(%rsp),%rax
  7f8b06:	movzwl 0x2(%r12),%ecx
  7f8b0c:	mov    (%rax,%rcx,8),%rdx
  7f8b10:	movzwl 0x4(%r12),%ecx
  7f8b16:	mov    (%rax,%rcx,8),%rcx
  7f8b1a:	movzwl 0x6(%r12),%esi
  7f8b20:	mov    (%rax,%rsi,8),%rax
  7f8b24:	mov    %rcx,0xa0(%rsp)
  7f8b2c:	mov    %rax,0xa8(%rsp)
  7f8b34:	testb  $0x1,0xc(%rdx)
  7f8b38:	jne    7f8b60 <MVM_interp_run@@Base+0xef00>
  7f8b3a:	mov    0x10(%rdx),%rsi
  7f8b3e:	mov    0x10(%rsi),%rax
  7f8b42:	lea    0x18(%rdx),%rcx
  7f8b46:	mov    %rsp,%rdi
  7f8b49:	lea    0x2e0(%rsp),%r8
  7f8b51:	mov    %r8,(%rdi)
  7f8b54:	movl   $0x7,0x8(%rdi)
  7f8b5b:	jmp    7f8977 <MVM_interp_run@@Base+0xed17>
  7f8b60:	lea    -0x5ad502(%rip),%rsi        # 24b665 <MVM_running_threads_context@@Base+0x20b63d>
  7f8b67:	mov    %r15,%rdi
  7f8b6a:	vzeroupper
  7f8b6d:	call   9cfa50 <MVM_exception_throw_not_concrete@plt>
  7f8b72:	mov    0x30(%rsp),%rax
  7f8b77:	movzwl 0x2(%r12),%ecx
  7f8b7d:	mov    (%rax,%rcx,8),%rdx
  7f8b81:	movzwl 0x4(%r12),%ecx
  7f8b87:	mov    (%rax,%rcx,8),%rcx
  7f8b8b:	movzwl 0x6(%r12),%esi
  7f8b91:	mov    (%rax,%rsi,8),%rax
  7f8b95:	mov    %rcx,0xa0(%rsp)
  7f8b9d:	mov    %rax,0xa8(%rsp)
  7f8ba5:	testb  $0x1,0xc(%rdx)
  7f8ba9:	jne    7f8bd1 <MVM_interp_run@@Base+0xef71>
  7f8bab:	mov    0x10(%rdx),%rsi
  7f8baf:	mov    0x10(%rsi),%rax
  7f8bb3:	lea    0x18(%rdx),%rcx
  7f8bb7:	mov    %rsp,%rdi
  7f8bba:	lea    0x2e0(%rsp),%r8
  7f8bc2:	mov    %r8,(%rdi)
  7f8bc5:	movl   $0x8,0x8(%rdi)
  7f8bcc:	jmp    7f8977 <MVM_interp_run@@Base+0xed17>
  7f8bd1:	lea    -0x5a73c6(%rip),%rsi        # 251812 <MVM_running_threads_context@@Base+0x2117ea>
  7f8bd8:	mov    %r15,%rdi
  7f8bdb:	vzeroupper
  7f8bde:	call   9cfa50 <MVM_exception_throw_not_concrete@plt>
  7f8be3:	mov    0x30(%rsp),%rax
  7f8be8:	movzwl 0x2(%r12),%ecx
  7f8bee:	mov    (%rax,%rcx,8),%rdx
  7f8bf2:	movzwl 0x4(%r12),%ecx
  7f8bf8:	mov    (%rax,%rcx,8),%rcx
  7f8bfc:	movzwl 0x6(%r12),%esi
  7f8c02:	mov    (%rax,%rsi,8),%rsi
  7f8c06:	movzwl 0x8(%r12),%edi
  7f8c0c:	mov    (%rax,%rdi,8),%rax
  7f8c10:	mov    %rcx,0xa0(%rsp)
  7f8c18:	mov    %rsi,0xa8(%rsp)
  7f8c20:	mov    %rax,0xb0(%rsp)
  7f8c28:	testb  $0x1,0xc(%rdx)
  7f8c2c:	jne    7f8c51 <MVM_interp_run@@Base+0xeff1>
  7f8c2e:	mov    0x10(%rdx),%rsi
  7f8c32:	mov    0x10(%rsi),%rax
  7f8c36:	lea    0x18(%rdx),%rcx
  7f8c3a:	mov    %rsp,%rdi
  7f8c3d:	lea    0x2e0(%rsp),%r8
  7f8c45:	mov    %r8,(%rdi)
  7f8c48:	movl   $0x4,0x8(%rdi)
  7f8c4f:	jmp    7f8c63 <MVM_interp_run@@Base+0xf003>
  7f8c51:	lea    -0x59e5d6(%rip),%rsi        # 25a682 <MVM_running_threads_context@@Base+0x21a65a>
  7f8c58:	mov    %r15,%rdi
  7f8c5b:	vzeroupper
  7f8c5e:	call   9cfa50 <MVM_exception_throw_not_concrete@plt>
  7f8c63:	lea    0xa0(%rsp),%r9
  7f8c6b:	mov    $0x3,%r8d
  7f8c71:	mov    %r15,%rdi
  7f8c74:	vzeroupper
  7f8c77:	call   *0xd8(%rax)
  7f8c7d:	mov    0x2e0(%rsp),%rax
  7f8c85:	mov    0x30(%rsp),%rcx
  7f8c8a:	mov    0x28(%rsp),%rdx
  7f8c8f:	movzwl (%rdx),%edx
  7f8c92:	mov    %rax,(%rcx,%rdx,8)
  7f8c96:	mov    0x28(%rsp),%rax
  7f8c9b:	lea    0xa(%rax),%rcx
  7f8c9f:	add    $0xc,%rax
  7f8ca3:	mov    %rax,%r12
  7f8ca6:	movzwl (%rcx),%eax
  7f8ca9:	mov    %r12,0x28(%rsp)
  7f8cae:	mov    %eax,%r13d
  7f8cb1:	jmp    *0x0(%rbp,%r13,8)
  7f8cb6:	mov    0x30(%rsp),%rax
  7f8cbb:	movzwl 0x2(%r12),%ecx
  7f8cc1:	mov    (%rax,%rcx,8),%rdx
  7f8cc5:	movzwl 0x4(%r12),%ecx
  7f8ccb:	mov    (%rax,%rcx,8),%rcx
  7f8ccf:	movzwl 0x6(%r12),%esi
  7f8cd5:	mov    (%rax,%rsi,8),%rsi
  7f8cd9:	movzwl 0x8(%r12),%edi
  7f8cdf:	mov    (%rax,%rdi,8),%rax
  7f8ce3:	mov    %rcx,0xa0(%rsp)
  7f8ceb:	mov    %rsi,0xa8(%rsp)
  7f8cf3:	mov    %rax,0xb0(%rsp)
  7f8cfb:	testb  $0x1,0xc(%rdx)
  7f8cff:	jne    7f8d27 <MVM_interp_run@@Base+0xf0c7>
  7f8d01:	mov    0x10(%rdx),%rsi
  7f8d05:	mov    0x10(%rsi),%rax
  7f8d09:	lea    0x18(%rdx),%rcx
  7f8d0d:	mov    %rsp,%rdi
  7f8d10:	lea    0x2e0(%rsp),%r8
  7f8d18:	mov    %r8,(%rdi)
  7f8d1b:	movl   $0x14,0x8(%rdi)
  7f8d22:	jmp    7f8c63 <MVM_interp_run@@Base+0xf003>
  7f8d27:	lea    -0x5b70f9(%rip),%rsi        # 241c35 <MVM_running_threads_context@@Base+0x201c0d>
  7f8d2e:	mov    %r15,%rdi
  7f8d31:	vzeroupper
  7f8d34:	call   9cfa50 <MVM_exception_throw_not_concrete@plt>
  7f8d39:	nopl   0x0(%rax)
  7f8d40:	mov    0x30(%rsp),%rax
  7f8d45:	movzwl 0x2(%r12),%ecx
  7f8d4b:	mov    (%rax,%rcx,8),%rdx
  7f8d4f:	movzwl 0x4(%r12),%ecx
  7f8d55:	mov    (%rax,%rcx,8),%rcx
  7f8d59:	movzwl 0x6(%r12),%esi
  7f8d5f:	mov    (%rax,%rsi,8),%rsi
  7f8d63:	movzwl 0x8(%r12),%edi
  7f8d69:	mov    (%rax,%rdi,8),%rax
  7f8d6d:	mov    %rcx,0xa0(%rsp)
  7f8d75:	mov    %rsi,0xa8(%rsp)
  7f8d7d:	mov    %rax,0xb0(%rsp)
  7f8d85:	testb  $0x1,0xc(%rdx)
  7f8d89:	jne    7f8e01 <MVM_interp_run@@Base+0xf1a1>
  7f8d8b:	mov    0x10(%rdx),%rsi
  7f8d8f:	mov    0x10(%rsi),%rax
  7f8d93:	lea    0x18(%rdx),%rcx
  7f8d97:	mov    %rsp,%rdi
  7f8d9a:	lea    0x2e0(%rsp),%r8
  7f8da2:	mov    %r8,(%rdi)
  7f8da5:	movl   $0x6,0x8(%rdi)
  7f8dac:	lea    0xa0(%rsp),%r9
  7f8db4:	mov    $0x3,%r8d
  7f8dba:	mov    %r15,%rdi
  7f8dbd:	vzeroupper
  7f8dc0:	call   *0xd8(%rax)
  7f8dc6:	vmovsd 0x2e0(%rsp),%xmm0
  7f8dcf:	mov    0x30(%rsp),%rax
  7f8dd4:	mov    0x28(%rsp),%rcx
  7f8dd9:	movzwl (%rcx),%ecx
  7f8ddc:	vmovsd %xmm0,(%rax,%rcx,8)
  7f8de1:	mov    0x28(%rsp),%rax
  7f8de6:	lea    0xa(%rax),%rcx
  7f8dea:	add    $0xc,%rax
  7f8dee:	mov    %rax,%r12
  7f8df1:	movzwl (%rcx),%eax
  7f8df4:	mov    %r12,0x28(%rsp)
  7f8df9:	mov    %eax,%r13d
  7f8dfc:	jmp    *0x0(%rbp,%r13,8)
  7f8e01:	lea    -0x5a414d(%rip),%rsi        # 254cbb <MVM_running_threads_context@@Base+0x214c93>
  7f8e08:	mov    %r15,%rdi
  7f8e0b:	vzeroupper
  7f8e0e:	call   9cfa50 <MVM_exception_throw_not_concrete@plt>
  7f8e13:	mov    0x30(%rsp),%rax
  7f8e18:	movzwl 0x2(%r12),%ecx
  7f8e1e:	mov    (%rax,%rcx,8),%rdx
  7f8e22:	movzwl 0x4(%r12),%ecx
  7f8e28:	mov    (%rax,%rcx,8),%rcx
  7f8e2c:	movzwl 0x6(%r12),%esi
  7f8e32:	mov    (%rax,%rsi,8),%rsi
  7f8e36:	movzwl 0x8(%r12),%edi
  7f8e3c:	mov    (%rax,%rdi,8),%rax
  7f8e40:	mov    %rcx,0xa0(%rsp)
  7f8e48:	mov    %rsi,0xa8(%rsp)
  7f8e50:	mov    %rax,0xb0(%rsp)
  7f8e58:	testb  $0x1,0xc(%rdx)
  7f8e5c:	jne    7f8e84 <MVM_interp_run@@Base+0xf224>
  7f8e5e:	mov    0x10(%rdx),%rsi
  7f8e62:	mov    0x10(%rsi),%rax
  7f8e66:	lea    0x18(%rdx),%rcx
  7f8e6a:	mov    %rsp,%rdi
  7f8e6d:	lea    0x2e0(%rsp),%r8
  7f8e75:	mov    %r8,(%rdi)
  7f8e78:	movl   $0x7,0x8(%rdi)
  7f8e7f:	jmp    7f8c63 <MVM_interp_run@@Base+0xf003>
  7f8e84:	lea    -0x5ad83c(%rip),%rsi        # 24b64f <MVM_running_threads_context@@Base+0x20b627>
  7f8e8b:	mov    %r15,%rdi
  7f8e8e:	vzeroupper
  7f8e91:	call   9cfa50 <MVM_exception_throw_not_concrete@plt>
  7f8e96:	mov    0x30(%rsp),%rax
  7f8e9b:	movzwl 0x2(%r12),%ecx
  7f8ea1:	mov    (%rax,%rcx,8),%rdx
  7f8ea5:	movzwl 0x4(%r12),%ecx
  7f8eab:	mov    (%rax,%rcx,8),%rcx
  7f8eaf:	movzwl 0x6(%r12),%esi
  7f8eb5:	mov    (%rax,%rsi,8),%rsi
  7f8eb9:	movzwl 0x8(%r12),%edi
  7f8ebf:	mov    (%rax,%rdi,8),%rax
  7f8ec3:	mov    %rcx,0xa0(%rsp)
  7f8ecb:	mov    %rsi,0xa8(%rsp)
  7f8ed3:	mov    %rax,0xb0(%rsp)
  7f8edb:	testb  $0x1,0xc(%rdx)
  7f8edf:	jne    7f8f07 <MVM_interp_run@@Base+0xf2a7>
  7f8ee1:	mov    0x10(%rdx),%rsi
  7f8ee5:	mov    0x10(%rsi),%rax
  7f8ee9:	lea    0x18(%rdx),%rcx
  7f8eed:	mov    %rsp,%rdi
  7f8ef0:	lea    0x2e0(%rsp),%r8
  7f8ef8:	mov    %r8,(%rdi)
  7f8efb:	movl   $0x8,0x8(%rdi)
  7f8f02:	jmp    7f8c63 <MVM_interp_run@@Base+0xf003>
  7f8f07:	lea    -0x5a7712(%rip),%rsi        # 2517fc <MVM_running_threads_context@@Base+0x2117d4>
  7f8f0e:	mov    %r15,%rdi
  7f8f11:	vzeroupper
  7f8f14:	call   9cfa50 <MVM_exception_throw_not_concrete@plt>
  7f8f19:	mov    0x30(%rsp),%rax
  7f8f1e:	movzwl 0x2(%r12),%ecx
  7f8f24:	mov    (%rax,%rcx,8),%r14
  7f8f28:	testb  $0x1,0xc(%r14)
  7f8f2d:	jne    7f8f7e <MVM_interp_run@@Base+0xf31e>
  7f8f2f:	movzwl 0x4(%r12),%ecx
  7f8f35:	mov    (%rax,%rcx,8),%rsi
  7f8f39:	lea    0xa0(%rsp),%rdx
  7f8f41:	mov    %r15,%rdi
  7f8f44:	vzeroupper
  7f8f47:	call   9d1220 <MVM_repr_populate_indices_array@plt>
  7f8f4c:	mov    0x10(%r14),%rsi
  7f8f50:	mov    0x10(%rsi),%rax
  7f8f54:	lea    0x18(%r14),%rcx
  7f8f58:	mov    0xa0(%rsp),%r8
  7f8f60:	mov    0x2d8(%r15),%r9
  7f8f67:	mov    %rsp,%rdx
  7f8f6a:	lea    0x2e0(%rsp),%rdi
  7f8f72:	mov    %rdi,(%rdx)
  7f8f75:	movl   $0x4,0x8(%rdx)
  7f8f7c:	jmp    7f8f93 <MVM_interp_run@@Base+0xf333>
  7f8f7e:	lea    -0x59e953(%rip),%rsi        # 25a632 <MVM_running_threads_context@@Base+0x21a60a>
  7f8f85:	mov    %r15,%rdi
  7f8f88:	mov    %r14,%rdx
  7f8f8b:	vzeroupper
  7f8f8e:	call   9cfa50 <MVM_exception_throw_not_concrete@plt>
  7f8f93:	mov    %r15,%rdi
  7f8f96:	mov    %r14,%rdx
  7f8f99:	call   *0xd8(%rax)
  7f8f9f:	mov    0x2e0(%rsp),%rax
  7f8fa7:	jmp    7fa0e1 <MVM_interp_run@@Base+0x10481>
  7f8fac:	mov    0x30(%rsp),%rax
  7f8fb1:	movzwl 0x2(%r12),%ecx
  7f8fb7:	mov    (%rax,%rcx,8),%r14
  7f8fbb:	testb  $0x1,0xc(%r14)
  7f8fc0:	jne    7f9028 <MVM_interp_run@@Base+0xf3c8>
  7f8fc2:	movzwl 0x4(%r12),%ecx
  7f8fc8:	mov    (%rax,%rcx,8),%rsi
  7f8fcc:	lea    0xa0(%rsp),%rdx
  7f8fd4:	mov    %r15,%rdi
  7f8fd7:	vzeroupper
  7f8fda:	call   9d1220 <MVM_repr_populate_indices_array@plt>
  7f8fdf:	mov    0x10(%r14),%rsi
  7f8fe3:	mov    0x10(%rsi),%rax
  7f8fe7:	lea    0x18(%r14),%rcx
  7f8feb:	mov    0xa0(%rsp),%r8
  7f8ff3:	mov    0x2d8(%r15),%r9
  7f8ffa:	mov    %rsp,%rdx
  7f8ffd:	lea    0x2e0(%rsp),%rdi
  7f9005:	mov    %rdi,(%rdx)
  7f9008:	movl   $0x14,0x8(%rdx)
  7f900f:	mov    %r15,%rdi
  7f9012:	mov    %r14,%rdx
  7f9015:	call   *0xd8(%rax)
  7f901b:	mov    0x2e0(%rsp),%rax
  7f9023:	jmp    7f52a4 <MVM_interp_run@@Base+0xb644>
  7f9028:	lea    -0x5b741d(%rip),%rsi        # 241c12 <MVM_running_threads_context@@Base+0x201bea>
  7f902f:	mov    %r15,%rdi
  7f9032:	mov    %r14,%rdx
  7f9035:	vzeroupper
  7f9038:	call   9cfa50 <MVM_exception_throw_not_concrete@plt>
  7f903d:	mov    0x30(%rsp),%rax
  7f9042:	movzwl 0x2(%r12),%ecx
  7f9048:	mov    (%rax,%rcx,8),%r14
  7f904c:	testb  $0x1,0xc(%r14)
  7f9051:	jne    7f90ba <MVM_interp_run@@Base+0xf45a>
  7f9053:	movzwl 0x4(%r12),%ecx
  7f9059:	mov    (%rax,%rcx,8),%rsi
  7f905d:	lea    0xa0(%rsp),%rdx
  7f9065:	mov    %r15,%rdi
  7f9068:	vzeroupper
  7f906b:	call   9d1220 <MVM_repr_populate_indices_array@plt>
  7f9070:	mov    0x10(%r14),%rsi
  7f9074:	mov    0x10(%rsi),%rax
  7f9078:	lea    0x18(%r14),%rcx
  7f907c:	mov    0xa0(%rsp),%r8
  7f9084:	mov    0x2d8(%r15),%r9
  7f908b:	mov    %rsp,%rdx
  7f908e:	lea    0x2e0(%rsp),%rdi
  7f9096:	mov    %rdi,(%rdx)
  7f9099:	movl   $0x6,0x8(%rdx)
  7f90a0:	mov    %r15,%rdi
  7f90a3:	mov    %r14,%rdx
  7f90a6:	call   *0xd8(%rax)
  7f90ac:	vmovsd 0x2e0(%rsp),%xmm0
  7f90b5:	jmp    7fa739 <MVM_interp_run@@Base+0x10ad9>
  7f90ba:	lea    -0x5a4450(%rip),%rsi        # 254c71 <MVM_running_threads_context@@Base+0x214c49>
  7f90c1:	mov    %r15,%rdi
  7f90c4:	mov    %r14,%rdx
  7f90c7:	vzeroupper
  7f90ca:	call   9cfa50 <MVM_exception_throw_not_concrete@plt>
  7f90cf:	mov    0x30(%rsp),%rax
  7f90d4:	movzwl 0x2(%r12),%ecx
  7f90da:	mov    (%rax,%rcx,8),%r14
  7f90de:	testb  $0x1,0xc(%r14)
  7f90e3:	jne    7f9137 <MVM_interp_run@@Base+0xf4d7>
  7f90e5:	movzwl 0x4(%r12),%ecx
  7f90eb:	mov    (%rax,%rcx,8),%rsi
  7f90ef:	lea    0xa0(%rsp),%rdx
  7f90f7:	mov    %r15,%rdi
  7f90fa:	vzeroupper
  7f90fd:	call   9d1220 <MVM_repr_populate_indices_array@plt>
  7f9102:	mov    0x10(%r14),%rsi
  7f9106:	mov    0x10(%rsi),%rax
  7f910a:	lea    0x18(%r14),%rcx
  7f910e:	mov    0xa0(%rsp),%r8
  7f9116:	mov    0x2d8(%r15),%r9
  7f911d:	mov    %rsp,%rdx
  7f9120:	lea    0x2e0(%rsp),%rdi
  7f9128:	mov    %rdi,(%rdx)
  7f912b:	movl   $0x7,0x8(%rdx)
  7f9132:	jmp    7f8f93 <MVM_interp_run@@Base+0xf333>
  7f9137:	lea    -0x5adb25(%rip),%rsi        # 24b619 <MVM_running_threads_context@@Base+0x20b5f1>
  7f913e:	mov    %r15,%rdi
  7f9141:	mov    %r14,%rdx
  7f9144:	vzeroupper
  7f9147:	call   9cfa50 <MVM_exception_throw_not_concrete@plt>
  7f914c:	mov    0x30(%rsp),%rax
  7f9151:	movzwl 0x2(%r12),%ecx
  7f9157:	mov    (%rax,%rcx,8),%r14
  7f915b:	testb  $0x1,0xc(%r14)
  7f9160:	jne    7f91b4 <MVM_interp_run@@Base+0xf554>
  7f9162:	movzwl 0x4(%r12),%ecx
  7f9168:	mov    (%rax,%rcx,8),%rsi
  7f916c:	lea    0xa0(%rsp),%rdx
  7f9174:	mov    %r15,%rdi
  7f9177:	vzeroupper
  7f917a:	call   9d1220 <MVM_repr_populate_indices_array@plt>
  7f917f:	mov    0x10(%r14),%rsi
  7f9183:	mov    0x10(%rsi),%rax
  7f9187:	lea    0x18(%r14),%rcx
  7f918b:	mov    0xa0(%rsp),%r8
  7f9193:	mov    0x2d8(%r15),%r9
  7f919a:	mov    %rsp,%rdx
  7f919d:	lea    0x2e0(%rsp),%rdi
  7f91a5:	mov    %rdi,(%rdx)
  7f91a8:	movl   $0x8,0x8(%rdx)
  7f91af:	jmp    7f8f93 <MVM_interp_run@@Base+0xf333>
  7f91b4:	lea    -0x5a79fc(%rip),%rsi        # 2517bf <MVM_running_threads_context@@Base+0x211797>
  7f91bb:	mov    %r15,%rdi
  7f91be:	mov    %r14,%rdx
  7f91c1:	vzeroupper
  7f91c4:	call   9cfa50 <MVM_exception_throw_not_concrete@plt>
  7f91c9:	mov    0x30(%rsp),%rax
  7f91ce:	movzwl (%r12),%ecx
  7f91d3:	mov    (%rax,%rcx,8),%rdx
  7f91d7:	movzwl 0x2(%r12),%ecx
  7f91dd:	mov    (%rax,%rcx,8),%rcx
  7f91e1:	movzwl 0x4(%r12),%esi
  7f91e7:	mov    (%rax,%rsi,8),%rsi
  7f91eb:	movzwl 0x6(%r12),%edi
  7f91f1:	mov    (%rax,%rdi,8),%rax
  7f91f5:	mov    %rcx,0xa0(%rsp)
  7f91fd:	mov    %rsi,0xa8(%rsp)
  7f9205:	testb  $0x1,0xc(%rdx)
  7f9209:	jne    7f9226 <MVM_interp_run@@Base+0xf5c6>
  7f920b:	mov    0x10(%rdx),%rsi
  7f920f:	mov    0x10(%rsi),%r10
  7f9213:	lea    0x18(%rdx),%rcx
  7f9217:	mov    %rsp,%rdi
  7f921a:	mov    %rax,(%rdi)
  7f921d:	movl   $0x4,0x8(%rdi)
  7f9224:	jmp    7f9238 <MVM_interp_run@@Base+0xf5d8>
  7f9226:	lea    -0x59eb8b(%rip),%rsi        # 25a6a2 <MVM_running_threads_context@@Base+0x21a67a>
  7f922d:	mov    %r15,%rdi
  7f9230:	vzeroupper
  7f9233:	call   9cfa50 <MVM_exception_throw_not_concrete@plt>
  7f9238:	lea    0xa0(%rsp),%r9
  7f9240:	mov    $0x2,%r8d
  7f9246:	mov    %r15,%rdi
  7f9249:	vzeroupper
  7f924c:	call   *0xe0(%r10)
  7f9253:	mov    0x28(%rsp),%rax
  7f9258:	lea    0x8(%rax),%rcx
  7f925c:	add    $0xa,%rax
  7f9260:	mov    %rax,%r12
  7f9263:	movzwl (%rcx),%eax
  7f9266:	mov    %r12,0x28(%rsp)
  7f926b:	mov    %eax,%r13d
  7f926e:	jmp    *0x0(%rbp,%r13,8)
  7f9273:	mov    0x30(%rsp),%rax
  7f9278:	movzwl (%r12),%ecx
  7f927d:	mov    (%rax,%rcx,8),%rdx
  7f9281:	movzwl 0x2(%r12),%ecx
  7f9287:	mov    (%rax,%rcx,8),%rcx
  7f928b:	movzwl 0x4(%r12),%esi
  7f9291:	mov    (%rax,%rsi,8),%rsi
  7f9295:	movzwl 0x6(%r12),%edi
  7f929b:	mov    (%rax,%rdi,8),%rax
  7f929f:	mov    %rcx,0xa0(%rsp)
  7f92a7:	mov    %rsi,0xa8(%rsp)
  7f92af:	testb  $0x1,0xc(%rdx)
  7f92b3:	jne    7f92d3 <MVM_interp_run@@Base+0xf673>
  7f92b5:	mov    0x10(%rdx),%rsi
  7f92b9:	mov    0x10(%rsi),%r10
  7f92bd:	lea    0x18(%rdx),%rcx
  7f92c1:	mov    %rsp,%rdi
  7f92c4:	mov    %rax,(%rdi)
  7f92c7:	movl   $0x14,0x8(%rdi)
  7f92ce:	jmp    7f9238 <MVM_interp_run@@Base+0xf5d8>
  7f92d3:	lea    -0x5b7685(%rip),%rsi        # 241c55 <MVM_running_threads_context@@Base+0x201c2d>
  7f92da:	mov    %r15,%rdi
  7f92dd:	vzeroupper
  7f92e0:	call   9cfa50 <MVM_exception_throw_not_concrete@plt>
  7f92e5:	mov    0x30(%rsp),%rax
  7f92ea:	movzwl (%r12),%ecx
  7f92ef:	mov    (%rax,%rcx,8),%rdx
  7f92f3:	movzwl 0x2(%r12),%ecx
  7f92f9:	mov    (%rax,%rcx,8),%rcx
  7f92fd:	movzwl 0x4(%r12),%esi
  7f9303:	mov    (%rax,%rsi,8),%rsi
  7f9307:	movzwl 0x6(%r12),%edi
  7f930d:	mov    (%rax,%rdi,8),%rax
  7f9311:	mov    %rcx,0xa0(%rsp)
  7f9319:	mov    %rsi,0xa8(%rsp)
  7f9321:	testb  $0x1,0xc(%rdx)
  7f9325:	jne    7f9345 <MVM_interp_run@@Base+0xf6e5>
  7f9327:	mov    0x10(%rdx),%rsi
  7f932b:	mov    0x10(%rsi),%r10
  7f932f:	lea    0x18(%rdx),%rcx
  7f9333:	mov    %rsp,%rdi
  7f9336:	mov    %rax,(%rdi)
  7f9339:	movl   $0x6,0x8(%rdi)
  7f9340:	jmp    7f9238 <MVM_interp_run@@Base+0xf5d8>
  7f9345:	lea    -0x5a4671(%rip),%rsi        # 254cdb <MVM_running_threads_context@@Base+0x214cb3>
  7f934c:	mov    %r15,%rdi
  7f934f:	vzeroupper
  7f9352:	call   9cfa50 <MVM_exception_throw_not_concrete@plt>
  7f9357:	mov    0x30(%rsp),%rax
  7f935c:	movzwl (%r12),%ecx
  7f9361:	mov    (%rax,%rcx,8),%rdx
  7f9365:	movzwl 0x2(%r12),%ecx
  7f936b:	mov    (%rax,%rcx,8),%rcx
  7f936f:	movzwl 0x4(%r12),%esi
  7f9375:	mov    (%rax,%rsi,8),%rsi
  7f9379:	movzwl 0x6(%r12),%edi
  7f937f:	mov    (%rax,%rdi,8),%rax
  7f9383:	mov    %rcx,0xa0(%rsp)
  7f938b:	mov    %rsi,0xa8(%rsp)
  7f9393:	testb  $0x1,0xc(%rdx)
  7f9397:	jne    7f93b7 <MVM_interp_run@@Base+0xf757>
  7f9399:	mov    0x10(%rdx),%rsi
  7f939d:	mov    0x10(%rsi),%r10
  7f93a1:	lea    0x18(%rdx),%rcx
  7f93a5:	mov    %rsp,%rdi
  7f93a8:	mov    %rax,(%rdi)
  7f93ab:	movl   $0x7,0x8(%rdi)
  7f93b2:	jmp    7f9238 <MVM_interp_run@@Base+0xf5d8>
  7f93b7:	lea    -0x5add4f(%rip),%rsi        # 24b66f <MVM_running_threads_context@@Base+0x20b647>
  7f93be:	mov    %r15,%rdi
  7f93c1:	vzeroupper
  7f93c4:	call   9cfa50 <MVM_exception_throw_not_concrete@plt>
  7f93c9:	mov    0x30(%rsp),%rax
  7f93ce:	movzwl (%r12),%ecx
  7f93d3:	mov    (%rax,%rcx,8),%rdx
  7f93d7:	movzwl 0x2(%r12),%ecx
  7f93dd:	mov    (%rax,%rcx,8),%rcx
  7f93e1:	movzwl 0x4(%r12),%esi
  7f93e7:	mov    (%rax,%rsi,8),%rsi
  7f93eb:	movzwl 0x6(%r12),%edi
  7f93f1:	mov    (%rax,%rdi,8),%rax
  7f93f5:	mov    %rcx,0xa0(%rsp)
  7f93fd:	mov    %rsi,0xa8(%rsp)
  7f9405:	testb  $0x1,0xc(%rdx)
  7f9409:	jne    7f9429 <MVM_interp_run@@Base+0xf7c9>
  7f940b:	mov    0x10(%rdx),%rsi
  7f940f:	mov    0x10(%rsi),%r10
  7f9413:	lea    0x18(%rdx),%rcx
  7f9417:	mov    %rsp,%rdi
  7f941a:	mov    %rax,(%rdi)
  7f941d:	movl   $0x8,0x8(%rdi)
  7f9424:	jmp    7f9238 <MVM_interp_run@@Base+0xf5d8>
  7f9429:	lea    -0x5a7c14(%rip),%rsi        # 25181c <MVM_running_threads_context@@Base+0x2117f4>
  7f9430:	mov    %r15,%rdi
  7f9433:	vzeroupper
  7f9436:	call   9cfa50 <MVM_exception_throw_not_concrete@plt>
  7f943b:	mov    0x30(%rsp),%rax
  7f9440:	movzwl (%r12),%ecx
  7f9445:	mov    (%rax,%rcx,8),%rdx
  7f9449:	movzwl 0x2(%r12),%ecx
  7f944f:	mov    (%rax,%rcx,8),%rcx
  7f9453:	movzwl 0x4(%r12),%esi
  7f9459:	mov    (%rax,%rsi,8),%rsi
  7f945d:	movzwl 0x6(%r12),%edi
  7f9463:	mov    (%rax,%rdi,8),%rdi
  7f9467:	movzwl 0x8(%r12),%r8d
  7f946d:	mov    (%rax,%r8,8),%rax
  7f9471:	mov    %rcx,0xa0(%rsp)
  7f9479:	mov    %rsi,0xa8(%rsp)
  7f9481:	mov    %rdi,0xb0(%rsp)
  7f9489:	testb  $0x1,0xc(%rdx)
  7f948d:	jne    7f94aa <MVM_interp_run@@Base+0xf84a>
  7f948f:	mov    0x10(%rdx),%rsi
  7f9493:	mov    0x10(%rsi),%r10
  7f9497:	lea    0x18(%rdx),%rcx
  7f949b:	mov    %rsp,%rdi
  7f949e:	mov    %rax,(%rdi)
  7f94a1:	movl   $0x4,0x8(%rdi)
  7f94a8:	jmp    7f94bc <MVM_interp_run@@Base+0xf85c>
  7f94aa:	lea    -0x59ee25(%rip),%rsi        # 25a68c <MVM_running_threads_context@@Base+0x21a664>
  7f94b1:	mov    %r15,%rdi
  7f94b4:	vzeroupper
  7f94b7:	call   9cfa50 <MVM_exception_throw_not_concrete@plt>
  7f94bc:	lea    0xa0(%rsp),%r9
  7f94c4:	mov    $0x3,%r8d
  7f94ca:	mov    %r15,%rdi
  7f94cd:	vzeroupper
  7f94d0:	call   *0xe0(%r10)
  7f94d7:	mov    0x28(%rsp),%rax
  7f94dc:	lea    0xa(%rax),%rcx
  7f94e0:	add    $0xc,%rax
  7f94e4:	mov    %rax,%r12
  7f94e7:	movzwl (%rcx),%eax
  7f94ea:	mov    %r12,0x28(%rsp)
  7f94ef:	mov    %eax,%r13d
  7f94f2:	jmp    *0x0(%rbp,%r13,8)
  7f94f7:	nopw   0x0(%rax,%rax,1)
  7f9500:	mov    0x30(%rsp),%rax
  7f9505:	movzwl (%r12),%ecx
  7f950a:	mov    (%rax,%rcx,8),%rdx
  7f950e:	movzwl 0x2(%r12),%ecx
  7f9514:	mov    (%rax,%rcx,8),%rcx
  7f9518:	movzwl 0x4(%r12),%esi
  7f951e:	mov    (%rax,%rsi,8),%rsi
  7f9522:	movzwl 0x6(%r12),%edi
  7f9528:	mov    (%rax,%rdi,8),%rdi
  7f952c:	movzwl 0x8(%r12),%r8d
  7f9532:	mov    (%rax,%r8,8),%rax
  7f9536:	mov    %rcx,0xa0(%rsp)
  7f953e:	mov    %rsi,0xa8(%rsp)
  7f9546:	mov    %rdi,0xb0(%rsp)
  7f954e:	testb  $0x1,0xc(%rdx)
  7f9552:	jne    7f95a8 <MVM_interp_run@@Base+0xf948>
  7f9554:	mov    0x10(%rdx),%rsi
  7f9558:	mov    0x10(%rsi),%r10
  7f955c:	lea    0x18(%rdx),%rcx
  7f9560:	mov    %rsp,%rdi
  7f9563:	mov    %rax,(%rdi)
  7f9566:	movl   $0x14,0x8(%rdi)
  7f956d:	lea    0xa0(%rsp),%r9
  7f9575:	mov    $0x3,%r8d
  7f957b:	mov    %r15,%rdi
  7f957e:	vzeroupper
  7f9581:	call   *0xe0(%r10)
  7f9588:	mov    0x28(%rsp),%rax
  7f958d:	lea    0xa(%rax),%rcx
  7f9591:	add    $0xc,%rax
  7f9595:	mov    %rax,%r12
  7f9598:	movzwl (%rcx),%eax
  7f959b:	mov    %r12,0x28(%rsp)
  7f95a0:	mov    %eax,%r13d
  7f95a3:	jmp    *0x0(%rbp,%r13,8)
  7f95a8:	lea    -0x5b7970(%rip),%rsi        # 241c3f <MVM_running_threads_context@@Base+0x201c17>
  7f95af:	mov    %r15,%rdi
  7f95b2:	vzeroupper
  7f95b5:	call   9cfa50 <MVM_exception_throw_not_concrete@plt>
  7f95ba:	mov    0x30(%rsp),%rax
  7f95bf:	movzwl (%r12),%ecx
  7f95c4:	mov    (%rax,%rcx,8),%rdx
  7f95c8:	movzwl 0x2(%r12),%ecx
  7f95ce:	mov    (%rax,%rcx,8),%rcx
  7f95d2:	movzwl 0x4(%r12),%esi
  7f95d8:	mov    (%rax,%rsi,8),%rsi
  7f95dc:	movzwl 0x6(%r12),%edi
  7f95e2:	mov    (%rax,%rdi,8),%rdi
  7f95e6:	movzwl 0x8(%r12),%r8d
  7f95ec:	mov    (%rax,%r8,8),%rax
  7f95f0:	mov    %rcx,0xa0(%rsp)
  7f95f8:	mov    %rsi,0xa8(%rsp)
  7f9600:	mov    %rdi,0xb0(%rsp)
  7f9608:	testb  $0x1,0xc(%rdx)
  7f960c:	jne    7f962c <MVM_interp_run@@Base+0xf9cc>
  7f960e:	mov    0x10(%rdx),%rsi
  7f9612:	mov    0x10(%rsi),%r10
  7f9616:	lea    0x18(%rdx),%rcx
  7f961a:	mov    %rsp,%rdi
  7f961d:	mov    %rax,(%rdi)
  7f9620:	movl   $0x6,0x8(%rdi)
  7f9627:	jmp    7f94bc <MVM_interp_run@@Base+0xf85c>
  7f962c:	lea    -0x5a496e(%rip),%rsi        # 254cc5 <MVM_running_threads_context@@Base+0x214c9d>
  7f9633:	mov    %r15,%rdi
  7f9636:	vzeroupper
  7f9639:	call   9cfa50 <MVM_exception_throw_not_concrete@plt>
  7f963e:	mov    0x30(%rsp),%rax
  7f9643:	movzwl (%r12),%ecx
  7f9648:	mov    (%rax,%rcx,8),%rdx
  7f964c:	movzwl 0x2(%r12),%ecx
  7f9652:	mov    (%rax,%rcx,8),%rcx
  7f9656:	movzwl 0x4(%r12),%esi
  7f965c:	mov    (%rax,%rsi,8),%rsi
  7f9660:	movzwl 0x6(%r12),%edi
  7f9666:	mov    (%rax,%rdi,8),%rdi
  7f966a:	movzwl 0x8(%r12),%r8d
  7f9670:	mov    (%rax,%r8,8),%rax
  7f9674:	mov    %rcx,0xa0(%rsp)
  7f967c:	mov    %rsi,0xa8(%rsp)
  7f9684:	mov    %rdi,0xb0(%rsp)
  7f968c:	testb  $0x1,0xc(%rdx)
  7f9690:	jne    7f96b0 <MVM_interp_run@@Base+0xfa50>
  7f9692:	mov    0x10(%rdx),%rsi
  7f9696:	mov    0x10(%rsi),%r10
  7f969a:	lea    0x18(%rdx),%rcx
  7f969e:	mov    %rsp,%rdi
  7f96a1:	mov    %rax,(%rdi)
  7f96a4:	movl   $0x7,0x8(%rdi)
  7f96ab:	jmp    7f94bc <MVM_interp_run@@Base+0xf85c>
  7f96b0:	lea    -0x5ae05e(%rip),%rsi        # 24b659 <MVM_running_threads_context@@Base+0x20b631>
  7f96b7:	mov    %r15,%rdi
  7f96ba:	vzeroupper
  7f96bd:	call   9cfa50 <MVM_exception_throw_not_concrete@plt>
  7f96c2:	mov    0x30(%rsp),%rax
  7f96c7:	movzwl (%r12),%ecx
  7f96cc:	mov    (%rax,%rcx,8),%rdx
  7f96d0:	movzwl 0x2(%r12),%ecx
  7f96d6:	mov    (%rax,%rcx,8),%rcx
  7f96da:	movzwl 0x4(%r12),%esi
  7f96e0:	mov    (%rax,%rsi,8),%rsi
  7f96e4:	movzwl 0x6(%r12),%edi
  7f96ea:	mov    (%rax,%rdi,8),%rdi
  7f96ee:	movzwl 0x8(%r12),%r8d
  7f96f4:	mov    (%rax,%r8,8),%rax
  7f96f8:	mov    %rcx,0xa0(%rsp)
  7f9700:	mov    %rsi,0xa8(%rsp)
  7f9708:	mov    %rdi,0xb0(%rsp)
  7f9710:	testb  $0x1,0xc(%rdx)
  7f9714:	jne    7f9734 <MVM_interp_run@@Base+0xfad4>
  7f9716:	mov    0x10(%rdx),%rsi
  7f971a:	mov    0x10(%rsi),%r10
  7f971e:	lea    0x18(%rdx),%rcx
  7f9722:	mov    %rsp,%rdi
  7f9725:	mov    %rax,(%rdi)
  7f9728:	movl   $0x8,0x8(%rdi)
  7f972f:	jmp    7f94bc <MVM_interp_run@@Base+0xf85c>
  7f9734:	lea    -0x5a7f35(%rip),%rsi        # 251806 <MVM_running_threads_context@@Base+0x2117de>
  7f973b:	mov    %r15,%rdi
  7f973e:	vzeroupper
  7f9741:	call   9cfa50 <MVM_exception_throw_not_concrete@plt>
  7f9746:	mov    0x30(%rsp),%rax
  7f974b:	movzwl (%r12),%ecx
  7f9750:	mov    (%rax,%rcx,8),%r14
  7f9754:	testb  $0x1,0xc(%r14)
  7f9759:	jne    7f97ac <MVM_interp_run@@Base+0xfb4c>
  7f975b:	movzwl 0x2(%r12),%ecx
  7f9761:	mov    (%rax,%rcx,8),%rsi
  7f9765:	movzwl 0x4(%r12),%ecx
  7f976b:	mov    (%rax,%rcx,8),%rbx
  7f976f:	lea    0xa0(%rsp),%rdx
  7f9777:	mov    %r15,%rdi
  7f977a:	vzeroupper
  7f977d:	call   9d1220 <MVM_repr_populate_indices_array@plt>
  7f9782:	mov    0x10(%r14),%rsi
  7f9786:	mov    0x10(%rsi),%rax
  7f978a:	lea    0x18(%r14),%rcx
  7f978e:	mov    0xa0(%rsp),%r8
  7f9796:	mov    0x2d8(%r15),%r9
  7f979d:	mov    %rsp,%rdx
  7f97a0:	mov    %rbx,(%rdx)
  7f97a3:	movl   $0x4,0x8(%rdx)
  7f97aa:	jmp    7f97c1 <MVM_interp_run@@Base+0xfb61>
  7f97ac:	lea    -0x59f177(%rip),%rsi        # 25a63c <MVM_running_threads_context@@Base+0x21a614>
  7f97b3:	mov    %r15,%rdi
  7f97b6:	mov    %r14,%rdx
  7f97b9:	vzeroupper
  7f97bc:	call   9cfa50 <MVM_exception_throw_not_concrete@plt>
  7f97c1:	mov    %r15,%rdi
  7f97c4:	mov    %r14,%rdx
  7f97c7:	call   *0xe0(%rax)
  7f97cd:	mov    0x28(%rsp),%rax
  7f97d2:	lea    0x6(%rax),%rcx
  7f97d6:	add    $0x8,%rax
  7f97da:	mov    %rax,%r12
  7f97dd:	movzwl (%rcx),%eax
  7f97e0:	mov    %r12,0x28(%rsp)
  7f97e5:	mov    %eax,%r13d
  7f97e8:	jmp    *0x0(%rbp,%r13,8)
  7f97ed:	nopl   (%rax)
  7f97f0:	mov    0x30(%rsp),%rax
  7f97f5:	movzwl (%r12),%ecx
  7f97fa:	mov    (%rax,%rcx,8),%r14
  7f97fe:	testb  $0x1,0xc(%r14)
  7f9803:	jne    7f9880 <MVM_interp_run@@Base+0xfc20>
  7f9805:	movzwl 0x2(%r12),%ecx
  7f980b:	mov    (%rax,%rcx,8),%rsi
  7f980f:	movzwl 0x4(%r12),%ecx
  7f9815:	mov    (%rax,%rcx,8),%rbx
  7f9819:	lea    0xa0(%rsp),%rdx
  7f9821:	mov    %r15,%rdi
  7f9824:	vzeroupper
  7f9827:	call   9d1220 <MVM_repr_populate_indices_array@plt>
  7f982c:	mov    0x10(%r14),%rsi
  7f9830:	mov    0x10(%rsi),%rax
  7f9834:	lea    0x18(%r14),%rcx
  7f9838:	mov    0xa0(%rsp),%r8
  7f9840:	mov    0x2d8(%r15),%r9
  7f9847:	mov    %rsp,%rdx
  7f984a:	mov    %rbx,(%rdx)
  7f984d:	movl   $0x14,0x8(%rdx)
  7f9854:	mov    %r15,%rdi
  7f9857:	mov    %r14,%rdx
  7f985a:	call   *0xe0(%rax)
  7f9860:	mov    0x28(%rsp),%rax
  7f9865:	lea    0x6(%rax),%rcx
  7f9869:	add    $0x8,%rax
  7f986d:	mov    %rax,%r12
  7f9870:	movzwl (%rcx),%eax
  7f9873:	mov    %r12,0x28(%rsp)
  7f9878:	mov    %eax,%r13d
  7f987b:	jmp    *0x0(%rbp,%r13,8)
  7f9880:	lea    -0x5b7c6b(%rip),%rsi        # 241c1c <MVM_running_threads_context@@Base+0x201bf4>
  7f9887:	mov    %r15,%rdi
  7f988a:	mov    %r14,%rdx
  7f988d:	vzeroupper
  7f9890:	call   9cfa50 <MVM_exception_throw_not_concrete@plt>
  7f9895:	mov    0x30(%rsp),%rax
  7f989a:	movzwl (%r12),%ecx
  7f989f:	mov    (%rax,%rcx,8),%r14
  7f98a3:	testb  $0x1,0xc(%r14)
  7f98a8:	jne    7f98fe <MVM_interp_run@@Base+0xfc9e>
  7f98aa:	movzwl 0x2(%r12),%ecx
  7f98b0:	mov    (%rax,%rcx,8),%rsi
  7f98b4:	movzwl 0x4(%r12),%ecx
  7f98ba:	mov    (%rax,%rcx,8),%rbx
  7f98be:	lea    0xa0(%rsp),%rdx
  7f98c6:	mov    %r15,%rdi
  7f98c9:	vzeroupper
  7f98cc:	call   9d1220 <MVM_repr_populate_indices_array@plt>
  7f98d1:	mov    0x10(%r14),%rsi
  7f98d5:	mov    0x10(%rsi),%rax
  7f98d9:	lea    0x18(%r14),%rcx
  7f98dd:	mov    0xa0(%rsp),%r8
  7f98e5:	mov    0x2d8(%r15),%r9
  7f98ec:	mov    %rsp,%rdx
  7f98ef:	mov    %rbx,(%rdx)
  7f98f2:	movl   $0x6,0x8(%rdx)
  7f98f9:	jmp    7f97c1 <MVM_interp_run@@Base+0xfb61>
  7f98fe:	lea    -0x5a4c8a(%rip),%rsi        # 254c7b <MVM_running_threads_context@@Base+0x214c53>
  7f9905:	mov    %r15,%rdi
  7f9908:	mov    %r14,%rdx
  7f990b:	vzeroupper
  7f990e:	call   9cfa50 <MVM_exception_throw_not_concrete@plt>
  7f9913:	mov    0x30(%rsp),%rax
  7f9918:	movzwl (%r12),%ecx
  7f991d:	mov    (%rax,%rcx,8),%r14
  7f9921:	testb  $0x1,0xc(%r14)
  7f9926:	jne    7f997c <MVM_interp_run@@Base+0xfd1c>
  7f9928:	movzwl 0x2(%r12),%ecx
  7f992e:	mov    (%rax,%rcx,8),%rsi
  7f9932:	movzwl 0x4(%r12),%ecx
  7f9938:	mov    (%rax,%rcx,8),%rbx
  7f993c:	lea    0xa0(%rsp),%rdx
  7f9944:	mov    %r15,%rdi
  7f9947:	vzeroupper
  7f994a:	call   9d1220 <MVM_repr_populate_indices_array@plt>
  7f994f:	mov    0x10(%r14),%rsi
  7f9953:	mov    0x10(%rsi),%rax
  7f9957:	lea    0x18(%r14),%rcx
  7f995b:	mov    0xa0(%rsp),%r8
  7f9963:	mov    0x2d8(%r15),%r9
  7f996a:	mov    %rsp,%rdx
  7f996d:	mov    %rbx,(%rdx)
  7f9970:	movl   $0x7,0x8(%rdx)
  7f9977:	jmp    7f97c1 <MVM_interp_run@@Base+0xfb61>
  7f997c:	lea    -0x5ae360(%rip),%rsi        # 24b623 <MVM_running_threads_context@@Base+0x20b5fb>
  7f9983:	mov    %r15,%rdi
  7f9986:	mov    %r14,%rdx
  7f9989:	vzeroupper
  7f998c:	call   9cfa50 <MVM_exception_throw_not_concrete@plt>
  7f9991:	mov    0x30(%rsp),%rax
  7f9996:	movzwl (%r12),%ecx
  7f999b:	mov    (%rax,%rcx,8),%r14
  7f999f:	testb  $0x1,0xc(%r14)
  7f99a4:	jne    7f99fa <MVM_interp_run@@Base+0xfd9a>
  7f99a6:	movzwl 0x2(%r12),%ecx
  7f99ac:	mov    (%rax,%rcx,8),%rsi
  7f99b0:	movzwl 0x4(%r12),%ecx
  7f99b6:	mov    (%rax,%rcx,8),%rbx
  7f99ba:	lea    0xa0(%rsp),%rdx
  7f99c2:	mov    %r15,%rdi
  7f99c5:	vzeroupper
  7f99c8:	call   9d1220 <MVM_repr_populate_indices_array@plt>
  7f99cd:	mov    0x10(%r14),%rsi
  7f99d1:	mov    0x10(%rsi),%rax
  7f99d5:	lea    0x18(%r14),%rcx
  7f99d9:	mov    0xa0(%rsp),%r8
  7f99e1:	mov    0x2d8(%r15),%r9
  7f99e8:	mov    %rsp,%rdx
  7f99eb:	mov    %rbx,(%rdx)
  7f99ee:	movl   $0x8,0x8(%rdx)
  7f99f5:	jmp    7f97c1 <MVM_interp_run@@Base+0xfb61>
  7f99fa:	lea    -0x5a8238(%rip),%rsi        # 2517c9 <MVM_running_threads_context@@Base+0x2117a1>
  7f9a01:	mov    %r15,%rdi
  7f9a04:	mov    %r14,%rdx
  7f9a07:	vzeroupper
  7f9a0a:	call   9cfa50 <MVM_exception_throw_not_concrete@plt>
  7f9a0f:	mov    0x30(%rsp),%rax
  7f9a14:	movzwl 0x2(%r12),%ecx
  7f9a1a:	mov    (%rax,%rcx,8),%rsi
  7f9a1e:	mov    %r15,%rdi
  7f9a21:	vzeroupper
  7f9a24:	call   9d0780 <MVM_repr_dimensions@plt>
  7f9a29:	jmp    7ea992 <MVM_interp_run@@Base+0xd32>
  7f9a2e:	xchg   %ax,%ax
  7f9a30:	mov    0x30(%rsp),%rax
  7f9a35:	movzwl (%r12),%ecx
  7f9a3a:	mov    (%rax,%rcx,8),%r14
  7f9a3e:	testb  $0x1,0xc(%r14)
  7f9a43:	jne    7f9aa9 <MVM_interp_run@@Base+0xfe49>
  7f9a45:	movzwl 0x2(%r12),%ecx
  7f9a4b:	mov    (%rax,%rcx,8),%rsi
  7f9a4f:	lea    0xa0(%rsp),%rdx
  7f9a57:	mov    %r15,%rdi
  7f9a5a:	vzeroupper
  7f9a5d:	call   9d1220 <MVM_repr_populate_indices_array@plt>
  7f9a62:	mov    0x10(%r14),%rsi
  7f9a66:	mov    0x10(%rsi),%rax
  7f9a6a:	lea    0x18(%r14),%rcx
  7f9a6e:	mov    0xa0(%rsp),%r8
  7f9a76:	mov    0x2d8(%r15),%r9
  7f9a7d:	mov    %r15,%rdi
  7f9a80:	mov    %r14,%rdx
  7f9a83:	call   *0xf0(%rax)
  7f9a89:	mov    0x28(%rsp),%rax
  7f9a8e:	lea    0x4(%rax),%rcx
  7f9a92:	add    $0x6,%rax
  7f9a96:	mov    %rax,%r12
  7f9a99:	movzwl (%rcx),%eax
  7f9a9c:	mov    %r12,0x28(%rsp)
  7f9aa1:	mov    %eax,%r13d
  7f9aa4:	jmp    *0x0(%rbp,%r13,8)
  7f9aa9:	lea    -0x46e2e2(%rip),%rsi        # 38b7ce <MVM_running_threads_context@@Base+0x34b7a6>
  7f9ab0:	xor    %eax,%eax
  7f9ab2:	mov    %r15,%rdi
  7f9ab5:	vzeroupper
  7f9ab8:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7f9abd:	mov    0x30(%rsp),%rax
  7f9ac2:	movzwl 0x2(%r12),%ecx
  7f9ac8:	mov    (%rax,%rcx,8),%rdx
  7f9acc:	testb  $0x1,0xc(%rdx)
  7f9ad0:	jne    7f9b07 <MVM_interp_run@@Base+0xfea7>
  7f9ad2:	mov    0x10(%rdx),%rsi
  7f9ad6:	mov    0x10(%rsi),%rax
  7f9ada:	lea    0x18(%rdx),%rcx
  7f9ade:	lea    0xa0(%rsp),%r8
  7f9ae6:	lea    0x2e0(%rsp),%r9
  7f9aee:	mov    %r15,%rdi
  7f9af1:	vzeroupper
  7f9af4:	call   *0xe8(%rax)
  7f9afa:	mov    0xa0(%rsp),%rax
  7f9b02:	jmp    7ea992 <MVM_interp_run@@Base+0xd32>
  7f9b07:	lea    -0x46e2be(%rip),%rsi        # 38b850 <MVM_running_threads_context@@Base+0x34b828>
  7f9b0e:	xor    %eax,%eax
  7f9b10:	mov    %r15,%rdi
  7f9b13:	vzeroupper
  7f9b16:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7f9b1b:	mov    0x30(%rsp),%rax
  7f9b20:	movzwl 0x2(%r12),%ecx
  7f9b26:	mov    (%rax,%rcx,8),%rsi
  7f9b2a:	mov    0x10(%rsi),%rax
  7f9b2e:	mov    0x10(%rax),%rcx
  7f9b32:	testb  $0x1,0xc(%rsi)
  7f9b36:	jne    7f9b51 <MVM_interp_run@@Base+0xfef1>
  7f9b38:	cmpl   $0x10,0x1c8(%rcx)
  7f9b3f:	jne    7f9b51 <MVM_interp_run@@Base+0xfef1>
  7f9b41:	mov    %r15,%rdi
  7f9b44:	vzeroupper
  7f9b47:	call   9d0790 <MVM_context_get_code@plt>
  7f9b4c:	jmp    7ea992 <MVM_interp_run@@Base+0xd32>
  7f9b51:	mov    0x1c0(%rcx),%rdx
  7f9b58:	mov    0x98(%rax),%rax
  7f9b5f:	test   %rax,%rax
  7f9b62:	lea    -0x42441a(%rip),%rcx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7f9b69:	cmovne %rax,%rcx
  7f9b6d:	lea    -0x42c255(%rip),%rsi        # 3cd91f <MVM_running_threads_context@@Base+0x38d8f7>
  7f9b74:	jmp    7ea1ac <MVM_interp_run@@Base+0x54c>
  7f9b79:	mov    0x30(%rsp),%rax
  7f9b7e:	movzwl 0x2(%r12),%ecx
  7f9b84:	mov    (%rax,%rcx,8),%rsi
  7f9b88:	test   %rsi,%rsi
  7f9b8b:	je     7f9bb5 <MVM_interp_run@@Base+0xff55>
  7f9b8d:	testb  $0x1,0xc(%rsi)
  7f9b91:	jne    7f9bb5 <MVM_interp_run@@Base+0xff55>
  7f9b93:	mov    0x10(%rsi),%rax
  7f9b97:	mov    0x38(%rax),%rax
  7f9b9b:	test   %rax,%rax
  7f9b9e:	je     7f9bb5 <MVM_interp_run@@Base+0xff55>
  7f9ba0:	mov    %r15,%rdi
  7f9ba3:	vzeroupper
  7f9ba6:	call   *0x90(%rax)
  7f9bac:	mov    $0x1,%ecx
  7f9bb1:	test   %eax,%eax
  7f9bb3:	jne    7f9bb9 <MVM_interp_run@@Base+0xff59>
  7f9bb5:	xor    %eax,%eax
  7f9bb7:	mov    %eax,%ecx
  7f9bb9:	mov    0x30(%rsp),%rax
  7f9bbe:	mov    0x28(%rsp),%rdx
  7f9bc3:	movzwl (%rdx),%edx
  7f9bc6:	mov    %rcx,(%rax,%rdx,8)
  7f9bca:	mov    0x28(%rsp),%rax
  7f9bcf:	lea    0x4(%rax),%rcx
  7f9bd3:	add    $0x6,%rax
  7f9bd7:	mov    %rax,%r12
  7f9bda:	movzwl (%rcx),%eax
  7f9bdd:	mov    %r12,0x28(%rsp)
  7f9be2:	mov    %eax,%r13d
  7f9be5:	jmp    *0x0(%rbp,%r13,8)
  7f9bea:	mov    0x30(%rsp),%rax
  7f9bef:	movzwl 0x2(%r12),%ecx
  7f9bf5:	mov    (%rax,%rcx,8),%rsi
  7f9bf9:	lea    -0x5928e2(%rip),%rcx        # 26731e <MVM_running_threads_context@@Base+0x2272f6>
  7f9c00:	mov    %r15,%rdi
  7f9c03:	mov    $0x3,%edx
  7f9c08:	vzeroupper
  7f9c0b:	call   920f00 <MVM_string_equal_at_ignore_case@@Base+0x1d0>
  7f9c10:	jmp    7ea992 <MVM_interp_run@@Base+0xd32>
  7f9c15:	mov    0x30(%rsp),%rax
  7f9c1a:	movzwl 0x2(%r12),%ecx
  7f9c20:	mov    (%rax,%rcx,8),%rsi
  7f9c24:	movzwl 0x4(%r12),%ecx
  7f9c2a:	mov    (%rax,%rcx,8),%rdx
  7f9c2e:	movzwl 0x8(%r12),%ecx
  7f9c34:	mov    (%rax,%rcx,8),%rcx
  7f9c38:	movzwl 0x6(%r12),%edi
  7f9c3e:	mov    (%rax,%rdi,8),%r8
  7f9c42:	mov    $0x1,%r9d
  7f9c48:	mov    %r15,%rdi
  7f9c4b:	vzeroupper
  7f9c4e:	call   9d0900 <MVM_string_encode_to_buf_config@plt>
  7f9c53:	jmp    7f8c85 <MVM_interp_run@@Base+0xf025>
  7f9c58:	mov    0x30(%rsp),%rax
  7f9c5d:	movzwl 0x2(%r12),%ecx
  7f9c63:	mov    (%rax,%rcx,8),%rsi
  7f9c67:	mov    %r15,%rdi
  7f9c6a:	vzeroupper
  7f9c6d:	call   9d07a0 <MVM_io_is_tty@plt>
  7f9c72:	jmp    7ea992 <MVM_interp_run@@Base+0xd32>
  7f9c77:	mov    0x1a8(%r15),%rax
  7f9c7e:	mov    0x30(%rax),%rax
  7f9c82:	mov    0x20(%rax),%rax
  7f9c86:	mov    0xc8(%rax),%rax
  7f9c8d:	mov    0xd8(%rax),%rsi
  7f9c94:	test   %rsi,%rsi
  7f9c97:	je     7f9d0d <MVM_interp_run@@Base+0x100ad>
  7f9c99:	mov    0x30(%rsp),%rax
  7f9c9e:	movzwl 0x4(%r12),%ecx
  7f9ca4:	mov    (%rax,%rcx,8),%rcx
  7f9ca8:	movzwl 0x2(%r12),%edx
  7f9cae:	mov    (%rax,%rdx,8),%rdx
  7f9cb2:	mov    %r15,%rdi
  7f9cb5:	vzeroupper
  7f9cb8:	call   886e60 <MVM_nativeref_multidim_i@@Base+0x40>
  7f9cbd:	jmp    7fa0e1 <MVM_interp_run@@Base+0x10481>
  7f9cc2:	mov    0x1a8(%r15),%rax
  7f9cc9:	mov    0x30(%rax),%rax
  7f9ccd:	mov    0x20(%rax),%rax
  7f9cd1:	mov    0xc8(%rax),%rax
  7f9cd8:	mov    0xe0(%rax),%rsi
  7f9cdf:	test   %rsi,%rsi
  7f9ce2:	je     7f9d0d <MVM_interp_run@@Base+0x100ad>
  7f9ce4:	mov    0x30(%rsp),%rax
  7f9ce9:	movzwl 0x4(%r12),%ecx
  7f9cef:	mov    (%rax,%rcx,8),%rcx
  7f9cf3:	movzwl 0x2(%r12),%edx
  7f9cf9:	mov    (%rax,%rdx,8),%rdx
  7f9cfd:	mov    %r15,%rdi
  7f9d00:	vzeroupper
  7f9d03:	call   886e60 <MVM_nativeref_multidim_i@@Base+0x40>
  7f9d08:	jmp    7f52a4 <MVM_interp_run@@Base+0xb644>
  7f9d0d:	lea    -0x5170a9(%rip),%rsi        # 2e2c6b <MVM_running_threads_context@@Base+0x2a2c43>
  7f9d14:	xor    %eax,%eax
  7f9d16:	mov    %r15,%rdi
  7f9d19:	vzeroupper
  7f9d1c:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7f9d21:	mov    0x1a8(%r15),%rax
  7f9d28:	mov    0x30(%rax),%rax
  7f9d2c:	mov    0x20(%rax),%rax
  7f9d30:	mov    0xc8(%rax),%rax
  7f9d37:	mov    0xe8(%rax),%rsi
  7f9d3e:	test   %rsi,%rsi
  7f9d41:	jne    7f9c99 <MVM_interp_run@@Base+0x10039>
  7f9d47:	lea    -0x517059(%rip),%rsi        # 2e2cf5 <MVM_running_threads_context@@Base+0x2a2ccd>
  7f9d4e:	xor    %eax,%eax
  7f9d50:	mov    %r15,%rdi
  7f9d53:	vzeroupper
  7f9d56:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7f9d5b:	mov    0x1a8(%r15),%rax
  7f9d62:	mov    0x30(%rax),%rax
  7f9d66:	mov    0x20(%rax),%rax
  7f9d6a:	mov    0xc8(%rax),%rax
  7f9d71:	mov    0xf0(%rax),%rsi
  7f9d78:	test   %rsi,%rsi
  7f9d7b:	jne    7f9c99 <MVM_interp_run@@Base+0x10039>
  7f9d81:	lea    -0x5170d8(%rip),%rsi        # 2e2cb0 <MVM_running_threads_context@@Base+0x2a2c88>
  7f9d88:	xor    %eax,%eax
  7f9d8a:	mov    %r15,%rdi
  7f9d8d:	vzeroupper
  7f9d90:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7f9d95:	mov    0x30(%rsp),%rax
  7f9d9a:	movzwl 0x2(%r12),%ecx
  7f9da0:	mov    (%rax,%rcx,8),%rsi
  7f9da4:	mov    %r15,%rdi
  7f9da7:	vzeroupper
  7f9daa:	call   9d07b0 <MVM_io_fileno@plt>
  7f9daf:	jmp    7ea992 <MVM_interp_run@@Base+0xd32>
  7f9db4:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f9dc0:	mov    0x30(%rsp),%rax
  7f9dc5:	movzwl 0x2(%r12),%ecx
  7f9dcb:	mov    (%rax,%rcx,8),%rsi
  7f9dcf:	movzwl 0x4(%r12),%ecx
  7f9dd5:	mov    (%rax,%rcx,8),%rdx
  7f9dd9:	movzwl 0x6(%r12),%ecx
  7f9ddf:	mov    (%rax,%rcx,8),%rcx
  7f9de3:	movzwl 0x8(%r12),%edi
  7f9de9:	mov    (%rax,%rdi,8),%r8
  7f9ded:	movzwl 0xa(%r12),%edi
  7f9df3:	mov    (%rax,%rdi,8),%r9
  7f9df7:	movzwl 0xc(%r12),%edi
  7f9dfd:	mov    (%rax,%rdi,8),%rax
  7f9e01:	mov    %rsp,%rdi
  7f9e04:	mov    %rax,(%rdi)
  7f9e07:	mov    %r15,%rdi
  7f9e0a:	vzeroupper
  7f9e0d:	call   9d07c0 <MVM_io_socket_udp_async@plt>
  7f9e12:	mov    0x30(%rsp),%rcx
  7f9e17:	mov    0x28(%rsp),%rdx
  7f9e1c:	movzwl (%rdx),%edx
  7f9e1f:	mov    %rax,(%rcx,%rdx,8)
  7f9e23:	mov    0x28(%rsp),%rax
  7f9e28:	lea    0xe(%rax),%rcx
  7f9e2c:	add    $0x10,%rax
  7f9e30:	mov    %rax,%r12
  7f9e33:	movzwl (%rcx),%eax
  7f9e36:	mov    %r12,0x28(%rsp)
  7f9e3b:	mov    %eax,%r13d
  7f9e3e:	jmp    *0x0(%rbp,%r13,8)
  7f9e43:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f9e50:	mov    0x30(%rsp),%rax
  7f9e55:	movzwl 0x2(%r12),%ecx
  7f9e5b:	mov    (%rax,%rcx,8),%rsi
  7f9e5f:	movzwl 0x4(%r12),%ecx
  7f9e65:	mov    (%rax,%rcx,8),%rdx
  7f9e69:	movzwl 0x6(%r12),%ecx
  7f9e6f:	mov    (%rax,%rcx,8),%rcx
  7f9e73:	movzwl 0x8(%r12),%edi
  7f9e79:	mov    (%rax,%rdi,8),%r8
  7f9e7d:	movzwl 0xa(%r12),%edi
  7f9e83:	mov    (%rax,%rdi,8),%r9
  7f9e87:	movzwl 0xc(%r12),%edi
  7f9e8d:	mov    (%rax,%rdi,8),%rdi
  7f9e91:	movzwl 0xe(%r12),%r10d
  7f9e97:	mov    (%rax,%r10,8),%rax
  7f9e9b:	mov    %rsp,%r10
  7f9e9e:	mov    %rax,0x8(%r10)
  7f9ea2:	mov    %rdi,(%r10)
  7f9ea5:	mov    %r15,%rdi
  7f9ea8:	vzeroupper
  7f9eab:	call   9d07d0 <MVM_io_write_bytes_to_async@plt>
  7f9eb0:	mov    0x30(%rsp),%rcx
  7f9eb5:	mov    0x28(%rsp),%rdx
  7f9eba:	movzwl (%rdx),%edx
  7f9ebd:	mov    %rax,(%rcx,%rdx,8)
  7f9ec1:	mov    0x28(%rsp),%rax
  7f9ec6:	lea    0x10(%rax),%rcx
  7f9eca:	add    $0x12,%rax
  7f9ece:	mov    %rax,%r12
  7f9ed1:	movzwl (%rcx),%eax
  7f9ed4:	mov    %r12,0x28(%rsp)
  7f9ed9:	mov    %eax,%r13d
  7f9edc:	jmp    *0x0(%rbp,%r13,8)
  7f9ee1:	mov    0x30(%rsp),%rax
  7f9ee6:	movzwl 0x2(%r12),%ecx
  7f9eec:	mov    (%rax,%rcx,8),%rcx
  7f9ef0:	test   %rcx,%rcx
  7f9ef3:	je     7fae9d <MVM_interp_run@@Base+0x1123d>
  7f9ef9:	mov    0x10(%rcx),%rsi
  7f9efd:	mov    0x10(%rsi),%rax
  7f9f01:	mov    %r15,%rdi
  7f9f04:	vzeroupper
  7f9f07:	call   *0x150(%rax)
  7f9f0d:	cmpw   $0x0,0x6(%rax)
  7f9f12:	je     7f9f1a <MVM_interp_run@@Base+0x102ba>
  7f9f14:	movzwl 0x2(%rax),%eax
  7f9f18:	jmp    7f9f1c <MVM_interp_run@@Base+0x102bc>
  7f9f1a:	xor    %eax,%eax
  7f9f1c:	mov    %rax,%rcx
  7f9f1f:	mov    0x30(%rsp),%rax
  7f9f24:	mov    0x28(%rsp),%r12
  7f9f29:	movzwl (%r12),%edx
  7f9f2e:	mov    %rcx,(%rax,%rdx,8)
  7f9f32:	mov    0x28(%rsp),%rax
  7f9f37:	lea    0x4(%rax),%rcx
  7f9f3b:	add    $0x6,%rax
  7f9f3f:	mov    %rax,%r12
  7f9f42:	movzwl (%rcx),%eax
  7f9f45:	mov    %r12,0x28(%rsp)
  7f9f4a:	mov    %eax,%r13d
  7f9f4d:	jmp    *0x0(%rbp,%r13,8)
  7f9f52:	mov    0x30(%rsp),%rax
  7f9f57:	movzwl 0x2(%r12),%ecx
  7f9f5d:	mov    (%rax,%rcx,8),%rcx
  7f9f61:	test   %rcx,%rcx
  7f9f64:	je     7fae9d <MVM_interp_run@@Base+0x1123d>
  7f9f6a:	mov    0x10(%rcx),%rsi
  7f9f6e:	mov    0x10(%rsi),%rax
  7f9f72:	mov    %r15,%rdi
  7f9f75:	vzeroupper
  7f9f78:	call   *0x150(%rax)
  7f9f7e:	cmpw   $0x0,0x6(%rax)
  7f9f83:	je     7f9f1a <MVM_interp_run@@Base+0x102ba>
  7f9f85:	movzbl 0xa(%rax),%eax
  7f9f89:	jmp    7f9f1c <MVM_interp_run@@Base+0x102bc>
  7f9f8b:	movzwl 0x4(%r12),%esi
  7f9f91:	movzwl 0x2(%r12),%edx
  7f9f97:	mov    %r15,%rdi
  7f9f9a:	vzeroupper
  7f9f9d:	call   9d0680 <MVM_nativeref_lex_i@plt>
  7f9fa2:	jmp    7fa0e1 <MVM_interp_run@@Base+0x10481>
  7f9fa7:	movzwl 0x4(%r12),%esi
  7f9fad:	movzwl 0x2(%r12),%edx
  7f9fb3:	mov    %r15,%rdi
  7f9fb6:	vzeroupper
  7f9fb9:	call   9d0690 <MVM_nativeref_lex_n@plt>
  7f9fbe:	jmp    7fa0e1 <MVM_interp_run@@Base+0x10481>
  7f9fc3:	mov    0x30(%rsp),%rax
  7f9fc8:	movzwl 0x4(%r12),%ecx
  7f9fce:	mov    (%rax,%rcx,8),%r14
  7f9fd2:	movzwl 0x2(%r12),%ecx
  7f9fd8:	mov    (%rax,%rcx,8),%r12
  7f9fdc:	cmp    $0xe,%r12
  7f9fe0:	ja     7f9ffc <MVM_interp_run@@Base+0x1039c>
  7f9fe2:	mov    %r15,%rdi
  7f9fe5:	mov    %r14,%rsi
  7f9fe8:	mov    %r12,%rdx
  7f9feb:	vzeroupper
  7f9fee:	call   9cc930 <MVM_intcache_get@plt>
  7f9ff3:	test   %rax,%rax
  7f9ff6:	jne    7fa0e1 <MVM_interp_run@@Base+0x10481>
  7f9ffc:	mov    0x10(%r14),%rsi
  7fa000:	mov    0x10(%rsi),%rax
  7fa004:	mov    %r15,%rdi
  7fa007:	vzeroupper
  7fa00a:	call   *0x8(%rax)
  7fa00d:	mov    %rax,0xa0(%rsp)
  7fa015:	mov    0x10(%rax),%rcx
  7fa019:	mov    0x10(%rcx),%rsi
  7fa01d:	mov    0x10(%rsi),%rdx
  7fa021:	test   %rdx,%rdx
  7fa024:	je     7fa071 <MVM_interp_run@@Base+0x10411>
  7fa026:	mov    0x60(%r15),%esi
  7fa02a:	cmp    $0xf,%rsi
  7fa02e:	ja     7fa092 <MVM_interp_run@@Base+0x10432>
  7fa030:	mov    0x70(%r15),%r8
  7fa034:	lea    0xa0(%rsp),%r9
  7fa03c:	mov    %r9,(%r8,%rsi,8)
  7fa040:	inc    %esi
  7fa042:	mov    %esi,0x60(%r15)
  7fa046:	mov    %rdx,%rdi
  7fa049:	mov    %rcx,%rsi
  7fa04c:	mov    %rax,%rdx
  7fa04f:	mov    %rdi,%rax
  7fa052:	lea    0x18(%rdx),%rcx
  7fa056:	mov    %r15,%rdi
  7fa059:	call   *%rax
  7fa05b:	decl   0x60(%r15)
  7fa05f:	mov    0xa0(%rsp),%r14
  7fa067:	mov    0x10(%r14),%rsi
  7fa06b:	mov    0x10(%rsi),%rdx
  7fa06f:	jmp    7fa07a <MVM_interp_run@@Base+0x1041a>
  7fa071:	mov    %rsi,%rdx
  7fa074:	mov    %rcx,%rsi
  7fa077:	mov    %rax,%r14
  7fa07a:	mov    %rdx,%rax
  7fa07d:	lea    0x18(%r14),%rcx
  7fa081:	mov    %r15,%rdi
  7fa084:	mov    %r14,%rdx
  7fa087:	mov    %r12,%r8
  7fa08a:	call   *0x78(%rax)
  7fa08d:	mov    %r14,%rax
  7fa090:	jmp    7fa0e1 <MVM_interp_run@@Base+0x10481>
  7fa092:	lea    0xa0(%rsp),%rsi
  7fa09a:	mov    %r15,%rdi
  7fa09d:	call   7aaf20 <MVMP6str_get_str@@Base+0x970>
  7fa0a2:	mov    0xa0(%rsp),%rdx
  7fa0aa:	mov    0x10(%rdx),%rsi
  7fa0ae:	mov    0x10(%rsi),%rax
  7fa0b2:	mov    0x10(%rax),%rdi
  7fa0b6:	jmp    7fa04f <MVM_interp_run@@Base+0x103ef>
  7fa0b8:	mov    0x30(%rsp),%rax
  7fa0bd:	movzwl 0x2(%r12),%ecx
  7fa0c3:	mov    (%rax,%rcx,8),%rsi
  7fa0c7:	movzwl 0x4(%r12),%ecx
  7fa0cd:	mov    (%rax,%rcx,8),%rdx
  7fa0d1:	mov    %r15,%rdi
  7fa0d4:	mov    $0x1,%ecx
  7fa0d9:	vzeroupper
  7fa0dc:	call   9d02c0 <MVM_file_stat@plt>
  7fa0e1:	mov    0x30(%rsp),%rcx
  7fa0e6:	mov    0x28(%rsp),%rdx
  7fa0eb:	movzwl (%rdx),%edx
  7fa0ee:	mov    %rax,(%rcx,%rdx,8)
  7fa0f2:	mov    0x28(%rsp),%rax
  7fa0f7:	lea    0x6(%rax),%rcx
  7fa0fb:	add    $0x8,%rax
  7fa0ff:	mov    %rax,%r12
  7fa102:	movzwl (%rcx),%eax
  7fa105:	mov    %r12,0x28(%rsp)
  7fa10a:	mov    %eax,%r13d
  7fa10d:	jmp    *0x0(%rbp,%r13,8)
  7fa112:	mov    0x30(%rsp),%rax
  7fa117:	movzwl 0x2(%r12),%ecx
  7fa11d:	mov    (%rax,%rcx,8),%rdx
  7fa121:	testb  $0x1,0xc(%rdx)
  7fa125:	mov    0x10(%rdx),%rsi
  7fa129:	mov    0x10(%rsi),%rax
  7fa12d:	jne    7fa144 <MVM_interp_run@@Base+0x104e4>
  7fa12f:	lea    0x18(%rdx),%rcx
  7fa133:	mov    %r15,%rdi
  7fa136:	vzeroupper
  7fa139:	call   *0x80(%rax)
  7fa13f:	jmp    7ea992 <MVM_interp_run@@Base+0xd32>
  7fa144:	mov    0x1c0(%rax),%rdx
  7fa14b:	mov    0x98(%rsi),%rax
  7fa152:	test   %rax,%rax
  7fa155:	lea    -0x424a0d(%rip),%rcx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7fa15c:	cmovne %rax,%rcx
  7fa160:	lea    -0x5b3c9a(%rip),%rsi        # 2464cd <MVM_running_threads_context@@Base+0x2064a5>
  7fa167:	xor    %eax,%eax
  7fa169:	mov    %r15,%rdi
  7fa16c:	vzeroupper
  7fa16f:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7fa174:	mov    0x30(%rsp),%rax
  7fa179:	movzwl 0x2(%r12),%ecx
  7fa17f:	mov    (%rax,%rcx,8),%rcx
  7fa183:	movzwl (%r12),%edx
  7fa188:	mov    %rcx,(%rax,%rdx,8)
  7fa18c:	mov    0x28(%rsp),%rax
  7fa191:	lea    0x4(%rax),%rcx
  7fa195:	add    $0x6,%rax
  7fa199:	mov    %rax,%r12
  7fa19c:	movzwl (%rcx),%eax
  7fa19f:	mov    %r12,0x28(%rsp)
  7fa1a4:	mov    %eax,%r13d
  7fa1a7:	jmp    *0x0(%rbp,%r13,8)
  7fa1ac:	mov    0x30(%rsp),%rax
  7fa1b1:	movzwl 0x2(%r12),%ecx
  7fa1b7:	vmovsd (%rax,%rcx,8),%xmm0
  7fa1bc:	vcvttsd2si %xmm0,%rcx
  7fa1c1:	mov    %rcx,%rdx
  7fa1c4:	sar    $0x3f,%rdx
  7fa1c8:	vsubsd -0x423ce8(%rip),%xmm0,%xmm0        # 3d64e8 <MVM_running_threads_context@@Base+0x3964c0>
  7fa1d0:	vcvttsd2si %xmm0,%rsi
  7fa1d5:	and    %rdx,%rsi
  7fa1d8:	or     %rcx,%rsi
  7fa1db:	movzwl (%r12),%ecx
  7fa1e0:	mov    %rsi,(%rax,%rcx,8)
  7fa1e4:	mov    0x28(%rsp),%rax
  7fa1e9:	lea    0x4(%rax),%rcx
  7fa1ed:	add    $0x6,%rax
  7fa1f1:	mov    %rax,%r12
  7fa1f4:	movzwl (%rcx),%eax
  7fa1f7:	mov    %r12,0x28(%rsp)
  7fa1fc:	mov    %eax,%r13d
  7fa1ff:	jmp    *0x0(%rbp,%r13,8)
  7fa204:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fa210:	mov    0x30(%rsp),%rax
  7fa215:	movzwl 0x2(%r12),%ecx
  7fa21b:	vmovsd (%rax,%rcx,8),%xmm0
  7fa220:	vunpcklps -0x423768(%rip),%xmm0,%xmm0        # 3d6ac0 <MVM_running_threads_context@@Base+0x396a98>
  7fa228:	vsubpd -0x423910(%rip),%xmm0,%xmm0        # 3d6920 <MVM_running_threads_context@@Base+0x3968f8>
  7fa230:	vshufpd $0x1,%xmm0,%xmm0,%xmm1
  7fa235:	vaddsd %xmm0,%xmm1,%xmm0
  7fa239:	movzwl (%r12),%ecx
  7fa23e:	vmovsd %xmm0,(%rax,%rcx,8)
  7fa243:	mov    0x28(%rsp),%rax
  7fa248:	lea    0x4(%rax),%rcx
  7fa24c:	add    $0x6,%rax
  7fa250:	mov    %rax,%r12
  7fa253:	movzwl (%rcx),%eax
  7fa256:	mov    %r12,0x28(%rsp)
  7fa25b:	mov    %eax,%r13d
  7fa25e:	jmp    *0x0(%rbp,%r13,8)
  7fa263:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fa270:	mov    0x30(%rsp),%rax
  7fa275:	movzwl 0x2(%r12),%ecx
  7fa27b:	mov    (%rax,%rcx,8),%rdx
  7fa27f:	movzwl (%r12),%ecx
  7fa284:	lea    (%rax,%rcx,8),%r14
  7fa288:	add    $0x4,%r12
  7fa28c:	mov    %r12,0x28(%rsp)
  7fa291:	mov    0x10(%rdx),%rsi
  7fa295:	mov    0x38(%rsi),%rax
  7fa299:	test   %rax,%rax
  7fa29c:	setne  %dil
  7fa2a0:	movzbl 0xc(%rdx),%ecx
  7fa2a4:	test   $0x1,%cl
  7fa2a7:	sete   %r8b
  7fa2ab:	and    %dil,%r8b
  7fa2ae:	cmp    $0x1,%r8b
  7fa2b2:	jne    7fa2e0 <MVM_interp_run@@Base+0x10680>
  7fa2b4:	mov    %r15,%rdi
  7fa2b7:	mov    %rdx,%rsi
  7fa2ba:	mov    %r14,%rdx
  7fa2bd:	vzeroupper
  7fa2c0:	call   *0x18(%rax)
  7fa2c3:	mov    0x28(%rsp),%rax
  7fa2c8:	lea    0x2(%rax),%r12
  7fa2cc:	movzwl (%rax),%eax
  7fa2cf:	mov    %r12,0x28(%rsp)
  7fa2d4:	mov    %eax,%r13d
  7fa2d7:	jmp    *0x0(%rbp,%r13,8)
  7fa2dc:	nopl   0x0(%rax)
  7fa2e0:	test   $0x1,%cl
  7fa2e3:	jne    7fa315 <MVM_interp_run@@Base+0x106b5>
  7fa2e5:	mov    0x10(%rsi),%rax
  7fa2e9:	lea    0x18(%rdx),%rcx
  7fa2ed:	mov    %r15,%rdi
  7fa2f0:	vzeroupper
  7fa2f3:	call   *0x80(%rax)
  7fa2f9:	mov    %rax,(%r14)
  7fa2fc:	mov    0x28(%rsp),%rax
  7fa301:	lea    0x2(%rax),%r12
  7fa305:	movzwl (%rax),%eax
  7fa308:	mov    %r12,0x28(%rsp)
  7fa30d:	mov    %eax,%r13d
  7fa310:	jmp    *0x0(%rbp,%r13,8)
  7fa315:	mov    0x98(%rsi),%rax
  7fa31c:	test   %rax,%rax
  7fa31f:	lea    -0x424bd7(%rip),%rdx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7fa326:	cmovne %rax,%rdx
  7fa32a:	lea    -0x436532(%rip),%rsi        # 3c3dff <MVM_running_threads_context@@Base+0x383dd7>
  7fa331:	xor    %eax,%eax
  7fa333:	mov    %r15,%rdi
  7fa336:	vzeroupper
  7fa339:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7fa33e:	movzwl 0x4(%r12),%esi
  7fa344:	movzwl 0x2(%r12),%edx
  7fa34a:	mov    %r15,%rdi
  7fa34d:	vzeroupper
  7fa350:	call   9d07e0 <MVM_nativeref_lex_u@plt>
  7fa355:	jmp    7fa0e1 <MVM_interp_run@@Base+0x10481>
  7fa35a:	mov    0x1a8(%r15),%rsi
  7fa361:	add    $0x40,%rsi
  7fa365:	movzwl 0x2(%r12),%edx
  7fa36b:	mov    %r15,%rdi
  7fa36e:	vzeroupper
  7fa371:	call   9cf750 <MVM_args_get_required_pos_uint@plt>
  7fa376:	jmp    7ea992 <MVM_interp_run@@Base+0xd32>
  7fa37b:	nopl   0x0(%rax,%rax,1)
  7fa380:	mov    0x1a8(%r15),%rsi
  7fa387:	add    $0x40,%rsi
  7fa38b:	movzwl 0x2(%r12),%edx
  7fa391:	mov    %r15,%rdi
  7fa394:	vzeroupper
  7fa397:	call   9cf760 <MVM_args_get_optional_pos_uint@plt>
  7fa39c:	test   $0xff00,%edx
  7fa3a2:	je     7fa3e0 <MVM_interp_run@@Base+0x10780>
  7fa3a4:	mov    0x30(%rsp),%rcx
  7fa3a9:	mov    0x28(%rsp),%rdx
  7fa3ae:	movzwl (%rdx),%edx
  7fa3b1:	mov    %rax,(%rcx,%rdx,8)
  7fa3b5:	mov    0x28(%rsp),%rax
  7fa3ba:	mov    0x4(%rax),%eax
  7fa3bd:	add    0x48(%rsp),%rax
  7fa3c2:	lea    0x2(%rax),%r12
  7fa3c6:	movzwl (%rax),%eax
  7fa3c9:	mov    %r12,0x28(%rsp)
  7fa3ce:	mov    %eax,%r13d
  7fa3d1:	jmp    *0x0(%rbp,%r13,8)
  7fa3d6:	cs nopw 0x0(%rax,%rax,1)
  7fa3e0:	mov    0x28(%rsp),%rax
  7fa3e5:	add    $0x8,%rax
  7fa3e9:	lea    0x2(%rax),%r12
  7fa3ed:	movzwl (%rax),%eax
  7fa3f0:	mov    %r12,0x28(%rsp)
  7fa3f5:	mov    %eax,%r13d
  7fa3f8:	jmp    *0x0(%rbp,%r13,8)
  7fa3fd:	mov    0x1a8(%r15),%rbx
  7fa404:	mov    0x38(%rsp),%rsi
  7fa409:	mov    0x2(%r12),%eax
  7fa40e:	mov    0x70(%rsi),%rcx
  7fa412:	mov    (%rcx,%rax,8),%rdx
  7fa416:	test   %rdx,%rdx
  7fa419:	jne    7fa42b <MVM_interp_run@@Base+0x107cb>
  7fa41b:	mov    %eax,%edx
  7fa41d:	mov    %r15,%rdi
  7fa420:	vzeroupper
  7fa423:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7fa428:	mov    %rax,%rdx
  7fa42b:	mov    %rbx,%rsi
  7fa42e:	add    $0x40,%rsi
  7fa432:	mov    %r15,%rdi
  7fa435:	mov    $0x1,%ecx
  7fa43a:	vzeroupper
  7fa43d:	call   9cf7b0 <MVM_args_get_named_uint@plt>
  7fa442:	jmp    7fa0e1 <MVM_interp_run@@Base+0x10481>
  7fa447:	nopw   0x0(%rax,%rax,1)
  7fa450:	mov    0x1a8(%r15),%rbx
  7fa457:	mov    0x38(%rsp),%rsi
  7fa45c:	mov    0x2(%r12),%eax
  7fa461:	mov    0x70(%rsi),%rcx
  7fa465:	mov    (%rcx,%rax,8),%rdx
  7fa469:	test   %rdx,%rdx
  7fa46c:	jne    7fa47e <MVM_interp_run@@Base+0x1081e>
  7fa46e:	mov    %eax,%edx
  7fa470:	mov    %r15,%rdi
  7fa473:	vzeroupper
  7fa476:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7fa47b:	mov    %rax,%rdx
  7fa47e:	mov    %rbx,%rsi
  7fa481:	add    $0x40,%rsi
  7fa485:	mov    %r15,%rdi
  7fa488:	xor    %ecx,%ecx
  7fa48a:	vzeroupper
  7fa48d:	call   9cf7b0 <MVM_args_get_named_uint@plt>
  7fa492:	test   $0xff00,%edx
  7fa498:	je     7fa4d0 <MVM_interp_run@@Base+0x10870>
  7fa49a:	mov    0x30(%rsp),%rcx
  7fa49f:	mov    0x28(%rsp),%rdx
  7fa4a4:	movzwl (%rdx),%edx
  7fa4a7:	mov    %rax,(%rcx,%rdx,8)
  7fa4ab:	mov    0x28(%rsp),%rax
  7fa4b0:	mov    0x6(%rax),%eax
  7fa4b3:	add    0x48(%rsp),%rax
  7fa4b8:	lea    0x2(%rax),%r12
  7fa4bc:	movzwl (%rax),%eax
  7fa4bf:	mov    %r12,0x28(%rsp)
  7fa4c4:	mov    %eax,%r13d
  7fa4c7:	jmp    *0x0(%rbp,%r13,8)
  7fa4cc:	nopl   0x0(%rax)
  7fa4d0:	mov    0x28(%rsp),%rax
  7fa4d5:	add    $0xa,%rax
  7fa4d9:	lea    0x2(%rax),%r12
  7fa4dd:	movzwl (%rax),%eax
  7fa4e0:	mov    %r12,0x28(%rsp)
  7fa4e5:	mov    %eax,%r13d
  7fa4e8:	jmp    *0x0(%rbp,%r13,8)
  7fa4ed:	nopl   (%rax)
  7fa4f0:	mov    0x1a8(%r15),%rbx
  7fa4f7:	mov    0x38(%rsp),%rsi
  7fa4fc:	mov    0x2(%r12),%eax
  7fa501:	mov    0x70(%rsi),%rcx
  7fa505:	mov    (%rcx,%rax,8),%rdx
  7fa509:	test   %rdx,%rdx
  7fa50c:	jne    7fa51e <MVM_interp_run@@Base+0x108be>
  7fa50e:	mov    %eax,%edx
  7fa510:	mov    %r15,%rdi
  7fa513:	vzeroupper
  7fa516:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7fa51b:	mov    %rax,%rdx
  7fa51e:	mov    %rbx,%rsi
  7fa521:	add    $0x40,%rsi
  7fa525:	mov    %r15,%rdi
  7fa528:	xor    %ecx,%ecx
  7fa52a:	vzeroupper
  7fa52d:	call   9cf7b0 <MVM_args_get_named_uint@plt>
  7fa532:	mov    0x28(%rsp),%rcx
  7fa537:	test   $0xff00,%edx
  7fa53d:	jne    7fa581 <MVM_interp_run@@Base+0x10921>
  7fa53f:	mov    0x1a8(%r15),%rbx
  7fa546:	mov    0x38(%rsp),%rsi
  7fa54b:	mov    0x6(%rcx),%eax
  7fa54e:	mov    0x70(%rsi),%rcx
  7fa552:	mov    (%rcx,%rax,8),%rdx
  7fa556:	test   %rdx,%rdx
  7fa559:	jne    7fa568 <MVM_interp_run@@Base+0x10908>
  7fa55b:	mov    %eax,%edx
  7fa55d:	mov    %r15,%rdi
  7fa560:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7fa565:	mov    %rax,%rdx
  7fa568:	mov    %rbx,%rsi
  7fa56b:	add    $0x40,%rsi
  7fa56f:	mov    %r15,%rdi
  7fa572:	mov    $0x1,%ecx
  7fa577:	call   9cf7b0 <MVM_args_get_named_uint@plt>
  7fa57c:	mov    0x28(%rsp),%rcx
  7fa581:	mov    0x30(%rsp),%rdx
  7fa586:	movzwl (%rcx),%ecx
  7fa589:	mov    %rax,(%rdx,%rcx,8)
  7fa58d:	mov    0x28(%rsp),%rax
  7fa592:	lea    0xa(%rax),%rcx
  7fa596:	add    $0xc,%rax
  7fa59a:	mov    %rax,%r12
  7fa59d:	movzwl (%rcx),%eax
  7fa5a0:	mov    %r12,0x28(%rsp)
  7fa5a5:	mov    %eax,%r13d
  7fa5a8:	jmp    *0x0(%rbp,%r13,8)
  7fa5ad:	mov    0x1a8(%r15),%rbx
  7fa5b4:	mov    0x38(%rsp),%rsi
  7fa5b9:	mov    0x2(%r12),%eax
  7fa5be:	mov    0x70(%rsi),%rcx
  7fa5c2:	mov    (%rcx,%rax,8),%rdx
  7fa5c6:	test   %rdx,%rdx
  7fa5c9:	jne    7fa5db <MVM_interp_run@@Base+0x1097b>
  7fa5cb:	mov    %eax,%edx
  7fa5cd:	mov    %r15,%rdi
  7fa5d0:	vzeroupper
  7fa5d3:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7fa5d8:	mov    %rax,%rdx
  7fa5db:	mov    %rbx,%rsi
  7fa5de:	add    $0x40,%rsi
  7fa5e2:	mov    %r15,%rdi
  7fa5e5:	xor    %ecx,%ecx
  7fa5e7:	vzeroupper
  7fa5ea:	call   9cf7b0 <MVM_args_get_named_uint@plt>
  7fa5ef:	test   $0xff00,%edx
  7fa5f5:	jne    7f7497 <MVM_interp_run@@Base+0xd837>
  7fa5fb:	mov    0x1a8(%r15),%rbx
  7fa602:	mov    0x38(%rsp),%rsi
  7fa607:	mov    0x28(%rsp),%rax
  7fa60c:	mov    0x6(%rax),%eax
  7fa60f:	mov    0x70(%rsi),%rcx
  7fa613:	mov    (%rcx,%rax,8),%rdx
  7fa617:	test   %rdx,%rdx
  7fa61a:	jne    7fa629 <MVM_interp_run@@Base+0x109c9>
  7fa61c:	mov    %eax,%edx
  7fa61e:	mov    %r15,%rdi
  7fa621:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7fa626:	mov    %rax,%rdx
  7fa629:	mov    %rbx,%rsi
  7fa62c:	add    $0x40,%rsi
  7fa630:	mov    %r15,%rdi
  7fa633:	xor    %ecx,%ecx
  7fa635:	call   9cf7b0 <MVM_args_get_named_uint@plt>
  7fa63a:	jmp    7f748b <MVM_interp_run@@Base+0xd82b>
  7fa63f:	mov    0x30(%rsp),%rax
  7fa644:	movzwl 0x2(%r12),%ecx
  7fa64a:	mov    (%rax,%rcx,8),%rsi
  7fa64e:	movzwl 0x4(%r12),%ecx
  7fa654:	mov    (%rax,%rcx,8),%rbx
  7fa658:	mov    %r15,%rdi
  7fa65b:	vzeroupper
  7fa65e:	call   9d0d90 <MVM_string_utf8_c8_encode_C_string@plt>
  7fa663:	mov    %rax,%r14
  7fa666:	xor    %ecx,%ecx
  7fa668:	lea    0xa0(%rsp),%rsi
  7fa670:	mov    %rcx,%rdi
  7fa673:	mov    %rax,%rdx
  7fa676:	call   9cdba0 <uv_fs_stat@plt>
  7fa67b:	mov    %r14,%rdi
  7fa67e:	test   %eax,%eax
  7fa680:	js     7fa7b2 <MVM_interp_run@@Base+0x10b52>
  7fa686:	call   9cca80 <mi_free@plt>
  7fa68b:	lea    0xb8(%rsp),%rax
  7fa693:	vmovups 0xd8(%rax),%ymm0
  7fa69b:	vmovups %ymm0,0x360(%rsp)
  7fa6a4:	vmovupd 0x58(%rax),%ymm0
  7fa6a9:	vmovupd 0x78(%rax),%ymm1
  7fa6ae:	vmovupd 0x98(%rax),%ymm2
  7fa6b6:	vmovupd 0xb8(%rax),%ymm3
  7fa6be:	vmovupd %ymm3,0x340(%rsp)
  7fa6c7:	vmovupd %ymm2,0x320(%rsp)
  7fa6d0:	vmovupd %ymm1,0x300(%rsp)
  7fa6d9:	vmovupd %ymm0,0x2e0(%rsp)
  7fa6e2:	lea    -0x5(%rbx),%rax
  7fa6e6:	cmp    $0x3,%rax
  7fa6ea:	ja     7fa731 <MVM_interp_run@@Base+0x10ad1>
  7fa6ec:	lea    -0x422393(%rip),%rax        # 3d8360 <MVM_running_threads_context@@Base+0x398338>
  7fa6f3:	mov    -0x28(%rax,%rbx,8),%rax
  7fa6f8:	lea    -0x42237f(%rip),%rcx        # 3d8380 <MVM_running_threads_context@@Base+0x398358>
  7fa6ff:	mov    -0x28(%rcx,%rbx,8),%rcx
  7fa704:	vxorps %xmm15,%xmm15,%xmm15
  7fa709:	vcvtsi2sdq 0x2e0(%rsp,%rax,1),%xmm15,%xmm0
  7fa713:	vxorps %xmm15,%xmm15,%xmm15
  7fa718:	vcvtsi2sdq 0x2e0(%rsp,%rcx,1),%xmm15,%xmm1
  7fa722:	vfmadd132sd -0x424193(%rip),%xmm0,%xmm1        # 3d6598 <MVM_running_threads_context@@Base+0x396570>
  7fa72b:	vmovapd %xmm1,%xmm0
  7fa72f:	jmp    7fa739 <MVM_interp_run@@Base+0x10ad9>
  7fa731:	vmovsd -0x4243a9(%rip),%xmm0        # 3d6390 <MVM_running_threads_context@@Base+0x396368>
  7fa739:	mov    0x30(%rsp),%rax
  7fa73e:	mov    0x28(%rsp),%rcx
  7fa743:	movzwl (%rcx),%ecx
  7fa746:	vmovsd %xmm0,(%rax,%rcx,8)
  7fa74b:	mov    0x28(%rsp),%rax
  7fa750:	lea    0x6(%rax),%rcx
  7fa754:	add    $0x8,%rax
  7fa758:	mov    %rax,%r12
  7fa75b:	movzwl (%rcx),%eax
  7fa75e:	mov    %r12,0x28(%rsp)
  7fa763:	mov    %eax,%r13d
  7fa766:	jmp    *0x0(%rbp,%r13,8)
  7fa76b:	mov    0x30(%rsp),%rax
  7fa770:	movzwl 0x2(%r12),%ecx
  7fa776:	mov    (%rax,%rcx,8),%rsi
  7fa77a:	movzwl 0x4(%r12),%ecx
  7fa780:	mov    (%rax,%rcx,8),%rbx
  7fa784:	mov    %r15,%rdi
  7fa787:	vzeroupper
  7fa78a:	call   9d0d90 <MVM_string_utf8_c8_encode_C_string@plt>
  7fa78f:	mov    %rax,%r14
  7fa792:	xor    %ecx,%ecx
  7fa794:	lea    0xa0(%rsp),%rsi
  7fa79c:	mov    %rcx,%rdi
  7fa79f:	mov    %rax,%rdx
  7fa7a2:	call   9ce070 <uv_fs_lstat@plt>
  7fa7a7:	mov    %r14,%rdi
  7fa7aa:	test   %eax,%eax
  7fa7ac:	jns    7fa686 <MVM_interp_run@@Base+0x10a26>
  7fa7b2:	call   9cca80 <mi_free@plt>
  7fa7b7:	mov    0xf8(%rsp),%edi
  7fa7be:	call   9cd3c0 <uv_strerror@plt>
  7fa7c3:	lea    -0x5adadf(%rip),%rsi        # 24cceb <MVM_running_threads_context@@Base+0x20ccc3>
  7fa7ca:	xor    %ecx,%ecx
  7fa7cc:	mov    %r15,%rdi
  7fa7cf:	mov    %rax,%rdx
  7fa7d2:	mov    %ecx,%eax
  7fa7d4:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7fa7d9:	nopl   0x0(%rax)
  7fa7e0:	mov    0x30(%rsp),%rax
  7fa7e5:	movzwl (%r12),%ecx
  7fa7ea:	mov    (%rax,%rcx,8),%rsi
  7fa7ee:	movzwl 0x2(%r12),%ecx
  7fa7f4:	mov    (%rax,%rcx,8),%rdx
  7fa7f8:	mov    %r15,%rdi
  7fa7fb:	vzeroupper
  7fa7fe:	call   9d07f0 <MVM_6model_set_debug_name@plt>
  7fa803:	mov    0x28(%rsp),%rax
  7fa808:	lea    0x4(%rax),%rcx
  7fa80c:	add    $0x6,%rax
  7fa810:	mov    %rax,%r12
  7fa813:	movzwl (%rcx),%eax
  7fa816:	mov    %r12,0x28(%rsp)
  7fa81b:	mov    %eax,%r13d
  7fa81e:	jmp    *0x0(%rbp,%r13,8)
  7fa823:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fa830:	mov    0x30(%rsp),%rax
  7fa835:	movzwl (%r12),%ecx
  7fa83a:	mov    (%rax,%rcx,8),%rsi
  7fa83e:	add    $0x2,%r12
  7fa842:	mov    %r12,0x28(%rsp)
  7fa847:	mov    0x1a8(%r15),%rax
  7fa84e:	mov    %r12,0x78(%rax)
  7fa852:	mov    %r15,%rdi
  7fa855:	vzeroupper
  7fa858:	call   9d0800 <MVM_load_bytecode_buffer@plt>
  7fa85d:	mov    0x28(%rsp),%rax
  7fa862:	lea    0x2(%rax),%r12
  7fa866:	movzwl (%rax),%eax
  7fa869:	mov    %r12,0x28(%rsp)
  7fa86e:	mov    %eax,%r13d
  7fa871:	jmp    *0x0(%rbp,%r13,8)
  7fa876:	cs nopw 0x0(%rax,%rax,1)
  7fa880:	mov    0x30(%rsp),%rax
  7fa885:	movzwl (%r12),%ecx
  7fa88a:	lea    (%rax,%rcx,8),%rdx
  7fa88e:	movzwl 0x2(%r12),%ecx
  7fa894:	mov    (%rax,%rcx,8),%rsi
  7fa898:	add    $0x4,%r12
  7fa89c:	mov    %r12,0x28(%rsp)
  7fa8a1:	mov    0x1a8(%r15),%rax
  7fa8a8:	mov    %r12,0x78(%rax)
  7fa8ac:	mov    %r15,%rdi
  7fa8af:	vzeroupper
  7fa8b2:	call   9d0810 <MVM_load_bytecode_buffer_to_cu@plt>
  7fa8b7:	mov    0x28(%rsp),%rax
  7fa8bc:	lea    0x2(%rax),%r12
  7fa8c0:	movzwl (%rax),%eax
  7fa8c3:	mov    %r12,0x28(%rsp)
  7fa8c8:	mov    %eax,%r13d
  7fa8cb:	jmp    *0x0(%rbp,%r13,8)
  7fa8d0:	mov    0x30(%rsp),%rax
  7fa8d5:	movzwl (%r12),%ecx
  7fa8da:	mov    (%rax,%rcx,8),%rsi
  7fa8de:	movzwl 0x2(%r12),%ecx
  7fa8e4:	mov    (%rax,%rcx,8),%rdx
  7fa8e8:	add    $0x4,%r12
  7fa8ec:	mov    %r12,0x28(%rsp)
  7fa8f1:	mov    0x1a8(%r15),%rax
  7fa8f8:	mov    %r12,0x78(%rax)
  7fa8fc:	mov    %r15,%rdi
  7fa8ff:	vzeroupper
  7fa902:	call   9d0820 <MVM_load_bytecode_fh@plt>
  7fa907:	mov    0x28(%rsp),%rax
  7fa90c:	lea    0x2(%rax),%r12
  7fa910:	movzwl (%rax),%eax
  7fa913:	mov    %r12,0x28(%rsp)
  7fa918:	mov    %eax,%r13d
  7fa91b:	jmp    *0x0(%rbp,%r13,8)
  7fa920:	mov    0x30(%rsp),%rax
  7fa925:	mov    0x2(%r12),%edx
  7fa92a:	movzwl 0xa(%r12),%ecx
  7fa930:	mov    (%rax,%rcx,8),%rcx
  7fa934:	add    $0xc,%r12
  7fa938:	mov    %r12,0x28(%rsp)
  7fa93d:	mov    %r15,%rdi
  7fa940:	mov    $0x1,%esi
  7fa945:	vzeroupper
  7fa948:	call   9cfa10 <MVM_exception_throwpayload@plt>
  7fa94d:	mov    0x28(%rsp),%rax
  7fa952:	lea    0x2(%rax),%r12
  7fa956:	movzwl (%rax),%eax
  7fa959:	mov    %r12,0x28(%rsp)
  7fa95e:	mov    %eax,%r13d
  7fa961:	jmp    *0x0(%rbp,%r13,8)
  7fa966:	cs nopw 0x0(%rax,%rax,1)
  7fa970:	mov    0x30(%rsp),%rax
  7fa975:	mov    0x2(%r12),%edx
  7fa97a:	movzwl 0xa(%r12),%ecx
  7fa980:	mov    (%rax,%rcx,8),%rcx
  7fa984:	add    $0xc,%r12
  7fa988:	mov    %r12,0x28(%rsp)
  7fa98d:	mov    %r15,%rdi
  7fa990:	mov    $0x3,%esi
  7fa995:	vzeroupper
  7fa998:	call   9cfa10 <MVM_exception_throwpayload@plt>
  7fa99d:	mov    0x28(%rsp),%rax
  7fa9a2:	lea    0x2(%rax),%r12
  7fa9a6:	movzwl (%rax),%eax
  7fa9a9:	mov    %r12,0x28(%rsp)
  7fa9ae:	mov    %eax,%r13d
  7fa9b1:	jmp    *0x0(%rbp,%r13,8)
  7fa9b6:	mov    0x1e0(%r15),%rax
  7fa9bd:	mov    0x30(%rsp),%rcx
  7fa9c2:	movzwl (%r12),%edx
  7fa9c7:	mov    %rax,(%rcx,%rdx,8)
  7fa9cb:	mov    0x28(%rsp),%rax
  7fa9d0:	lea    0x2(%rax),%rcx
  7fa9d4:	add    $0x4,%rax
  7fa9d8:	mov    %rax,%r12
  7fa9db:	movzwl (%rcx),%eax
  7fa9de:	mov    %r12,0x28(%rsp)
  7fa9e3:	mov    %eax,%r13d
  7fa9e6:	jmp    *0x0(%rbp,%r13,8)
  7fa9eb:	nopl   0x0(%rax,%rax,1)
  7fa9f0:	mov    0x30(%rsp),%rax
  7fa9f5:	movzwl (%r12),%ecx
  7fa9fa:	mov    (%rax,%rcx,8),%rsi
  7fa9fe:	movzwl 0x2(%r12),%ecx
  7faa04:	mov    (%rax,%rcx,8),%rdx
  7faa08:	movzwl 0x4(%r12),%ecx
  7faa0e:	mov    (%rax,%rcx,8),%rcx
  7faa12:	mov    %r15,%rdi
  7faa15:	vzeroupper
  7faa18:	call   9d0580 <MVM_io_eventloop_cancel_work@plt>
  7faa1d:	mov    0x28(%rsp),%rax
  7faa22:	lea    0x6(%rax),%rcx
  7faa26:	add    $0x8,%rax
  7faa2a:	mov    %rax,%r12
  7faa2d:	movzwl (%rcx),%eax
  7faa30:	mov    %r12,0x28(%rsp)
  7faa35:	mov    %eax,%r13d
  7faa38:	jmp    *0x0(%rbp,%r13,8)
  7faa3d:	nopl   (%rax)
  7faa40:	mov    0x30(%rsp),%rax
  7faa45:	movzwl (%r12),%ecx
  7faa4a:	mov    (%rax,%rcx,8),%rsi
  7faa4e:	mov    0x10(%rsi),%rcx
  7faa52:	mov    0x10(%rcx),%rcx
  7faa56:	cmpl   $0x29,0x1c8(%rcx)
  7faa5d:	jne    7faaa4 <MVM_interp_run@@Base+0x10e44>
  7faa5f:	testb  $0x1,0xc(%rsi)
  7faa63:	jne    7faaa4 <MVM_interp_run@@Base+0x10e44>
  7faa65:	movzwl 0x2(%r12),%ecx
  7faa6b:	mov    (%rax,%rcx,8),%rdx
  7faa6f:	movzwl 0x4(%r12),%ecx
  7faa75:	mov    (%rax,%rcx,8),%rcx
  7faa79:	mov    %r15,%rdi
  7faa7c:	vzeroupper
  7faa7f:	call   9d0830 <MVM_decoder_configure@plt>
  7faa84:	mov    0x28(%rsp),%rax
  7faa89:	lea    0x6(%rax),%rcx
  7faa8d:	add    $0x8,%rax
  7faa91:	mov    %rax,%r12
  7faa94:	movzwl (%rcx),%eax
  7faa97:	mov    %r12,0x28(%rsp)
  7faa9c:	mov    %eax,%r13d
  7faa9f:	jmp    *0x0(%rbp,%r13,8)
  7faaa4:	lea    -0x5a7a7b(%rip),%rsi        # 253030 <MVM_running_threads_context@@Base+0x213008>
  7faaab:	lea    -0x59b5c4(%rip),%rdx        # 25f4ee <MVM_running_threads_context@@Base+0x21f4c6>
  7faab2:	xor    %eax,%eax
  7faab4:	mov    %r15,%rdi
  7faab7:	vzeroupper
  7faaba:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7faabf:	nop
  7faac0:	mov    0x30(%rsp),%rax
  7faac5:	movzwl (%r12),%ecx
  7faaca:	mov    (%rax,%rcx,8),%rsi
  7faace:	mov    0x10(%rsi),%rcx
  7faad2:	mov    0x10(%rcx),%rcx
  7faad6:	cmpl   $0x29,0x1c8(%rcx)
  7faadd:	jne    7fab1a <MVM_interp_run@@Base+0x10eba>
  7faadf:	testb  $0x1,0xc(%rsi)
  7faae3:	jne    7fab1a <MVM_interp_run@@Base+0x10eba>
  7faae5:	movzwl 0x2(%r12),%ecx
  7faaeb:	mov    (%rax,%rcx,8),%rdx
  7faaef:	mov    %r15,%rdi
  7faaf2:	vzeroupper
  7faaf5:	call   9d0840 <MVM_decoder_set_separators@plt>
  7faafa:	mov    0x28(%rsp),%rax
  7faaff:	lea    0x4(%rax),%rcx
  7fab03:	add    $0x6,%rax
  7fab07:	mov    %rax,%r12
  7fab0a:	movzwl (%rcx),%eax
  7fab0d:	mov    %r12,0x28(%rsp)
  7fab12:	mov    %eax,%r13d
  7fab15:	jmp    *0x0(%rbp,%r13,8)
  7fab1a:	lea    -0x5a7af1(%rip),%rsi        # 253030 <MVM_running_threads_context@@Base+0x213008>
  7fab21:	lea    -0x5b2cd7(%rip),%rdx        # 247e51 <MVM_running_threads_context@@Base+0x207e29>
  7fab28:	xor    %eax,%eax
  7fab2a:	mov    %r15,%rdi
  7fab2d:	vzeroupper
  7fab30:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7fab35:	data16 cs nopw 0x0(%rax,%rax,1)
  7fab40:	mov    0x30(%rsp),%rax
  7fab45:	movzwl (%r12),%ecx
  7fab4a:	mov    (%rax,%rcx,8),%rsi
  7fab4e:	mov    0x10(%rsi),%rcx
  7fab52:	mov    0x10(%rcx),%rcx
  7fab56:	cmpl   $0x29,0x1c8(%rcx)
  7fab5d:	jne    7fab9a <MVM_interp_run@@Base+0x10f3a>
  7fab5f:	testb  $0x1,0xc(%rsi)
  7fab63:	jne    7fab9a <MVM_interp_run@@Base+0x10f3a>
  7fab65:	movzwl 0x2(%r12),%ecx
  7fab6b:	mov    (%rax,%rcx,8),%rdx
  7fab6f:	mov    %r15,%rdi
  7fab72:	vzeroupper
  7fab75:	call   9d0850 <MVM_decoder_add_bytes@plt>
  7fab7a:	mov    0x28(%rsp),%rax
  7fab7f:	lea    0x4(%rax),%rcx
  7fab83:	add    $0x6,%rax
  7fab87:	mov    %rax,%r12
  7fab8a:	movzwl (%rcx),%eax
  7fab8d:	mov    %r12,0x28(%rsp)
  7fab92:	mov    %eax,%r13d
  7fab95:	jmp    *0x0(%rbp,%r13,8)
  7fab9a:	lea    -0x5a7b71(%rip),%rsi        # 253030 <MVM_running_threads_context@@Base+0x213008>
  7faba1:	lea    -0x5b0795(%rip),%rdx        # 24a413 <MVM_running_threads_context@@Base+0x20a3eb>
  7faba8:	xor    %eax,%eax
  7fabaa:	mov    %r15,%rdi
  7fabad:	vzeroupper
  7fabb0:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7fabb5:	mov    0x30(%rsp),%rax
  7fabba:	movzwl 0x2(%r12),%ecx
  7fabc0:	mov    (%rax,%rcx,8),%rsi
  7fabc4:	mov    0x10(%rsi),%rcx
  7fabc8:	mov    0x10(%rcx),%rcx
  7fabcc:	cmpl   $0x29,0x1c8(%rcx)
  7fabd3:	jne    7fabee <MVM_interp_run@@Base+0x10f8e>
  7fabd5:	testb  $0x1,0xc(%rsi)
  7fabd9:	jne    7fabee <MVM_interp_run@@Base+0x10f8e>
  7fabdb:	movzwl 0x4(%r12),%ecx
  7fabe1:	mov    (%rax,%rcx,8),%rdx
  7fabe5:	xor    %eax,%eax
  7fabe7:	mov    %eax,%ecx
  7fabe9:	jmp    7fb1cd <MVM_interp_run@@Base+0x1156d>
  7fabee:	lea    -0x5a7bc5(%rip),%rsi        # 253030 <MVM_running_threads_context@@Base+0x213008>
  7fabf5:	lea    -0x5b2e1e(%rip),%rdx        # 247dde <MVM_running_threads_context@@Base+0x207db6>
  7fabfc:	xor    %eax,%eax
  7fabfe:	mov    %r15,%rdi
  7fac01:	vzeroupper
  7fac04:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7fac09:	mov    0x30(%rsp),%rax
  7fac0e:	movzwl 0x2(%r12),%ecx
  7fac14:	mov    (%rax,%rcx,8),%rsi
  7fac18:	mov    0x10(%rsi),%rax
  7fac1c:	mov    0x10(%rax),%rax
  7fac20:	cmpl   $0x29,0x1c8(%rax)
  7fac27:	jne    7fac3f <MVM_interp_run@@Base+0x10fdf>
  7fac29:	testb  $0x1,0xc(%rsi)
  7fac2d:	jne    7fac3f <MVM_interp_run@@Base+0x10fdf>
  7fac2f:	mov    %r15,%rdi
  7fac32:	vzeroupper
  7fac35:	call   9d0870 <MVM_decoder_take_all_chars@plt>
  7fac3a:	jmp    7ea992 <MVM_interp_run@@Base+0xd32>
  7fac3f:	lea    -0x5a7c16(%rip),%rsi        # 253030 <MVM_running_threads_context@@Base+0x213008>
  7fac46:	lea    -0x5b2e9d(%rip),%rdx        # 247db0 <MVM_running_threads_context@@Base+0x207d88>
  7fac4d:	xor    %eax,%eax
  7fac4f:	mov    %r15,%rdi
  7fac52:	vzeroupper
  7fac55:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7fac5a:	mov    0x30(%rsp),%rax
  7fac5f:	movzwl 0x2(%r12),%ecx
  7fac65:	mov    (%rax,%rcx,8),%rsi
  7fac69:	mov    0x10(%rsi),%rax
  7fac6d:	mov    0x10(%rax),%rax
  7fac71:	cmpl   $0x29,0x1c8(%rax)
  7fac78:	jne    7fac90 <MVM_interp_run@@Base+0x11030>
  7fac7a:	testb  $0x1,0xc(%rsi)
  7fac7e:	jne    7fac90 <MVM_interp_run@@Base+0x11030>
  7fac80:	mov    %r15,%rdi
  7fac83:	vzeroupper
  7fac86:	call   9d0880 <MVM_decoder_take_available_chars@plt>
  7fac8b:	jmp    7ea992 <MVM_interp_run@@Base+0xd32>
  7fac90:	lea    -0x5a7c67(%rip),%rsi        # 253030 <MVM_running_threads_context@@Base+0x213008>
  7fac97:	lea    -0x5b2eda(%rip),%rdx        # 247dc4 <MVM_running_threads_context@@Base+0x207d9c>
  7fac9e:	xor    %eax,%eax
  7faca0:	mov    %r15,%rdi
  7faca3:	vzeroupper
  7faca6:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7facab:	mov    0x30(%rsp),%rax
  7facb0:	movzwl 0x2(%r12),%ecx
  7facb6:	mov    (%rax,%rcx,8),%rsi
  7facba:	mov    0x10(%rsi),%rcx
  7facbe:	mov    0x10(%rcx),%rcx
  7facc2:	cmpl   $0x29,0x1c8(%rcx)
  7facc9:	jne    7facf5 <MVM_interp_run@@Base+0x11095>
  7faccb:	testb  $0x1,0xc(%rsi)
  7faccf:	jne    7facf5 <MVM_interp_run@@Base+0x11095>
  7facd1:	movzwl 0x4(%r12),%ecx
  7facd7:	mov    (%rax,%rcx,8),%rdx
  7facdb:	movzwl 0x6(%r12),%ecx
  7face1:	mov    (%rax,%rcx,8),%rcx
  7face5:	mov    %r15,%rdi
  7face8:	vzeroupper
  7faceb:	call   9d0890 <MVM_decoder_take_line@plt>
  7facf0:	jmp    7f871f <MVM_interp_run@@Base+0xeabf>
  7facf5:	lea    -0x5a7ccc(%rip),%rsi        # 253030 <MVM_running_threads_context@@Base+0x213008>
  7facfc:	lea    -0x59aa30(%rip),%rdx        # 2602d3 <MVM_running_threads_context@@Base+0x2202ab>
  7fad03:	xor    %eax,%eax
  7fad05:	mov    %r15,%rdi
  7fad08:	vzeroupper
  7fad0b:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7fad10:	mov    0x30(%rsp),%rax
  7fad15:	movzwl 0x2(%r12),%ecx
  7fad1b:	mov    (%rax,%rcx,8),%rcx
  7fad1f:	mov    0x10(%rcx),%rdx
  7fad23:	mov    0x10(%rdx),%rdx
  7fad27:	cmpl   $0x29,0x1c8(%rdx)
  7fad2e:	jne    7fadd9 <MVM_interp_run@@Base+0x11179>
  7fad34:	testb  $0x1,0xc(%rcx)
  7fad38:	jne    7fadd9 <MVM_interp_run@@Base+0x11179>
  7fad3e:	mov    0x20(%rcx),%rcx
  7fad42:	test   %rcx,%rcx
  7fad45:	je     7faf1c <MVM_interp_run@@Base+0x112bc>
  7fad4b:	mov    (%rcx),%rdx
  7fad4e:	xor    %r8d,%r8d
  7fad51:	test   %rdx,%rdx
  7fad54:	je     7fadad <MVM_interp_run@@Base+0x1114d>
  7fad56:	mov    %rdx,%rsi
  7fad59:	jmp    7fad6f <MVM_interp_run@@Base+0x1110f>
  7fad5b:	nopl   0x0(%rax,%rax,1)
  7fad60:	add    %r8d,%edi
  7fad63:	mov    0x10(%rsi),%rsi
  7fad67:	mov    %edi,%r8d
  7fad6a:	test   %rsi,%rsi
  7fad6d:	je     7fad81 <MVM_interp_run@@Base+0x11121>
  7fad6f:	mov    %r8d,%edi
  7fad72:	mov    0x8(%rsi),%r8d
  7fad76:	cmp    %rdx,%rsi
  7fad79:	jne    7fad60 <MVM_interp_run@@Base+0x11100>
  7fad7b:	sub    0x30(%rcx),%r8d
  7fad7f:	jmp    7fad60 <MVM_interp_run@@Base+0x11100>
  7fad81:	movslq %edi,%rcx
  7fad84:	movzwl (%r12),%edx
  7fad89:	mov    %rcx,(%rax,%rdx,8)
  7fad8d:	mov    0x28(%rsp),%rax
  7fad92:	lea    0x4(%rax),%rcx
  7fad96:	add    $0x6,%rax
  7fad9a:	mov    %rax,%r12
  7fad9d:	movzwl (%rcx),%eax
  7fada0:	mov    %r12,0x28(%rsp)
  7fada5:	mov    %eax,%r13d
  7fada8:	jmp    *0x0(%rbp,%r13,8)
  7fadad:	mov    %r8d,%ecx
  7fadb0:	movzwl (%r12),%edx
  7fadb5:	mov    %rcx,(%rax,%rdx,8)
  7fadb9:	mov    0x28(%rsp),%rax
  7fadbe:	lea    0x4(%rax),%rcx
  7fadc2:	add    $0x6,%rax
  7fadc6:	mov    %rax,%r12
  7fadc9:	movzwl (%rcx),%eax
  7fadcc:	mov    %r12,0x28(%rsp)
  7fadd1:	mov    %eax,%r13d
  7fadd4:	jmp    *0x0(%rbp,%r13,8)
  7fadd9:	lea    -0x5a7db0(%rip),%rsi        # 253030 <MVM_running_threads_context@@Base+0x213008>
  7fade0:	lea    -0x5998d4(%rip),%rdx        # 261513 <MVM_running_threads_context@@Base+0x2214eb>
  7fade7:	xor    %eax,%eax
  7fade9:	mov    %r15,%rdi
  7fadec:	vzeroupper
  7fadef:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7fadf4:	mov    0x30(%rsp),%rax
  7fadf9:	movzwl 0x2(%r12),%ecx
  7fadff:	mov    (%rax,%rcx,8),%rsi
  7fae03:	mov    0x10(%rsi),%rcx
  7fae07:	mov    0x10(%rcx),%rcx
  7fae0b:	cmpl   $0x29,0x1c8(%rcx)
  7fae12:	jne    7fae3e <MVM_interp_run@@Base+0x111de>
  7fae14:	testb  $0x1,0xc(%rsi)
  7fae18:	jne    7fae3e <MVM_interp_run@@Base+0x111de>
  7fae1a:	movzwl 0x4(%r12),%ecx
  7fae20:	mov    (%rax,%rcx,8),%rdx
  7fae24:	movzwl 0x6(%r12),%ecx
  7fae2a:	mov    (%rax,%rcx,8),%rcx
  7fae2e:	mov    %r15,%rdi
  7fae31:	vzeroupper
  7fae34:	call   9d08a0 <MVM_decoder_take_bytes@plt>
  7fae39:	jmp    7f871f <MVM_interp_run@@Base+0xeabf>
  7fae3e:	lea    -0x5a7e15(%rip),%rsi        # 253030 <MVM_running_threads_context@@Base+0x213008>
  7fae45:	lea    -0x5b0a4a(%rip),%rdx        # 24a402 <MVM_running_threads_context@@Base+0x20a3da>
  7fae4c:	xor    %eax,%eax
  7fae4e:	mov    %r15,%rdi
  7fae51:	vzeroupper
  7fae54:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7fae59:	mov    0x30(%rsp),%rax
  7fae5e:	movzwl 0x2(%r12),%ecx
  7fae64:	mov    (%rax,%rcx,8),%rcx
  7fae68:	mov    0x10(%rcx),%rdx
  7fae6c:	mov    0x10(%rdx),%rdx
  7fae70:	cmpl   $0x29,0x1c8(%rdx)
  7fae77:	jne    7faf01 <MVM_interp_run@@Base+0x112a1>
  7fae7d:	testb  $0x1,0xc(%rcx)
  7fae81:	jne    7faf01 <MVM_interp_run@@Base+0x112a1>
  7fae83:	mov    0x20(%rcx),%rcx
  7fae87:	test   %rcx,%rcx
  7fae8a:	je     7faf1c <MVM_interp_run@@Base+0x112bc>
  7fae90:	cmpq   $0x0,(%rcx)
  7fae94:	jne    7fae9d <MVM_interp_run@@Base+0x1123d>
  7fae96:	cmpq   $0x0,0x10(%rcx)
  7fae9b:	je     7faec8 <MVM_interp_run@@Base+0x11268>
  7fae9d:	xor    %ecx,%ecx
  7fae9f:	movzwl (%r12),%edx
  7faea4:	mov    %rcx,(%rax,%rdx,8)
  7faea8:	mov    0x28(%rsp),%rax
  7faead:	lea    0x4(%rax),%rcx
  7faeb1:	add    $0x6,%rax
  7faeb5:	mov    %rax,%r12
  7faeb8:	movzwl (%rcx),%eax
  7faebb:	mov    %r12,0x28(%rsp)
  7faec0:	mov    %eax,%r13d
  7faec3:	jmp    *0x0(%rbp,%r13,8)
  7faec8:	mov    0x58(%rcx),%edx
  7faecb:	xor    %esi,%esi
  7faecd:	cmp    0x54(%rcx),%edx
  7faed0:	sete   %cl
  7faed3:	mov    %cl,%sil
  7faed6:	mov    %esi,%ecx
  7faed8:	movzwl (%r12),%edx
  7faedd:	mov    %rcx,(%rax,%rdx,8)
  7faee1:	mov    0x28(%rsp),%rax
  7faee6:	lea    0x4(%rax),%rcx
  7faeea:	add    $0x6,%rax
  7faeee:	mov    %rax,%r12
  7faef1:	movzwl (%rcx),%eax
  7faef4:	mov    %r12,0x28(%rsp)
  7faef9:	mov    %eax,%r13d
  7faefc:	jmp    *0x0(%rbp,%r13,8)
  7faf01:	lea    -0x5a7ed8(%rip),%rsi        # 253030 <MVM_running_threads_context@@Base+0x213008>
  7faf08:	lea    -0x5bb1db(%rip),%rdx        # 23fd34 <MVM_running_threads_context@@Base+0x1ffd0c>
  7faf0f:	xor    %eax,%eax
  7faf11:	mov    %r15,%rdi
  7faf14:	vzeroupper
  7faf17:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7faf1c:	lea    -0x59698b(%rip),%rsi        # 264598 <MVM_running_threads_context@@Base+0x224570>
  7faf23:	xor    %eax,%eax
  7faf25:	mov    %r15,%rdi
  7faf28:	vzeroupper
  7faf2b:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7faf30:	mov    0x30(%rsp),%rax
  7faf35:	movzwl 0x2(%r12),%ecx
  7faf3b:	mov    (%rax,%rcx,8),%rsi
  7faf3f:	test   %rsi,%rsi
  7faf42:	je     7fafd2 <MVM_interp_run@@Base+0x11372>
  7faf48:	testb  $0x1,0xc(%rsi)
  7faf4c:	jne    7fafbf <MVM_interp_run@@Base+0x1135f>
  7faf4e:	cmpw   $0x3,0x20(%rsi)
  7faf53:	jne    7faf96 <MVM_interp_run@@Base+0x11336>
  7faf55:	mov    %r15,%rdi
  7faf58:	vzeroupper
  7faf5b:	call   91d420 <MVM_string_index@@Base+0x12e0>
  7faf60:	mov    %rax,%rsi
  7faf63:	mov    0x30(%rsp),%rax
  7faf68:	mov    0x28(%rsp),%r12
  7faf6d:	movzwl (%r12),%ecx
  7faf72:	mov    %rsi,(%rax,%rcx,8)
  7faf76:	mov    0x28(%rsp),%rax
  7faf7b:	lea    0x4(%rax),%rcx
  7faf7f:	add    $0x6,%rax
  7faf83:	mov    %rax,%r12
  7faf86:	movzwl (%rcx),%eax
  7faf89:	mov    %r12,0x28(%rsp)
  7faf8e:	mov    %eax,%r13d
  7faf91:	jmp    *0x0(%rbp,%r13,8)
  7faf96:	movzwl (%r12),%ecx
  7faf9b:	mov    %rsi,(%rax,%rcx,8)
  7faf9f:	mov    0x28(%rsp),%rax
  7fafa4:	lea    0x4(%rax),%rcx
  7fafa8:	add    $0x6,%rax
  7fafac:	mov    %rax,%r12
  7fafaf:	movzwl (%rcx),%eax
  7fafb2:	mov    %r12,0x28(%rsp)
  7fafb7:	mov    %eax,%r13d
  7fafba:	jmp    *0x0(%rbp,%r13,8)
  7fafbf:	lea    -0x5af6f8(%rip),%rsi        # 24b8ce <MVM_running_threads_context@@Base+0x20b8a6>
  7fafc6:	lea    -0x5979e6(%rip),%rdx        # 2635e7 <MVM_running_threads_context@@Base+0x2235bf>
  7fafcd:	jmp    7f8807 <MVM_interp_run@@Base+0xeba7>
  7fafd2:	lea    -0x5af70b(%rip),%rsi        # 24b8ce <MVM_running_threads_context@@Base+0x20b8a6>
  7fafd9:	lea    -0x5979f9(%rip),%rdx        # 2635e7 <MVM_running_threads_context@@Base+0x2235bf>
  7fafe0:	lea    -0x5a4e1b(%rip),%rcx        # 2561cc <MVM_running_threads_context@@Base+0x2161a4>
  7fafe7:	xor    %eax,%eax
  7fafe9:	mov    %r15,%rdi
  7fafec:	vzeroupper
  7fafef:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7faff4:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fb000:	mov    0x30(%rsp),%rax
  7fb005:	movzwl (%r12),%ecx
  7fb00a:	mov    (%rax,%rcx,8),%rdx
  7fb00e:	testb  $0x1,0xc(%rdx)
  7fb012:	jne    7fccfa <MVM_interp_run@@Base+0x1309a>
  7fb018:	mov    %r15,%rdi
  7fb01b:	mov    %rdx,%rsi
  7fb01e:	vzeroupper
  7fb021:	call   9d08b0 <MVM_frame_capture_inner@plt>
  7fb026:	mov    0x28(%rsp),%rax
  7fb02b:	lea    0x2(%rax),%rcx
  7fb02f:	add    $0x4,%rax
  7fb033:	mov    %rax,%r12
  7fb036:	movzwl (%rcx),%eax
  7fb039:	mov    %r12,0x28(%rsp)
  7fb03e:	mov    %eax,%r13d
  7fb041:	jmp    *0x0(%rbp,%r13,8)
  7fb046:	mov    0x30(%rsp),%rax
  7fb04b:	movzwl 0x2(%r12),%ecx
  7fb051:	mov    (%rax,%rcx,8),%rsi
  7fb055:	movzwl 0x4(%r12),%ecx
  7fb05b:	mov    (%rax,%rcx,8),%rdx
  7fb05f:	movzwl 0x6(%r12),%ecx
  7fb065:	mov    (%rax,%rcx,8),%rcx
  7fb069:	mov    %r15,%rdi
  7fb06c:	vzeroupper
  7fb06f:	call   9d08c0 <MVM_unicode_string_compare@plt>
  7fb074:	jmp    7f8288 <MVM_interp_run@@Base+0xe628>
  7fb079:	mov    0x30(%rsp),%rax
  7fb07e:	movzwl 0x2(%r12),%ecx
  7fb084:	mov    (%rax,%rcx,8),%rsi
  7fb088:	mov    %r15,%rdi
  7fb08b:	vzeroupper
  7fb08e:	call   9d08d0 <MVM_unicode_string_from_name@plt>
  7fb093:	jmp    7ea992 <MVM_interp_run@@Base+0xd32>
  7fb098:	mov    0x30(%rsp),%rax
  7fb09d:	movzwl 0x2(%r12),%ecx
  7fb0a3:	mov    (%rax,%rcx,8),%rsi
  7fb0a7:	movzwl 0x4(%r12),%ecx
  7fb0ad:	mov    (%rax,%rcx,8),%rdx
  7fb0b1:	movzwl 0x6(%r12),%ecx
  7fb0b7:	mov    (%rax,%rcx,8),%rcx
  7fb0bb:	mov    %r15,%rdi
  7fb0be:	xor    %r8d,%r8d
  7fb0c1:	mov    $0x1,%r9d
  7fb0c7:	vzeroupper
  7fb0ca:	call   922370 <MVM_string_index_ignore_case@@Base+0x10>
  7fb0cf:	jmp    7f871f <MVM_interp_run@@Base+0xeabf>
  7fb0d4:	mov    0x30(%rsp),%rax
  7fb0d9:	movzwl 0x2(%r12),%ecx
  7fb0df:	mov    (%rax,%rcx,8),%rsi
  7fb0e3:	mov    %r15,%rdi
  7fb0e6:	vzeroupper
  7fb0e9:	call   9d08e0 <MVM_io_getport@plt>
  7fb0ee:	jmp    7ea992 <MVM_interp_run@@Base+0xd32>
  7fb0f3:	lea    0xa0(%rsp),%rdi
  7fb0fb:	lea    0x2e0(%rsp),%rsi
  7fb103:	vzeroupper
  7fb106:	call   9cea00 <uv_cpu_info@plt>
  7fb10b:	test   %eax,%eax
  7fb10d:	jne    7fb123 <MVM_interp_run@@Base+0x114c3>
  7fb10f:	mov    0xa0(%rsp),%rdi
  7fb117:	mov    0x2e0(%rsp),%esi
  7fb11e:	call   9cd520 <uv_free_cpu_info@plt>
  7fb123:	movslq 0x2e0(%rsp),%rax
  7fb12b:	jmp    7ec563 <MVM_interp_run@@Base+0x2903>
  7fb130:	mov    0x30(%rsp),%rax
  7fb135:	movzwl 0x2(%r12),%ecx
  7fb13b:	mov    (%rax,%rcx,8),%rsi
  7fb13f:	movzwl 0x4(%r12),%ecx
  7fb145:	mov    (%rax,%rcx,8),%rdx
  7fb149:	movzwl 0x6(%r12),%ecx
  7fb14f:	mov    (%rax,%rcx,8),%rcx
  7fb153:	mov    %r15,%rdi
  7fb156:	mov    $0x1,%r8d
  7fb15c:	mov    $0x1,%r9d
  7fb162:	jmp    7f8717 <MVM_interp_run@@Base+0xeab7>
  7fb167:	mov    0x30(%rsp),%rax
  7fb16c:	movzwl 0x2(%r12),%ecx
  7fb172:	mov    (%rax,%rcx,8),%rsi
  7fb176:	movzwl 0x4(%r12),%ecx
  7fb17c:	mov    (%rax,%rcx,8),%rdx
  7fb180:	movzwl 0x6(%r12),%ecx
  7fb186:	mov    (%rax,%rcx,8),%rcx
  7fb18a:	mov    %r15,%rdi
  7fb18d:	mov    $0x1,%r8d
  7fb193:	jmp    7fb0c1 <MVM_interp_run@@Base+0x11461>
  7fb198:	mov    0x30(%rsp),%rax
  7fb19d:	movzwl 0x2(%r12),%ecx
  7fb1a3:	mov    (%rax,%rcx,8),%rsi
  7fb1a7:	mov    0x10(%rsi),%rcx
  7fb1ab:	mov    0x10(%rcx),%rcx
  7fb1af:	cmpl   $0x29,0x1c8(%rcx)
  7fb1b6:	jne    7fb1dd <MVM_interp_run@@Base+0x1157d>
  7fb1b8:	testb  $0x1,0xc(%rsi)
  7fb1bc:	jne    7fb1dd <MVM_interp_run@@Base+0x1157d>
  7fb1be:	movzwl 0x4(%r12),%ecx
  7fb1c4:	mov    (%rax,%rcx,8),%rdx
  7fb1c8:	mov    $0x1,%ecx
  7fb1cd:	mov    %r15,%rdi
  7fb1d0:	vzeroupper
  7fb1d3:	call   9d0860 <MVM_decoder_take_chars@plt>
  7fb1d8:	jmp    7fa0e1 <MVM_interp_run@@Base+0x10481>
  7fb1dd:	lea    -0x5a81b4(%rip),%rsi        # 253030 <MVM_running_threads_context@@Base+0x213008>
  7fb1e4:	lea    -0x59e319(%rip),%rdx        # 25ced2 <MVM_running_threads_context@@Base+0x21ceaa>
  7fb1eb:	xor    %eax,%eax
  7fb1ed:	mov    %r15,%rdi
  7fb1f0:	vzeroupper
  7fb1f3:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7fb1f8:	mov    0x30(%rsp),%rax
  7fb1fd:	movzwl 0x2(%r12),%ecx
  7fb203:	mov    (%rax,%rcx,8),%rsi
  7fb207:	movzwl 0x4(%r12),%ecx
  7fb20d:	mov    (%rax,%rcx,8),%rdx
  7fb211:	movzwl 0x6(%r12),%ecx
  7fb217:	mov    (%rax,%rcx,8),%rcx
  7fb21b:	mov    %r15,%rdi
  7fb21e:	mov    $0x1,%r8d
  7fb224:	xor    %r9d,%r9d
  7fb227:	vzeroupper
  7fb22a:	call   922370 <MVM_string_index_ignore_case@@Base+0x10>
  7fb22f:	jmp    7f871f <MVM_interp_run@@Base+0xeabf>
  7fb234:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fb240:	mov    0x30(%rsp),%rax
  7fb245:	movzwl (%r12),%edi
  7fb24a:	movzwl 0x2(%r12),%ecx
  7fb250:	mov    (%rax,%rcx,8),%rsi
  7fb254:	movzwl 0x4(%r12),%ecx
  7fb25a:	mov    (%rax,%rcx,8),%rdx
  7fb25e:	movzwl 0x6(%r12),%ecx
  7fb264:	mov    (%rax,%rcx,8),%rcx
  7fb268:	add    $0x8,%r12
  7fb26c:	mov    %r12,0x28(%rsp)
  7fb271:	mov    0x10(%rsi),%r8
  7fb275:	testb  $0x1,0xc(%rsi)
  7fb279:	jne    7fb2b6 <MVM_interp_run@@Base+0x11656>
  7fb27b:	mov    0x38(%r8),%r9
  7fb27f:	test   %r9,%r9
  7fb282:	je     7fb2f8 <MVM_interp_run@@Base+0x11698>
  7fb284:	mov    0x98(%r9),%r9
  7fb28b:	test   %r9,%r9
  7fb28e:	je     7fb2d7 <MVM_interp_run@@Base+0x11677>
  7fb290:	lea    (%rax,%rdi,8),%r8
  7fb294:	mov    %r15,%rdi
  7fb297:	vzeroupper
  7fb29a:	call   *%r9
  7fb29d:	mov    0x28(%rsp),%rax
  7fb2a2:	lea    0x2(%rax),%r12
  7fb2a6:	movzwl (%rax),%eax
  7fb2a9:	mov    %r12,0x28(%rsp)
  7fb2ae:	mov    %eax,%r13d
  7fb2b1:	jmp    *0x0(%rbp,%r13,8)
  7fb2b6:	mov    0x98(%r8),%rax
  7fb2bd:	test   %rax,%rax
  7fb2c0:	lea    -0x425b78(%rip),%rdx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7fb2c7:	cmovne %rax,%rdx
  7fb2cb:	lea    -0x5b4fd6(%rip),%rsi        # 2462fc <MVM_running_threads_context@@Base+0x2062d4>
  7fb2d2:	jmp    7ef2b8 <MVM_interp_run@@Base+0x5658>
  7fb2d7:	mov    0x98(%r8),%rax
  7fb2de:	test   %rax,%rax
  7fb2e1:	lea    -0x425b99(%rip),%rdx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7fb2e8:	cmovne %rax,%rdx
  7fb2ec:	lea    -0x5aa45e(%rip),%rsi        # 250e95 <MVM_running_threads_context@@Base+0x210e6d>
  7fb2f3:	jmp    7ef2b8 <MVM_interp_run@@Base+0x5658>
  7fb2f8:	mov    0x98(%r8),%rax
  7fb2ff:	test   %rax,%rax
  7fb302:	lea    -0x425bba(%rip),%rdx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7fb309:	cmovne %rax,%rdx
  7fb30d:	lea    -0x5af377(%rip),%rsi        # 24bf9d <MVM_running_threads_context@@Base+0x20bf75>
  7fb314:	jmp    7ef2b8 <MVM_interp_run@@Base+0x5658>
  7fb319:	mov    0x30(%rsp),%rax
  7fb31e:	movzwl 0x2(%r12),%ecx
  7fb324:	mov    (%rax,%rcx,8),%rsi
  7fb328:	movzwl 0x4(%r12),%ecx
  7fb32e:	mov    (%rax,%rcx,8),%r14
  7fb332:	movzwl 0x6(%r12),%ecx
  7fb338:	mov    (%rax,%rcx,8),%rbx
  7fb33c:	mov    %r15,%rdi
  7fb33f:	vzeroupper
  7fb342:	call   859480 <MVM_6model_container_cas_i@@Base+0x30>
  7fb347:	mov    %rax,%rcx
  7fb34a:	mov    %r14,%rax
  7fb34d:	lock cmpxchg %rbx,(%rcx)
  7fb352:	jmp    7f871f <MVM_interp_run@@Base+0xeabf>
  7fb357:	mov    0x30(%rsp),%rax
  7fb35c:	movzwl 0x2(%r12),%ecx
  7fb362:	mov    (%rax,%rcx,8),%rsi
  7fb366:	mov    %r15,%rdi
  7fb369:	vzeroupper
  7fb36c:	call   859480 <MVM_6model_container_cas_i@@Base+0x30>
  7fb371:	mov    $0x1,%ecx
  7fb376:	lock xadd %rcx,(%rax)
  7fb37b:	jmp    7f9bb9 <MVM_interp_run@@Base+0xff59>
  7fb380:	mov    0x30(%rsp),%rax
  7fb385:	movzwl 0x2(%r12),%ecx
  7fb38b:	mov    (%rax,%rcx,8),%rsi
  7fb38f:	mov    %r15,%rdi
  7fb392:	vzeroupper
  7fb395:	call   859480 <MVM_6model_container_cas_i@@Base+0x30>
  7fb39a:	mov    $0xffffffffffffffff,%rcx
  7fb3a1:	lock xadd %rcx,(%rax)
  7fb3a6:	jmp    7f9bb9 <MVM_interp_run@@Base+0xff59>
  7fb3ab:	nopl   0x0(%rax,%rax,1)
  7fb3b0:	mov    0x30(%rsp),%rax
  7fb3b5:	movzwl 0x2(%r12),%ecx
  7fb3bb:	mov    (%rax,%rcx,8),%rsi
  7fb3bf:	movzwl 0x4(%r12),%ecx
  7fb3c5:	mov    (%rax,%rcx,8),%rbx
  7fb3c9:	mov    %r15,%rdi
  7fb3cc:	vzeroupper
  7fb3cf:	call   859480 <MVM_6model_container_cas_i@@Base+0x30>
  7fb3d4:	lock xadd %rbx,(%rax)
  7fb3d9:	mov    0x30(%rsp),%rax
  7fb3de:	mov    0x28(%rsp),%rcx
  7fb3e3:	movzwl (%rcx),%ecx
  7fb3e6:	mov    %rbx,(%rax,%rcx,8)
  7fb3ea:	mov    0x28(%rsp),%rax
  7fb3ef:	lea    0x6(%rax),%rcx
  7fb3f3:	add    $0x8,%rax
  7fb3f7:	mov    %rax,%r12
  7fb3fa:	movzwl (%rcx),%eax
  7fb3fd:	mov    %r12,0x28(%rsp)
  7fb402:	mov    %eax,%r13d
  7fb405:	jmp    *0x0(%rbp,%r13,8)
  7fb40a:	mov    0x30(%rsp),%rax
  7fb40f:	movzwl 0x2(%r12),%ecx
  7fb415:	mov    (%rax,%rcx,8),%rsi
  7fb419:	mov    0x10(%rsi),%rax
  7fb41d:	testb  $0x1,0xc(%rsi)
  7fb421:	jne    7fb445 <MVM_interp_run@@Base+0x117e5>
  7fb423:	mov    0x38(%rax),%rcx
  7fb427:	test   %rcx,%rcx
  7fb42a:	je     7fb487 <MVM_interp_run@@Base+0x11827>
  7fb42c:	mov    0xa0(%rcx),%rcx
  7fb433:	test   %rcx,%rcx
  7fb436:	je     7fb466 <MVM_interp_run@@Base+0x11806>
  7fb438:	mov    %r15,%rdi
  7fb43b:	vzeroupper
  7fb43e:	call   *%rcx
  7fb440:	jmp    7ea992 <MVM_interp_run@@Base+0xd32>
  7fb445:	mov    0x98(%rax),%rax
  7fb44c:	test   %rax,%rax
  7fb44f:	lea    -0x425d07(%rip),%rdx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7fb456:	cmovne %rax,%rdx
  7fb45a:	lea    -0x5b512c(%rip),%rsi        # 246335 <MVM_running_threads_context@@Base+0x20630d>
  7fb461:	jmp    7ef2b8 <MVM_interp_run@@Base+0x5658>
  7fb466:	mov    0x98(%rax),%rax
  7fb46d:	test   %rax,%rax
  7fb470:	lea    -0x425d28(%rip),%rdx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7fb477:	cmovne %rax,%rdx
  7fb47b:	lea    -0x595e31(%rip),%rsi        # 265651 <MVM_running_threads_context@@Base+0x225629>
  7fb482:	jmp    7ef2b8 <MVM_interp_run@@Base+0x5658>
  7fb487:	mov    0x98(%rax),%rax
  7fb48e:	test   %rax,%rax
  7fb491:	lea    -0x425d49(%rip),%rdx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7fb498:	cmovne %rax,%rdx
  7fb49c:	lea    -0x5af47d(%rip),%rsi        # 24c026 <MVM_running_threads_context@@Base+0x20bffe>
  7fb4a3:	jmp    7ef2b8 <MVM_interp_run@@Base+0x5658>
  7fb4a8:	mov    0x30(%rsp),%rax
  7fb4ad:	movzwl 0x2(%r12),%ecx
  7fb4b3:	mov    (%rax,%rcx,8),%rsi
  7fb4b7:	mov    %r15,%rdi
  7fb4ba:	vzeroupper
  7fb4bd:	call   859480 <MVM_6model_container_cas_i@@Base+0x30>
  7fb4c2:	mov    (%rax),%rax
  7fb4c5:	jmp    7ea992 <MVM_interp_run@@Base+0xd32>
  7fb4ca:	nopw   0x0(%rax,%rax,1)
  7fb4d0:	mov    0x30(%rsp),%rax
  7fb4d5:	movzwl (%r12),%ecx
  7fb4da:	mov    (%rax,%rcx,8),%rsi
  7fb4de:	movzwl 0x2(%r12),%ecx
  7fb4e4:	mov    (%rax,%rcx,8),%rdx
  7fb4e8:	add    $0x4,%r12
  7fb4ec:	mov    %r12,0x28(%rsp)
  7fb4f1:	mov    0x10(%rsi),%rax
  7fb4f5:	testb  $0x1,0xc(%rsi)
  7fb4f9:	jne    7fb573 <MVM_interp_run@@Base+0x11913>
  7fb4fb:	mov    0x38(%rax),%rcx
  7fb4ff:	test   %rcx,%rcx
  7fb502:	je     7fb552 <MVM_interp_run@@Base+0x118f2>
  7fb504:	mov    0xa8(%rcx),%rcx
  7fb50b:	test   %rcx,%rcx
  7fb50e:	je     7fb531 <MVM_interp_run@@Base+0x118d1>
  7fb510:	mov    %r15,%rdi
  7fb513:	vzeroupper
  7fb516:	call   *%rcx
  7fb518:	mov    0x28(%rsp),%rax
  7fb51d:	lea    0x2(%rax),%r12
  7fb521:	movzwl (%rax),%eax
  7fb524:	mov    %r12,0x28(%rsp)
  7fb529:	mov    %eax,%r13d
  7fb52c:	jmp    *0x0(%rbp,%r13,8)
  7fb531:	mov    0x98(%rax),%rax
  7fb538:	test   %rax,%rax
  7fb53b:	lea    -0x425df3(%rip),%rdx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7fb542:	cmovne %rax,%rdx
  7fb546:	lea    -0x59c041(%rip),%rsi        # 25f50c <MVM_running_threads_context@@Base+0x21f4e4>
  7fb54d:	jmp    7ef2b8 <MVM_interp_run@@Base+0x5658>
  7fb552:	mov    0x98(%rax),%rax
  7fb559:	test   %rax,%rax
  7fb55c:	lea    -0x425e14(%rip),%rdx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7fb563:	cmovne %rax,%rdx
  7fb567:	lea    -0x5af588(%rip),%rsi        # 24bfe6 <MVM_running_threads_context@@Base+0x20bfbe>
  7fb56e:	jmp    7ef2b8 <MVM_interp_run@@Base+0x5658>
  7fb573:	mov    0x98(%rax),%rax
  7fb57a:	test   %rax,%rax
  7fb57d:	lea    -0x425e35(%rip),%rdx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7fb584:	cmovne %rax,%rdx
  7fb588:	lea    -0x5b52c1(%rip),%rsi        # 2462ce <MVM_running_threads_context@@Base+0x2062a6>
  7fb58f:	jmp    7ef2b8 <MVM_interp_run@@Base+0x5658>
  7fb594:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fb5a0:	mov    0x30(%rsp),%rax
  7fb5a5:	movzwl (%r12),%ecx
  7fb5aa:	mov    (%rax,%rcx,8),%rsi
  7fb5ae:	movzwl 0x2(%r12),%ecx
  7fb5b4:	mov    (%rax,%rcx,8),%rbx
  7fb5b8:	mov    %r15,%rdi
  7fb5bb:	vzeroupper
  7fb5be:	call   859480 <MVM_6model_container_cas_i@@Base+0x30>
  7fb5c3:	xchg   %rbx,(%rax)
  7fb5c6:	mov    0x28(%rsp),%rax
  7fb5cb:	lea    0x4(%rax),%rcx
  7fb5cf:	add    $0x6,%rax
  7fb5d3:	mov    %rax,%r12
  7fb5d6:	movzwl (%rcx),%eax
  7fb5d9:	mov    %r12,0x28(%rsp)
  7fb5de:	mov    %eax,%r13d
  7fb5e1:	jmp    *0x0(%rbp,%r13,8)
  7fb5e6:	cs nopw 0x0(%rax,%rax,1)
  7fb5f0:	lock orl $0x0,-0x40(%rsp)
  7fb5f6:	mov    0x28(%rsp),%rax
  7fb5fb:	lea    0x2(%rax),%r12
  7fb5ff:	movzwl (%rax),%eax
  7fb602:	mov    %r12,0x28(%rsp)
  7fb607:	mov    %eax,%r13d
  7fb60a:	jmp    *0x0(%rbp,%r13,8)
  7fb60f:	nop
  7fb610:	mov    0x10(%r15),%rax
  7fb614:	cmpl   $0x0,0xb28(%rax)
  7fb61b:	je     7fb637 <MVM_interp_run@@Base+0x119d7>
  7fb61d:	mov    0x30(%rsp),%rcx
  7fb622:	movzwl (%r12),%edx
  7fb627:	mov    (%rcx,%rdx,8),%ecx
  7fb62a:	cmp    $0x1,%ecx
  7fb62d:	ja     7fb637 <MVM_interp_run@@Base+0x119d7>
  7fb62f:	inc    %ecx
  7fb631:	mov    %ecx,0xb28(%rax)
  7fb637:	lea    0x2(%r12),%rax
  7fb63c:	add    $0x4,%r12
  7fb640:	movzwl (%rax),%eax
  7fb643:	mov    %r12,0x28(%rsp)
  7fb648:	mov    %eax,%r13d
  7fb64b:	jmp    *0x0(%rbp,%r13,8)
  7fb650:	lea    -0x5a6377(%rip),%rsi        # 2552e0 <MVM_running_threads_context@@Base+0x2152b8>
  7fb657:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7fb65c:	mov    0x30(%rsp),%rax
  7fb661:	movzwl 0x4(%r12),%ecx
  7fb667:	mov    (%rax,%rcx,8),%rsi
  7fb66b:	movzwl 0x2(%r12),%ecx
  7fb671:	mov    (%rax,%rcx,8),%rdx
  7fb675:	mov    %r15,%rdi
  7fb678:	vzeroupper
  7fb67b:	call   9d08f0 <MVM_bigint_from_bigint@plt>
  7fb680:	jmp    7fe855 <MVM_interp_run@@Base+0x14bf5>
  7fb685:	mov    0x30(%rsp),%rax
  7fb68a:	movzwl 0x2(%r12),%ecx
  7fb690:	mov    (%rax,%rcx,8),%rsi
  7fb694:	movzwl 0x4(%r12),%ecx
  7fb69a:	mov    (%rax,%rcx,8),%rdx
  7fb69e:	movzwl 0x6(%r12),%ecx
  7fb6a4:	mov    (%rax,%rcx,8),%rcx
  7fb6a8:	movzwl 0x8(%r12),%edi
  7fb6ae:	mov    (%rax,%rdi,8),%r9
  7fb6b2:	xor    %eax,%eax
  7fb6b4:	mov    %eax,%r8d
  7fb6b7:	mov    %r15,%rdi
  7fb6ba:	vzeroupper
  7fb6bd:	call   9d0900 <MVM_string_encode_to_buf_config@plt>
  7fb6c2:	jmp    7f8c85 <MVM_interp_run@@Base+0xf025>
  7fb6c7:	mov    0x30(%rsp),%rax
  7fb6cc:	movzwl 0x2(%r12),%ecx
  7fb6d2:	mov    (%rax,%rcx,8),%rsi
  7fb6d6:	movzwl 0x4(%r12),%ecx
  7fb6dc:	mov    (%rax,%rcx,8),%rdx
  7fb6e0:	movzwl 0x6(%r12),%ecx
  7fb6e6:	mov    (%rax,%rcx,8),%r8
  7fb6ea:	xor    %eax,%eax
  7fb6ec:	mov    %eax,%ecx
  7fb6ee:	mov    %r15,%rdi
  7fb6f1:	vzeroupper
  7fb6f4:	call   9d0910 <MVM_string_decode_from_buf_config@plt>
  7fb6f9:	jmp    7fc229 <MVM_interp_run@@Base+0x125c9>
  7fb6fe:	mov    0x30(%rsp),%rax
  7fb703:	movzwl 0x2(%r12),%ecx
  7fb709:	mov    (%rax,%rcx,8),%rsi
  7fb70d:	movzwl 0x4(%r12),%ecx
  7fb713:	mov    (%rax,%rcx,8),%rdx
  7fb717:	movzwl 0x6(%r12),%ecx
  7fb71d:	mov    (%rax,%rcx,8),%rcx
  7fb721:	movzwl 0x8(%r12),%edi
  7fb727:	mov    (%rax,%rdi,8),%r8
  7fb72b:	mov    %r15,%rdi
  7fb72e:	vzeroupper
  7fb731:	call   9d0910 <MVM_string_decode_from_buf_config@plt>
  7fb736:	jmp    7f8c85 <MVM_interp_run@@Base+0xf025>
  7fb73b:	vzeroupper
  7fb73e:	call   9cda60 <uv_os_getppid@plt>
  7fb743:	cltq
  7fb745:	jmp    7ec563 <MVM_interp_run@@Base+0x2903>
  7fb74a:	mov    %r15,%rdi
  7fb74d:	vzeroupper
  7fb750:	call   9d0920 <MVM_io_get_signals@plt>
  7fb755:	jmp    7ec563 <MVM_interp_run@@Base+0x2903>
  7fb75a:	nopw   0x0(%rax,%rax,1)
  7fb760:	mov    0x30(%rsp),%rax
  7fb765:	movzwl 0x2(%r12),%ecx
  7fb76b:	mov    (%rax,%rcx,8),%rax
  7fb76f:	mov    0x10(%rax),%rsi
  7fb773:	mov    0x10(%rsi),%rax
  7fb777:	mov    %r15,%rdi
  7fb77a:	vzeroupper
  7fb77d:	call   *0x8(%rax)
  7fb780:	mov    %rax,0xa0(%rsp)
  7fb788:	mov    0x10(%rax),%rcx
  7fb78c:	mov    0x10(%rcx),%rdx
  7fb790:	mov    0x10(%rdx),%rdx
  7fb794:	test   %rdx,%rdx
  7fb797:	je     7fb7e0 <MVM_interp_run@@Base+0x11b80>
  7fb799:	mov    0x60(%r15),%esi
  7fb79d:	cmp    $0xf,%rsi
  7fb7a1:	ja     7fb853 <MVM_interp_run@@Base+0x11bf3>
  7fb7a7:	mov    0x70(%r15),%r8
  7fb7ab:	lea    0xa0(%rsp),%r9
  7fb7b3:	mov    %r9,(%r8,%rsi,8)
  7fb7b7:	inc    %esi
  7fb7b9:	mov    %esi,0x60(%r15)
  7fb7bd:	mov    %rdx,%rdi
  7fb7c0:	mov    %rcx,%rsi
  7fb7c3:	mov    %rax,%rdx
  7fb7c6:	mov    %rdi,%rax
  7fb7c9:	lea    0x18(%rdx),%rcx
  7fb7cd:	mov    %r15,%rdi
  7fb7d0:	call   *%rax
  7fb7d2:	decl   0x60(%r15)
  7fb7d6:	mov    0xa0(%rsp),%r8
  7fb7de:	jmp    7fb7e3 <MVM_interp_run@@Base+0x11b83>
  7fb7e0:	mov    %rax,%r8
  7fb7e3:	mov    0x30(%rsp),%rax
  7fb7e8:	mov    0x28(%rsp),%rcx
  7fb7ed:	movzwl 0x2(%rcx),%edx
  7fb7f1:	mov    (%rax,%rdx,8),%rdx
  7fb7f5:	movzwl (%rcx),%ecx
  7fb7f8:	mov    %r8,(%rax,%rcx,8)
  7fb7fc:	mov    0x10(%rdx),%rsi
  7fb800:	mov    0x10(%rsi),%rax
  7fb804:	lea    0x18(%rdx),%rcx
  7fb808:	mov    0x30(%rsp),%rdi
  7fb80d:	mov    0x28(%rsp),%r10
  7fb812:	movzwl 0x4(%r10),%r9d
  7fb817:	mov    (%rdi,%r9,8),%r9
  7fb81b:	movzwl 0x6(%r10),%r10d
  7fb820:	mov    (%rdi,%r10,8),%rdi
  7fb824:	mov    %rsp,%r10
  7fb827:	mov    %rdi,(%r10)
  7fb82a:	mov    %r15,%rdi
  7fb82d:	call   *0xc8(%rax)
  7fb833:	mov    0x28(%rsp),%rax
  7fb838:	lea    0x8(%rax),%rcx
  7fb83c:	add    $0xa,%rax
  7fb840:	mov    %rax,%r12
  7fb843:	movzwl (%rcx),%eax
  7fb846:	mov    %r12,0x28(%rsp)
  7fb84b:	mov    %eax,%r13d
  7fb84e:	jmp    *0x0(%rbp,%r13,8)
  7fb853:	lea    0xa0(%rsp),%rsi
  7fb85b:	mov    %r15,%rdi
  7fb85e:	call   7aaf20 <MVMP6str_get_str@@Base+0x970>
  7fb863:	mov    0xa0(%rsp),%rdx
  7fb86b:	mov    0x10(%rdx),%rsi
  7fb86f:	mov    0x10(%rsi),%rax
  7fb873:	mov    0x10(%rax),%rdi
  7fb877:	jmp    7fb7c6 <MVM_interp_run@@Base+0x11b66>
  7fb87c:	mov    0x30(%rsp),%rax
  7fb881:	movzwl (%r12),%ecx
  7fb886:	mov    (%rax,%rcx,8),%r13
  7fb88a:	testb  $0x1,0xc(%r13)
  7fb88f:	mov    0x10(%r13),%rsi
  7fb893:	jne    7fba5b <MVM_interp_run@@Base+0x11dfb>
  7fb899:	movzwl 0x6(%r12),%ecx
  7fb89f:	mov    (%rax,%rcx,8),%rbx
  7fb8a3:	movzwl 0x4(%r12),%ecx
  7fb8a9:	mov    (%rax,%rcx,8),%r8
  7fb8ad:	movzwl 0x2(%r12),%ecx
  7fb8b3:	mov    (%rax,%rcx,8),%rcx
  7fb8b7:	mov    0x10(%rsi),%rax
  7fb8bb:	lea    0x18(%r13),%rdx
  7fb8bf:	mov    %r15,%rdi
  7fb8c2:	mov    $0x8,%r9d
  7fb8c8:	vzeroupper
  7fb8cb:	call   *0x40(%rax)
  7fb8ce:	mov    %rbx,%rcx
  7fb8d1:	xchg   %rcx,(%rax)
  7fb8d4:	test   %rbx,%rbx
  7fb8d7:	je     7fb907 <MVM_interp_run@@Base+0x11ca7>
  7fb8d9:	movzbl 0xd(%r13),%eax
  7fb8de:	mov    %eax,%ecx
  7fb8e0:	and    $0x2,%cl
  7fb8e3:	je     7fb907 <MVM_interp_run@@Base+0x11ca7>
  7fb8e5:	movzbl 0xd(%rbx),%ecx
  7fb8e9:	test   $0x2,%cl
  7fb8ec:	jne    7fb907 <MVM_interp_run@@Base+0x11ca7>
  7fb8ee:	test   $0x4,%al
  7fb8f0:	jne    7fb901 <MVM_interp_run@@Base+0x11ca1>
  7fb8f2:	mov    %r15,%rdi
  7fb8f5:	mov    %r13,%rsi
  7fb8f8:	call   7aaca0 <MVMP6str_get_str@@Base+0x6f0>
  7fb8fd:	movzbl 0xd(%rbx),%ecx
  7fb901:	or     $0x20,%cl
  7fb904:	mov    %cl,0xd(%rbx)
  7fb907:	cmpl   $0x0,0x0(%r13)
  7fb90c:	je     7fb943 <MVM_interp_run@@Base+0x11ce3>
  7fb90e:	mov    0x10(%r13),%rax
  7fb912:	testb  $0x40,0x26(%rax)
  7fb916:	jne    7fb943 <MVM_interp_run@@Base+0x11ce3>
  7fb918:	mov    %r15,%rdi
  7fb91b:	mov    %r13,%rsi
  7fb91e:	call   9d1540 <MVM_sc_wb_hit_obj@plt>
  7fb923:	mov    0x28(%rsp),%rax
  7fb928:	lea    0x8(%rax),%rcx
  7fb92c:	add    $0xa,%rax
  7fb930:	mov    %rax,%r12
  7fb933:	movzwl (%rcx),%eax
  7fb936:	mov    %r12,0x28(%rsp)
  7fb93b:	mov    %eax,%r13d
  7fb93e:	jmp    *0x0(%rbp,%r13,8)
  7fb943:	mov    0x28(%rsp),%rax
  7fb948:	lea    0x8(%rax),%rcx
  7fb94c:	add    $0xa,%rax
  7fb950:	mov    %rax,%r12
  7fb953:	movzwl (%rcx),%eax
  7fb956:	mov    %r12,0x28(%rsp)
  7fb95b:	mov    %eax,%r13d
  7fb95e:	jmp    *0x0(%rbp,%r13,8)
  7fb963:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fb970:	mov    0x30(%rsp),%rax
  7fb975:	movzwl 0x2(%r12),%ecx
  7fb97b:	mov    (%rax,%rcx,8),%r13
  7fb97f:	testb  $0x1,0xc(%r13)
  7fb984:	mov    0x10(%r13),%rsi
  7fb988:	jne    7fba5b <MVM_interp_run@@Base+0x11dfb>
  7fb98e:	movzwl 0xa(%r12),%ecx
  7fb994:	mov    (%rax,%rcx,8),%rbx
  7fb998:	movzwl 0x8(%r12),%ecx
  7fb99e:	mov    (%rax,%rcx,8),%r14
  7fb9a2:	movzwl 0x6(%r12),%ecx
  7fb9a8:	mov    (%rax,%rcx,8),%r8
  7fb9ac:	movzwl 0x4(%r12),%ecx
  7fb9b2:	mov    (%rax,%rcx,8),%rcx
  7fb9b6:	mov    0x10(%rsi),%rax
  7fb9ba:	lea    0x18(%r13),%rdx
  7fb9be:	mov    %r15,%rdi
  7fb9c1:	mov    $0x8,%r9d
  7fb9c7:	vzeroupper
  7fb9ca:	call   *0x40(%rax)
  7fb9cd:	mov    %rax,%rcx
  7fb9d0:	mov    %r14,%rax
  7fb9d3:	lock cmpxchg %rbx,(%rcx)
  7fb9d8:	mov    %rax,%r12
  7fb9db:	test   %rbx,%rbx
  7fb9de:	je     7fba0e <MVM_interp_run@@Base+0x11dae>
  7fb9e0:	movzbl 0xd(%r13),%eax
  7fb9e5:	mov    %eax,%ecx
  7fb9e7:	and    $0x2,%cl
  7fb9ea:	je     7fba0e <MVM_interp_run@@Base+0x11dae>
  7fb9ec:	movzbl 0xd(%rbx),%ecx
  7fb9f0:	test   $0x2,%cl
  7fb9f3:	jne    7fba0e <MVM_interp_run@@Base+0x11dae>
  7fb9f5:	test   $0x4,%al
  7fb9f7:	jne    7fba08 <MVM_interp_run@@Base+0x11da8>
  7fb9f9:	mov    %r15,%rdi
  7fb9fc:	mov    %r13,%rsi
  7fb9ff:	call   7aaca0 <MVMP6str_get_str@@Base+0x6f0>
  7fba04:	movzbl 0xd(%rbx),%ecx
  7fba08:	or     $0x20,%cl
  7fba0b:	mov    %cl,0xd(%rbx)
  7fba0e:	cmpl   $0x0,0x0(%r13)
  7fba13:	je     7fba2a <MVM_interp_run@@Base+0x11dca>
  7fba15:	mov    0x10(%r13),%rax
  7fba19:	testb  $0x40,0x26(%rax)
  7fba1d:	jne    7fba2a <MVM_interp_run@@Base+0x11dca>
  7fba1f:	mov    %r15,%rdi
  7fba22:	mov    %r13,%rsi
  7fba25:	call   9d1540 <MVM_sc_wb_hit_obj@plt>
  7fba2a:	mov    0x30(%rsp),%rax
  7fba2f:	mov    0x28(%rsp),%rcx
  7fba34:	movzwl (%rcx),%ecx
  7fba37:	mov    %r12,(%rax,%rcx,8)
  7fba3b:	mov    0x28(%rsp),%rax
  7fba40:	lea    0xc(%rax),%rcx
  7fba44:	add    $0xe,%rax
  7fba48:	mov    %rax,%r12
  7fba4b:	movzwl (%rcx),%eax
  7fba4e:	mov    %r12,0x28(%rsp)
  7fba53:	mov    %eax,%r13d
  7fba56:	jmp    *0x0(%rbp,%r13,8)
  7fba5b:	mov    0x98(%rsi),%rax
  7fba62:	test   %rax,%rax
  7fba65:	lea    -0x42631d(%rip),%rdx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7fba6c:	cmovne %rax,%rdx
  7fba70:	lea    -0x4702ee(%rip),%rsi        # 38b789 <MVM_running_threads_context@@Base+0x34b761>
  7fba77:	xor    %eax,%eax
  7fba79:	mov    %r15,%rdi
  7fba7c:	vzeroupper
  7fba7f:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7fba84:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fba90:	mov    0x30(%rsp),%rax
  7fba95:	movzwl 0x2(%r12),%ecx
  7fba9b:	mov    (%rax,%rcx,8),%rdx
  7fba9f:	testb  $0x1,0xc(%rdx)
  7fbaa3:	jne    7fccfa <MVM_interp_run@@Base+0x1309a>
  7fbaa9:	mov    0x10(%rdx),%rsi
  7fbaad:	mov    0x10(%rsi),%r10
  7fbab1:	lea    0x18(%rdx),%rcx
  7fbab5:	movzwl 0x4(%r12),%edi
  7fbabb:	mov    (%rax,%rdi,8),%r8
  7fbabf:	movzwl (%r12),%edi
  7fbac4:	lea    (%rax,%rdi,8),%r9
  7fbac8:	mov    %rsp,%rax
  7fbacb:	movl   $0x14,(%rax)
  7fbad1:	mov    %r15,%rdi
  7fbad4:	vzeroupper
  7fbad7:	call   *0x120(%r10)
  7fbade:	mov    0x28(%rsp),%rax
  7fbae3:	lea    0x6(%rax),%rcx
  7fbae7:	add    $0x8,%rax
  7fbaeb:	mov    %rax,%r12
  7fbaee:	movzwl (%rcx),%eax
  7fbaf1:	mov    %r12,0x28(%rsp)
  7fbaf6:	mov    %eax,%r13d
  7fbaf9:	jmp    *0x0(%rbp,%r13,8)
  7fbafe:	mov    0x30(%rsp),%rax
  7fbb03:	movzwl 0x2(%r12),%ecx
  7fbb09:	mov    (%rax,%rcx,8),%rsi
  7fbb0d:	mov    %r15,%rdi
  7fbb10:	vzeroupper
  7fbb13:	call   9cfa70 <MVM_coerce_u_s@plt>
  7fbb18:	jmp    7ea992 <MVM_interp_run@@Base+0xd32>
  7fbb1d:	nopl   (%rax)
  7fbb20:	mov    0x10(%r15),%rax
  7fbb24:	mov    0x690(%rax),%rax
  7fbb2b:	mov    0x10(%rax),%rsi
  7fbb2f:	mov    0x10(%rsi),%rax
  7fbb33:	mov    %r15,%rdi
  7fbb36:	vzeroupper
  7fbb39:	call   *0x8(%rax)
  7fbb3c:	mov    %rax,0xa0(%rsp)
  7fbb44:	mov    0x10(%rax),%rcx
  7fbb48:	mov    0x10(%rcx),%rdx
  7fbb4c:	mov    0x10(%rdx),%rdx
  7fbb50:	test   %rdx,%rdx
  7fbb53:	je     7fbb9a <MVM_interp_run@@Base+0x11f3a>
  7fbb55:	mov    0x60(%r15),%esi
  7fbb59:	cmp    $0xf,%rsi
  7fbb5d:	ja     7fbe5b <MVM_interp_run@@Base+0x121fb>
  7fbb63:	mov    0x70(%r15),%r8
  7fbb67:	lea    0xa0(%rsp),%r9
  7fbb6f:	mov    %r9,(%r8,%rsi,8)
  7fbb73:	inc    %esi
  7fbb75:	mov    %esi,0x60(%r15)
  7fbb79:	mov    %rdx,%rdi
  7fbb7c:	mov    %rcx,%rsi
  7fbb7f:	mov    %rax,%rdx
  7fbb82:	mov    %rdi,%rax
  7fbb85:	lea    0x18(%rdx),%rcx
  7fbb89:	mov    %r15,%rdi
  7fbb8c:	call   *%rax
  7fbb8e:	decl   0x60(%r15)
  7fbb92:	mov    0xa0(%rsp),%rax
  7fbb9a:	mov    %rax,0x58(%rsp)
  7fbb9f:	mov    0x30(%rsp),%rcx
  7fbba4:	mov    0x28(%rsp),%rdx
  7fbba9:	movzwl (%rdx),%edx
  7fbbac:	mov    %rax,(%rcx,%rdx,8)
  7fbbb0:	mov    0x30(%rsp),%rax
  7fbbb5:	mov    0x28(%rsp),%rcx
  7fbbba:	movzwl 0x2(%rcx),%ecx
  7fbbbe:	mov    (%rax,%rcx,8),%rsi
  7fbbc2:	lea    0x5e0(%rsp),%rdx
  7fbbca:	mov    %r15,%rdi
  7fbbcd:	call   9cc950 <MVM_platform_decodelocaltime@plt>
  7fbbd2:	mov    0x60(%r15),%eax
  7fbbd6:	cmp    $0xf,%rax
  7fbbda:	ja     7fbe49 <MVM_interp_run@@Base+0x121e9>
  7fbbe0:	mov    0x70(%r15),%rdx
  7fbbe4:	lea    0x58(%rsp),%rsi
  7fbbe9:	mov    %rsi,(%rdx,%rax,8)
  7fbbed:	inc    %eax
  7fbbef:	mov    %eax,0x60(%r15)
  7fbbf3:	mov    0x58(%rsp),%rdx
  7fbbf8:	mov    0x10(%rdx),%rsi
  7fbbfc:	mov    0x10(%rsi),%rax
  7fbc00:	lea    0x18(%rdx),%rcx
  7fbc04:	mov    $0x9,%r8d
  7fbc0a:	mov    %r15,%rdi
  7fbc0d:	call   *0xa0(%rax)
  7fbc13:	mov    0x58(%rsp),%rdx
  7fbc18:	testb  $0x1,0xc(%rdx)
  7fbc1c:	jne    7fbe84 <MVM_interp_run@@Base+0x12224>
  7fbc22:	mov    0x5e0(%rsp),%r9
  7fbc2a:	mov    0x10(%rdx),%rsi
  7fbc2e:	mov    0x10(%rsi),%rax
  7fbc32:	lea    0x18(%rdx),%rcx
  7fbc36:	mov    %rsp,%rdi
  7fbc39:	movl   $0x4,(%rdi)
  7fbc3f:	xor    %edi,%edi
  7fbc41:	mov    %edi,%r8d
  7fbc44:	mov    %r15,%rdi
  7fbc47:	call   *0x98(%rax)
  7fbc4d:	mov    0x58(%rsp),%rdx
  7fbc52:	testb  $0x1,0xc(%rdx)
  7fbc56:	jne    7fbe84 <MVM_interp_run@@Base+0x12224>
  7fbc5c:	mov    0x5e8(%rsp),%r9
  7fbc64:	mov    0x10(%rdx),%rsi
  7fbc68:	mov    0x10(%rsi),%rax
  7fbc6c:	lea    0x18(%rdx),%rcx
  7fbc70:	mov    %rsp,%rdi
  7fbc73:	movl   $0x4,(%rdi)
  7fbc79:	mov    $0x1,%r8d
  7fbc7f:	mov    %r15,%rdi
  7fbc82:	call   *0x98(%rax)
  7fbc88:	mov    0x58(%rsp),%rdx
  7fbc8d:	testb  $0x1,0xc(%rdx)
  7fbc91:	jne    7fbe84 <MVM_interp_run@@Base+0x12224>
  7fbc97:	mov    0x5f0(%rsp),%r9
  7fbc9f:	mov    0x10(%rdx),%rsi
  7fbca3:	mov    0x10(%rsi),%rax
  7fbca7:	lea    0x18(%rdx),%rcx
  7fbcab:	mov    %rsp,%rdi
  7fbcae:	movl   $0x4,(%rdi)
  7fbcb4:	mov    $0x2,%r8d
  7fbcba:	mov    %r15,%rdi
  7fbcbd:	call   *0x98(%rax)
  7fbcc3:	mov    0x58(%rsp),%rdx
  7fbcc8:	testb  $0x1,0xc(%rdx)
  7fbccc:	jne    7fbe84 <MVM_interp_run@@Base+0x12224>
  7fbcd2:	mov    0x5f8(%rsp),%r9
  7fbcda:	mov    0x10(%rdx),%rsi
  7fbcde:	mov    0x10(%rsi),%rax
  7fbce2:	lea    0x18(%rdx),%rcx
  7fbce6:	mov    %rsp,%rdi
  7fbce9:	movl   $0x4,(%rdi)
  7fbcef:	mov    $0x3,%r8d
  7fbcf5:	mov    %r15,%rdi
  7fbcf8:	call   *0x98(%rax)
  7fbcfe:	mov    0x58(%rsp),%rdx
  7fbd03:	testb  $0x1,0xc(%rdx)
  7fbd07:	jne    7fbe84 <MVM_interp_run@@Base+0x12224>
  7fbd0d:	mov    0x600(%rsp),%r9
  7fbd15:	mov    0x10(%rdx),%rsi
  7fbd19:	mov    0x10(%rsi),%rax
  7fbd1d:	lea    0x18(%rdx),%rcx
  7fbd21:	mov    %rsp,%rdi
  7fbd24:	movl   $0x4,(%rdi)
  7fbd2a:	mov    $0x4,%r8d
  7fbd30:	mov    %r15,%rdi
  7fbd33:	call   *0x98(%rax)
  7fbd39:	mov    0x58(%rsp),%rdx
  7fbd3e:	testb  $0x1,0xc(%rdx)
  7fbd42:	jne    7fbe84 <MVM_interp_run@@Base+0x12224>
  7fbd48:	mov    0x608(%rsp),%r9
  7fbd50:	mov    0x10(%rdx),%rsi
  7fbd54:	mov    0x10(%rsi),%rax
  7fbd58:	lea    0x18(%rdx),%rcx
  7fbd5c:	mov    %rsp,%rdi
  7fbd5f:	movl   $0x4,(%rdi)
  7fbd65:	mov    $0x5,%r8d
  7fbd6b:	mov    %r15,%rdi
  7fbd6e:	call   *0x98(%rax)
  7fbd74:	mov    0x58(%rsp),%rdx
  7fbd79:	testb  $0x1,0xc(%rdx)
  7fbd7d:	jne    7fbe84 <MVM_interp_run@@Base+0x12224>
  7fbd83:	mov    0x610(%rsp),%r9
  7fbd8b:	mov    0x10(%rdx),%rsi
  7fbd8f:	mov    0x10(%rsi),%rax
  7fbd93:	lea    0x18(%rdx),%rcx
  7fbd97:	mov    %rsp,%rdi
  7fbd9a:	movl   $0x4,(%rdi)
  7fbda0:	mov    $0x6,%r8d
  7fbda6:	mov    %r15,%rdi
  7fbda9:	call   *0x98(%rax)
  7fbdaf:	mov    0x58(%rsp),%rdx
  7fbdb4:	testb  $0x1,0xc(%rdx)
  7fbdb8:	jne    7fbe84 <MVM_interp_run@@Base+0x12224>
  7fbdbe:	mov    0x618(%rsp),%r9
  7fbdc6:	mov    0x10(%rdx),%rsi
  7fbdca:	mov    0x10(%rsi),%rax
  7fbdce:	lea    0x18(%rdx),%rcx
  7fbdd2:	mov    %rsp,%rdi
  7fbdd5:	movl   $0x4,(%rdi)
  7fbddb:	mov    $0x7,%r8d
  7fbde1:	mov    %r15,%rdi
  7fbde4:	call   *0x98(%rax)
  7fbdea:	mov    0x58(%rsp),%rdx
  7fbdef:	testb  $0x1,0xc(%rdx)
  7fbdf3:	jne    7fbe84 <MVM_interp_run@@Base+0x12224>
  7fbdf9:	mov    0x620(%rsp),%r9
  7fbe01:	mov    0x10(%rdx),%rsi
  7fbe05:	mov    0x10(%rsi),%rax
  7fbe09:	lea    0x18(%rdx),%rcx
  7fbe0d:	mov    %rsp,%rdi
  7fbe10:	movl   $0x4,(%rdi)
  7fbe16:	mov    $0x8,%r8d
  7fbe1c:	mov    %r15,%rdi
  7fbe1f:	call   *0x98(%rax)
  7fbe25:	decl   0x60(%r15)
  7fbe29:	mov    0x28(%rsp),%rax
  7fbe2e:	lea    0x4(%rax),%rcx
  7fbe32:	add    $0x6,%rax
  7fbe36:	mov    %rax,%r12
  7fbe39:	movzwl (%rcx),%eax
  7fbe3c:	mov    %r12,0x28(%rsp)
  7fbe41:	mov    %eax,%r13d
  7fbe44:	jmp    *0x0(%rbp,%r13,8)
  7fbe49:	lea    0x58(%rsp),%rsi
  7fbe4e:	mov    %r15,%rdi
  7fbe51:	call   7aaf20 <MVMP6str_get_str@@Base+0x970>
  7fbe56:	jmp    7fbbf3 <MVM_interp_run@@Base+0x11f93>
  7fbe5b:	lea    0xa0(%rsp),%rsi
  7fbe63:	mov    %r15,%rdi
  7fbe66:	call   7aaf20 <MVMP6str_get_str@@Base+0x970>
  7fbe6b:	mov    0xa0(%rsp),%rdx
  7fbe73:	mov    0x10(%rdx),%rsi
  7fbe77:	mov    0x10(%rsi),%rax
  7fbe7b:	mov    0x10(%rax),%rdi
  7fbe7f:	jmp    7fbb82 <MVM_interp_run@@Base+0x11f22>
  7fbe84:	lea    -0x5a1a7c(%rip),%rsi        # 25a40f <MVM_running_threads_context@@Base+0x21a3e7>
  7fbe8b:	mov    %r15,%rdi
  7fbe8e:	call   9cfa50 <MVM_exception_throw_not_concrete@plt>
  7fbe93:	lea    -0x5982e5(%rip),%rsi        # 263bb5 <MVM_running_threads_context@@Base+0x223b8d>
  7fbe9a:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7fbe9f:	mov    0x30(%rsp),%rax
  7fbea4:	movzwl 0x2(%r12),%ecx
  7fbeaa:	xor    %edx,%edx
  7fbeac:	cmpq   $0x0,(%rax,%rcx,8)
  7fbeb1:	sete   %cl
  7fbeb4:	mov    0x38(%rsp),%rsi
  7fbeb9:	mov    0xc8(%rsi),%rsi
  7fbec0:	mov    %cl,%dl
  7fbec2:	mov    %edx,%ecx
  7fbec4:	mov    0xf8(%rsi,%rcx,8),%rcx
  7fbecc:	test   %rcx,%rcx
  7fbecf:	je     7fbefa <MVM_interp_run@@Base+0x1229a>
  7fbed1:	movzwl (%r12),%edx
  7fbed6:	mov    %rcx,(%rax,%rdx,8)
  7fbeda:	mov    0x28(%rsp),%rax
  7fbedf:	lea    0x4(%rax),%rcx
  7fbee3:	add    $0x6,%rax
  7fbee7:	mov    %rax,%r12
  7fbeea:	movzwl (%rcx),%eax
  7fbeed:	mov    %r12,0x28(%rsp)
  7fbef2:	mov    %eax,%r13d
  7fbef5:	jmp    *0x0(%rbp,%r13,8)
  7fbefa:	lea    -0x5b355c(%rip),%rsi        # 2489a5 <MVM_running_threads_context@@Base+0x20897d>
  7fbf01:	xor    %eax,%eax
  7fbf03:	mov    %r15,%rdi
  7fbf06:	vzeroupper
  7fbf09:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7fbf0e:	mov    0x30(%rsp),%rax
  7fbf13:	movzwl 0x4(%r12),%ecx
  7fbf19:	mov    (%rax,%rcx,8),%r14
  7fbf1d:	mov    %r15,%rdi
  7fbf20:	mov    %r14,%rsi
  7fbf23:	vzeroupper
  7fbf26:	call   9cfee0 <MVM_hll_get_config_for@plt>
  7fbf2b:	mov    0x30(%rsp),%rcx
  7fbf30:	mov    0x28(%rsp),%rdx
  7fbf35:	movzwl 0x2(%rdx),%esi
  7fbf39:	xor    %edi,%edi
  7fbf3b:	cmpq   $0x0,(%rcx,%rsi,8)
  7fbf40:	sete   %sil
  7fbf44:	mov    %sil,%dil
  7fbf47:	mov    %edi,%esi
  7fbf49:	mov    0xf8(%rax,%rsi,8),%rax
  7fbf51:	test   %rax,%rax
  7fbf54:	jne    7fbf91 <MVM_interp_run@@Base+0x12331>
  7fbf56:	mov    %r15,%rdi
  7fbf59:	mov    %r14,%rsi
  7fbf5c:	call   9cd280 <MVM_string_utf8_encode_C_string@plt>
  7fbf61:	mov    %rax,%rcx
  7fbf64:	mov    %rax,0x590(%rsp)
  7fbf6c:	movq   $0x0,0x598(%rsp)
  7fbf78:	lea    -0x5b3593(%rip),%rdx        # 2489ec <MVM_running_threads_context@@Base+0x2089c4>
  7fbf7f:	xor    %eax,%eax
  7fbf81:	lea    0x590(%rsp),%rsi
  7fbf89:	mov    %r15,%rdi
  7fbf8c:	call   9cd290 <MVM_exception_throw_adhoc_free@plt>
  7fbf91:	movzwl (%rdx),%edx
  7fbf94:	mov    %rax,(%rcx,%rdx,8)
  7fbf98:	mov    0x28(%rsp),%rax
  7fbf9d:	lea    0x6(%rax),%rcx
  7fbfa1:	add    $0x8,%rax
  7fbfa5:	mov    %rax,%r12
  7fbfa8:	movzwl (%rcx),%eax
  7fbfab:	mov    %r12,0x28(%rsp)
  7fbfb0:	mov    %eax,%r13d
  7fbfb3:	jmp    *0x0(%rbp,%r13,8)
  7fbfb8:	mov    %r15,%rdi
  7fbfbb:	vzeroupper
  7fbfbe:	call   9d0930 <MVM_proc_fork@plt>
  7fbfc3:	jmp    7ec563 <MVM_interp_run@@Base+0x2903>
  7fbfc8:	mov    0x30(%rsp),%rcx
  7fbfcd:	movzwl (%r12),%eax
  7fbfd2:	mov    (%rcx,%rax,8),%r13
  7fbfd6:	movzwl 0x2(%r12),%eax
  7fbfdc:	mov    (%rcx,%rax,8),%r9
  7fbfe0:	movzwl 0x4(%r12),%eax
  7fbfe6:	mov    (%rcx,%rax,8),%rax
  7fbfea:	mov    %rax,0x2d8(%rsp)
  7fbff2:	movzwl 0x6(%r12),%edx
  7fbff8:	mov    (%rcx,%rdx,8),%rdx
  7fbffc:	mov    %edx,%ecx
  7fbffe:	shr    $0x2,%ecx
  7fc001:	xor    %esi,%esi
  7fc003:	cmp    $0x20,%rdx
  7fc007:	mov    $0x1,%edi
  7fc00c:	shlx   %ecx,%edi,%ecx
  7fc011:	cmovae %esi,%ecx
  7fc014:	testb  $0x1,0xc(%r13)
  7fc019:	jne    7fc1a9 <MVM_interp_run@@Base+0x12549>
  7fc01f:	mov    %ecx,%edi
  7fc021:	mov    %edx,%ecx
  7fc023:	and    $0x3,%ecx
  7fc026:	mov    %ecx,%esi
  7fc028:	movzbl %dil,%ecx
  7fc02c:	cmp    $0x3,%rsi
  7fc030:	je     7fc0a1 <MVM_interp_run@@Base+0x12441>
  7fc032:	add    $0xf7,%dil
  7fc036:	cmp    $0xf7,%dil
  7fc03a:	jbe    7fc0a1 <MVM_interp_run@@Base+0x12441>
  7fc03c:	cmp    $0x2,%esi
  7fc03f:	jne    7fc06f <MVM_interp_run@@Base+0x1240f>
  7fc041:	xor    %edx,%edx
  7fc043:	tzcnt  %ecx,%edx
  7fc047:	lea    -0x41a906(%rip),%rsi        # 3e1748 <ltm_prime_tab@@Base+0x8d48>
  7fc04e:	movslq (%rsi,%rdx,4),%rdx
  7fc052:	add    %rsi,%rdx
  7fc055:	jmp    *%rdx
  7fc057:	rol    $0x8,%ax
  7fc05b:	movzwl %ax,%eax
  7fc05e:	jmp    7fc067 <MVM_interp_run@@Base+0x12407>
  7fc060:	bswap  %eax
  7fc062:	jmp    7fc067 <MVM_interp_run@@Base+0x12407>
  7fc064:	bswap  %rax
  7fc067:	mov    %rax,0x2d8(%rsp)
  7fc06f:	mov    0x10(%r13),%rsi
  7fc073:	mov    0x10(%rsi),%r10
  7fc077:	lea    0x18(%r13),%rax
  7fc07b:	mov    %rsp,%rdx
  7fc07e:	mov    %rcx,(%rdx)
  7fc081:	lea    0x2d8(%rsp),%r8
  7fc089:	mov    %r15,%rdi
  7fc08c:	mov    %r13,%rdx
  7fc08f:	mov    %rax,%rcx
  7fc092:	vzeroupper
  7fc095:	call   *0x110(%r10)
  7fc09c:	jmp    7fb907 <MVM_interp_run@@Base+0x11ca7>
  7fc0a1:	lea    -0x5b89fa(%rip),%rsi        # 2436ae <MVM_running_threads_context@@Base+0x203686>
  7fc0a8:	xor    %eax,%eax
  7fc0aa:	mov    %r15,%rdi
  7fc0ad:	vzeroupper
  7fc0b0:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7fc0b5:	mov    0x30(%rsp),%rax
  7fc0ba:	movzwl (%r12),%ecx
  7fc0bf:	mov    (%rax,%rcx,8),%r13
  7fc0c3:	testb  $0x1,0xc(%r13)
  7fc0c8:	jne    7fc1a9 <MVM_interp_run@@Base+0x12549>
  7fc0ce:	movzwl 0x2(%r12),%ecx
  7fc0d4:	mov    (%rax,%rcx,8),%r9
  7fc0d8:	movzwl 0x6(%r12),%ecx
  7fc0de:	mov    (%rax,%rcx,8),%rcx
  7fc0e2:	mov    %ecx,%edx
  7fc0e4:	shr    $0x2,%edx
  7fc0e7:	xor    %esi,%esi
  7fc0e9:	cmp    $0x20,%rcx
  7fc0ed:	mov    $0x1,%edi
  7fc0f2:	shlx   %edx,%edi,%edx
  7fc0f7:	cmovae %esi,%edx
  7fc0fa:	cmp    $0x4,%dl
  7fc0fd:	je     7fc14d <MVM_interp_run@@Base+0x124ed>
  7fc0ff:	movzbl %dl,%edx
  7fc102:	cmp    $0x8,%edx
  7fc105:	jne    7fc1d6 <MVM_interp_run@@Base+0x12576>
  7fc10b:	movzwl 0x4(%r12),%edx
  7fc111:	mov    (%rax,%rdx,8),%rax
  7fc115:	and    $0x3,%ecx
  7fc118:	mov    %rax,%rdx
  7fc11b:	bswap  %rdx
  7fc11e:	cmp    $0x2,%ecx
  7fc121:	cmovne %rax,%rdx
  7fc125:	mov    %rdx,0x3c8(%rsp)
  7fc12d:	mov    0x10(%r13),%rsi
  7fc131:	mov    0x10(%rsi),%rax
  7fc135:	lea    0x18(%r13),%rcx
  7fc139:	mov    %rsp,%rdx
  7fc13c:	movq   $0x8,(%rdx)
  7fc143:	lea    0x3c8(%rsp),%r8
  7fc14b:	jmp    7fc195 <MVM_interp_run@@Base+0x12535>
  7fc14d:	movzwl 0x4(%r12),%edx
  7fc153:	vmovsd (%rax,%rdx,8),%xmm0
  7fc158:	vcvtsd2ss %xmm0,%xmm0,%xmm0
  7fc15c:	vmovd  %xmm0,%eax
  7fc160:	and    $0x3,%ecx
  7fc163:	cmp    $0x2,%ecx
  7fc166:	mov    %eax,%ecx
  7fc168:	bswap  %ecx
  7fc16a:	cmovne %eax,%ecx
  7fc16d:	mov    %ecx,%eax
  7fc16f:	mov    %rax,0x3d0(%rsp)
  7fc177:	mov    0x10(%r13),%rsi
  7fc17b:	mov    0x10(%rsi),%rax
  7fc17f:	lea    0x18(%r13),%rcx
  7fc183:	mov    %rsp,%rdx
  7fc186:	movq   $0x4,(%rdx)
  7fc18d:	lea    0x3d0(%rsp),%r8
  7fc195:	mov    %r15,%rdi
  7fc198:	mov    %r13,%rdx
  7fc19b:	vzeroupper
  7fc19e:	call   *0x110(%rax)
  7fc1a4:	jmp    7fb907 <MVM_interp_run@@Base+0x11ca7>
  7fc1a9:	mov    0x10(%r13),%rax
  7fc1ad:	mov    0x98(%rax),%rax
  7fc1b4:	test   %rax,%rax
  7fc1b7:	lea    -0x426a6f(%rip),%rdx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7fc1be:	cmovne %rax,%rdx
  7fc1c2:	lea    -0x5b5e40(%rip),%rsi        # 246389 <MVM_running_threads_context@@Base+0x206361>
  7fc1c9:	xor    %eax,%eax
  7fc1cb:	mov    %r15,%rdi
  7fc1ce:	vzeroupper
  7fc1d1:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7fc1d6:	lea    -0x5b1ae2(%rip),%rsi        # 24a6fb <MVM_running_threads_context@@Base+0x20a6d3>
  7fc1dd:	xor    %eax,%eax
  7fc1df:	mov    %r15,%rdi
  7fc1e2:	vzeroupper
  7fc1e5:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7fc1ea:	mov    0x30(%rsp),%rax
  7fc1ef:	movzwl 0x2(%r12),%ecx
  7fc1f5:	mov    (%rax,%rcx,8),%rsi
  7fc1f9:	mov    0x10(%rsi),%rcx
  7fc1fd:	mov    0x10(%rcx),%rdx
  7fc201:	cmpl   $0x11,0x1c8(%rdx)
  7fc208:	jne    7fc25a <MVM_interp_run@@Base+0x125fa>
  7fc20a:	movzwl 0x6(%r12),%ecx
  7fc210:	mov    (%rax,%rcx,8),%rcx
  7fc214:	movzwl 0x4(%r12),%edx
  7fc21a:	mov    (%rax,%rdx,8),%rdx
  7fc21e:	mov    %r15,%rdi
  7fc221:	vzeroupper
  7fc224:	call   9cff70 <MVM_serialization_serialize@plt>
  7fc229:	mov    0x30(%rsp),%rcx
  7fc22e:	mov    0x28(%rsp),%rdx
  7fc233:	movzwl (%rdx),%edx
  7fc236:	mov    %rax,(%rcx,%rdx,8)
  7fc23a:	mov    0x28(%rsp),%rax
  7fc23f:	lea    0x8(%rax),%rcx
  7fc243:	add    $0xa,%rax
  7fc247:	mov    %rax,%r12
  7fc24a:	movzwl (%rcx),%eax
  7fc24d:	mov    %r12,0x28(%rsp)
  7fc252:	mov    %eax,%r13d
  7fc255:	jmp    *0x0(%rbp,%r13,8)
  7fc25a:	mov    0x1c0(%rdx),%rdx
  7fc261:	mov    0x98(%rcx),%rax
  7fc268:	test   %rax,%rax
  7fc26b:	lea    -0x426b23(%rip),%rcx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7fc272:	cmovne %rax,%rcx
  7fc276:	lea    -0x42e6c9(%rip),%rsi        # 3cdbb4 <MVM_running_threads_context@@Base+0x38db8c>
  7fc27d:	xor    %eax,%eax
  7fc27f:	mov    %r15,%rdi
  7fc282:	vzeroupper
  7fc285:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7fc28a:	nopw   0x0(%rax,%rax,1)
  7fc290:	mov    0x30(%rsp),%rax
  7fc295:	movzwl 0x2(%r12),%ecx
  7fc29b:	mov    (%rax,%rcx,8),%rdx
  7fc29f:	movzwl 0x6(%r12),%ecx
  7fc2a5:	mov    (%rax,%rcx,8),%rcx
  7fc2a9:	mov    %ecx,%esi
  7fc2ab:	shr    $0x2,%esi
  7fc2ae:	xor    %edi,%edi
  7fc2b0:	cmp    $0x20,%rcx
  7fc2b4:	mov    $0x1,%r8d
  7fc2ba:	shlx   %esi,%r8d,%esi
  7fc2bf:	cmovae %edi,%esi
  7fc2c2:	testb  $0x1,0xc(%rdx)
  7fc2c6:	jne    7fc527 <MVM_interp_run@@Base+0x128c7>
  7fc2cc:	and    $0x3,%ecx
  7fc2cf:	mov    %ecx,%r14d
  7fc2d2:	cmp    $0x3,%r14
  7fc2d6:	je     7fc3cf <MVM_interp_run@@Base+0x1276f>
  7fc2dc:	mov    %sil,%cl
  7fc2df:	add    $0xfffffff7,%ecx
  7fc2e2:	cmp    $0xf7,%cl
  7fc2e5:	jbe    7fc3cf <MVM_interp_run@@Base+0x1276f>
  7fc2eb:	mov    %esi,%ebx
  7fc2ed:	movzwl 0x4(%r12),%ecx
  7fc2f3:	mov    (%rax,%rcx,8),%r8
  7fc2f7:	mov    0x10(%rdx),%rsi
  7fc2fb:	mov    0x10(%rsi),%rax
  7fc2ff:	lea    0x18(%rdx),%rcx
  7fc303:	movzbl %bl,%ebp
  7fc306:	mov    %ebp,%r9d
  7fc309:	mov    %r15,%rdi
  7fc30c:	vzeroupper
  7fc30f:	call   *0x118(%rax)
  7fc315:	mov    %rax,%rcx
  7fc318:	cmp    $0x2,%r14d
  7fc31c:	jne    7fc350 <MVM_interp_run@@Base+0x126f0>
  7fc31e:	xor    %edx,%edx
  7fc320:	tzcnt  %ebp,%edx
  7fc324:	lea    -0x41abf3(%rip),%rsi        # 3e1738 <ltm_prime_tab@@Base+0x8d38>
  7fc32b:	movslq (%rsi,%rdx,4),%rdx
  7fc32f:	add    %rsi,%rdx
  7fc332:	jmp    *%rdx
  7fc334:	rol    $0x8,%ax
  7fc338:	movzwl %ax,%eax
  7fc33b:	mov    %eax,%ecx
  7fc33d:	jmp    7fc350 <MVM_interp_run@@Base+0x126f0>
  7fc33f:	bswap  %eax
  7fc341:	mov    %eax,%ecx
  7fc343:	jmp    7fc350 <MVM_interp_run@@Base+0x126f0>
  7fc345:	bswap  %rax
  7fc348:	mov    %rax,%rcx
  7fc34b:	nopl   0x0(%rax,%rax,1)
  7fc350:	mov    0x30(%rsp),%rax
  7fc355:	mov    0x28(%rsp),%rdx
  7fc35a:	movzwl (%rdx),%edx
  7fc35d:	mov    %rcx,(%rax,%rdx,8)
  7fc361:	cmp    $0x330,%r13d
  7fc368:	jne    7fc3a8 <MVM_interp_run@@Base+0x12748>
  7fc36a:	cmp    $0x1,%bl
  7fc36d:	je     7fc387 <MVM_interp_run@@Base+0x12727>
  7fc36f:	cmp    $0x4,%ebp
  7fc372:	je     7fc380 <MVM_interp_run@@Base+0x12720>
  7fc374:	cmp    $0x2,%ebp
  7fc377:	jne    7fc3a8 <MVM_interp_run@@Base+0x12748>
  7fc379:	mov    $0x30,%eax
  7fc37e:	jmp    7fc38c <MVM_interp_run@@Base+0x1272c>
  7fc380:	mov    $0x20,%eax
  7fc385:	jmp    7fc38c <MVM_interp_run@@Base+0x1272c>
  7fc387:	mov    $0x38,%eax
  7fc38c:	mov    0x30(%rsp),%rcx
  7fc391:	mov    0x28(%rsp),%rdx
  7fc396:	movzwl (%rdx),%edx
  7fc399:	shlx   %rax,(%rcx,%rdx,8),%rsi
  7fc39f:	sarx   %rax,%rsi,%rax
  7fc3a4:	mov    %rax,(%rcx,%rdx,8)
  7fc3a8:	mov    0x28(%rsp),%rax
  7fc3ad:	lea    0x8(%rax),%rcx
  7fc3b1:	add    $0xa,%rax
  7fc3b5:	mov    %rax,%r12
  7fc3b8:	lea    0x1d83d1(%rip),%rbp        # 9d4790 <MVM_zig_repr_ops@@Base+0xc48>
  7fc3bf:	movzwl (%rcx),%eax
  7fc3c2:	mov    %r12,0x28(%rsp)
  7fc3c7:	mov    %eax,%r13d
  7fc3ca:	jmp    *0x0(%rbp,%r13,8)
  7fc3cf:	cmp    $0x330,%r13d
  7fc3d6:	lea    -0x5b8cf9(%rip),%rax        # 2436e4 <MVM_running_threads_context@@Base+0x2036bc>
  7fc3dd:	lea    -0x5b900d(%rip),%rdx        # 2433d7 <MVM_running_threads_context@@Base+0x2033af>
  7fc3e4:	cmove  %rax,%rdx
  7fc3e8:	lea    -0x5b0981(%rip),%rsi        # 24ba6e <MVM_running_threads_context@@Base+0x20ba46>
  7fc3ef:	xor    %eax,%eax
  7fc3f1:	mov    %r15,%rdi
  7fc3f4:	vzeroupper
  7fc3f7:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7fc3fc:	nopl   0x0(%rax)
  7fc400:	mov    0x30(%rsp),%rax
  7fc405:	movzwl 0x2(%r12),%ecx
  7fc40b:	mov    (%rax,%rcx,8),%rdx
  7fc40f:	testb  $0x1,0xc(%rdx)
  7fc413:	jne    7fc527 <MVM_interp_run@@Base+0x128c7>
  7fc419:	movzwl 0x4(%r12),%ecx
  7fc41f:	mov    (%rax,%rcx,8),%r8
  7fc423:	movzwl 0x6(%r12),%ecx
  7fc429:	mov    (%rax,%rcx,8),%rbx
  7fc42d:	mov    %ebx,%eax
  7fc42f:	shr    $0x2,%eax
  7fc432:	xor    %ecx,%ecx
  7fc434:	cmp    $0x20,%rbx
  7fc438:	mov    $0x1,%esi
  7fc43d:	shlx   %eax,%esi,%eax
  7fc442:	cmovae %ecx,%eax
  7fc445:	cmp    $0x4,%al
  7fc447:	je     7fc4c0 <MVM_interp_run@@Base+0x12860>
  7fc449:	movzbl %al,%ecx
  7fc44c:	cmp    $0x8,%ecx
  7fc44f:	jne    7fc554 <MVM_interp_run@@Base+0x128f4>
  7fc455:	mov    0x10(%rdx),%rsi
  7fc459:	mov    0x10(%rsi),%rax
  7fc45d:	lea    0x18(%rdx),%rcx
  7fc461:	mov    $0x8,%r9d
  7fc467:	mov    %r15,%rdi
  7fc46a:	vzeroupper
  7fc46d:	call   *0x118(%rax)
  7fc473:	mov    %ebx,%ecx
  7fc475:	and    $0x3,%ecx
  7fc478:	mov    %rax,%rdx
  7fc47b:	bswap  %rdx
  7fc47e:	cmp    $0x2,%ecx
  7fc481:	cmovne %rax,%rdx
  7fc485:	mov    0x30(%rsp),%rax
  7fc48a:	mov    0x28(%rsp),%rcx
  7fc48f:	movzwl (%rcx),%ecx
  7fc492:	mov    %rdx,(%rax,%rcx,8)
  7fc496:	mov    0x28(%rsp),%rax
  7fc49b:	lea    0x8(%rax),%rcx
  7fc49f:	add    $0xa,%rax
  7fc4a3:	mov    %rax,%r12
  7fc4a6:	movzwl (%rcx),%eax
  7fc4a9:	mov    %r12,0x28(%rsp)
  7fc4ae:	mov    %eax,%r13d
  7fc4b1:	jmp    *0x0(%rbp,%r13,8)
  7fc4b6:	cs nopw 0x0(%rax,%rax,1)
  7fc4c0:	mov    0x10(%rdx),%rsi
  7fc4c4:	mov    0x10(%rsi),%rax
  7fc4c8:	lea    0x18(%rdx),%rcx
  7fc4cc:	mov    $0x4,%r9d
  7fc4d2:	mov    %r15,%rdi
  7fc4d5:	vzeroupper
  7fc4d8:	call   *0x118(%rax)
  7fc4de:	mov    %ebx,%ecx
  7fc4e0:	and    $0x3,%ecx
  7fc4e3:	cmp    $0x2,%ecx
  7fc4e6:	mov    %eax,%ecx
  7fc4e8:	bswap  %ecx
  7fc4ea:	cmovne %eax,%ecx
  7fc4ed:	vmovd  %ecx,%xmm0
  7fc4f1:	vcvtss2sd %xmm0,%xmm0,%xmm0
  7fc4f5:	mov    0x30(%rsp),%rax
  7fc4fa:	mov    0x28(%rsp),%rcx
  7fc4ff:	movzwl (%rcx),%ecx
  7fc502:	vmovsd %xmm0,(%rax,%rcx,8)
  7fc507:	mov    0x28(%rsp),%rax
  7fc50c:	lea    0x8(%rax),%rcx
  7fc510:	add    $0xa,%rax
  7fc514:	mov    %rax,%r12
  7fc517:	movzwl (%rcx),%eax
  7fc51a:	mov    %r12,0x28(%rsp)
  7fc51f:	mov    %eax,%r13d
  7fc522:	jmp    *0x0(%rbp,%r13,8)
  7fc527:	mov    0x10(%rdx),%rax
  7fc52b:	mov    0x98(%rax),%rax
  7fc532:	test   %rax,%rax
  7fc535:	lea    -0x426ded(%rip),%rdx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7fc53c:	cmovne %rax,%rdx
  7fc540:	lea    -0x5b619d(%rip),%rsi        # 2463aa <MVM_running_threads_context@@Base+0x206382>
  7fc547:	xor    %eax,%eax
  7fc549:	mov    %r15,%rdi
  7fc54c:	vzeroupper
  7fc54f:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7fc554:	lea    -0x5b1e41(%rip),%rsi        # 24a71a <MVM_running_threads_context@@Base+0x20a6f2>
  7fc55b:	xor    %eax,%eax
  7fc55d:	mov    %r15,%rdi
  7fc560:	mov    %ecx,%edx
  7fc562:	vzeroupper
  7fc565:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7fc56a:	mov    %r15,%rdi
  7fc56d:	vzeroupper
  7fc570:	call   9d0940 <MVM_platform_uname@plt>
  7fc575:	jmp    7ec563 <MVM_interp_run@@Base+0x2903>
  7fc57a:	vzeroupper
  7fc57d:	call   9cea80 <uv_get_free_memory@plt>
  7fc582:	jmp    7ec563 <MVM_interp_run@@Base+0x2903>
  7fc587:	vzeroupper
  7fc58a:	call   9ceaa0 <uv_get_total_memory@plt>
  7fc58f:	jmp    7ec563 <MVM_interp_run@@Base+0x2903>
  7fc594:	lea    -0x5a733f(%rip),%rsi        # 25525c <MVM_running_threads_context@@Base+0x215234>
  7fc59b:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7fc5a0:	vzeroupper
  7fc5a3:	call   9cc980 <MVM_platform_now@plt>
  7fc5a8:	jmp    7ec563 <MVM_interp_run@@Base+0x2903>
  7fc5ad:	mov    0x48(%rsp),%rdx
  7fc5b2:	mov    0x1a8(%r15),%rax
  7fc5b9:	mov    0x30(%rax),%rcx
  7fc5bd:	mov    %r12,%rsi
  7fc5c0:	sub    %rdx,%rsi
  7fc5c3:	add    $0xfffffffffffffffe,%rsi
  7fc5c7:	movzbl 0x34(%rcx),%r8d
  7fc5cc:	sarx   %r8,%rsi,%rsi
  7fc5d1:	mov    0x28(%rcx),%r8
  7fc5d5:	mov    %esi,%esi
  7fc5d7:	lea    (%r8,%rsi,8),%rbp
  7fc5db:	mov    (%r8,%rsi,8),%r13
  7fc5df:	mov    0x38(%rsp),%rsi
  7fc5e4:	mov    (%r12),%r8d
  7fc5e8:	mov    0x70(%rsi),%r9
  7fc5ec:	mov    (%r9,%r8,8),%r9
  7fc5f0:	test   %r9,%r9
  7fc5f3:	je     7fc600 <MVM_interp_run@@Base+0x129a0>
  7fc5f5:	mov    %r12,%rdi
  7fc5f8:	mov    %rcx,%r8
  7fc5fb:	mov    %r9,%rcx
  7fc5fe:	jmp    7fc634 <MVM_interp_run@@Base+0x129d4>
  7fc600:	mov    %r8d,%edx
  7fc603:	mov    %r15,%rdi
  7fc606:	vzeroupper
  7fc609:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7fc60e:	mov    %rax,%rcx
  7fc611:	mov    0x38(%rsp),%rsi
  7fc616:	mov    0x28(%rsp),%rax
  7fc61b:	mov    0x48(%rsp),%rdx
  7fc620:	mov    0x1a8(%r15),%r9
  7fc627:	mov    0x30(%r9),%r8
  7fc62b:	mov    %rax,%r12
  7fc62e:	mov    %rax,%rdi
  7fc631:	mov    %r9,%rax
  7fc634:	mov    %r12,%r9
  7fc637:	mov    %r8,%r10
  7fc63a:	mov    0x58(%rsi),%rsi
  7fc63e:	movzwl 0x4(%r12),%r8d
  7fc644:	mov    (%rsi,%r8,8),%r8
  7fc648:	mov    %edi,%esi
  7fc64a:	sub    %edx,%esi
  7fc64c:	add    $0xfffffffe,%esi
  7fc64f:	movq   $0x0,0x80(%rax)
  7fc65a:	movb   $0x0,0x88(%rax)
  7fc661:	movzwl 0x8(%r8),%edx
  7fc666:	lea    (%r12,%rdx,2),%rdx
  7fc66a:	add    $0x6,%rdx
  7fc66e:	add    $0x6,%r9
  7fc672:	mov    %rdx,0x28(%rsp)
  7fc677:	mov    %rdx,0x78(%rax)
  7fc67b:	mov    0x18(%rax),%rax
  7fc67f:	mov    %rsp,%rdx
  7fc682:	mov    %esi,0x10(%rdx)
  7fc685:	mov    %r10,0x8(%rdx)
  7fc689:	mov    %rax,(%rdx)
  7fc68c:	jmp    7fc77c <MVM_interp_run@@Base+0x12b1c>
  7fc691:	mov    0x48(%rsp),%rdx
  7fc696:	mov    0x1a8(%r15),%rax
  7fc69d:	mov    0x30(%rax),%rcx
  7fc6a1:	mov    %r12,%rsi
  7fc6a4:	sub    %rdx,%rsi
  7fc6a7:	add    $0xfffffffffffffffe,%rsi
  7fc6ab:	movzbl 0x34(%rcx),%r8d
  7fc6b0:	sarx   %r8,%rsi,%rsi
  7fc6b5:	mov    0x28(%rcx),%r8
  7fc6b9:	mov    %esi,%esi
  7fc6bb:	lea    (%r8,%rsi,8),%rbp
  7fc6bf:	mov    (%r8,%rsi,8),%r13
  7fc6c3:	mov    0x38(%rsp),%rsi
  7fc6c8:	mov    0x2(%r12),%r8d
  7fc6cd:	mov    0x70(%rsi),%r9
  7fc6d1:	mov    (%r9,%r8,8),%r9
  7fc6d5:	test   %r9,%r9
  7fc6d8:	je     7fc6e5 <MVM_interp_run@@Base+0x12a85>
  7fc6da:	mov    %r12,%rdi
  7fc6dd:	mov    %rcx,%r8
  7fc6e0:	mov    %r9,%rcx
  7fc6e3:	jmp    7fc719 <MVM_interp_run@@Base+0x12ab9>
  7fc6e5:	mov    %r8d,%edx
  7fc6e8:	mov    %r15,%rdi
  7fc6eb:	vzeroupper
  7fc6ee:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7fc6f3:	mov    %rax,%rcx
  7fc6f6:	mov    0x38(%rsp),%rsi
  7fc6fb:	mov    0x28(%rsp),%rax
  7fc700:	mov    0x48(%rsp),%rdx
  7fc705:	mov    0x1a8(%r15),%r9
  7fc70c:	mov    0x30(%r9),%r8
  7fc710:	mov    %rax,%r12
  7fc713:	mov    %rax,%rdi
  7fc716:	mov    %r9,%rax
  7fc719:	mov    %rax,%r10
  7fc71c:	mov    %r8,%rax
  7fc71f:	mov    0x58(%rsi),%rsi
  7fc723:	movzwl 0x6(%r12),%r8d
  7fc729:	mov    (%rsi,%r8,8),%r8
  7fc72d:	lea    0x8(%r12),%r9
  7fc732:	mov    %edi,%esi
  7fc734:	sub    %edx,%esi
  7fc736:	movzwl (%r12),%edx
  7fc73b:	shl    $0x3,%edx
  7fc73e:	add    0x30(%rsp),%rdx
  7fc743:	add    $0xfffffffe,%esi
  7fc746:	mov    %rdx,0x80(%r10)
  7fc74d:	movb   $0x2,0x88(%r10)
  7fc755:	movzwl 0x8(%r8),%edx
  7fc75a:	lea    (%r12,%rdx,2),%rdx
  7fc75e:	add    $0x8,%rdx
  7fc762:	mov    %rdx,0x28(%rsp)
  7fc767:	mov    %rdx,0x78(%r10)
  7fc76b:	mov    0x18(%r10),%rdx
  7fc76f:	mov    %rsp,%rdi
  7fc772:	mov    %esi,0x10(%rdi)
  7fc775:	mov    %rax,0x8(%rdi)
  7fc779:	mov    %rdx,(%rdi)
  7fc77c:	mov    %r15,%rdi
  7fc77f:	mov    %rbp,%rsi
  7fc782:	mov    %r13,%rdx
  7fc785:	vzeroupper
  7fc788:	call   *0x0(%r13)
  7fc78c:	mov    0x28(%rsp),%rax
  7fc791:	lea    0x2(%rax),%r12
  7fc795:	lea    0x1d7ff4(%rip),%rbp        # 9d4790 <MVM_zig_repr_ops@@Base+0xc48>
  7fc79c:	movzwl (%rax),%eax
  7fc79f:	mov    %r12,0x28(%rsp)
  7fc7a4:	mov    %eax,%r13d
  7fc7a7:	jmp    *0x0(%rbp,%r13,8)
  7fc7ac:	nopl   0x0(%rax)
  7fc7b0:	mov    0x48(%rsp),%rdi
  7fc7b5:	mov    0x1a8(%r15),%rcx
  7fc7bc:	mov    0x30(%rcx),%rdx
  7fc7c0:	mov    %r12,%rax
  7fc7c3:	sub    %rdi,%rax
  7fc7c6:	add    $0xfffffffffffffffe,%rax
  7fc7ca:	movzbl 0x34(%rdx),%esi
  7fc7ce:	sarx   %rsi,%rax,%rax
  7fc7d3:	mov    0x28(%rdx),%r9
  7fc7d7:	mov    %eax,%eax
  7fc7d9:	lea    (%r9,%rax,8),%rsi
  7fc7dd:	mov    (%r9,%rax,8),%r13
  7fc7e1:	mov    0x38(%rsp),%rax
  7fc7e6:	mov    0x2(%r12),%r9d
  7fc7eb:	mov    0x70(%rax),%r10
  7fc7ef:	mov    (%r10,%r9,8),%r10
  7fc7f3:	test   %r10,%r10
  7fc7f6:	je     7fc810 <MVM_interp_run@@Base+0x12bb0>
  7fc7f8:	mov    %r12,%r8
  7fc7fb:	mov    %rcx,%r9
  7fc7fe:	mov    %r10,%rcx
  7fc801:	jmp    7fc84d <MVM_interp_run@@Base+0x12bed>
  7fc803:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fc810:	mov    %r9d,%edx
  7fc813:	mov    %r15,%rdi
  7fc816:	mov    %rsi,%rbx
  7fc819:	mov    %rax,%rsi
  7fc81c:	vzeroupper
  7fc81f:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7fc824:	mov    %rbx,%rsi
  7fc827:	mov    %rax,%rcx
  7fc82a:	mov    0x38(%rsp),%rax
  7fc82f:	mov    0x28(%rsp),%rdx
  7fc834:	mov    0x48(%rsp),%rdi
  7fc839:	mov    0x1a8(%r15),%r9
  7fc840:	mov    0x30(%r9),%r10
  7fc844:	mov    %rdx,%r12
  7fc847:	mov    %rdx,%r8
  7fc84a:	mov    %r10,%rdx
  7fc84d:	mov    %rax,%r10
  7fc850:	mov    %r9,%r11
  7fc853:	mov    %rdx,%rax
  7fc856:	mov    %r8,%rdx
  7fc859:	mov    0x58(%r10),%r8
  7fc85d:	movzwl 0x6(%r12),%r9d
  7fc863:	mov    (%r8,%r9,8),%r8
  7fc867:	lea    0x8(%r12),%r9
  7fc86c:	sub    %edi,%edx
  7fc86e:	movzwl (%r12),%edi
  7fc873:	shl    $0x3,%edi
  7fc876:	add    0x30(%rsp),%rdi
  7fc87b:	add    $0xfffffffe,%edx
  7fc87e:	mov    %rdi,0x80(%r11)
  7fc885:	movb   $0x20,0x88(%r11)
  7fc88d:	movzwl 0x8(%r8),%edi
  7fc892:	lea    0x8(%r12,%rdi,2),%rdi
  7fc897:	mov    %rdi,0x28(%rsp)
  7fc89c:	mov    %rdi,0x78(%r11)
  7fc8a0:	mov    0x18(%r11),%rdi
  7fc8a4:	mov    %rsp,%r10
  7fc8a7:	mov    %edx,0x10(%r10)
  7fc8ab:	mov    %rax,0x8(%r10)
  7fc8af:	mov    %rdi,(%r10)
  7fc8b2:	mov    %r15,%rdi
  7fc8b5:	mov    %r13,%rdx
  7fc8b8:	vzeroupper
  7fc8bb:	call   *0x0(%r13)
  7fc8bf:	mov    0x28(%rsp),%rax
  7fc8c4:	lea    0x2(%rax),%r12
  7fc8c8:	movzwl (%rax),%eax
  7fc8cb:	mov    %r12,0x28(%rsp)
  7fc8d0:	mov    %eax,%r13d
  7fc8d3:	jmp    *0x0(%rbp,%r13,8)
  7fc8d8:	mov    0x48(%rsp),%rdx
  7fc8dd:	mov    0x1a8(%r15),%rax
  7fc8e4:	mov    0x30(%rax),%rcx
  7fc8e8:	mov    %r12,%rsi
  7fc8eb:	sub    %rdx,%rsi
  7fc8ee:	add    $0xfffffffffffffffe,%rsi
  7fc8f2:	movzbl 0x34(%rcx),%r8d
  7fc8f7:	sarx   %r8,%rsi,%rsi
  7fc8fc:	mov    0x28(%rcx),%r8
  7fc900:	mov    %esi,%esi
  7fc902:	lea    (%r8,%rsi,8),%rbp
  7fc906:	mov    (%r8,%rsi,8),%r13
  7fc90a:	mov    0x38(%rsp),%rsi
  7fc90f:	mov    0x2(%r12),%r8d
  7fc914:	mov    0x70(%rsi),%r9
  7fc918:	mov    (%r9,%r8,8),%r9
  7fc91c:	test   %r9,%r9
  7fc91f:	je     7fc92c <MVM_interp_run@@Base+0x12ccc>
  7fc921:	mov    %r12,%rdi
  7fc924:	mov    %rcx,%r8
  7fc927:	mov    %r9,%rcx
  7fc92a:	jmp    7fc960 <MVM_interp_run@@Base+0x12d00>
  7fc92c:	mov    %r8d,%edx
  7fc92f:	mov    %r15,%rdi
  7fc932:	vzeroupper
  7fc935:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7fc93a:	mov    %rax,%rcx
  7fc93d:	mov    0x38(%rsp),%rsi
  7fc942:	mov    0x28(%rsp),%rax
  7fc947:	mov    0x48(%rsp),%rdx
  7fc94c:	mov    0x1a8(%r15),%r9
  7fc953:	mov    0x30(%r9),%r8
  7fc957:	mov    %rax,%r12
  7fc95a:	mov    %rax,%rdi
  7fc95d:	mov    %r9,%rax
  7fc960:	mov    %rax,%r10
  7fc963:	mov    %r8,%rax
  7fc966:	mov    0x58(%rsi),%rsi
  7fc96a:	movzwl 0x6(%r12),%r8d
  7fc970:	mov    (%rsi,%r8,8),%r8
  7fc974:	lea    0x8(%r12),%r9
  7fc979:	mov    %edi,%esi
  7fc97b:	sub    %edx,%esi
  7fc97d:	movzwl (%r12),%edx
  7fc982:	shl    $0x3,%edx
  7fc985:	add    0x30(%rsp),%rdx
  7fc98a:	add    $0xfffffffe,%esi
  7fc98d:	mov    %rdx,0x80(%r10)
  7fc994:	movb   $0x4,0x88(%r10)
  7fc99c:	jmp    7fc755 <MVM_interp_run@@Base+0x12af5>
  7fc9a1:	mov    0x48(%rsp),%rdx
  7fc9a6:	mov    0x1a8(%r15),%rax
  7fc9ad:	mov    0x30(%rax),%rcx
  7fc9b1:	mov    %r12,%rsi
  7fc9b4:	sub    %rdx,%rsi
  7fc9b7:	add    $0xfffffffffffffffe,%rsi
  7fc9bb:	movzbl 0x34(%rcx),%r8d
  7fc9c0:	sarx   %r8,%rsi,%rsi
  7fc9c5:	mov    0x28(%rcx),%r8
  7fc9c9:	mov    %esi,%esi
  7fc9cb:	lea    (%r8,%rsi,8),%rbp
  7fc9cf:	mov    (%r8,%rsi,8),%r13
  7fc9d3:	mov    0x38(%rsp),%rsi
  7fc9d8:	mov    0x2(%r12),%r8d
  7fc9dd:	mov    0x70(%rsi),%r9
  7fc9e1:	mov    (%r9,%r8,8),%r9
  7fc9e5:	test   %r9,%r9
  7fc9e8:	je     7fc9f5 <MVM_interp_run@@Base+0x12d95>
  7fc9ea:	mov    %r12,%rdi
  7fc9ed:	mov    %rcx,%r8
  7fc9f0:	mov    %r9,%rcx
  7fc9f3:	jmp    7fca29 <MVM_interp_run@@Base+0x12dc9>
  7fc9f5:	mov    %r8d,%edx
  7fc9f8:	mov    %r15,%rdi
  7fc9fb:	vzeroupper
  7fc9fe:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7fca03:	mov    %rax,%rcx
  7fca06:	mov    0x38(%rsp),%rsi
  7fca0b:	mov    0x28(%rsp),%rax
  7fca10:	mov    0x48(%rsp),%rdx
  7fca15:	mov    0x1a8(%r15),%r9
  7fca1c:	mov    0x30(%r9),%r8
  7fca20:	mov    %rax,%r12
  7fca23:	mov    %rax,%rdi
  7fca26:	mov    %r9,%rax
  7fca29:	mov    %rax,%r10
  7fca2c:	mov    %r8,%rax
  7fca2f:	mov    0x58(%rsi),%rsi
  7fca33:	movzwl 0x6(%r12),%r8d
  7fca39:	mov    (%rsi,%r8,8),%r8
  7fca3d:	lea    0x8(%r12),%r9
  7fca42:	mov    %edi,%esi
  7fca44:	sub    %edx,%esi
  7fca46:	movzwl (%r12),%edx
  7fca4b:	shl    $0x3,%edx
  7fca4e:	add    0x30(%rsp),%rdx
  7fca53:	add    $0xfffffffe,%esi
  7fca56:	mov    %rdx,0x80(%r10)
  7fca5d:	movb   $0x8,0x88(%r10)
  7fca65:	jmp    7fc755 <MVM_interp_run@@Base+0x12af5>
  7fca6a:	nopw   0x0(%rax,%rax,1)
  7fca70:	mov    0x48(%rsp),%rdi
  7fca75:	mov    0x1a8(%r15),%rcx
  7fca7c:	mov    0x30(%rcx),%rdx
  7fca80:	mov    %r12,%rax
  7fca83:	sub    %rdi,%rax
  7fca86:	add    $0xfffffffffffffffe,%rax
  7fca8a:	movzbl 0x34(%rdx),%esi
  7fca8e:	sarx   %rsi,%rax,%rax
  7fca93:	mov    0x28(%rdx),%r9
  7fca97:	mov    %eax,%eax
  7fca99:	lea    (%r9,%rax,8),%rsi
  7fca9d:	mov    (%r9,%rax,8),%r13
  7fcaa1:	mov    0x38(%rsp),%rax
  7fcaa6:	mov    0x2(%r12),%r9d
  7fcaab:	mov    0x70(%rax),%r10
  7fcaaf:	mov    (%r10,%r9,8),%r10
  7fcab3:	test   %r10,%r10
  7fcab6:	je     7fcad0 <MVM_interp_run@@Base+0x12e70>
  7fcab8:	mov    %r12,%r8
  7fcabb:	mov    %rcx,%r9
  7fcabe:	mov    %r10,%rcx
  7fcac1:	jmp    7fcb0d <MVM_interp_run@@Base+0x12ead>
  7fcac3:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fcad0:	mov    %r9d,%edx
  7fcad3:	mov    %r15,%rdi
  7fcad6:	mov    %rsi,%rbx
  7fcad9:	mov    %rax,%rsi
  7fcadc:	vzeroupper
  7fcadf:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7fcae4:	mov    %rbx,%rsi
  7fcae7:	mov    %rax,%rcx
  7fcaea:	mov    0x38(%rsp),%rax
  7fcaef:	mov    0x28(%rsp),%rdx
  7fcaf4:	mov    0x48(%rsp),%rdi
  7fcaf9:	mov    0x1a8(%r15),%r9
  7fcb00:	mov    0x30(%r9),%r10
  7fcb04:	mov    %rdx,%r12
  7fcb07:	mov    %rdx,%r8
  7fcb0a:	mov    %r10,%rdx
  7fcb0d:	mov    %rax,%r10
  7fcb10:	mov    %r9,%r11
  7fcb13:	mov    %rdx,%rax
  7fcb16:	mov    %r8,%rdx
  7fcb19:	mov    0x58(%r10),%r8
  7fcb1d:	movzwl 0x6(%r12),%r9d
  7fcb23:	mov    (%r8,%r9,8),%r8
  7fcb27:	lea    0x8(%r12),%r9
  7fcb2c:	sub    %edi,%edx
  7fcb2e:	movzwl (%r12),%edi
  7fcb33:	shl    $0x3,%edi
  7fcb36:	add    0x30(%rsp),%rdi
  7fcb3b:	add    $0xfffffffe,%edx
  7fcb3e:	mov    %rdi,0x80(%r11)
  7fcb45:	movb   $0x1,0x88(%r11)
  7fcb4d:	movzwl 0x8(%r8),%edi
  7fcb52:	lea    0x8(%r12,%rdi,2),%rdi
  7fcb57:	mov    %rdi,0x28(%rsp)
  7fcb5c:	mov    %rdi,0x78(%r11)
  7fcb60:	mov    0x18(%r11),%rdi
  7fcb64:	mov    %rsp,%r10
  7fcb67:	mov    %edx,0x10(%r10)
  7fcb6b:	mov    %rax,0x8(%r10)
  7fcb6f:	mov    %rdi,(%r10)
  7fcb72:	mov    %r15,%rdi
  7fcb75:	mov    %r13,%rdx
  7fcb78:	vzeroupper
  7fcb7b:	call   *0x0(%r13)
  7fcb7f:	mov    0x28(%rsp),%rax
  7fcb84:	lea    0x2(%rax),%r12
  7fcb88:	movzwl (%rax),%eax
  7fcb8b:	mov    %r12,0x28(%rsp)
  7fcb90:	mov    %eax,%r13d
  7fcb93:	jmp    *0x0(%rbp,%r13,8)
  7fcb98:	mov    0x30(%rsp),%rax
  7fcb9d:	movzwl 0x2(%r12),%ecx
  7fcba3:	mov    (%rax,%rcx,8),%rcx
  7fcba7:	mov    0x10(%rcx),%rcx
  7fcbab:	mov    0x58(%rcx),%rcx
  7fcbaf:	movzwl (%r12),%edx
  7fcbb4:	mov    %rcx,(%rax,%rdx,8)
  7fcbb8:	mov    0x28(%rsp),%rax
  7fcbbd:	lea    0x4(%rax),%rcx
  7fcbc1:	add    $0x6,%rax
  7fcbc5:	mov    %rax,%r12
  7fcbc8:	movzwl (%rcx),%eax
  7fcbcb:	mov    %r12,0x28(%rsp)
  7fcbd0:	mov    %eax,%r13d
  7fcbd3:	jmp    *0x0(%rbp,%r13,8)
  7fcbd8:	nopl   0x0(%rax,%rax,1)
  7fcbe0:	mov    0x30(%rsp),%rax
  7fcbe5:	movzwl (%r12),%ecx
  7fcbea:	mov    (%rax,%rcx,8),%r14
  7fcbee:	testb  $0x1,0xc(%r14)
  7fcbf3:	jne    7fcc69 <MVM_interp_run@@Base+0x13009>
  7fcbf5:	mov    0x10(%r14),%rsi
  7fcbf9:	mov    0x10(%rsi),%r10
  7fcbfd:	lea    0x18(%r14),%rcx
  7fcc01:	movzwl 0x2(%r12),%edx
  7fcc07:	mov    (%rax,%rdx,8),%r8
  7fcc0b:	movzwl 0x4(%r12),%edx
  7fcc11:	mov    (%rax,%rdx,8),%r9
  7fcc15:	mov    %rsp,%rax
  7fcc18:	movl   $0x14,(%rax)
  7fcc1e:	mov    %r15,%rdi
  7fcc21:	mov    %r14,%rdx
  7fcc24:	vzeroupper
  7fcc27:	call   *0x98(%r10)
  7fcc2e:	cmpl   $0x0,(%r14)
  7fcc32:	je     7fcc49 <MVM_interp_run@@Base+0x12fe9>
  7fcc34:	mov    0x10(%r14),%rax
  7fcc38:	testb  $0x40,0x26(%rax)
  7fcc3c:	jne    7fcc49 <MVM_interp_run@@Base+0x12fe9>
  7fcc3e:	mov    %r15,%rdi
  7fcc41:	mov    %r14,%rsi
  7fcc44:	call   9d1540 <MVM_sc_wb_hit_obj@plt>
  7fcc49:	mov    0x28(%rsp),%rax
  7fcc4e:	lea    0x6(%rax),%rcx
  7fcc52:	add    $0x8,%rax
  7fcc56:	mov    %rax,%r12
  7fcc59:	movzwl (%rcx),%eax
  7fcc5c:	mov    %r12,0x28(%rsp)
  7fcc61:	mov    %eax,%r13d
  7fcc64:	jmp    *0x0(%rbp,%r13,8)
  7fcc69:	mov    %r13d,%eax
  7fcc6c:	shl    $0x5,%eax
  7fcc6f:	lea    0x1dbbba(%rip),%rcx        # 9d8830 <MVM_zig_repr_ops@@Base+0x4ce8>
  7fcc76:	mov    0x8(%rax,%rcx,1),%rsi
  7fcc7b:	mov    %r15,%rdi
  7fcc7e:	mov    %r14,%rdx
  7fcc81:	vzeroupper
  7fcc84:	call   9cfa50 <MVM_exception_throw_not_concrete@plt>
  7fcc89:	nopl   0x0(%rax)
  7fcc90:	mov    0x30(%rsp),%rax
  7fcc95:	movzwl 0x2(%r12),%ecx
  7fcc9b:	mov    (%rax,%rcx,8),%rdx
  7fcc9f:	testb  $0x1,0xc(%rdx)
  7fcca3:	jne    7fccfa <MVM_interp_run@@Base+0x1309a>
  7fcca5:	mov    0x10(%rdx),%rsi
  7fcca9:	mov    0x10(%rsi),%r10
  7fccad:	lea    0x18(%rdx),%rcx
  7fccb1:	movzwl 0x4(%r12),%edi
  7fccb7:	mov    (%rax,%rdi,8),%r8
  7fccbb:	movzwl (%r12),%edi
  7fccc0:	lea    (%rax,%rdi,8),%r9
  7fccc4:	mov    %rsp,%rax
  7fccc7:	movl   $0x14,(%rax)
  7fcccd:	mov    %r15,%rdi
  7fccd0:	vzeroupper
  7fccd3:	call   *0x90(%r10)
  7fccda:	mov    0x28(%rsp),%rax
  7fccdf:	lea    0x6(%rax),%rcx
  7fcce3:	add    $0x8,%rax
  7fcce7:	mov    %rax,%r12
  7fccea:	movzwl (%rcx),%eax
  7fcced:	mov    %r12,0x28(%rsp)
  7fccf2:	mov    %eax,%r13d
  7fccf5:	jmp    *0x0(%rbp,%r13,8)
  7fccfa:	mov    %r13d,%eax
  7fccfd:	shl    $0x5,%eax
  7fcd00:	lea    0x1dbb29(%rip),%rcx        # 9d8830 <MVM_zig_repr_ops@@Base+0x4ce8>
  7fcd07:	mov    0x8(%rax,%rcx,1),%rsi
  7fcd0c:	mov    %r15,%rdi
  7fcd0f:	vzeroupper
  7fcd12:	call   9cfa50 <MVM_exception_throw_not_concrete@plt>
  7fcd17:	mov    0x30(%rsp),%rax
  7fcd1c:	movzwl 0x2(%r12),%ecx
  7fcd22:	mov    (%rax,%rcx,8),%rsi
  7fcd26:	movzwl 0x4(%r12),%ecx
  7fcd2c:	mov    (%rax,%rcx,8),%rdx
  7fcd30:	mov    %r15,%rdi
  7fcd33:	vzeroupper
  7fcd36:	call   9d0950 <MVM_nativeref_pos_u@plt>
  7fcd3b:	jmp    7fe855 <MVM_interp_run@@Base+0x14bf5>
  7fcd40:	mov    0x30(%rsp),%rax
  7fcd45:	movzwl 0x2(%r12),%ecx
  7fcd4b:	mov    (%rax,%rcx,8),%rcx
  7fcd4f:	test   %rcx,%rcx
  7fcd52:	je     7fcdb8 <MVM_interp_run@@Base+0x13158>
  7fcd54:	testb  $0x1,0xc(%rcx)
  7fcd58:	jne    7fcdb8 <MVM_interp_run@@Base+0x13158>
  7fcd5a:	mov    0x10(%rcx),%rcx
  7fcd5e:	lea    0x1e3cb3(%rip),%rdx        # 9e0a18 <MVM_zig_repr_ops@@Base+0xced0>
  7fcd65:	cmp    %rdx,0x38(%rcx)
  7fcd69:	jne    7fcdb8 <MVM_interp_run@@Base+0x13158>
  7fcd6b:	mov    0x10(%rcx),%rdx
  7fcd6f:	cmpl   $0x25,0x1c8(%rdx)
  7fcd76:	jne    7fcdb8 <MVM_interp_run@@Base+0x13158>
  7fcd78:	mov    0x18(%rcx),%rcx
  7fcd7c:	cmpw   $0xa,(%rcx)
  7fcd80:	jne    7fcdb8 <MVM_interp_run@@Base+0x13158>
  7fcd82:	xor    %edx,%edx
  7fcd84:	cmpb   $0x0,0x4(%rcx)
  7fcd88:	setne  %cl
  7fcd8b:	mov    %cl,%dl
  7fcd8d:	mov    %edx,%ecx
  7fcd8f:	movzwl (%r12),%edx
  7fcd94:	mov    %rcx,(%rax,%rdx,8)
  7fcd98:	mov    0x28(%rsp),%rax
  7fcd9d:	lea    0x4(%rax),%rcx
  7fcda1:	add    $0x6,%rax
  7fcda5:	mov    %rax,%r12
  7fcda8:	movzwl (%rcx),%eax
  7fcdab:	mov    %r12,0x28(%rsp)
  7fcdb0:	mov    %eax,%r13d
  7fcdb3:	jmp    *0x0(%rbp,%r13,8)
  7fcdb8:	xor    %ecx,%ecx
  7fcdba:	movzwl (%r12),%edx
  7fcdbf:	mov    %rcx,(%rax,%rdx,8)
  7fcdc3:	mov    0x28(%rsp),%rax
  7fcdc8:	lea    0x4(%rax),%rcx
  7fcdcc:	add    $0x6,%rax
  7fcdd0:	mov    %rax,%r12
  7fcdd3:	movzwl (%rcx),%eax
  7fcdd6:	mov    %r12,0x28(%rsp)
  7fcddb:	mov    %eax,%r13d
  7fcdde:	jmp    *0x0(%rbp,%r13,8)
  7fcde3:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fcdf0:	mov    0x30(%rsp),%rax
  7fcdf5:	movzwl (%r12),%ecx
  7fcdfa:	mov    (%rax,%rcx,8),%rsi
  7fcdfe:	movzwl 0x2(%r12),%ecx
  7fce04:	mov    (%rax,%rcx,8),%rdx
  7fce08:	add    $0x4,%r12
  7fce0c:	mov    %r12,0x28(%rsp)
  7fce11:	mov    0x10(%rsi),%rax
  7fce15:	mov    0x38(%rax),%rax
  7fce19:	test   %rax,%rax
  7fce1c:	je     7fce46 <MVM_interp_run@@Base+0x131e6>
  7fce1e:	testb  $0x1,0xc(%rsi)
  7fce22:	jne    7fce46 <MVM_interp_run@@Base+0x131e6>
  7fce24:	mov    %r15,%rdi
  7fce27:	vzeroupper
  7fce2a:	call   *0x40(%rax)
  7fce2d:	mov    0x28(%rsp),%rax
  7fce32:	lea    0x2(%rax),%r12
  7fce36:	movzwl (%rax),%eax
  7fce39:	mov    %r12,0x28(%rsp)
  7fce3e:	mov    %eax,%r13d
  7fce41:	jmp    *0x0(%rbp,%r13,8)
  7fce46:	lea    -0x59ef1b(%rip),%rsi        # 25df32 <MVM_running_threads_context@@Base+0x21df0a>
  7fce4d:	xor    %eax,%eax
  7fce4f:	mov    %r15,%rdi
  7fce52:	vzeroupper
  7fce55:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7fce5a:	mov    0x30(%rsp),%rax
  7fce5f:	movzwl 0x2(%r12),%ecx
  7fce65:	mov    (%rax,%rcx,8),%rsi
  7fce69:	mov    0x10(%rsi),%rcx
  7fce6d:	mov    0x10(%rcx),%rcx
  7fce71:	cmpl   $0x2c,0x1c8(%rcx)
  7fce78:	jne    7fced6 <MVM_interp_run@@Base+0x13276>
  7fce7a:	testb  $0x1,0xc(%rsi)
  7fce7e:	jne    7fcefe <MVM_interp_run@@Base+0x1329e>
  7fce80:	movzwl 0x4(%r12),%ecx
  7fce86:	mov    (%rax,%rcx,8),%rcx
  7fce8a:	mov    %ecx,%edx
  7fce8c:	mov    0x18(%rsi),%rdi
  7fce90:	movzwl 0xc(%rdi),%ecx
  7fce94:	cmp    %ecx,%edx
  7fce96:	jae    7fcf12 <MVM_interp_run@@Base+0x132b2>
  7fce98:	mov    %edx,%edx
  7fce9a:	mov    %edx,%ecx
  7fce9c:	mov    (%rdi),%rdx
  7fce9f:	testb  $0x82,(%rdx,%rcx,1)
  7fcea3:	je     7fceea <MVM_interp_run@@Base+0x1328a>
  7fcea5:	mov    0x20(%rsi),%rdx
  7fcea9:	mov    (%rdx,%rcx,8),%rcx
  7fcead:	movzwl (%r12),%edx
  7fceb2:	mov    %rcx,(%rax,%rdx,8)
  7fceb6:	mov    0x28(%rsp),%rax
  7fcebb:	lea    0x6(%rax),%rcx
  7fcebf:	add    $0x8,%rax
  7fcec3:	mov    %rax,%r12
  7fcec6:	movzwl (%rcx),%eax
  7fcec9:	mov    %r12,0x28(%rsp)
  7fcece:	mov    %eax,%r13d
  7fced1:	jmp    *0x0(%rbp,%r13,8)
  7fced6:	lea    -0x59db17(%rip),%rsi        # 25f3c6 <MVM_running_threads_context@@Base+0x21f39e>
  7fcedd:	xor    %eax,%eax
  7fcedf:	mov    %r15,%rdi
  7fcee2:	vzeroupper
  7fcee5:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7fceea:	lea    -0x5bb3cb(%rip),%rsi        # 241b26 <MVM_running_threads_context@@Base+0x201afe>
  7fcef1:	xor    %eax,%eax
  7fcef3:	mov    %r15,%rdi
  7fcef6:	vzeroupper
  7fcef9:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7fcefe:	lea    -0x5b6c6b(%rip),%rsi        # 24629a <MVM_running_threads_context@@Base+0x206272>
  7fcf05:	xor    %eax,%eax
  7fcf07:	mov    %r15,%rdi
  7fcf0a:	vzeroupper
  7fcf0d:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7fcf12:	lea    -0x5bb3b3(%rip),%rsi        # 241b66 <MVM_running_threads_context@@Base+0x201b3e>
  7fcf19:	xor    %eax,%eax
  7fcf1b:	mov    %r15,%rdi
  7fcf1e:	vzeroupper
  7fcf21:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7fcf26:	mov    0x30(%rsp),%rax
  7fcf2b:	movzwl 0x2(%r12),%ecx
  7fcf31:	mov    (%rax,%rcx,8),%rbx
  7fcf35:	test   %rbx,%rbx
  7fcf38:	je     7fd028 <MVM_interp_run@@Base+0x133c8>
  7fcf3e:	testb  $0x1,0xc(%rbx)
  7fcf42:	jne    7fd028 <MVM_interp_run@@Base+0x133c8>
  7fcf48:	mov    0x10(%rbx),%rcx
  7fcf4c:	mov    0x10(%rcx),%rcx
  7fcf50:	cmpl   $0x2,0x1c8(%rcx)
  7fcf57:	jne    7fd028 <MVM_interp_run@@Base+0x133c8>
  7fcf5d:	movzwl 0x4(%r12),%ecx
  7fcf63:	mov    (%rax,%rcx,8),%r15
  7fcf67:	movzwl 0x6(%r12),%ecx
  7fcf6d:	mov    (%rax,%rcx,8),%r12
  7fcf71:	lea    0x18(%rbx),%r14
  7fcf75:	mov    0x18(%rbx),%rax
  7fcf79:	test   %rax,%rax
  7fcf7c:	je     7fcfb2 <MVM_interp_run@@Base+0x13352>
  7fcf7e:	cmpb   $0x0,0x3(%rax)
  7fcf82:	jne    7fd03e <MVM_interp_run@@Base+0x133de>
  7fcf88:	cmpb   $0x0,0x2(%rax)
  7fcf8c:	je     7fcfb2 <MVM_interp_run@@Base+0x13352>
  7fcf8e:	cmpb   $0x0,0x3(%rax)
  7fcf92:	jne    7fd06a <MVM_interp_run@@Base+0x1340a>
  7fcf98:	cmpl   $0x0,0x4(%rax)
  7fcf9c:	jne    7fd054 <MVM_interp_run@@Base+0x133f4>
  7fcfa2:	mov    0x40(%rsp),%rdi
  7fcfa7:	mov    %r14,%rsi
  7fcfaa:	vzeroupper
  7fcfad:	call   7dcb40 <MVM_str_hash_demolish@@Base>
  7fcfb2:	cmp    $0xff,%r15
  7fcfb9:	mov    $0xff,%eax
  7fcfbe:	cmovb  %r15,%rax
  7fcfc2:	mov    %r12,%rcx
  7fcfc5:	sar    $0x3f,%rcx
  7fcfc9:	andn   %r12,%rcx,%rcx
  7fcfce:	mov    $0xffffffff,%edx
  7fcfd3:	cmp    %rdx,%rcx
  7fcfd6:	cmovl  %rcx,%rdx
  7fcfda:	mov    %edx,%ecx
  7fcfdc:	mov    %eax,%r8d
  7fcfdf:	mov    0x40(%rsp),%r15
  7fcfe4:	mov    %r15,%rdi
  7fcfe7:	mov    %r14,%rsi
  7fcfea:	mov    $0x10,%edx
  7fcfef:	vzeroupper
  7fcff2:	call   7dcc80 <MVM_str_hash_build_strategy@@Base>
  7fcff7:	mov    0x30(%rsp),%rax
  7fcffc:	mov    0x28(%rsp),%rcx
  7fd001:	movzwl (%rcx),%ecx
  7fd004:	mov    %rbx,(%rax,%rcx,8)
  7fd008:	mov    0x28(%rsp),%rax
  7fd00d:	lea    0x8(%rax),%rcx
  7fd011:	add    $0xa,%rax
  7fd015:	mov    %rax,%r12
  7fd018:	movzwl (%rcx),%eax
  7fd01b:	mov    %r12,0x28(%rsp)
  7fd020:	mov    %eax,%r13d
  7fd023:	jmp    *0x0(%rbp,%r13,8)
  7fd028:	lea    -0x5a21ef(%rip),%rsi        # 25ae40 <MVM_running_threads_context@@Base+0x21ae18>
  7fd02f:	xor    %eax,%eax
  7fd031:	mov    0x40(%rsp),%rdi
  7fd036:	vzeroupper
  7fd039:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7fd03e:	lea    -0x5ade8f(%rip),%rsi        # 24f1b6 <MVM_running_threads_context@@Base+0x20f18e>
  7fd045:	xor    %eax,%eax
  7fd047:	mov    0x40(%rsp),%rdi
  7fd04c:	vzeroupper
  7fd04f:	call   9cd220 <MVM_oops@plt>
  7fd054:	lea    -0x5a22b7(%rip),%rsi        # 25ada4 <MVM_running_threads_context@@Base+0x21ad7c>
  7fd05b:	xor    %eax,%eax
  7fd05d:	mov    0x40(%rsp),%rdi
  7fd062:	vzeroupper
  7fd065:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7fd06a:	lea    -0x5ae064(%rip),%rsi        # 24f00d <MVM_running_threads_context@@Base+0x20efe5>
  7fd071:	xor    %eax,%eax
  7fd073:	mov    0x40(%rsp),%rdi
  7fd078:	vzeroupper
  7fd07b:	call   9cd220 <MVM_oops@plt>
  7fd080:	mov    0x30(%rsp),%rax
  7fd085:	movzwl (%r12),%ecx
  7fd08a:	movzwl 0x2(%r12),%edx
  7fd090:	mov    (%rax,%rdx,8),%rdx
  7fd094:	mov    0x1a8(%r15),%rsi
  7fd09b:	mov    0x68(%rsi),%rsi
  7fd09f:	movzwl 0x4(%r12),%edi
  7fd0a5:	mov    (%rsi,%rdi,8),%rsi
  7fd0a9:	lea    0xa(%r12),%rdi
  7fd0ae:	mov    %rdi,0x28(%rsp)
  7fd0b3:	test   %rdx,%rdx
  7fd0b6:	je     7fd0be <MVM_interp_run@@Base+0x1345e>
  7fd0b8:	cmp    %rsi,0x10(%rdx)
  7fd0bc:	je     7fd11c <MVM_interp_run@@Base+0x134bc>
  7fd0be:	mov    0x6(%r12),%esi
  7fd0c3:	mov    %r15,%rdi
  7fd0c6:	vzeroupper
  7fd0c9:	call   9d0960 <MVM_spesh_deopt_one@plt>
  7fd0ce:	mov    0x28(%rsp),%rax
  7fd0d3:	lea    0x2(%rax),%r12
  7fd0d7:	movzwl (%rax),%eax
  7fd0da:	mov    %r12,0x28(%rsp)
  7fd0df:	mov    %eax,%r13d
  7fd0e2:	jmp    *0x0(%rbp,%r13,8)
  7fd0e7:	mov    0x30(%rsp),%rax
  7fd0ec:	movzwl (%r12),%ecx
  7fd0f1:	movzwl 0x2(%r12),%edx
  7fd0f7:	mov    (%rax,%rdx,8),%rdx
  7fd0fb:	mov    0x1a8(%r15),%rsi
  7fd102:	mov    0x68(%rsi),%rsi
  7fd106:	movzwl 0x4(%r12),%edi
  7fd10c:	lea    0xa(%r12),%r8
  7fd111:	cmp    (%rsi,%rdi,8),%rdx
  7fd115:	mov    %r8,0x28(%rsp)
  7fd11a:	jne    7fd0be <MVM_interp_run@@Base+0x1345e>
  7fd11c:	mov    %rdx,(%rax,%rcx,8)
  7fd120:	mov    0x28(%rsp),%rax
  7fd125:	lea    0x2(%rax),%r12
  7fd129:	movzwl (%rax),%eax
  7fd12c:	mov    %r12,0x28(%rsp)
  7fd131:	mov    %eax,%r13d
  7fd134:	jmp    *0x0(%rbp,%r13,8)
  7fd139:	mov    0x30(%rsp),%rax
  7fd13e:	movzwl (%r12),%ecx
  7fd143:	movzwl 0x2(%r12),%edx
  7fd149:	mov    (%rax,%rdx,8),%rdx
  7fd14d:	mov    0x1a8(%r15),%rsi
  7fd154:	mov    0x68(%rsi),%rsi
  7fd158:	movzwl 0x4(%r12),%edi
  7fd15e:	mov    (%rsi,%rdi,8),%rsi
  7fd162:	lea    0xa(%r12),%rdi
  7fd167:	mov    %rdi,0x28(%rsp)
  7fd16c:	test   %rdx,%rdx
  7fd16f:	je     7fd0be <MVM_interp_run@@Base+0x1345e>
  7fd175:	testb  $0x1,0xc(%rdx)
  7fd179:	je     7fd0b8 <MVM_interp_run@@Base+0x13458>
  7fd17f:	jmp    7fd0be <MVM_interp_run@@Base+0x1345e>
  7fd184:	mov    0x30(%rsp),%rax
  7fd189:	movzwl (%r12),%ecx
  7fd18e:	movzwl 0x2(%r12),%edx
  7fd194:	mov    (%rax,%rdx,8),%rdx
  7fd198:	mov    0x1a8(%r15),%rsi
  7fd19f:	mov    0x68(%rsi),%rsi
  7fd1a3:	movzwl 0x4(%r12),%edi
  7fd1a9:	mov    (%rsi,%rdi,8),%rsi
  7fd1ad:	lea    0xa(%r12),%rdi
  7fd1b2:	mov    %rdi,0x28(%rsp)
  7fd1b7:	test   %rdx,%rdx
  7fd1ba:	je     7fd0be <MVM_interp_run@@Base+0x1345e>
  7fd1c0:	testb  $0x1,0xc(%rdx)
  7fd1c4:	jne    7fd0b8 <MVM_interp_run@@Base+0x13458>
  7fd1ca:	jmp    7fd0be <MVM_interp_run@@Base+0x1345e>
  7fd1cf:	nop
  7fd1d0:	mov    0x30(%rsp),%rax
  7fd1d5:	movzwl (%r12),%ecx
  7fd1da:	movzwl 0x2(%r12),%edx
  7fd1e0:	mov    (%rax,%rdx,8),%rdx
  7fd1e4:	mov    0x4(%r12),%rsi
  7fd1e9:	lea    0x10(%r12),%rdi
  7fd1ee:	mov    %rdi,0x28(%rsp)
  7fd1f3:	mov    0x10(%rdx),%rdi
  7fd1f7:	cmp    %rsi,0x50(%rdi)
  7fd1fb:	je     7fd11c <MVM_interp_run@@Base+0x134bc>
  7fd201:	mov    0xc(%r12),%esi
  7fd206:	mov    %r15,%rdi
  7fd209:	vzeroupper
  7fd20c:	call   9d0960 <MVM_spesh_deopt_one@plt>
  7fd211:	mov    0x28(%rsp),%rax
  7fd216:	lea    0x2(%rax),%r12
  7fd21a:	movzwl (%rax),%eax
  7fd21d:	mov    %r12,0x28(%rsp)
  7fd222:	mov    %eax,%r13d
  7fd225:	jmp    *0x0(%rbp,%r13,8)
  7fd22a:	nopw   0x0(%rax,%rax,1)
  7fd230:	mov    0x30(%rsp),%rax
  7fd235:	movzwl (%r12),%ecx
  7fd23a:	mov    (%rax,%rcx,8),%rcx
  7fd23e:	mov    0x1a8(%r15),%rax
  7fd245:	mov    0x68(%rax),%rax
  7fd249:	movzwl 0x2(%r12),%edx
  7fd24f:	mov    (%rax,%rdx,8),%rdx
  7fd253:	lea    0x8(%r12),%rax
  7fd258:	mov    %rax,0x28(%rsp)
  7fd25d:	cmp    %rdx,0x18(%rcx)
  7fd261:	je     7fd278 <MVM_interp_run@@Base+0x13618>
  7fd263:	mov    0x4(%r12),%esi
  7fd268:	mov    %r15,%rdi
  7fd26b:	vzeroupper
  7fd26e:	call   9d0960 <MVM_spesh_deopt_one@plt>
  7fd273:	mov    0x28(%rsp),%rax
  7fd278:	lea    0x2(%rax),%r12
  7fd27c:	movzwl (%rax),%eax
  7fd27f:	mov    %r12,0x28(%rsp)
  7fd284:	mov    %eax,%r13d
  7fd287:	jmp    *0x0(%rbp,%r13,8)
  7fd28c:	nopl   0x0(%rax)
  7fd290:	mov    0x30(%rsp),%rax
  7fd295:	movzwl (%r12),%ecx
  7fd29a:	mov    (%rax,%rcx,8),%rax
  7fd29e:	mov    0x1a8(%r15),%rcx
  7fd2a5:	mov    0x68(%rcx),%rdx
  7fd2a9:	movzwl 0x2(%r12),%esi
  7fd2af:	mov    (%rdx,%rsi,8),%rsi
  7fd2b3:	lea    0x8(%r12),%rdx
  7fd2b8:	mov    %rdx,0x28(%rsp)
  7fd2bd:	cmp    %rsi,0x18(%rax)
  7fd2c1:	jne    7fd2c9 <MVM_interp_run@@Base+0x13669>
  7fd2c3:	cmp    %rcx,0x20(%rax)
  7fd2c7:	je     7fd2de <MVM_interp_run@@Base+0x1367e>
  7fd2c9:	mov    0x4(%r12),%esi
  7fd2ce:	mov    %r15,%rdi
  7fd2d1:	vzeroupper
  7fd2d4:	call   9d0960 <MVM_spesh_deopt_one@plt>
  7fd2d9:	mov    0x28(%rsp),%rdx
  7fd2de:	lea    0x2(%rdx),%r12
  7fd2e2:	movzwl (%rdx),%eax
  7fd2e5:	mov    %r12,0x28(%rsp)
  7fd2ea:	mov    %eax,%r13d
  7fd2ed:	jmp    *0x0(%rbp,%r13,8)
  7fd2f2:	mov    0x30(%rsp),%rax
  7fd2f7:	movzwl (%r12),%ecx
  7fd2fc:	movzwl 0x2(%r12),%edx
  7fd302:	mov    (%rax,%rdx,8),%rdx
  7fd306:	mov    0x1a8(%r15),%rsi
  7fd30d:	mov    0x68(%rsi),%rsi
  7fd311:	movzwl 0x4(%r12),%edi
  7fd317:	lea    0xa(%r12),%r8
  7fd31c:	cmp    (%rsi,%rdi,8),%rdx
  7fd320:	mov    %r8,0x28(%rsp)
  7fd325:	jne    7fd11c <MVM_interp_run@@Base+0x134bc>
  7fd32b:	jmp    7fd0be <MVM_interp_run@@Base+0x1345e>
  7fd330:	mov    0x30(%rsp),%rax
  7fd335:	movzwl (%r12),%ecx
  7fd33a:	movzwl 0x2(%r12),%edx
  7fd340:	mov    (%rax,%rdx,8),%rdx
  7fd344:	lea    0x8(%r12),%rsi
  7fd349:	mov    %rsi,0x28(%rsp)
  7fd34e:	testb  $0x1,0xc(%rdx)
  7fd352:	je     7fd11c <MVM_interp_run@@Base+0x134bc>
  7fd358:	mov    0x4(%r12),%esi
  7fd35d:	mov    %r15,%rdi
  7fd360:	vzeroupper
  7fd363:	call   9d0960 <MVM_spesh_deopt_one@plt>
  7fd368:	mov    0x28(%rsp),%rax
  7fd36d:	lea    0x2(%rax),%r12
  7fd371:	movzwl (%rax),%eax
  7fd374:	mov    %r12,0x28(%rsp)
  7fd379:	mov    %eax,%r13d
  7fd37c:	jmp    *0x0(%rbp,%r13,8)
  7fd381:	mov    0x30(%rsp),%rax
  7fd386:	movzwl (%r12),%ecx
  7fd38b:	movzwl 0x2(%r12),%edx
  7fd391:	mov    (%rax,%rdx,8),%rdx
  7fd395:	lea    0x8(%r12),%rsi
  7fd39a:	mov    %rsi,0x28(%rsp)
  7fd39f:	testb  $0x1,0xc(%rdx)
  7fd3a3:	jne    7fd11c <MVM_interp_run@@Base+0x134bc>
  7fd3a9:	jmp    7fd358 <MVM_interp_run@@Base+0x136f8>
  7fd3ab:	mov    0x30(%rsp),%rax
  7fd3b0:	movzwl (%r12),%ecx
  7fd3b5:	movzwl 0x2(%r12),%edx
  7fd3bb:	mov    (%rax,%rdx,8),%rdx
  7fd3bf:	lea    0x8(%r12),%rsi
  7fd3c4:	mov    %rsi,0x28(%rsp)
  7fd3c9:	test   %rdx,%rdx
  7fd3cc:	jne    7fd11c <MVM_interp_run@@Base+0x134bc>
  7fd3d2:	jmp    7fd358 <MVM_interp_run@@Base+0x136f8>
  7fd3d4:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fd3e0:	mov    0x30(%rsp),%rax
  7fd3e5:	movzwl 0x2(%r12),%ecx
  7fd3eb:	mov    (%rax,%rcx,8),%r14
  7fd3ef:	mov    0x10(%r14),%rsi
  7fd3f3:	mov    0x10(%rsi),%rdx
  7fd3f7:	mov    0x158(%rdx),%rcx
  7fd3fe:	test   %rcx,%rcx
  7fd401:	je     7fd53c <MVM_interp_run@@Base+0x138dc>
  7fd407:	movzwl 0x4(%r12),%edx
  7fd40d:	mov    (%rax,%rdx,8),%rdx
  7fd411:	mov    %r15,%rdi
  7fd414:	mov    %r14,%rsi
  7fd417:	vzeroupper
  7fd41a:	call   *%rcx
  7fd41c:	mov    0x30(%rsp),%rax
  7fd421:	mov    0x28(%rsp),%rcx
  7fd426:	movzwl (%rcx),%ecx
  7fd429:	mov    %r14,(%rax,%rcx,8)
  7fd42d:	mov    0x30(%rsp),%rcx
  7fd432:	mov    0x28(%rsp),%rax
  7fd437:	movzwl (%rax),%edx
  7fd43a:	mov    (%rcx,%rdx,8),%rsi
  7fd43e:	cmpl   $0x0,(%rsi)
  7fd441:	je     7fd45a <MVM_interp_run@@Base+0x137fa>
  7fd443:	mov    0x10(%rsi),%rcx
  7fd447:	testb  $0x40,0x26(%rcx)
  7fd44b:	jne    7fd45a <MVM_interp_run@@Base+0x137fa>
  7fd44d:	mov    %r15,%rdi
  7fd450:	call   9d1540 <MVM_sc_wb_hit_obj@plt>
  7fd455:	mov    0x28(%rsp),%rax
  7fd45a:	add    $0xa,%rax
  7fd45e:	mov    %rax,0x28(%rsp)
  7fd463:	mov    0x10(%r15),%rax
  7fd467:	cmpl   $0x0,0xadc(%rax)
  7fd46e:	je     7fd478 <MVM_interp_run@@Base+0x13818>
  7fd470:	mov    %r15,%rdi
  7fd473:	call   9d1a20 <MVM_profiler_log_deopt_all@plt>
  7fd478:	mov    0x298(%rsp),%rcx
  7fd480:	mov    (%rcx),%rax
  7fd483:	test   %rax,%rax
  7fd486:	je     7fd500 <MVM_interp_run@@Base+0x138a0>
  7fd488:	mov    0x8(%rax),%ecx
  7fd48b:	mov    $0x3c,%edx
  7fd490:	bt     %ecx,%edx
  7fd493:	mov    %rax,%rcx
  7fd496:	jae    7fd480 <MVM_interp_run@@Base+0x13820>
  7fd498:	jmp    7fd4fb <MVM_interp_run@@Base+0x1389b>
  7fd49a:	nopw   0x0(%rax,%rax,1)
  7fd4a0:	mov    (%rdx),%rax
  7fd4a3:	test   %rax,%rax
  7fd4a6:	je     7fd500 <MVM_interp_run@@Base+0x138a0>
  7fd4a8:	movzbl 0x8(%rax),%ecx
  7fd4ac:	mov    $0x3c,%edx
  7fd4b1:	bt     %ecx,%edx
  7fd4b4:	mov    %rax,%rdx
  7fd4b7:	jae    7fd4a0 <MVM_interp_run@@Base+0x13840>
  7fd4b9:	mov    %ecx,%edx
  7fd4bb:	add    $0xfffffffe,%edx
  7fd4be:	cmp    $0x3,%edx
  7fd4c1:	ja     7fd529 <MVM_interp_run@@Base+0x138c9>
  7fd4c3:	lea    -0x41bda2(%rip),%rsi        # 3e1728 <ltm_prime_tab@@Base+0x8d28>
  7fd4ca:	movslq (%rsi,%rdx,4),%rdi
  7fd4ce:	add    %rsi,%rdi
  7fd4d1:	mov    %rax,%rdx
  7fd4d4:	jmp    *%rdi
  7fd4d6:	mov    0x10(%rax),%rdx
  7fd4da:	cmpq   $0x0,0x70(%rdx)
  7fd4df:	mov    %rax,%rdx
  7fd4e2:	jne    7fd4f4 <MVM_interp_run@@Base+0x13894>
  7fd4e4:	jmp    7fd4a0 <MVM_interp_run@@Base+0x13840>
  7fd4e6:	lea    0x10(%rax),%rdx
  7fd4ea:	cmpq   $0x0,0x70(%rdx)
  7fd4ef:	mov    %rax,%rdx
  7fd4f2:	je     7fd4a0 <MVM_interp_run@@Base+0x13840>
  7fd4f4:	mov    %cl,0x9(%rax)
  7fd4f7:	movb   $0x5,0x8(%rax)
  7fd4fb:	mov    %rax,%rdx
  7fd4fe:	jmp    7fd4a0 <MVM_interp_run@@Base+0x13840>
  7fd500:	mov    0x28(%rsp),%rax
  7fd505:	mov    -0x4(%rax),%esi
  7fd508:	mov    %r15,%rdi
  7fd50b:	call   9d0960 <MVM_spesh_deopt_one@plt>
  7fd510:	mov    0x28(%rsp),%rax
  7fd515:	lea    0x2(%rax),%r12
  7fd519:	movzwl (%rax),%eax
  7fd51c:	mov    %r12,0x28(%rsp)
  7fd521:	mov    %eax,%r13d
  7fd524:	jmp    *0x0(%rbp,%r13,8)
  7fd529:	lea    -0x5a45fa(%rip),%rsi        # 258f36 <MVM_running_threads_context@@Base+0x218f0e>
  7fd530:	xor    %eax,%eax
  7fd532:	mov    $0x1,%edi
  7fd537:	call   9ccb80 <MVM_panic@plt>
  7fd53c:	mov    0x1c0(%rdx),%rdx
  7fd543:	mov    0x98(%rsi),%rax
  7fd54a:	test   %rax,%rax
  7fd54d:	lea    -0x427e05(%rip),%rcx        # 3d574f <MVM_running_threads_context@@Base+0x395727>
  7fd554:	cmovne %rax,%rcx
  7fd558:	lea    -0x59d733(%rip),%rsi        # 25fe2c <MVM_running_threads_context@@Base+0x21fe04>
  7fd55f:	xor    %eax,%eax
  7fd561:	mov    %r15,%rdi
  7fd564:	vzeroupper
  7fd567:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7fd56c:	nopl   0x0(%rax)
  7fd570:	mov    0x30(%rsp),%rax
  7fd575:	movzwl 0x2(%r12),%ecx
  7fd57b:	mov    (%rax,%rcx,8),%rsi
  7fd57f:	movzwl (%r12),%ecx
  7fd584:	lea    (%rax,%rcx,8),%rdx
  7fd588:	add    $0x4,%r12
  7fd58c:	mov    %r12,0x28(%rsp)
  7fd591:	testb  $0x1,0xc(%rsi)
  7fd595:	jne    7fd5d0 <MVM_interp_run@@Base+0x13970>
  7fd597:	mov    0x10(%rsi),%rax
  7fd59b:	mov    0x38(%rax),%rax
  7fd59f:	test   %rax,%rax
  7fd5a2:	je     7fd5d0 <MVM_interp_run@@Base+0x13970>
  7fd5a4:	mov    %r15,%rdi
  7fd5a7:	vzeroupper
  7fd5aa:	call   *0x8(%rax)
  7fd5ad:	mov    0x28(%rsp),%rax
  7fd5b2:	lea    0x2(%rax),%r12
  7fd5b6:	movzwl (%rax),%eax
  7fd5b9:	mov    %r12,0x28(%rsp)
  7fd5be:	mov    %eax,%r13d
  7fd5c1:	jmp    *0x0(%rbp,%r13,8)
  7fd5c6:	cs nopw 0x0(%rax,%rax,1)
  7fd5d0:	mov    %rsi,(%rdx)
  7fd5d3:	mov    0x28(%rsp),%rax
  7fd5d8:	lea    0x2(%rax),%r12
  7fd5dc:	movzwl (%rax),%eax
  7fd5df:	mov    %r12,0x28(%rsp)
  7fd5e4:	mov    %eax,%r13d
  7fd5e7:	jmp    *0x0(%rbp,%r13,8)
  7fd5ec:	nopl   0x0(%rax)
  7fd5f0:	mov    0x20(%rsi),%rsi
  7fd5f4:	test   %rsi,%rsi
  7fd5f7:	je     7ff88e <MVM_interp_run@@Base+0x15c2e>
  7fd5fd:	dec    %cx
  7fd600:	jne    7fd5f0 <MVM_interp_run@@Base+0x13990>
  7fd602:	jmp    7fd61c <MVM_interp_run@@Base+0x139bc>
  7fd604:	mov    0x1a8(%r15),%rsi
  7fd60b:	movzwl 0x2(%r12),%eax
  7fd611:	movzwl 0x4(%r12),%ecx
  7fd617:	test   %cx,%cx
  7fd61a:	jne    7fd5f0 <MVM_interp_run@@Base+0x13990>
  7fd61c:	mov    0x10(%rsi),%rcx
  7fd620:	mov    (%rcx,%rax,8),%rcx
  7fd624:	test   %rcx,%rcx
  7fd627:	jne    7fd63e <MVM_interp_run@@Base+0x139de>
  7fd629:	mov    %eax,%edx
  7fd62b:	mov    %r15,%rdi
  7fd62e:	vzeroupper
  7fd631:	call   9cfb90 <MVM_frame_vivify_lexical@plt>
  7fd636:	mov    0x28(%rsp),%r12
  7fd63b:	mov    %rax,%rcx
  7fd63e:	mov    0x30(%rsp),%rax
  7fd643:	movzwl (%r12),%edx
  7fd648:	mov    %rcx,(%rax,%rdx,8)
  7fd64c:	mov    0x28(%rsp),%rax
  7fd651:	lea    0x6(%rax),%rcx
  7fd655:	add    $0x8,%rax
  7fd659:	mov    %rax,%r12
  7fd65c:	movzwl (%rcx),%eax
  7fd65f:	mov    %r12,0x28(%rsp)
  7fd664:	mov    %eax,%r13d
  7fd667:	jmp    *0x0(%rbp,%r13,8)
  7fd66c:	nopl   0x0(%rax)
  7fd670:	mov    0x1a8(%r15),%rax
  7fd677:	movzwl 0x4(%r12),%ecx
  7fd67d:	test   %cx,%cx
  7fd680:	je     7fd6a2 <MVM_interp_run@@Base+0x13a42>
  7fd682:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fd690:	mov    0x20(%rax),%rax
  7fd694:	test   %rax,%rax
  7fd697:	je     7ff88e <MVM_interp_run@@Base+0x15c2e>
  7fd69d:	dec    %cx
  7fd6a0:	jne    7fd690 <MVM_interp_run@@Base+0x13a30>
  7fd6a2:	mov    0x30(%rsp),%rcx
  7fd6a7:	movzwl (%r12),%edx
  7fd6ac:	mov    0x10(%rax),%rax
  7fd6b0:	movzwl 0x2(%r12),%esi
  7fd6b6:	mov    (%rax,%rsi,8),%rax
  7fd6ba:	mov    %rax,(%rcx,%rdx,8)
  7fd6be:	mov    0x28(%rsp),%rax
  7fd6c3:	lea    0x6(%rax),%rcx
  7fd6c7:	add    $0x8,%rax
  7fd6cb:	mov    %rax,%r12
  7fd6ce:	movzwl (%rcx),%eax
  7fd6d1:	mov    %r12,0x28(%rsp)
  7fd6d6:	mov    %eax,%r13d
  7fd6d9:	jmp    *0x0(%rbp,%r13,8)
  7fd6de:	mov    0x38(%rsp),%rsi
  7fd6e3:	mov    0x2(%r12),%eax
  7fd6e8:	mov    0x70(%rsi),%rcx
  7fd6ec:	mov    (%rcx,%rax,8),%rcx
  7fd6f0:	test   %rcx,%rcx
  7fd6f3:	jne    7fd705 <MVM_interp_run@@Base+0x13aa5>
  7fd6f5:	mov    %eax,%edx
  7fd6f7:	mov    %r15,%rdi
  7fd6fa:	vzeroupper
  7fd6fd:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7fd702:	mov    %rax,%rcx
  7fd705:	mov    %rcx,%rdx
  7fd708:	mov    0x1a8(%r15),%rax
  7fd70f:	mov    %rax,0xa0(%rsp)
  7fd717:	movq   $0x0,0xb8(%rsp)
  7fd723:	movw   $0x0,0xc2(%rsp)
  7fd72d:	movb   $0x0,0xc4(%rsp)
  7fd735:	movl   $0xfffffffe,0xb4(%rsp)
  7fd740:	mov    0x60(%r15),%eax
  7fd744:	cmp    $0xf,%rax
  7fd748:	ja     7fd7b5 <MVM_interp_run@@Base+0x13b55>
  7fd74a:	lea    0xa0(%rsp),%rcx
  7fd752:	mov    0x70(%r15),%rdi
  7fd756:	mov    %rcx,(%rdi,%rax,8)
  7fd75a:	inc    %eax
  7fd75c:	mov    %eax,0x60(%r15)
  7fd760:	cmp    $0xf,%eax
  7fd763:	ja     7fd7d7 <MVM_interp_run@@Base+0x13b77>
  7fd765:	mov    0x70(%r15),%rcx
  7fd769:	mov    %eax,%esi
  7fd76b:	lea    0xb8(%rsp),%rdi
  7fd773:	mov    %rdi,(%rcx,%rsi,8)
  7fd777:	inc    %eax
  7fd779:	mov    %eax,0x60(%r15)
  7fd77d:	movw   $0x1,0xc0(%rsp)
  7fd787:	lea    0xa0(%rsp),%rsi
  7fd78f:	mov    %r15,%rdi
  7fd792:	mov    $0x8,%ecx
  7fd797:	vzeroupper
  7fd79a:	call   9d0b10 <MVM_frame_lexical_lookup_using_frame_walker@plt>
  7fd79f:	test   %rax,%rax
  7fd7a2:	jne    7fd7ad <MVM_interp_run@@Base+0x13b4d>
  7fd7a4:	mov    $0x708,%eax
  7fd7a9:	add    0x10(%r15),%rax
  7fd7ad:	mov    (%rax),%rax
  7fd7b0:	jmp    7fe855 <MVM_interp_run@@Base+0x14bf5>
  7fd7b5:	lea    0xa0(%rsp),%rsi
  7fd7bd:	mov    %r15,%rdi
  7fd7c0:	mov    %rdx,%rbx
  7fd7c3:	vzeroupper
  7fd7c6:	call   7aaf20 <MVMP6str_get_str@@Base+0x970>
  7fd7cb:	mov    %rbx,%rdx
  7fd7ce:	mov    0x60(%r15),%eax
  7fd7d2:	cmp    $0xf,%eax
  7fd7d5:	jbe    7fd765 <MVM_interp_run@@Base+0x13b05>
  7fd7d7:	mov    %r15,%rdi
  7fd7da:	lea    0xb8(%rsp),%rsi
  7fd7e2:	mov    %rdx,%rbx
  7fd7e5:	vzeroupper
  7fd7e8:	call   7aaf20 <MVMP6str_get_str@@Base+0x970>
  7fd7ed:	mov    %rbx,%rdx
  7fd7f0:	jmp    7fd77d <MVM_interp_run@@Base+0x13b1d>
  7fd7f2:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fd800:	mov    0x1a8(%r15),%rax
  7fd807:	movzwl 0x2(%r12),%ecx
  7fd80d:	test   %cx,%cx
  7fd810:	je     7fd82e <MVM_interp_run@@Base+0x13bce>
  7fd812:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fd820:	mov    0x20(%rax),%rax
  7fd824:	test   %rax,%rax
  7fd827:	je     7fd86a <MVM_interp_run@@Base+0x13c0a>
  7fd829:	dec    %cx
  7fd82c:	jne    7fd820 <MVM_interp_run@@Base+0x13bc0>
  7fd82e:	mov    0x10(%rax),%rax
  7fd832:	movzwl (%r12),%ecx
  7fd837:	mov    0x30(%rsp),%rdx
  7fd83c:	movzwl 0x4(%r12),%esi
  7fd842:	mov    (%rdx,%rsi,8),%rdx
  7fd846:	mov    %rdx,(%rax,%rcx,8)
  7fd84a:	mov    0x28(%rsp),%rax
  7fd84f:	lea    0x6(%rax),%rcx
  7fd853:	add    $0x8,%rax
  7fd857:	mov    %rax,%r12
  7fd85a:	movzwl (%rcx),%eax
  7fd85d:	mov    %r12,0x28(%rsp)
  7fd862:	mov    %eax,%r13d
  7fd865:	jmp    *0x0(%rbp,%r13,8)
  7fd86a:	lea    -0x59bdbb(%rip),%rsi        # 261ab6 <MVM_running_threads_context@@Base+0x221a8e>
  7fd871:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7fd876:	cs nopw 0x0(%rax,%rax,1)
  7fd880:	mov    0x1a8(%r15),%r13
  7fd887:	movzwl 0x2(%r12),%eax
  7fd88d:	test   %ax,%ax
  7fd890:	je     7fd8ae <MVM_interp_run@@Base+0x13c4e>
  7fd892:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fd8a0:	mov    0x20(%r13),%r13
  7fd8a4:	test   %r13,%r13
  7fd8a7:	je     7fd86a <MVM_interp_run@@Base+0x13c0a>
  7fd8a9:	dec    %ax
  7fd8ac:	jne    7fd8a0 <MVM_interp_run@@Base+0x13c40>
  7fd8ae:	mov    0x30(%rsp),%rax
  7fd8b3:	movzwl 0x4(%r12),%ecx
  7fd8b9:	mov    (%rax,%rcx,8),%rbx
  7fd8bd:	test   %rbx,%rbx
  7fd8c0:	je     7fd8f8 <MVM_interp_run@@Base+0x13c98>
  7fd8c2:	movzbl 0xd(%r13),%eax
  7fd8c7:	mov    %eax,%ecx
  7fd8c9:	and    $0x2,%cl
  7fd8cc:	je     7fd8f8 <MVM_interp_run@@Base+0x13c98>
  7fd8ce:	movzbl 0xd(%rbx),%ecx
  7fd8d2:	test   $0x2,%cl
  7fd8d5:	jne    7fd8f8 <MVM_interp_run@@Base+0x13c98>
  7fd8d7:	test   $0x4,%al
  7fd8d9:	jne    7fd8f2 <MVM_interp_run@@Base+0x13c92>
  7fd8db:	mov    %r15,%rdi
  7fd8de:	mov    %r13,%rsi
  7fd8e1:	vzeroupper
  7fd8e4:	call   7aaca0 <MVMP6str_get_str@@Base+0x6f0>
  7fd8e9:	movzbl 0xd(%rbx),%ecx
  7fd8ed:	mov    0x28(%rsp),%r12
  7fd8f2:	or     $0x20,%cl
  7fd8f5:	mov    %cl,0xd(%rbx)
  7fd8f8:	mov    0x10(%r13),%rax
  7fd8fc:	movzwl (%r12),%ecx
  7fd901:	mov    %rbx,(%rax,%rcx,8)
  7fd905:	mov    0x28(%rsp),%rax
  7fd90a:	lea    0x6(%rax),%rcx
  7fd90e:	add    $0x8,%rax
  7fd912:	mov    %rax,%r12
  7fd915:	movzwl (%rcx),%eax
  7fd918:	mov    %r12,0x28(%rsp)
  7fd91d:	mov    %eax,%r13d
  7fd920:	jmp    *0x0(%rbp,%r13,8)
  7fd925:	mov    0x1a8(%r15),%rax
  7fd92c:	mov    0x68(%rax),%rax
  7fd930:	movzwl 0x4(%r12),%ecx
  7fd936:	mov    (%rax,%rcx,8),%rax
  7fd93a:	mov    0x6(%r12),%ecx
  7fd93f:	mov    0x28(%rax),%rax
  7fd943:	lea    (%rax,%rcx,8),%rsi
  7fd947:	mov    (%rax,%rcx,8),%rax
  7fd94b:	mov    0x30(%rsp),%rcx
  7fd950:	movzwl 0x2(%r12),%edx
  7fd956:	mov    (%rcx,%rdx,8),%rdx
  7fd95a:	mov    %r15,%rdi
  7fd95d:	vzeroupper
  7fd960:	call   *(%rax)
  7fd962:	jmp    7f8c85 <MVM_interp_run@@Base+0xf025>
  7fd967:	nopw   0x0(%rax,%rax,1)
  7fd970:	mov    0x30(%rsp),%rax
  7fd975:	movzwl (%r12),%ecx
  7fd97a:	cmpq   $0x0,(%rax,%rcx,8)
  7fd97f:	je     7fd9a0 <MVM_interp_run@@Base+0x13d40>
  7fd981:	add    $0x8,%r12
  7fd985:	lea    0x2(%r12),%rax
  7fd98a:	mov    %r12,%rcx
  7fd98d:	mov    %rax,%r12
  7fd990:	movzwl (%rcx),%eax
  7fd993:	mov    %r12,0x28(%rsp)
  7fd998:	mov    %eax,%r13d
  7fd99b:	jmp    *0x0(%rbp,%r13,8)
  7fd9a0:	mov    0x1a8(%r15),%rax
  7fd9a7:	mov    0x68(%rax),%rax
  7fd9ab:	movzwl 0x2(%r12),%ecx
  7fd9b1:	mov    (%rax,%rcx,8),%rax
  7fd9b5:	mov    0x4(%r12),%ecx
  7fd9ba:	shl    $0x3,%rcx
  7fd9be:	mov    %rcx,%rsi
  7fd9c1:	add    0x28(%rax),%rsi
  7fd9c5:	add    $0x8,%r12
  7fd9c9:	mov    %r12,0x28(%rsp)
  7fd9ce:	mov    %r15,%rdi
  7fd9d1:	vzeroupper
  7fd9d4:	call   9cf8b0 <MVM_args_bind_failed@plt>
  7fd9d9:	mov    0x28(%rsp),%rax
  7fd9de:	lea    0x2(%rax),%r12
  7fd9e2:	movzwl (%rax),%eax
  7fd9e5:	mov    %r12,0x28(%rsp)
  7fd9ea:	mov    %eax,%r13d
  7fd9ed:	jmp    *0x0(%rbp,%r13,8)
  7fd9f2:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fda00:	mov    0x1a8(%r15),%rax
  7fda07:	mov    0x68(%rax),%rcx
  7fda0b:	movzwl (%r12),%edx
  7fda10:	mov    (%rcx,%rdx,8),%rdx
  7fda14:	mov    0x2(%r12),%ecx
  7fda19:	shl    $0x3,%rcx
  7fda1d:	add    0x28(%rdx),%rcx
  7fda21:	add    $0x6,%r12
  7fda25:	mov    %r12,0x28(%rsp)
  7fda2a:	mov    0x1c8(%r15),%rdi
  7fda31:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fda40:	mov    (%rdi),%rdx
  7fda43:	movzbl 0x8(%rdx),%esi
  7fda47:	mov    %rdx,%rdi
  7fda4a:	cmp    $0x1,%esi
  7fda4d:	je     7fda40 <MVM_interp_run@@Base+0x13de0>
  7fda4f:	cmp    $0xb,%esi
  7fda52:	jne    7fda7f <MVM_interp_run@@Base+0x13e1f>
  7fda54:	cmpl   $0x1,0x10(%rdx)
  7fda58:	jne    7fda7f <MVM_interp_run@@Base+0x13e1f>
  7fda5a:	movl   $0x3,0x10(%rdx)
  7fda61:	mov    %rcx,0x28(%rdx)
  7fda65:	mov    0x30(%rax),%rax
  7fda69:	mov    %rax,0x30(%rdx)
  7fda6d:	mov    %r15,%rdi
  7fda70:	xor    %esi,%esi
  7fda72:	vzeroupper
  7fda75:	call   9d0b90 <MVM_callstack_unwind_frame@plt>
  7fda7a:	mov    0x28(%rsp),%r12
  7fda7f:	mov    %r12,%rax
  7fda82:	add    $0x2,%r12
  7fda86:	movzwl (%rax),%eax
  7fda89:	mov    %r12,0x28(%rsp)
  7fda8e:	mov    %eax,%r13d
  7fda91:	jmp    *0x0(%rbp,%r13,8)
  7fda96:	cs nopw 0x0(%rax,%rax,1)
  7fdaa0:	mov    0x30(%rsp),%rsi
  7fdaa5:	movzwl 0x2(%r12),%eax
  7fdaab:	mov    (%rsi,%rax,8),%rcx
  7fdaaf:	movzwl (%r12),%eax
  7fdab4:	lea    (%rsi,%rax,8),%rax
  7fdab8:	test   %rcx,%rcx
  7fdabb:	je     7fdb20 <MVM_interp_run@@Base+0x13ec0>
  7fdabd:	mov    0x10(%r15),%rdx
  7fdac1:	cmp    0x708(%rdx),%rcx
  7fdac8:	je     7fdb20 <MVM_interp_run@@Base+0x13ec0>
  7fdaca:	mov    0x10(%rcx),%rcx
  7fdace:	mov    0x28(%rcx),%rdx
  7fdad2:	test   %rdx,%rdx
  7fdad5:	je     7fdb50 <MVM_interp_run@@Base+0x13ef0>
  7fdad7:	movzwl 0x4(%r12),%edi
  7fdadd:	mov    (%rsi,%rdi,8),%rsi
  7fdae1:	movzwl 0x24(%rcx),%edi
  7fdae5:	test   %rdi,%rdi
  7fdae8:	je     7fdb02 <MVM_interp_run@@Base+0x13ea2>
  7fdaea:	xor    %r8d,%r8d
  7fdaed:	nopl   (%rax)
  7fdaf0:	cmp    %rsi,(%rdx,%r8,8)
  7fdaf4:	je     7fdc1b <MVM_interp_run@@Base+0x13fbb>
  7fdafa:	inc    %r8
  7fdafd:	cmp    %r8,%rdi
  7fdb00:	jne    7fdaf0 <MVM_interp_run@@Base+0x13e90>
  7fdb02:	testb  $0x1,0x26(%rcx)
  7fdb06:	jne    7fdb50 <MVM_interp_run@@Base+0x13ef0>
  7fdb08:	mov    0x10(%rsi),%rcx
  7fdb0c:	testb  $0x2,0x26(%rcx)
  7fdb10:	jne    7fdb50 <MVM_interp_run@@Base+0x13ef0>
  7fdb12:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fdb20:	xor    %ecx,%ecx
  7fdb22:	mov    %rcx,(%rax)
  7fdb25:	add    $0xc,%r12
  7fdb29:	lea    0x2(%r12),%rax
  7fdb2e:	mov    %r12,%rcx
  7fdb31:	mov    %rax,%r12
  7fdb34:	movzwl (%rcx),%eax
  7fdb37:	mov    %r12,0x28(%rsp)
  7fdb3c:	mov    %eax,%r13d
  7fdb3f:	jmp    *0x0(%rbp,%r13,8)
  7fdb44:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fdb50:	mov    0x1a8(%r15),%rdi
  7fdb57:	mov    0x30(%rdi),%rcx
  7fdb5b:	mov    0x20(%rcx),%rcx
  7fdb5f:	mov    0xc8(%rcx),%rcx
  7fdb66:	test   %rcx,%rcx
  7fdb69:	je     7fdbf7 <MVM_interp_run@@Base+0x13f97>
  7fdb6f:	mov    0x130(%rcx),%rcx
  7fdb76:	test   %rcx,%rcx
  7fdb79:	je     7fdbf7 <MVM_interp_run@@Base+0x13f97>
  7fdb7b:	lea    0x2(%r12),%r9
  7fdb80:	mov    0x68(%rdi),%rdx
  7fdb84:	movzwl 0x6(%r12),%esi
  7fdb8a:	mov    (%rdx,%rsi,8),%r8
  7fdb8e:	mov    0x8(%r12),%edx
  7fdb93:	mov    0x28(%r8),%r10
  7fdb97:	lea    (%r10,%rdx,8),%rsi
  7fdb9b:	mov    (%r10,%rdx,8),%rdx
  7fdb9f:	mov    %rax,0x80(%rdi)
  7fdba6:	movb   $0x2,0x88(%rdi)
  7fdbad:	add    $0xc,%r12
  7fdbb1:	mov    %r12,0x28(%rsp)
  7fdbb6:	mov    %r12,0x78(%rdi)
  7fdbba:	mov    0x18(%rdi),%rax
  7fdbbe:	mov    %rsp,%rdi
  7fdbc1:	mov    %r8,0x8(%rdi)
  7fdbc5:	mov    %rax,(%rdi)
  7fdbc8:	movl   $0xffffffff,0x10(%rdi)
  7fdbcf:	lea    0x2c6b6a(%rip),%r8        # ac4740 <s_mp_rand_source@@Base+0x4bb0>
  7fdbd6:	mov    %r15,%rdi
  7fdbd9:	vzeroupper
  7fdbdc:	call   *(%rdx)
  7fdbde:	mov    0x28(%rsp),%rax
  7fdbe3:	lea    0x2(%rax),%r12
  7fdbe7:	movzwl (%rax),%eax
  7fdbea:	mov    %r12,0x28(%rsp)
  7fdbef:	mov    %eax,%r13d
  7fdbf2:	jmp    *0x0(%rbp,%r13,8)
  7fdbf7:	movq   $0x0,(%rax)
  7fdbfe:	mov    0x28(%rsp),%rax
  7fdc03:	add    $0xc,%rax
  7fdc07:	lea    0x2(%rax),%r12
  7fdc0b:	movzwl (%rax),%eax
  7fdc0e:	mov    %r12,0x28(%rsp)
  7fdc13:	mov    %eax,%r13d
  7fdc16:	jmp    *0x0(%rbp,%r13,8)
  7fdc1b:	mov    $0x1,%ecx
  7fdc20:	mov    %rcx,(%rax)
  7fdc23:	add    $0xc,%r12
  7fdc27:	lea    0x2(%r12),%rax
  7fdc2c:	mov    %r12,%rcx
  7fdc2f:	mov    %rax,%r12
  7fdc32:	movzwl (%rcx),%eax
  7fdc35:	mov    %r12,0x28(%rsp)
  7fdc3a:	mov    %eax,%r13d
  7fdc3d:	jmp    *0x0(%rbp,%r13,8)
  7fdc42:	mov    0x38(%rsp),%rsi
  7fdc47:	mov    (%r12),%eax
  7fdc4b:	mov    %eax,%ecx
  7fdc4d:	mov    0x70(%rsi),%rax
  7fdc51:	mov    (%rax,%rcx,8),%rax
  7fdc55:	test   %rax,%rax
  7fdc58:	jne    7fdc71 <MVM_interp_run@@Base+0x14011>
  7fdc5a:	mov    %ecx,%edx
  7fdc5c:	mov    %r15,%rdi
  7fdc5f:	vzeroupper
  7fdc62:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7fdc67:	mov    0x38(%rsp),%rsi
  7fdc6c:	mov    0x28(%rsp),%r12
  7fdc71:	mov    %rax,%rcx
  7fdc74:	mov    %r12,%r9
  7fdc77:	mov    0x58(%rsi),%rax
  7fdc7b:	movzwl 0x4(%r12),%edx
  7fdc81:	mov    (%rax,%rdx,8),%r8
  7fdc85:	mov    0x1a8(%r15),%rax
  7fdc8c:	mov    0x68(%rax),%rdx
  7fdc90:	movzwl 0x6(%r12),%esi
  7fdc96:	mov    (%rdx,%rsi,8),%rdi
  7fdc9a:	mov    0x8(%r12),%edx
  7fdc9f:	mov    0x28(%rdi),%r10
  7fdca3:	lea    (%r10,%rdx,8),%rsi
  7fdca7:	mov    (%r10,%rdx,8),%rdx
  7fdcab:	movq   $0x0,0x80(%rax)
  7fdcb6:	movb   $0x0,0x88(%rax)
  7fdcbd:	movzwl 0x8(%r8),%r10d
  7fdcc2:	lea    (%r12,%r10,2),%r10
  7fdcc6:	add    $0xc,%r10
  7fdcca:	add    $0xc,%r9
  7fdcce:	jmp    7fdd6b <MVM_interp_run@@Base+0x1410b>
  7fdcd3:	mov    0x38(%rsp),%rsi
  7fdcd8:	mov    0x2(%r12),%eax
  7fdcdd:	mov    %eax,%ecx
  7fdcdf:	mov    0x70(%rsi),%rax
  7fdce3:	mov    (%rax,%rcx,8),%rax
  7fdce7:	test   %rax,%rax
  7fdcea:	jne    7fdd03 <MVM_interp_run@@Base+0x140a3>
  7fdcec:	mov    %ecx,%edx
  7fdcee:	mov    %r15,%rdi
  7fdcf1:	vzeroupper
  7fdcf4:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7fdcf9:	mov    0x38(%rsp),%rsi
  7fdcfe:	mov    0x28(%rsp),%r12
  7fdd03:	mov    %rax,%rcx
  7fdd06:	mov    0x58(%rsi),%rax
  7fdd0a:	movzwl 0x6(%r12),%edx
  7fdd10:	mov    (%rax,%rdx,8),%r8
  7fdd14:	mov    0x1a8(%r15),%rax
  7fdd1b:	mov    0x68(%rax),%rdx
  7fdd1f:	movzwl 0x8(%r12),%esi
  7fdd25:	mov    (%rdx,%rsi,8),%rdi
  7fdd29:	mov    0xa(%r12),%edx
  7fdd2e:	mov    0x28(%rdi),%r9
  7fdd32:	lea    (%r9,%rdx,8),%rsi
  7fdd36:	mov    (%r9,%rdx,8),%rdx
  7fdd3a:	movzwl (%r12),%r9d
  7fdd3f:	shl    $0x3,%r9d
  7fdd43:	mov    %r9,%r10
  7fdd46:	add    0x30(%rsp),%r10
  7fdd4b:	lea    0xe(%r12),%r9
  7fdd50:	mov    %r10,0x80(%rax)
  7fdd57:	movb   $0x2,0x88(%rax)
  7fdd5e:	movzwl 0x8(%r8),%r10d
  7fdd63:	lea    (%r12,%r10,2),%r10
  7fdd67:	add    $0xe,%r10
  7fdd6b:	mov    %r10,0x28(%rsp)
  7fdd70:	mov    %r10,0x78(%rax)
  7fdd74:	mov    0x18(%rax),%rax
  7fdd78:	mov    %rsp,%r10
  7fdd7b:	mov    %rdi,0x8(%r10)
  7fdd7f:	mov    %rax,(%r10)
  7fdd82:	movl   $0xffffffff,0x10(%r10)
  7fdd8a:	mov    %r15,%rdi
  7fdd8d:	vzeroupper
  7fdd90:	call   *(%rdx)
  7fdd92:	mov    0x28(%rsp),%rax
  7fdd97:	lea    0x2(%rax),%r12
  7fdd9b:	movzwl (%rax),%eax
  7fdd9e:	mov    %r12,0x28(%rsp)
  7fdda3:	mov    %eax,%r13d
  7fdda6:	jmp    *0x0(%rbp,%r13,8)
  7fddab:	mov    0x38(%rsp),%rsi
  7fddb0:	mov    0x2(%r12),%eax
  7fddb5:	mov    %eax,%ecx
  7fddb7:	mov    0x70(%rsi),%rax
  7fddbb:	mov    (%rax,%rcx,8),%rax
  7fddbf:	test   %rax,%rax
  7fddc2:	jne    7fdddb <MVM_interp_run@@Base+0x1417b>
  7fddc4:	mov    %ecx,%edx
  7fddc6:	mov    %r15,%rdi
  7fddc9:	vzeroupper
  7fddcc:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7fddd1:	mov    0x38(%rsp),%rsi
  7fddd6:	mov    0x28(%rsp),%r12
  7fdddb:	mov    %rax,%rcx
  7fddde:	mov    0x58(%rsi),%rax
  7fdde2:	movzwl 0x6(%r12),%edx
  7fdde8:	mov    (%rax,%rdx,8),%r8
  7fddec:	mov    0x1a8(%r15),%rax
  7fddf3:	mov    0x68(%rax),%rdx
  7fddf7:	movzwl 0x8(%r12),%esi
  7fddfd:	mov    (%rdx,%rsi,8),%rdi
  7fde01:	mov    0xa(%r12),%edx
  7fde06:	mov    0x28(%rdi),%r9
  7fde0a:	lea    (%r9,%rdx,8),%rsi
  7fde0e:	mov    (%r9,%rdx,8),%rdx
  7fde12:	movzwl (%r12),%r9d
  7fde17:	shl    $0x3,%r9d
  7fde1b:	mov    %r9,%r10
  7fde1e:	add    0x30(%rsp),%r10
  7fde23:	lea    0xe(%r12),%r9
  7fde28:	mov    %r10,0x80(%rax)
  7fde2f:	movb   $0x20,0x88(%rax)
  7fde36:	jmp    7fdd5e <MVM_interp_run@@Base+0x140fe>
  7fde3b:	mov    0x38(%rsp),%rsi
  7fde40:	mov    0x2(%r12),%eax
  7fde45:	mov    %eax,%ecx
  7fde47:	mov    0x70(%rsi),%rax
  7fde4b:	mov    (%rax,%rcx,8),%rax
  7fde4f:	test   %rax,%rax
  7fde52:	jne    7fde6b <MVM_interp_run@@Base+0x1420b>
  7fde54:	mov    %ecx,%edx
  7fde56:	mov    %r15,%rdi
  7fde59:	vzeroupper
  7fde5c:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7fde61:	mov    0x38(%rsp),%rsi
  7fde66:	mov    0x28(%rsp),%r12
  7fde6b:	mov    %rax,%rcx
  7fde6e:	mov    0x58(%rsi),%rax
  7fde72:	movzwl 0x6(%r12),%edx
  7fde78:	mov    (%rax,%rdx,8),%r8
  7fde7c:	mov    0x1a8(%r15),%rax
  7fde83:	mov    0x68(%rax),%rdx
  7fde87:	movzwl 0x8(%r12),%esi
  7fde8d:	mov    (%rdx,%rsi,8),%rdi
  7fde91:	mov    0xa(%r12),%edx
  7fde96:	mov    0x28(%rdi),%r9
  7fde9a:	lea    (%r9,%rdx,8),%rsi
  7fde9e:	mov    (%r9,%rdx,8),%rdx
  7fdea2:	movzwl (%r12),%r9d
  7fdea7:	shl    $0x3,%r9d
  7fdeab:	mov    %r9,%r10
  7fdeae:	add    0x30(%rsp),%r10
  7fdeb3:	lea    0xe(%r12),%r9
  7fdeb8:	mov    %r10,0x80(%rax)
  7fdebf:	movb   $0x4,0x88(%rax)
  7fdec6:	jmp    7fdd5e <MVM_interp_run@@Base+0x140fe>
  7fdecb:	mov    0x38(%rsp),%rsi
  7fded0:	mov    0x2(%r12),%eax
  7fded5:	mov    %eax,%ecx
  7fded7:	mov    0x70(%rsi),%rax
  7fdedb:	mov    (%rax,%rcx,8),%rax
  7fdedf:	test   %rax,%rax
  7fdee2:	jne    7fdefb <MVM_interp_run@@Base+0x1429b>
  7fdee4:	mov    %ecx,%edx
  7fdee6:	mov    %r15,%rdi
  7fdee9:	vzeroupper
  7fdeec:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7fdef1:	mov    0x38(%rsp),%rsi
  7fdef6:	mov    0x28(%rsp),%r12
  7fdefb:	mov    %rax,%rcx
  7fdefe:	mov    0x58(%rsi),%rax
  7fdf02:	movzwl 0x6(%r12),%edx
  7fdf08:	mov    (%rax,%rdx,8),%r8
  7fdf0c:	mov    0x1a8(%r15),%rax
  7fdf13:	mov    0x68(%rax),%rdx
  7fdf17:	movzwl 0x8(%r12),%esi
  7fdf1d:	mov    (%rdx,%rsi,8),%rdi
  7fdf21:	mov    0xa(%r12),%edx
  7fdf26:	mov    0x28(%rdi),%r9
  7fdf2a:	lea    (%r9,%rdx,8),%rsi
  7fdf2e:	mov    (%r9,%rdx,8),%rdx
  7fdf32:	movzwl (%r12),%r9d
  7fdf37:	shl    $0x3,%r9d
  7fdf3b:	mov    %r9,%r10
  7fdf3e:	add    0x30(%rsp),%r10
  7fdf43:	lea    0xe(%r12),%r9
  7fdf48:	mov    %r10,0x80(%rax)
  7fdf4f:	movb   $0x8,0x88(%rax)
  7fdf56:	jmp    7fdd5e <MVM_interp_run@@Base+0x140fe>
  7fdf5b:	mov    0x38(%rsp),%rsi
  7fdf60:	mov    0x2(%r12),%eax
  7fdf65:	mov    %eax,%ecx
  7fdf67:	mov    0x70(%rsi),%rax
  7fdf6b:	mov    (%rax,%rcx,8),%rax
  7fdf6f:	test   %rax,%rax
  7fdf72:	jne    7fdf8b <MVM_interp_run@@Base+0x1432b>
  7fdf74:	mov    %ecx,%edx
  7fdf76:	mov    %r15,%rdi
  7fdf79:	vzeroupper
  7fdf7c:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7fdf81:	mov    0x38(%rsp),%rsi
  7fdf86:	mov    0x28(%rsp),%r12
  7fdf8b:	mov    %rax,%rcx
  7fdf8e:	mov    0x58(%rsi),%rax
  7fdf92:	movzwl 0x6(%r12),%edx
  7fdf98:	mov    (%rax,%rdx,8),%r8
  7fdf9c:	mov    0x1a8(%r15),%rax
  7fdfa3:	mov    0x68(%rax),%rdx
  7fdfa7:	movzwl 0x8(%r12),%esi
  7fdfad:	mov    (%rdx,%rsi,8),%rdi
  7fdfb1:	mov    0xa(%r12),%edx
  7fdfb6:	mov    0x28(%rdi),%r9
  7fdfba:	lea    (%r9,%rdx,8),%rsi
  7fdfbe:	mov    (%r9,%rdx,8),%rdx
  7fdfc2:	movzwl (%r12),%r9d
  7fdfc7:	shl    $0x3,%r9d
  7fdfcb:	mov    %r9,%r10
  7fdfce:	add    0x30(%rsp),%r10
  7fdfd3:	lea    0xe(%r12),%r9
  7fdfd8:	mov    %r10,0x80(%rax)
  7fdfdf:	movb   $0x1,0x88(%rax)
  7fdfe6:	jmp    7fdd5e <MVM_interp_run@@Base+0x140fe>
  7fdfeb:	jmp    7fe03d <MVM_interp_run@@Base+0x143dd>
  7fdfed:	jmp    7fe03d <MVM_interp_run@@Base+0x143dd>
  7fdfef:	nop
  7fdff0:	mov    0x1a8(%r15),%rax
  7fdff7:	mov    0x48(%rax),%rcx
  7fdffb:	mov    0x50(%rax),%rax
  7fdfff:	movzwl 0x2(%r12),%edx
  7fe005:	movzwl (%rax,%rdx,2),%eax
  7fe009:	vmovsd (%rcx,%rax,8),%xmm0
  7fe00e:	mov    0x30(%rsp),%rax
  7fe013:	movzwl (%r12),%ecx
  7fe018:	vmovsd %xmm0,(%rax,%rcx,8)
  7fe01d:	mov    0x28(%rsp),%rax
  7fe022:	lea    0x4(%rax),%rcx
  7fe026:	add    $0x6,%rax
  7fe02a:	mov    %rax,%r12
  7fe02d:	movzwl (%rcx),%eax
  7fe030:	mov    %r12,0x28(%rsp)
  7fe035:	mov    %eax,%r13d
  7fe038:	jmp    *0x0(%rbp,%r13,8)
  7fe03d:	mov    0x1a8(%r15),%rax
  7fe044:	mov    0x48(%rax),%rcx
  7fe048:	mov    0x50(%rax),%rax
  7fe04c:	movzwl 0x2(%r12),%edx
  7fe052:	movzwl (%rax,%rdx,2),%eax
  7fe056:	mov    (%rcx,%rax,8),%rax
  7fe05a:	mov    0x30(%rsp),%rcx
  7fe05f:	movzwl (%r12),%edx
  7fe064:	mov    %rax,(%rcx,%rdx,8)
  7fe068:	mov    0x28(%rsp),%rax
  7fe06d:	lea    0x4(%rax),%rcx
  7fe071:	add    $0x6,%rax
  7fe075:	mov    %rax,%r12
  7fe078:	movzwl (%rcx),%eax
  7fe07b:	mov    %r12,0x28(%rsp)
  7fe080:	mov    %eax,%r13d
  7fe083:	jmp    *0x0(%rbp,%r13,8)
  7fe088:	mov    0x1a8(%r15),%rax
  7fe08f:	mov    0x68(%rax),%rax
  7fe093:	movzwl (%r12),%ecx
  7fe098:	mov    (%rax,%rcx,8),%rsi
  7fe09c:	mov    %r15,%rdi
  7fe09f:	vzeroupper
  7fe0a2:	call   9cf7d0 <MVM_args_throw_named_unused_error@plt>
  7fe0a7:	mov    0x1a8(%r15),%rax
  7fe0ae:	mov    0x68(%rax),%rax
  7fe0b2:	movzwl 0x2(%r12),%ecx
  7fe0b8:	mov    (%rax,%rcx,8),%rax
  7fe0bc:	jmp    7fe05a <MVM_interp_run@@Base+0x143fa>
  7fe0be:	movzwl 0x2(%r12),%ebx
  7fe0c4:	cmpq   $0x0,0x40(%r15)
  7fe0c9:	je     7fe0d6 <MVM_interp_run@@Base+0x14476>
  7fe0cb:	mov    %r15,%rdi
  7fe0ce:	vzeroupper
  7fe0d1:	call   7ab4b0 <MVMP6str_get_str@@Base+0xf00>
  7fe0d6:	test   %bx,%bx
  7fe0d9:	je     800363 <MVM_interp_run@@Base+0x16703>
  7fe0df:	movzwl %bx,%eax
  7fe0e2:	mov    %eax,%r14d
  7fe0e5:	mov    0x30(%r15),%rax
  7fe0e9:	lea    (%r14,%rax,1),%rcx
  7fe0ed:	cmp    0x38(%r15),%rcx
  7fe0f1:	jb     7fe119 <MVM_interp_run@@Base+0x144b9>
  7fe0f3:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fe100:	mov    %r15,%rdi
  7fe103:	vzeroupper
  7fe106:	call   7ab8b0 <MVMP6str_get_str@@Base+0x1300>
  7fe10b:	mov    0x30(%r15),%rax
  7fe10f:	lea    (%r14,%rax,1),%rcx
  7fe113:	cmp    0x38(%r15),%rcx
  7fe117:	jae    7fe100 <MVM_interp_run@@Base+0x144a0>
  7fe119:	mov    %rcx,0x30(%r15)
  7fe11d:	mov    0x1a8(%r15),%rcx
  7fe124:	mov    0x68(%rcx),%rcx
  7fe128:	movzwl 0x4(%r12),%edx
  7fe12e:	mov    (%rcx,%rdx,8),%rcx
  7fe132:	mov    %rcx,0x10(%rax)
  7fe136:	mov    %bx,0xe(%rax)
  7fe13a:	mov    (%r15),%ecx
  7fe13d:	mov    %ecx,0x8(%rax)
  7fe140:	jmp    7fe855 <MVM_interp_run@@Base+0x14bf5>
  7fe145:	mov    0x30(%rsp),%rax
  7fe14a:	movzwl 0x2(%r12),%ecx
  7fe150:	mov    (%rax,%rcx,8),%rcx
  7fe154:	movzwl 0x4(%r12),%edx
  7fe15a:	mov    (%rcx,%rdx,1),%rcx
  7fe15e:	test   %rcx,%rcx
  7fe161:	jne    7fe197 <MVM_interp_run@@Base+0x14537>
  7fe163:	mov    0x10(%r15),%rcx
  7fe167:	mov    0x708(%rcx),%rcx
  7fe16e:	movzwl (%r12),%edx
  7fe173:	mov    %rcx,(%rax,%rdx,8)
  7fe177:	mov    0x28(%rsp),%rax
  7fe17c:	lea    0x6(%rax),%rcx
  7fe180:	add    $0x8,%rax
  7fe184:	mov    %rax,%r12
  7fe187:	movzwl (%rcx),%eax
  7fe18a:	mov    %r12,0x28(%rsp)
  7fe18f:	mov    %eax,%r13d
  7fe192:	jmp    *0x0(%rbp,%r13,8)
  7fe197:	movzwl (%r12),%edx
  7fe19c:	mov    %rcx,(%rax,%rdx,8)
  7fe1a0:	mov    0x28(%rsp),%rax
  7fe1a5:	lea    0x6(%rax),%rcx
  7fe1a9:	add    $0x8,%rax
  7fe1ad:	mov    %rax,%r12
  7fe1b0:	movzwl (%rcx),%eax
  7fe1b3:	mov    %r12,0x28(%rsp)
  7fe1b8:	mov    %eax,%r13d
  7fe1bb:	jmp    *0x0(%rbp,%r13,8)
  7fe1c0:	mov    0x38(%rsp),%rax
  7fe1c5:	mov    0x68(%rax),%rbx
  7fe1c9:	imul   $0x38,%r13,%r14
  7fe1cd:	mov    %r15,%rdi
  7fe1d0:	mov    %r12,%rsi
  7fe1d3:	vzeroupper
  7fe1d6:	call   *-0xdff0(%rbx,%r14,1)
  7fe1de:	mov    0x28(%rsp),%rax
  7fe1e3:	cmp    %rax,%r12
  7fe1e6:	je     7fe200 <MVM_interp_run@@Base+0x145a0>
  7fe1e8:	lea    0x2(%rax),%r12
  7fe1ec:	movzwl (%rax),%eax
  7fe1ef:	mov    %r12,0x28(%rsp)
  7fe1f4:	mov    %eax,%r13d
  7fe1f7:	jmp    *0x0(%rbp,%r13,8)
  7fe1fc:	nopl   0x0(%rax)
  7fe200:	add    %r14,%rbx
  7fe203:	movzwl -0xdfe8(%rbx),%ecx
  7fe20a:	add    %rcx,%rax
  7fe20d:	lea    0x2(%rax),%r12
  7fe211:	movzwl (%rax),%eax
  7fe214:	mov    %r12,0x28(%rsp)
  7fe219:	mov    %eax,%r13d
  7fe21c:	jmp    *0x0(%rbp,%r13,8)
  7fe221:	mov    0x30(%rsp),%rax
  7fe226:	movzwl 0x2(%r12),%ecx
  7fe22c:	mov    (%rax,%rcx,8),%rcx
  7fe230:	movzwl 0x4(%r12),%edx
  7fe236:	mov    (%rcx,%rdx,1),%rcx
  7fe23a:	movzwl (%r12),%edx
  7fe23f:	mov    %rcx,(%rax,%rdx,8)
  7fe243:	mov    0x28(%rsp),%rax
  7fe248:	lea    0x6(%rax),%rcx
  7fe24c:	add    $0x8,%rax
  7fe250:	mov    %rax,%r12
  7fe253:	movzwl (%rcx),%eax
  7fe256:	mov    %r12,0x28(%rsp)
  7fe25b:	mov    %eax,%r13d
  7fe25e:	jmp    *0x0(%rbp,%r13,8)
  7fe263:	mov    0x30(%rsp),%rax
  7fe268:	movzwl 0x2(%r12),%ecx
  7fe26e:	mov    (%rax,%rcx,8),%rcx
  7fe272:	movzwl 0x4(%r12),%edx
  7fe278:	movslq (%rcx,%rdx,1),%rcx
  7fe27c:	movzwl (%r12),%edx
  7fe281:	mov    %rcx,(%rax,%rdx,8)
  7fe285:	mov    0x28(%rsp),%rax
  7fe28a:	lea    0x6(%rax),%rcx
  7fe28e:	add    $0x8,%rax
  7fe292:	mov    %rax,%r12
  7fe295:	movzwl (%rcx),%eax
  7fe298:	mov    %r12,0x28(%rsp)
  7fe29d:	mov    %eax,%r13d
  7fe2a0:	jmp    *0x0(%rbp,%r13,8)
  7fe2a5:	mov    0x30(%rsp),%rax
  7fe2aa:	movzwl 0x2(%r12),%ecx
  7fe2b0:	mov    (%rax,%rcx,8),%rcx
  7fe2b4:	movzwl 0x4(%r12),%edx
  7fe2ba:	movswq (%rcx,%rdx,1),%rcx
  7fe2bf:	movzwl (%r12),%edx
  7fe2c4:	mov    %rcx,(%rax,%rdx,8)
  7fe2c8:	mov    0x28(%rsp),%rax
  7fe2cd:	lea    0x6(%rax),%rcx
  7fe2d1:	add    $0x8,%rax
  7fe2d5:	mov    %rax,%r12
  7fe2d8:	movzwl (%rcx),%eax
  7fe2db:	mov    %r12,0x28(%rsp)
  7fe2e0:	mov    %eax,%r13d
  7fe2e3:	jmp    *0x0(%rbp,%r13,8)
  7fe2e8:	mov    0x30(%rsp),%rax
  7fe2ed:	movzwl 0x2(%r12),%ecx
  7fe2f3:	mov    (%rax,%rcx,8),%rcx
  7fe2f7:	movzwl 0x4(%r12),%edx
  7fe2fd:	movsbq (%rcx,%rdx,1),%rcx
  7fe302:	movzwl (%r12),%edx
  7fe307:	mov    %rcx,(%rax,%rdx,8)
  7fe30b:	mov    0x28(%rsp),%rax
  7fe310:	lea    0x6(%rax),%rcx
  7fe314:	add    $0x8,%rax
  7fe318:	mov    %rax,%r12
  7fe31b:	movzwl (%rcx),%eax
  7fe31e:	mov    %r12,0x28(%rsp)
  7fe323:	mov    %eax,%r13d
  7fe326:	jmp    *0x0(%rbp,%r13,8)
  7fe32b:	mov    0x30(%rsp),%rax
  7fe330:	movzwl 0x2(%r12),%ecx
  7fe336:	mov    (%rax,%rcx,8),%rcx
  7fe33a:	movzwl 0x4(%r12),%edx
  7fe340:	mov    (%rcx,%rdx,1),%ecx
  7fe343:	movzwl (%r12),%edx
  7fe348:	mov    %rcx,(%rax,%rdx,8)
  7fe34c:	mov    0x28(%rsp),%rax
  7fe351:	lea    0x6(%rax),%rcx
  7fe355:	add    $0x8,%rax
  7fe359:	mov    %rax,%r12
  7fe35c:	movzwl (%rcx),%eax
  7fe35f:	mov    %r12,0x28(%rsp)
  7fe364:	mov    %eax,%r13d
  7fe367:	jmp    *0x0(%rbp,%r13,8)
  7fe36c:	mov    0x30(%rsp),%rax
  7fe371:	movzwl 0x2(%r12),%ecx
  7fe377:	mov    (%rax,%rcx,8),%rcx
  7fe37b:	movzwl 0x4(%r12),%edx
  7fe381:	movzwl (%rcx,%rdx,1),%ecx
  7fe385:	movzwl (%r12),%edx
  7fe38a:	mov    %rcx,(%rax,%rdx,8)
  7fe38e:	mov    0x28(%rsp),%rax
  7fe393:	lea    0x6(%rax),%rcx
  7fe397:	add    $0x8,%rax
  7fe39b:	mov    %rax,%r12
  7fe39e:	movzwl (%rcx),%eax
  7fe3a1:	mov    %r12,0x28(%rsp)
  7fe3a6:	mov    %eax,%r13d
  7fe3a9:	jmp    *0x0(%rbp,%r13,8)
  7fe3ae:	mov    0x30(%rsp),%rax
  7fe3b3:	movzwl 0x2(%r12),%ecx
  7fe3b9:	mov    (%rax,%rcx,8),%rcx
  7fe3bd:	movzwl 0x4(%r12),%edx
  7fe3c3:	movzbl (%rcx,%rdx,1),%ecx
  7fe3c7:	movzwl (%r12),%edx
  7fe3cc:	mov    %rcx,(%rax,%rdx,8)
  7fe3d0:	mov    0x28(%rsp),%rax
  7fe3d5:	lea    0x6(%rax),%rcx
  7fe3d9:	add    $0x8,%rax
  7fe3dd:	mov    %rax,%r12
  7fe3e0:	movzwl (%rcx),%eax
  7fe3e3:	mov    %r12,0x28(%rsp)
  7fe3e8:	mov    %eax,%r13d
  7fe3eb:	jmp    *0x0(%rbp,%r13,8)
  7fe3f0:	mov    0x30(%rsp),%rax
  7fe3f5:	movzwl 0x2(%r12),%ecx
  7fe3fb:	mov    (%rax,%rcx,8),%rcx
  7fe3ff:	movzwl 0x4(%r12),%edx
  7fe405:	vmovsd (%rcx,%rdx,1),%xmm0
  7fe40a:	movzwl (%r12),%ecx
  7fe40f:	vmovsd %xmm0,(%rax,%rcx,8)
  7fe414:	mov    0x28(%rsp),%rax
  7fe419:	lea    0x6(%rax),%rcx
  7fe41d:	add    $0x8,%rax
  7fe421:	mov    %rax,%r12
  7fe424:	movzwl (%rcx),%eax
  7fe427:	mov    %r12,0x28(%rsp)
  7fe42c:	mov    %eax,%r13d
  7fe42f:	jmp    *0x0(%rbp,%r13,8)
  7fe434:	jmp    7fe221 <MVM_interp_run@@Base+0x145c1>
  7fe439:	mov    0x30(%rsp),%rax
  7fe43e:	movzwl (%r12),%ecx
  7fe443:	mov    (%rax,%rcx,8),%r13
  7fe447:	movzwl 0x4(%r12),%ecx
  7fe44d:	mov    (%rax,%rcx,8),%rbx
  7fe451:	test   %rbx,%rbx
  7fe454:	je     7fe48c <MVM_interp_run@@Base+0x1482c>
  7fe456:	movzbl 0xd(%r13),%eax
  7fe45b:	mov    %eax,%ecx
  7fe45d:	and    $0x2,%cl
  7fe460:	je     7fe48c <MVM_interp_run@@Base+0x1482c>
  7fe462:	movzbl 0xd(%rbx),%ecx
  7fe466:	test   $0x2,%cl
  7fe469:	jne    7fe48c <MVM_interp_run@@Base+0x1482c>
  7fe46b:	test   $0x4,%al
  7fe46d:	jne    7fe486 <MVM_interp_run@@Base+0x14826>
  7fe46f:	mov    %r15,%rdi
  7fe472:	mov    %r13,%rsi
  7fe475:	vzeroupper
  7fe478:	call   7aaca0 <MVMP6str_get_str@@Base+0x6f0>
  7fe47d:	movzbl 0xd(%rbx),%ecx
  7fe481:	mov    0x28(%rsp),%r12
  7fe486:	or     $0x20,%cl
  7fe489:	mov    %cl,0xd(%rbx)
  7fe48c:	movzwl 0x2(%r12),%eax
  7fe492:	mov    %rbx,0x0(%r13,%rax,1)
  7fe497:	lea    0x6(%r12),%rax
  7fe49c:	add    $0x8,%r12
  7fe4a0:	movzwl (%rax),%eax
  7fe4a3:	mov    %r12,0x28(%rsp)
  7fe4a8:	mov    %eax,%r13d
  7fe4ab:	jmp    *0x0(%rbp,%r13,8)
  7fe4b0:	mov    0x30(%rsp),%rax
  7fe4b5:	movzwl (%r12),%ecx
  7fe4ba:	mov    (%rax,%rcx,8),%rcx
  7fe4be:	movzwl 0x4(%r12),%edx
  7fe4c4:	mov    (%rax,%rdx,8),%rax
  7fe4c8:	movzwl 0x2(%r12),%edx
  7fe4ce:	mov    %rax,(%rcx,%rdx,1)
  7fe4d2:	lea    0x6(%r12),%rax
  7fe4d7:	add    $0x8,%r12
  7fe4db:	movzwl (%rax),%eax
  7fe4de:	mov    %r12,0x28(%rsp)
  7fe4e3:	mov    %eax,%r13d
  7fe4e6:	jmp    *0x0(%rbp,%r13,8)
  7fe4eb:	mov    0x30(%rsp),%rax
  7fe4f0:	movzwl (%r12),%ecx
  7fe4f5:	mov    (%rax,%rcx,8),%rcx
  7fe4f9:	movzwl 0x4(%r12),%edx
  7fe4ff:	mov    (%rax,%rdx,8),%eax
  7fe502:	movzwl 0x2(%r12),%edx
  7fe508:	mov    %eax,(%rcx,%rdx,1)
  7fe50b:	lea    0x6(%r12),%rax
  7fe510:	add    $0x8,%r12
  7fe514:	movzwl (%rax),%eax
  7fe517:	mov    %r12,0x28(%rsp)
  7fe51c:	mov    %eax,%r13d
  7fe51f:	jmp    *0x0(%rbp,%r13,8)
  7fe524:	mov    0x30(%rsp),%rax
  7fe529:	movzwl (%r12),%ecx
  7fe52e:	mov    (%rax,%rcx,8),%rcx
  7fe532:	movzwl 0x4(%r12),%edx
  7fe538:	movzwl (%rax,%rdx,8),%eax
  7fe53c:	movzwl 0x2(%r12),%edx
  7fe542:	mov    %ax,(%rcx,%rdx,1)
  7fe546:	lea    0x6(%r12),%rax
  7fe54b:	add    $0x8,%r12
  7fe54f:	movzwl (%rax),%eax
  7fe552:	mov    %r12,0x28(%rsp)
  7fe557:	mov    %eax,%r13d
  7fe55a:	jmp    *0x0(%rbp,%r13,8)
  7fe55f:	mov    0x30(%rsp),%rax
  7fe564:	movzwl (%r12),%ecx
  7fe569:	mov    (%rax,%rcx,8),%rcx
  7fe56d:	movzwl 0x4(%r12),%edx
  7fe573:	movzbl (%rax,%rdx,8),%eax
  7fe577:	movzwl 0x2(%r12),%edx
  7fe57d:	mov    %al,(%rcx,%rdx,1)
  7fe580:	mov    0x28(%rsp),%rax
  7fe585:	lea    0x6(%rax),%rcx
  7fe589:	add    $0x8,%rax
  7fe58d:	mov    %rax,%r12
  7fe590:	movzwl (%rcx),%eax
  7fe593:	mov    %r12,0x28(%rsp)
  7fe598:	mov    %eax,%r13d
  7fe59b:	jmp    *0x0(%rbp,%r13,8)
  7fe5a0:	mov    0x30(%rsp),%rax
  7fe5a5:	movzwl (%r12),%ecx
  7fe5aa:	mov    (%rax,%rcx,8),%rcx
  7fe5ae:	movzwl 0x4(%r12),%edx
  7fe5b4:	vmovsd (%rax,%rdx,8),%xmm0
  7fe5b9:	movzwl 0x2(%r12),%eax
  7fe5bf:	vmovsd %xmm0,(%rcx,%rax,1)
  7fe5c4:	lea    0x6(%r12),%rax
  7fe5c9:	add    $0x8,%r12
  7fe5cd:	movzwl (%rax),%eax
  7fe5d0:	mov    %r12,0x28(%rsp)
  7fe5d5:	mov    %eax,%r13d
  7fe5d8:	jmp    *0x0(%rbp,%r13,8)
  7fe5dd:	jmp    7fe4b0 <MVM_interp_run@@Base+0x14850>
  7fe5e2:	mov    0x30(%rsp),%rax
  7fe5e7:	movzwl 0x2(%r12),%ecx
  7fe5ed:	mov    (%rax,%rcx,8),%rcx
  7fe5f1:	mov    0x18(%rcx),%rdx
  7fe5f5:	add    $0x18,%rcx
  7fe5f9:	test   %rdx,%rdx
  7fe5fc:	cmovne %rdx,%rcx
  7fe600:	movzwl 0x4(%r12),%edx
  7fe606:	mov    (%rcx,%rdx,1),%rcx
  7fe60a:	test   %rcx,%rcx
  7fe60d:	jne    7fe197 <MVM_interp_run@@Base+0x14537>
  7fe613:	jmp    7fe163 <MVM_interp_run@@Base+0x14503>
  7fe618:	mov    0x30(%rsp),%rax
  7fe61d:	movzwl 0x2(%r12),%ecx
  7fe623:	mov    (%rax,%rcx,8),%rsi
  7fe627:	lea    0x18(%rsi),%rbx
  7fe62b:	mov    0x18(%rsi),%rcx
  7fe62f:	test   %rcx,%rcx
  7fe632:	cmovne %rcx,%rbx
  7fe636:	movzwl 0x4(%r12),%ecx
  7fe63c:	mov    (%rbx,%rcx,1),%rdx
  7fe640:	test   %rdx,%rdx
  7fe643:	jne    7fe6aa <MVM_interp_run@@Base+0x14a4a>
  7fe645:	mov    0x1a8(%r15),%rdx
  7fe64c:	mov    0x68(%rdx),%rdx
  7fe650:	movzwl 0x6(%r12),%edi
  7fe656:	mov    (%rdx,%rdi,8),%r14
  7fe65a:	test   %r14,%r14
  7fe65d:	je     7fe6a3 <MVM_interp_run@@Base+0x14a43>
  7fe65f:	movzbl 0xd(%rsi),%edx
  7fe663:	mov    %edx,%edi
  7fe665:	and    $0x2,%dil
  7fe669:	je     7fe6a3 <MVM_interp_run@@Base+0x14a43>
  7fe66b:	movzbl 0xd(%r14),%edi
  7fe670:	test   $0x2,%dil
  7fe674:	jne    7fe6a3 <MVM_interp_run@@Base+0x14a43>
  7fe676:	test   $0x4,%dl
  7fe679:	jne    7fe695 <MVM_interp_run@@Base+0x14a35>
  7fe67b:	mov    %r15,%rdi
  7fe67e:	vzeroupper
  7fe681:	call   7aaca0 <MVMP6str_get_str@@Base+0x6f0>
  7fe686:	movzbl 0xd(%r14),%edi
  7fe68b:	mov    0x28(%rsp),%r12
  7fe690:	mov    0x30(%rsp),%rax
  7fe695:	or     $0x20,%dil
  7fe699:	mov    %dil,0xd(%r14)
  7fe69d:	movzwl 0x4(%r12),%ecx
  7fe6a3:	mov    %r14,(%rbx,%rcx,1)
  7fe6a7:	mov    %r14,%rdx
  7fe6aa:	movzwl (%r12),%ecx
  7fe6af:	mov    %rdx,(%rax,%rcx,8)
  7fe6b3:	mov    0x28(%rsp),%rax
  7fe6b8:	lea    0x8(%rax),%rcx
  7fe6bc:	add    $0xa,%rax
  7fe6c0:	mov    %rax,%r12
  7fe6c3:	movzwl (%rcx),%eax
  7fe6c6:	mov    %r12,0x28(%rsp)
  7fe6cb:	mov    %eax,%r13d
  7fe6ce:	jmp    *0x0(%rbp,%r13,8)
  7fe6d3:	mov    0x30(%rsp),%rax
  7fe6d8:	movzwl 0x2(%r12),%ecx
  7fe6de:	mov    (%rax,%rcx,8),%rcx
  7fe6e2:	mov    0x18(%rcx),%rdx
  7fe6e6:	add    $0x18,%rcx
  7fe6ea:	test   %rdx,%rdx
  7fe6ed:	cmovne %rdx,%rcx
  7fe6f1:	movzwl 0x4(%r12),%edx
  7fe6f7:	mov    (%rcx,%rdx,1),%rcx
  7fe6fb:	test   %rcx,%rcx
  7fe6fe:	jne    7fe796 <MVM_interp_run@@Base+0x14b36>
  7fe704:	mov    0x1a8(%r15),%rax
  7fe70b:	mov    0x68(%rax),%rax
  7fe70f:	movzwl 0x6(%r12),%ecx
  7fe715:	mov    (%rax,%rcx,8),%rsi
  7fe719:	mov    %r15,%rdi
  7fe71c:	vzeroupper
  7fe71f:	call   9cff30 <MVM_repr_clone@plt>
  7fe724:	mov    0x30(%rsp),%rdx
  7fe729:	mov    0x28(%rsp),%rcx
  7fe72e:	movzwl 0x2(%rcx),%esi
  7fe732:	mov    (%rdx,%rsi,8),%rsi
  7fe736:	lea    0x18(%rsi),%r14
  7fe73a:	mov    0x18(%rsi),%rdi
  7fe73e:	test   %rdi,%rdi
  7fe741:	cmovne %rdi,%r14
  7fe745:	test   %rax,%rax
  7fe748:	mov    %rax,%rbx
  7fe74b:	je     7fe785 <MVM_interp_run@@Base+0x14b25>
  7fe74d:	movzbl 0xd(%rsi),%eax
  7fe751:	mov    %eax,%edi
  7fe753:	and    $0x2,%dil
  7fe757:	je     7fe785 <MVM_interp_run@@Base+0x14b25>
  7fe759:	movzbl 0xd(%rbx),%edi
  7fe75d:	test   $0x2,%dil
  7fe761:	jne    7fe785 <MVM_interp_run@@Base+0x14b25>
  7fe763:	test   $0x4,%al
  7fe765:	jne    7fe77d <MVM_interp_run@@Base+0x14b1d>
  7fe767:	mov    %r15,%rdi
  7fe76a:	call   7aaca0 <MVMP6str_get_str@@Base+0x6f0>
  7fe76f:	movzbl 0xd(%rbx),%edi
  7fe773:	mov    0x28(%rsp),%rcx
  7fe778:	mov    0x30(%rsp),%rdx
  7fe77d:	or     $0x20,%dil
  7fe781:	mov    %dil,0xd(%rbx)
  7fe785:	movzwl 0x4(%rcx),%eax
  7fe789:	mov    %rbx,(%r14,%rax,1)
  7fe78d:	mov    %rcx,%r12
  7fe790:	mov    %rdx,%rax
  7fe793:	mov    %rbx,%rcx
  7fe796:	movzwl (%r12),%edx
  7fe79b:	mov    %rcx,(%rax,%rdx,8)
  7fe79f:	mov    0x28(%rsp),%rax
  7fe7a4:	lea    0x8(%rax),%rcx
  7fe7a8:	add    $0xa,%rax
  7fe7ac:	mov    %rax,%r12
  7fe7af:	movzwl (%rcx),%eax
  7fe7b2:	mov    %r12,0x28(%rsp)
  7fe7b7:	mov    %eax,%r13d
  7fe7ba:	jmp    *0x0(%rbp,%r13,8)
  7fe7bf:	jmp    7fe7e4 <MVM_interp_run@@Base+0x14b84>
  7fe7c1:	mov    0x30(%rsp),%rax
  7fe7c6:	movzwl 0x2(%r12),%ecx
  7fe7cc:	mov    (%rax,%rcx,8),%rcx
  7fe7d0:	mov    0x18(%rcx),%rdx
  7fe7d4:	add    $0x18,%rcx
  7fe7d8:	test   %rdx,%rdx
  7fe7db:	cmovne %rdx,%rcx
  7fe7df:	jmp    7fe3ff <MVM_interp_run@@Base+0x1479f>
  7fe7e4:	mov    0x30(%rsp),%rax
  7fe7e9:	movzwl 0x2(%r12),%ecx
  7fe7ef:	mov    (%rax,%rcx,8),%rcx
  7fe7f3:	mov    0x18(%rcx),%rdx
  7fe7f7:	add    $0x18,%rcx
  7fe7fb:	test   %rdx,%rdx
  7fe7fe:	cmovne %rdx,%rcx
  7fe802:	jmp    7fe230 <MVM_interp_run@@Base+0x145d0>
  7fe807:	mov    0x30(%rsp),%rax
  7fe80c:	movzwl 0x2(%r12),%ecx
  7fe812:	mov    (%rax,%rcx,8),%rax
  7fe816:	mov    0x18(%rax),%rcx
  7fe81a:	add    $0x18,%rax
  7fe81e:	test   %rcx,%rcx
  7fe821:	cmovne %rcx,%rax
  7fe825:	movzwl 0x4(%r12),%ecx
  7fe82b:	mov    (%rax,%rcx,1),%rax
  7fe82f:	mov    %rax,0x3c0(%rsp)
  7fe837:	cmp    $0xffffffff,%eax
  7fe83a:	jne    7fe842 <MVM_interp_run@@Base+0x14be2>
  7fe83c:	sar    $0x20,%rax
  7fe840:	jmp    7fe855 <MVM_interp_run@@Base+0x14bf5>
  7fe842:	lea    0x3c0(%rsp),%rsi
  7fe84a:	mov    %r15,%rdi
  7fe84d:	vzeroupper
  7fe850:	call   9d0970 <MVM_p6bigint_get_int64@plt>
  7fe855:	mov    0x30(%rsp),%rcx
  7fe85a:	mov    0x28(%rsp),%rdx
  7fe85f:	jmp    7fbf91 <MVM_interp_run@@Base+0x12331>
  7fe864:	mov    0x30(%rsp),%rax
  7fe869:	movzwl 0x2(%r12),%ecx
  7fe86f:	mov    (%rax,%rcx,8),%rax
  7fe873:	mov    0x18(%rax),%rcx
  7fe877:	add    $0x18,%rax
  7fe87b:	test   %rcx,%rcx
  7fe87e:	cmovne %rcx,%rax
  7fe882:	movzwl 0x4(%r12),%ecx
  7fe888:	mov    (%rax,%rcx,1),%rax
  7fe88c:	mov    %rax,0x3b8(%rsp)
  7fe894:	cmp    $0xffffffff,%eax
  7fe897:	jne    7fe89f <MVM_interp_run@@Base+0x14c3f>
  7fe899:	sar    $0x20,%rax
  7fe89d:	jmp    7fe8d5 <MVM_interp_run@@Base+0x14c75>
  7fe89f:	mov    0x3b8(%rsp),%r14
  7fe8a7:	cmp    $0xffffffff,%r14d
  7fe8ab:	jne    7fe8b6 <MVM_interp_run@@Base+0x14c56>
  7fe8ad:	sar    $0x20,%r14
  7fe8b1:	mov    %r14,%rax
  7fe8b4:	jmp    7fe8d5 <MVM_interp_run@@Base+0x14c75>
  7fe8b6:	cmpl   $0x1,0x8(%r14)
  7fe8bb:	je     7fe8fa <MVM_interp_run@@Base+0x14c9a>
  7fe8bd:	mov    %r14,%rdi
  7fe8c0:	vzeroupper
  7fe8c3:	call   9cebd0 <mp_count_bits@plt>
  7fe8c8:	cmp    $0x41,%eax
  7fe8cb:	jge    7fe8e7 <MVM_interp_run@@Base+0x14c87>
  7fe8cd:	mov    %r14,%rdi
  7fe8d0:	call   9cecc0 <mp_get_mag_u64@plt>
  7fe8d5:	mov    0x30(%rsp),%rcx
  7fe8da:	mov    0x28(%rsp),%rdx
  7fe8df:	movzwl (%rdx),%edx
  7fe8e2:	jmp    7ea38c <MVM_interp_run@@Base+0x72c>
  7fe8e7:	mov    %eax,%edx
  7fe8e9:	lea    -0x47320d(%rip),%rsi        # 38b6e3 <MVM_running_threads_context@@Base+0x34b6bb>
  7fe8f0:	xor    %eax,%eax
  7fe8f2:	mov    %r15,%rdi
  7fe8f5:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7fe8fa:	lea    -0x5aebe6(%rip),%rsi        # 24fd1b <MVM_running_threads_context@@Base+0x20fcf3>
  7fe901:	xor    %eax,%eax
  7fe903:	mov    %r15,%rdi
  7fe906:	vzeroupper
  7fe909:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7fe90e:	xchg   %ax,%ax
  7fe910:	mov    0x30(%rsp),%rax
  7fe915:	movzwl (%r12),%ecx
  7fe91a:	mov    (%rax,%rcx,8),%rsi
  7fe91e:	movzwl 0x4(%r12),%ecx
  7fe924:	mov    (%rax,%rcx,8),%rbx
  7fe928:	lea    0x18(%rsi),%r14
  7fe92c:	mov    0x18(%rsi),%rax
  7fe930:	test   %rax,%rax
  7fe933:	cmovne %rax,%r14
  7fe937:	test   %rbx,%rbx
  7fe93a:	je     7fe96e <MVM_interp_run@@Base+0x14d0e>
  7fe93c:	movzbl 0xd(%rsi),%eax
  7fe940:	mov    %eax,%ecx
  7fe942:	and    $0x2,%cl
  7fe945:	je     7fe96e <MVM_interp_run@@Base+0x14d0e>
  7fe947:	movzbl 0xd(%rbx),%ecx
  7fe94b:	test   $0x2,%cl
  7fe94e:	jne    7fe96e <MVM_interp_run@@Base+0x14d0e>
  7fe950:	test   $0x4,%al
  7fe952:	jne    7fe968 <MVM_interp_run@@Base+0x14d08>
  7fe954:	mov    %r15,%rdi
  7fe957:	vzeroupper
  7fe95a:	call   7aaca0 <MVMP6str_get_str@@Base+0x6f0>
  7fe95f:	movzbl 0xd(%rbx),%ecx
  7fe963:	mov    0x28(%rsp),%r12
  7fe968:	or     $0x20,%cl
  7fe96b:	mov    %cl,0xd(%rbx)
  7fe96e:	movzwl 0x2(%r12),%eax
  7fe974:	mov    %rbx,(%r14,%rax,1)
  7fe978:	lea    0x6(%r12),%rax
  7fe97d:	add    $0x8,%r12
  7fe981:	movzwl (%rax),%eax
  7fe984:	mov    %r12,0x28(%rsp)
  7fe989:	mov    %eax,%r13d
  7fe98c:	jmp    *0x0(%rbp,%r13,8)
  7fe991:	mov    0x30(%rsp),%rax
  7fe996:	movzwl (%r12),%ecx
  7fe99b:	mov    (%rax,%rcx,8),%rcx
  7fe99f:	mov    0x18(%rcx),%rdx
  7fe9a3:	add    $0x18,%rcx
  7fe9a7:	test   %rdx,%rdx
  7fe9aa:	cmovne %rdx,%rcx
  7fe9ae:	movzwl 0x4(%r12),%edx
  7fe9b4:	mov    (%rax,%rdx,8),%rax
  7fe9b8:	movzwl 0x2(%r12),%edx
  7fe9be:	mov    %rax,(%rcx,%rdx,1)
  7fe9c2:	lea    0x6(%r12),%rax
  7fe9c7:	add    $0x8,%r12
  7fe9cb:	movzwl (%rax),%eax
  7fe9ce:	mov    %r12,0x28(%rsp)
  7fe9d3:	mov    %eax,%r13d
  7fe9d6:	jmp    *0x0(%rbp,%r13,8)
  7fe9db:	mov    0x30(%rsp),%rax
  7fe9e0:	movzwl (%r12),%ecx
  7fe9e5:	mov    (%rax,%rcx,8),%rcx
  7fe9e9:	mov    0x18(%rcx),%rdx
  7fe9ed:	add    $0x18,%rcx
  7fe9f1:	test   %rdx,%rdx
  7fe9f4:	cmovne %rdx,%rcx
  7fe9f8:	movzwl 0x4(%r12),%edx
  7fe9fe:	vmovsd (%rax,%rdx,8),%xmm0
  7fea03:	movzwl 0x2(%r12),%eax
  7fea09:	vmovsd %xmm0,(%rcx,%rax,1)
  7fea0e:	lea    0x6(%r12),%rax
  7fea13:	add    $0x8,%r12
  7fea17:	movzwl (%rax),%eax
  7fea1a:	mov    %r12,0x28(%rsp)
  7fea1f:	mov    %eax,%r13d
  7fea22:	jmp    *0x0(%rbp,%r13,8)
  7fea27:	nopw   0x0(%rax,%rax,1)
  7fea30:	mov    0x30(%rsp),%rax
  7fea35:	movzwl (%r12),%ecx
  7fea3a:	mov    (%rax,%rcx,8),%rsi
  7fea3e:	lea    0x18(%rsi),%rbx
  7fea42:	mov    0x18(%rsi),%rcx
  7fea46:	test   %rcx,%rcx
  7fea49:	cmovne %rcx,%rbx
  7fea4d:	movzwl 0x4(%r12),%ecx
  7fea53:	mov    (%rax,%rcx,8),%r14
  7fea57:	test   %r14,%r14
  7fea5a:	je     7fea91 <MVM_interp_run@@Base+0x14e31>
  7fea5c:	movzbl 0xd(%rsi),%eax
  7fea60:	mov    %eax,%ecx
  7fea62:	and    $0x2,%cl
  7fea65:	je     7fea91 <MVM_interp_run@@Base+0x14e31>
  7fea67:	movzbl 0xd(%r14),%ecx
  7fea6c:	test   $0x2,%cl
  7fea6f:	jne    7fea91 <MVM_interp_run@@Base+0x14e31>
  7fea71:	test   $0x4,%al
  7fea73:	jne    7fea8a <MVM_interp_run@@Base+0x14e2a>
  7fea75:	mov    %r15,%rdi
  7fea78:	vzeroupper
  7fea7b:	call   7aaca0 <MVMP6str_get_str@@Base+0x6f0>
  7fea80:	movzbl 0xd(%r14),%ecx
  7fea85:	mov    0x28(%rsp),%r12
  7fea8a:	or     $0x20,%cl
  7fea8d:	mov    %cl,0xd(%r14)
  7fea91:	movzwl 0x2(%r12),%eax
  7fea97:	mov    %r14,(%rbx,%rax,1)
  7fea9b:	lea    0x6(%r12),%rax
  7feaa0:	add    $0x8,%r12
  7feaa4:	movzwl (%rax),%eax
  7feaa7:	mov    %r12,0x28(%rsp)
  7feaac:	mov    %eax,%r13d
  7feaaf:	jmp    *0x0(%rbp,%r13,8)
  7feab4:	mov    0x30(%rsp),%rax
  7feab9:	movzwl 0x2(%r12),%ecx
  7feabf:	mov    (%rax,%rcx,8),%rcx
  7feac3:	mov    0x18(%rcx),%rdx
  7feac7:	add    $0x18,%rcx
  7feacb:	test   %rdx,%rdx
  7feace:	cmovne %rdx,%rcx
  7fead2:	jmp    7fe272 <MVM_interp_run@@Base+0x14612>
  7fead7:	mov    0x30(%rsp),%rax
  7feadc:	movzwl 0x2(%r12),%ecx
  7feae2:	mov    (%rax,%rcx,8),%rcx
  7feae6:	mov    0x18(%rcx),%rdx
  7feaea:	add    $0x18,%rcx
  7feaee:	test   %rdx,%rdx
  7feaf1:	cmovne %rdx,%rcx
  7feaf5:	jmp    7fe33a <MVM_interp_run@@Base+0x146da>
  7feafa:	mov    0x30(%rsp),%rax
  7feaff:	movzwl (%r12),%ecx
  7feb04:	mov    (%rax,%rcx,8),%rcx
  7feb08:	mov    0x18(%rcx),%rdx
  7feb0c:	add    $0x18,%rcx
  7feb10:	test   %rdx,%rdx
  7feb13:	cmovne %rdx,%rcx
  7feb17:	movzwl 0x4(%r12),%edx
  7feb1d:	mov    (%rax,%rdx,8),%eax
  7feb20:	movzwl 0x2(%r12),%edx
  7feb26:	mov    %eax,(%rcx,%rdx,1)
  7feb29:	lea    0x6(%r12),%rax
  7feb2e:	add    $0x8,%r12
  7feb32:	movzwl (%rax),%eax
  7feb35:	mov    %r12,0x28(%rsp)
  7feb3a:	mov    %eax,%r13d
  7feb3d:	jmp    *0x0(%rbp,%r13,8)
  7feb42:	mov    0x30(%rsp),%rax
  7feb47:	movzwl 0x2(%r12),%ecx
  7feb4d:	mov    (%rax,%rcx,8),%r13
  7feb51:	movzwl 0x4(%r12),%ecx
  7feb57:	mov    0x0(%r13,%rcx,1),%rdx
  7feb5c:	test   %rdx,%rdx
  7feb5f:	jne    7fe6aa <MVM_interp_run@@Base+0x14a4a>
  7feb65:	mov    0x1a8(%r15),%rdx
  7feb6c:	mov    0x68(%rdx),%rdx
  7feb70:	movzwl 0x6(%r12),%esi
  7feb76:	mov    (%rdx,%rsi,8),%rbx
  7feb7a:	test   %rbx,%rbx
  7feb7d:	je     7febc5 <MVM_interp_run@@Base+0x14f65>
  7feb7f:	movzbl 0xd(%r13),%edx
  7feb84:	mov    %edx,%esi
  7feb86:	and    $0x2,%sil
  7feb8a:	je     7febc5 <MVM_interp_run@@Base+0x14f65>
  7feb8c:	movzbl 0xd(%rbx),%esi
  7feb90:	test   $0x2,%sil
  7feb94:	jne    7febc5 <MVM_interp_run@@Base+0x14f65>
  7feb96:	test   $0x4,%dl
  7feb99:	jne    7febb7 <MVM_interp_run@@Base+0x14f57>
  7feb9b:	mov    %r15,%rdi
  7feb9e:	mov    %r13,%rsi
  7feba1:	vzeroupper
  7feba4:	call   7aaca0 <MVMP6str_get_str@@Base+0x6f0>
  7feba9:	movzbl 0xd(%rbx),%esi
  7febad:	mov    0x28(%rsp),%r12
  7febb2:	mov    0x30(%rsp),%rax
  7febb7:	or     $0x20,%sil
  7febbb:	mov    %sil,0xd(%rbx)
  7febbf:	movzwl 0x4(%r12),%ecx
  7febc5:	mov    %rbx,0x0(%r13,%rcx,1)
  7febca:	mov    %rbx,%rdx
  7febcd:	jmp    7fe6aa <MVM_interp_run@@Base+0x14a4a>
  7febd2:	mov    0x30(%rsp),%rax
  7febd7:	movzwl 0x2(%r12),%ecx
  7febdd:	mov    (%rax,%rcx,8),%rcx
  7febe1:	movzwl 0x4(%r12),%edx
  7febe7:	mov    (%rcx,%rdx,1),%rcx
  7febeb:	test   %rcx,%rcx
  7febee:	jne    7fe796 <MVM_interp_run@@Base+0x14b36>
  7febf4:	mov    0x1a8(%r15),%rax
  7febfb:	mov    0x68(%rax),%rax
  7febff:	movzwl 0x6(%r12),%ecx
  7fec05:	mov    (%rax,%rcx,8),%rsi
  7fec09:	mov    %r15,%rdi
  7fec0c:	vzeroupper
  7fec0f:	call   9cff30 <MVM_repr_clone@plt>
  7fec14:	mov    0x30(%rsp),%rdx
  7fec19:	mov    0x28(%rsp),%rcx
  7fec1e:	movzwl 0x2(%rcx),%esi
  7fec22:	mov    (%rdx,%rsi,8),%r12
  7fec26:	test   %rax,%rax
  7fec29:	mov    %rax,%rbx
  7fec2c:	je     7fec6b <MVM_interp_run@@Base+0x1500b>
  7fec2e:	movzbl 0xd(%r12),%eax
  7fec34:	mov    %eax,%esi
  7fec36:	and    $0x2,%sil
  7fec3a:	je     7fec6b <MVM_interp_run@@Base+0x1500b>
  7fec3c:	movzbl 0xd(%rbx),%esi
  7fec40:	test   $0x2,%sil
  7fec44:	jne    7fec6b <MVM_interp_run@@Base+0x1500b>
  7fec46:	test   $0x4,%al
  7fec48:	jne    7fec63 <MVM_interp_run@@Base+0x15003>
  7fec4a:	mov    %r15,%rdi
  7fec4d:	mov    %r12,%rsi
  7fec50:	call   7aaca0 <MVMP6str_get_str@@Base+0x6f0>
  7fec55:	movzbl 0xd(%rbx),%esi
  7fec59:	mov    0x28(%rsp),%rcx
  7fec5e:	mov    0x30(%rsp),%rdx
  7fec63:	or     $0x20,%sil
  7fec67:	mov    %sil,0xd(%rbx)
  7fec6b:	movzwl 0x4(%rcx),%eax
  7fec6f:	mov    %rbx,(%r12,%rax,1)
  7fec73:	jmp    7fe78d <MVM_interp_run@@Base+0x14b2d>
  7fec78:	movzwl 0x2(%r12),%ebx
  7fec7e:	cmpq   $0x0,0x40(%r15)
  7fec83:	je     7fec90 <MVM_interp_run@@Base+0x15030>
  7fec85:	mov    %r15,%rdi
  7fec88:	vzeroupper
  7fec8b:	call   7ab4b0 <MVMP6str_get_str@@Base+0xf00>
  7fec90:	test   %bx,%bx
  7fec93:	je     800363 <MVM_interp_run@@Base+0x16703>
  7fec99:	movzwl %bx,%eax
  7fec9c:	mov    %eax,%r14d
  7fec9f:	mov    0x30(%r15),%rax
  7feca3:	lea    (%r14,%rax,1),%rcx
  7feca7:	cmp    0x38(%r15),%rcx
  7fecab:	jb     7fecc9 <MVM_interp_run@@Base+0x15069>
  7fecad:	nopl   (%rax)
  7fecb0:	mov    %r15,%rdi
  7fecb3:	vzeroupper
  7fecb6:	call   7ab8b0 <MVMP6str_get_str@@Base+0x1300>
  7fecbb:	mov    0x30(%r15),%rax
  7fecbf:	lea    (%r14,%rax,1),%rcx
  7fecc3:	cmp    0x38(%r15),%rcx
  7fecc7:	jae    7fecb0 <MVM_interp_run@@Base+0x15050>
  7fecc9:	mov    %rcx,0x30(%r15)
  7feccd:	mov    0x1a8(%r15),%rcx
  7fecd4:	mov    0x68(%rcx),%rcx
  7fecd8:	movzwl 0x4(%r12),%edx
  7fecde:	mov    (%rcx,%rdx,8),%rcx
  7fece2:	mov    %rcx,0x10(%rax)
  7fece6:	mov    %bx,0xe(%rax)
  7fecea:	mov    (%r15),%ecx
  7feced:	mov    %ecx,0x8(%rax)
  7fecf0:	mov    0x30(%rsp),%rcx
  7fecf5:	mov    0x28(%rsp),%rdx
  7fecfa:	movzwl 0x8(%rdx),%esi
  7fecfe:	mov    (%rcx,%rsi,8),%rsi
  7fed02:	movzwl 0x6(%rdx),%edi
  7fed06:	mov    %rsi,(%rax,%rdi,1)
  7fed0a:	movzwl (%rdx),%edx
  7fed0d:	mov    %rax,(%rcx,%rdx,8)
  7fed11:	mov    0x28(%rsp),%rax
  7fed16:	lea    0xa(%rax),%rcx
  7fed1a:	add    $0xc,%rax
  7fed1e:	mov    %rax,%r12
  7fed21:	movzwl (%rcx),%eax
  7fed24:	mov    %r12,0x28(%rsp)
  7fed29:	mov    %eax,%r13d
  7fed2c:	jmp    *0x0(%rbp,%r13,8)
  7fed31:	movzwl 0x2(%r12),%ebx
  7fed37:	cmpq   $0x0,0x40(%r15)
  7fed3c:	je     7fed49 <MVM_interp_run@@Base+0x150e9>
  7fed3e:	mov    %r15,%rdi
  7fed41:	vzeroupper
  7fed44:	call   7ab4b0 <MVMP6str_get_str@@Base+0xf00>
  7fed49:	test   %bx,%bx
  7fed4c:	je     800363 <MVM_interp_run@@Base+0x16703>
  7fed52:	movzwl %bx,%eax
  7fed55:	mov    %eax,%r14d
  7fed58:	mov    0x30(%r15),%rax
  7fed5c:	lea    (%r14,%rax,1),%rcx
  7fed60:	cmp    0x38(%r15),%rcx
  7fed64:	jb     7fecc9 <MVM_interp_run@@Base+0x15069>
  7fed6a:	nopw   0x0(%rax,%rax,1)
  7fed70:	mov    %r15,%rdi
  7fed73:	vzeroupper
  7fed76:	call   7ab8b0 <MVMP6str_get_str@@Base+0x1300>
  7fed7b:	mov    0x30(%r15),%rax
  7fed7f:	lea    (%r14,%rax,1),%rcx
  7fed83:	cmp    0x38(%r15),%rcx
  7fed87:	jae    7fed70 <MVM_interp_run@@Base+0x15110>
  7fed89:	jmp    7fecc9 <MVM_interp_run@@Base+0x15069>
  7fed8e:	xchg   %ax,%ax
  7fed90:	movzwl 0x2(%r12),%ebp
  7fed96:	cmpq   $0x0,0x40(%r15)
  7fed9b:	je     7feda8 <MVM_interp_run@@Base+0x15148>
  7fed9d:	mov    %r15,%rdi
  7feda0:	vzeroupper
  7feda3:	call   7ab4b0 <MVMP6str_get_str@@Base+0xf00>
  7feda8:	test   %bp,%bp
  7fedab:	je     800363 <MVM_interp_run@@Base+0x16703>
  7fedb1:	movzwl %bp,%eax
  7fedb4:	mov    %eax,%ebx
  7fedb6:	mov    0x30(%r15),%rax
  7fedba:	lea    (%rbx,%rax,1),%rcx
  7fedbe:	cmp    0x38(%r15),%rcx
  7fedc2:	jb     7fede9 <MVM_interp_run@@Base+0x15189>
  7fedc4:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fedd0:	mov    %r15,%rdi
  7fedd3:	vzeroupper
  7fedd6:	call   7ab8b0 <MVMP6str_get_str@@Base+0x1300>
  7feddb:	mov    0x30(%r15),%rax
  7feddf:	lea    (%rbx,%rax,1),%rcx
  7fede3:	cmp    0x38(%r15),%rcx
  7fede7:	jae    7fedd0 <MVM_interp_run@@Base+0x15170>
  7fede9:	mov    %rax,%rbx
  7fedec:	mov    %rcx,0x30(%r15)
  7fedf0:	mov    0x1a8(%r15),%rax
  7fedf7:	mov    0x68(%rax),%rax
  7fedfb:	movzwl 0x4(%r12),%ecx
  7fee01:	mov    (%rax,%rcx,8),%rax
  7fee05:	mov    %rax,0x10(%rbx)
  7fee09:	mov    %bp,0xe(%rbx)
  7fee0d:	mov    (%r15),%eax
  7fee10:	mov    %eax,0x8(%rbx)
  7fee13:	mov    0x28(%rsp),%rax
  7fee18:	movzwl 0x6(%rax),%ebp
  7fee1c:	mov    0x30(%rsp),%rcx
  7fee21:	movzwl 0x8(%rax),%eax
  7fee25:	mov    (%rcx,%rax,8),%r12
  7fee29:	movslq %r12d,%rax
  7fee2c:	cmp    %r12,%rax
  7fee2f:	jne    7fee50 <MVM_interp_run@@Base+0x151f0>
  7fee31:	shl    $0x20,%r12
  7fee35:	mov    $0xffffffff,%eax
  7fee3a:	or     %rax,%r12
  7fee3d:	mov    %r12,%rax
  7fee40:	jmp    7fee90 <MVM_interp_run@@Base+0x15230>
  7fee42:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fee50:	mov    0x70(%rsp),%rax
  7fee55:	mov    (%rax),%rdi
  7fee58:	mov    0x18(%rdi),%rax
  7fee5c:	mov    0x10(%rax),%r14
  7fee60:	mov    0x28(%rax),%rdx
  7fee64:	test   %r14,%r14
  7fee67:	je     7feece <MVM_interp_run@@Base+0x1526e>
  7fee69:	add    $0x10001,%rdx
  7fee70:	mov    (%r14),%rsi
  7fee73:	mov    %rsi,0x10(%rax)
  7fee77:	mov    %rdx,0x28(%rax)
  7fee7b:	mov    %r14,%rdi
  7fee7e:	mov    %r12,%rsi
  7fee81:	vzeroupper
  7fee84:	call   9ced00 <mp_init_i64@plt>
  7fee89:	test   %eax,%eax
  7fee8b:	jne    7feef9 <MVM_interp_run@@Base+0x15299>
  7fee8d:	mov    %r14,%rax
  7fee90:	mov    %ebp,%ecx
  7fee92:	mov    %rax,(%rbx,%rcx,1)
  7fee96:	mov    0x30(%rsp),%rax
  7fee9b:	mov    0x28(%rsp),%rcx
  7feea0:	movzwl (%rcx),%ecx
  7feea3:	mov    %rbx,(%rax,%rcx,8)
  7feea7:	mov    0x28(%rsp),%rax
  7feeac:	lea    0xa(%rax),%rcx
  7feeb0:	add    $0xc,%rax
  7feeb4:	mov    %rax,%r12
  7feeb7:	lea    0x1d58d2(%rip),%rbp        # 9d4790 <MVM_zig_repr_ops@@Base+0xc48>
  7feebe:	movzwl (%rcx),%eax
  7feec1:	mov    %r12,0x28(%rsp)
  7feec6:	mov    %eax,%r13d
  7feec9:	jmp    *0x0(%rbp,%r13,8)
  7feece:	xor    %eax,%eax
  7feed0:	mov    %eax,%ecx
  7feed2:	mov    $0x18,%esi
  7feed7:	mov    %rcx,%rdx
  7feeda:	vzeroupper
  7feedd:	call   9d2750 <_mi_malloc_generic@plt>
  7feee2:	mov    %rax,%r14
  7feee5:	test   %rax,%rax
  7feee8:	jne    7fee7b <MVM_interp_run@@Base+0x1521b>
  7feeea:	mov    $0x18,%edi
  7feeef:	call   9ccab0 <MVM_malloc_after_null@plt>
  7feef4:	mov    %rax,%r14
  7feef7:	jmp    7fee7b <MVM_interp_run@@Base+0x1521b>
  7feef9:	mov    %eax,%ebp
  7feefb:	mov    %r14,%rdi
  7feefe:	call   9cca80 <mi_free@plt>
  7fef03:	mov    %ebp,%edi
  7fef05:	call   9cec40 <mp_error_to_string@plt>
  7fef0a:	mov    %rax,%rcx
  7fef0d:	lea    -0x5b1d8e(%rip),%rsi        # 24d186 <MVM_running_threads_context@@Base+0x20d15e>
  7fef14:	xor    %eax,%eax
  7fef16:	mov    %r15,%rdi
  7fef19:	mov    %r12,%rdx
  7fef1c:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7fef21:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fef30:	movzwl 0x2(%r12),%ebp
  7fef36:	cmpq   $0x0,0x40(%r15)
  7fef3b:	je     7fef48 <MVM_interp_run@@Base+0x152e8>
  7fef3d:	mov    %r15,%rdi
  7fef40:	vzeroupper
  7fef43:	call   7ab4b0 <MVMP6str_get_str@@Base+0xf00>
  7fef48:	test   %bp,%bp
  7fef4b:	je     800363 <MVM_interp_run@@Base+0x16703>
  7fef51:	movzwl %bp,%eax
  7fef54:	mov    %eax,%ebx
  7fef56:	mov    0x30(%r15),%rax
  7fef5a:	lea    (%rbx,%rax,1),%rcx
  7fef5e:	cmp    0x38(%r15),%rcx
  7fef62:	jb     7fef89 <MVM_interp_run@@Base+0x15329>
  7fef64:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fef70:	mov    %r15,%rdi
  7fef73:	vzeroupper
  7fef76:	call   7ab8b0 <MVMP6str_get_str@@Base+0x1300>
  7fef7b:	mov    0x30(%r15),%rax
  7fef7f:	lea    (%rbx,%rax,1),%rcx
  7fef83:	cmp    0x38(%r15),%rcx
  7fef87:	jae    7fef70 <MVM_interp_run@@Base+0x15310>
  7fef89:	mov    %rax,%rbx
  7fef8c:	mov    %rcx,0x30(%r15)
  7fef90:	mov    0x1a8(%r15),%rax
  7fef97:	mov    0x68(%rax),%rax
  7fef9b:	movzwl 0x4(%r12),%ecx
  7fefa1:	mov    (%rax,%rcx,8),%rax
  7fefa5:	mov    %rax,0x10(%rbx)
  7fefa9:	mov    %bp,0xe(%rbx)
  7fefad:	mov    (%r15),%eax
  7fefb0:	mov    %eax,0x8(%rbx)
  7fefb3:	mov    0x28(%rsp),%rax
  7fefb8:	movzwl 0x6(%rax),%ebp
  7fefbc:	mov    0x30(%rsp),%rcx
  7fefc1:	movzwl 0x8(%rax),%eax
  7fefc5:	mov    (%rcx,%rax,8),%r12
  7fefc9:	mov    $0xffffffff,%ecx
  7fefce:	lea    -0x7fffffff(%rcx),%rax
  7fefd5:	cmp    %rax,%r12
  7fefd8:	jae    7feff0 <MVM_interp_run@@Base+0x15390>
  7fefda:	shl    $0x20,%r12
  7fefde:	or     %rcx,%r12
  7fefe1:	mov    %r12,%rax
  7fefe4:	jmp    7ff030 <MVM_interp_run@@Base+0x153d0>
  7fefe6:	cs nopw 0x0(%rax,%rax,1)
  7feff0:	mov    0x70(%rsp),%rax
  7feff5:	mov    (%rax),%rdi
  7feff8:	mov    0x18(%rdi),%rax
  7feffc:	mov    0x10(%rax),%r14
  7ff000:	mov    0x28(%rax),%rdx
  7ff004:	test   %r14,%r14
  7ff007:	je     7ff06e <MVM_interp_run@@Base+0x1540e>
  7ff009:	add    $0x10001,%rdx
  7ff010:	mov    (%r14),%rsi
  7ff013:	mov    %rsi,0x10(%rax)
  7ff017:	mov    %rdx,0x28(%rax)
  7ff01b:	mov    %r14,%rdi
  7ff01e:	mov    %r12,%rsi
  7ff021:	vzeroupper
  7ff024:	call   9ced50 <mp_init_u64@plt>
  7ff029:	test   %eax,%eax
  7ff02b:	jne    7ff099 <MVM_interp_run@@Base+0x15439>
  7ff02d:	mov    %r14,%rax
  7ff030:	mov    %ebp,%ecx
  7ff032:	mov    %rax,(%rbx,%rcx,1)
  7ff036:	mov    0x30(%rsp),%rax
  7ff03b:	mov    0x28(%rsp),%rcx
  7ff040:	movzwl (%rcx),%ecx
  7ff043:	mov    %rbx,(%rax,%rcx,8)
  7ff047:	mov    0x28(%rsp),%rax
  7ff04c:	lea    0xa(%rax),%rcx
  7ff050:	add    $0xc,%rax
  7ff054:	mov    %rax,%r12
  7ff057:	lea    0x1d5732(%rip),%rbp        # 9d4790 <MVM_zig_repr_ops@@Base+0xc48>
  7ff05e:	movzwl (%rcx),%eax
  7ff061:	mov    %r12,0x28(%rsp)
  7ff066:	mov    %eax,%r13d
  7ff069:	jmp    *0x0(%rbp,%r13,8)
  7ff06e:	xor    %eax,%eax
  7ff070:	mov    %eax,%ecx
  7ff072:	mov    $0x18,%esi
  7ff077:	mov    %rcx,%rdx
  7ff07a:	vzeroupper
  7ff07d:	call   9d2750 <_mi_malloc_generic@plt>
  7ff082:	mov    %rax,%r14
  7ff085:	test   %rax,%rax
  7ff088:	jne    7ff01b <MVM_interp_run@@Base+0x153bb>
  7ff08a:	mov    $0x18,%edi
  7ff08f:	call   9ccab0 <MVM_malloc_after_null@plt>
  7ff094:	mov    %rax,%r14
  7ff097:	jmp    7ff01b <MVM_interp_run@@Base+0x153bb>
  7ff099:	mov    %eax,%ebp
  7ff09b:	mov    %r14,%rdi
  7ff09e:	call   9cca80 <mi_free@plt>
  7ff0a3:	mov    %ebp,%edi
  7ff0a5:	call   9cec40 <mp_error_to_string@plt>
  7ff0aa:	mov    %rax,%rcx
  7ff0ad:	lea    -0x5b1fa9(%rip),%rsi        # 24d10b <MVM_running_threads_context@@Base+0x20d0e3>
  7ff0b4:	jmp    7fef14 <MVM_interp_run@@Base+0x152b4>
  7ff0b9:	mov    0x30(%rsp),%rax
  7ff0be:	movzwl 0x8(%r12),%ecx
  7ff0c4:	mov    (%rax,%rcx,8),%rbx
  7ff0c8:	lea    0x1(%rbx),%rcx
  7ff0cc:	cmp    $0xf,%rcx
  7ff0d0:	jbe    7ff19a <MVM_interp_run@@Base+0x1553a>
  7ff0d6:	movzwl 0x2(%r12),%ebp
  7ff0dc:	cmpq   $0x0,0x40(%r15)
  7ff0e1:	je     7ff0ee <MVM_interp_run@@Base+0x1548e>
  7ff0e3:	mov    %r15,%rdi
  7ff0e6:	vzeroupper
  7ff0e9:	call   7ab4b0 <MVMP6str_get_str@@Base+0xf00>
  7ff0ee:	test   %bp,%bp
  7ff0f1:	je     800363 <MVM_interp_run@@Base+0x16703>
  7ff0f7:	movzwl %bp,%eax
  7ff0fa:	mov    %eax,%r14d
  7ff0fd:	mov    0x30(%r15),%rax
  7ff101:	lea    (%r14,%rax,1),%rcx
  7ff105:	cmp    0x38(%r15),%rcx
  7ff109:	jb     7ff129 <MVM_interp_run@@Base+0x154c9>
  7ff10b:	nopl   0x0(%rax,%rax,1)
  7ff110:	mov    %r15,%rdi
  7ff113:	vzeroupper
  7ff116:	call   7ab8b0 <MVMP6str_get_str@@Base+0x1300>
  7ff11b:	mov    0x30(%r15),%rax
  7ff11f:	lea    (%r14,%rax,1),%rcx
  7ff123:	cmp    0x38(%r15),%rcx
  7ff127:	jae    7ff110 <MVM_interp_run@@Base+0x154b0>
  7ff129:	mov    %rax,%rdx
  7ff12c:	mov    %rcx,0x30(%r15)
  7ff130:	mov    0x1a8(%r15),%rax
  7ff137:	mov    0x68(%rax),%rax
  7ff13b:	movzwl 0x4(%r12),%ecx
  7ff141:	mov    (%rax,%rcx,8),%rax
  7ff145:	mov    %rax,0x10(%rdx)
  7ff149:	mov    %bp,0xe(%rdx)
  7ff14d:	mov    (%r15),%eax
  7ff150:	mov    %eax,0x8(%rdx)
  7ff153:	mov    0x28(%rsp),%r12
  7ff158:	movzwl 0x6(%r12),%eax
  7ff15e:	mov    %rbx,(%rdx,%rax,1)
  7ff162:	mov    0x30(%rsp),%rax
  7ff167:	mov    %rdx,%rcx
  7ff16a:	lea    0x1d561f(%rip),%rbp        # 9d4790 <MVM_zig_repr_ops@@Base+0xc48>
  7ff171:	movzwl (%r12),%edx
  7ff176:	mov    %rcx,(%rax,%rdx,8)
  7ff17a:	mov    0x28(%rsp),%rax
  7ff17f:	lea    0xc(%rax),%rcx
  7ff183:	add    $0xe,%rax
  7ff187:	mov    %rax,%r12
  7ff18a:	movzwl (%rcx),%eax
  7ff18d:	mov    %r12,0x28(%rsp)
  7ff192:	mov    %eax,%r13d
  7ff195:	jmp    *0x0(%rbp,%r13,8)
  7ff19a:	movswq 0xa(%r12),%rcx
  7ff1a0:	mov    0x10(%r15),%rdx
  7ff1a4:	shl    $0x7,%rcx
  7ff1a8:	add    0x538(%rdx),%rcx
  7ff1af:	mov    0x28(%rcx,%rbx,8),%rcx
  7ff1b4:	movzwl (%r12),%edx
  7ff1b9:	mov    %rcx,(%rax,%rdx,8)
  7ff1bd:	mov    0x28(%rsp),%rax
  7ff1c2:	lea    0xc(%rax),%rcx
  7ff1c6:	add    $0xe,%rax
  7ff1ca:	mov    %rax,%r12
  7ff1cd:	movzwl (%rcx),%eax
  7ff1d0:	mov    %r12,0x28(%rsp)
  7ff1d5:	mov    %eax,%r13d
  7ff1d8:	jmp    *0x0(%rbp,%r13,8)
  7ff1dd:	mov    0x30(%rsp),%rax
  7ff1e2:	movzwl 0x8(%r12),%ecx
  7ff1e8:	mov    (%rax,%rcx,8),%rbx
  7ff1ec:	cmp    $0xe,%rbx
  7ff1f0:	jbe    7ff19a <MVM_interp_run@@Base+0x1553a>
  7ff1f2:	movzwl 0x2(%r12),%ebp
  7ff1f8:	cmpq   $0x0,0x40(%r15)
  7ff1fd:	je     7ff20a <MVM_interp_run@@Base+0x155aa>
  7ff1ff:	mov    %r15,%rdi
  7ff202:	vzeroupper
  7ff205:	call   7ab4b0 <MVMP6str_get_str@@Base+0xf00>
  7ff20a:	test   %bp,%bp
  7ff20d:	je     800363 <MVM_interp_run@@Base+0x16703>
  7ff213:	movzwl %bp,%eax
  7ff216:	mov    %eax,%r14d
  7ff219:	mov    0x30(%r15),%rax
  7ff21d:	lea    (%r14,%rax,1),%rcx
  7ff221:	cmp    0x38(%r15),%rcx
  7ff225:	jb     7ff129 <MVM_interp_run@@Base+0x154c9>
  7ff22b:	nopl   0x0(%rax,%rax,1)
  7ff230:	mov    %r15,%rdi
  7ff233:	vzeroupper
  7ff236:	call   7ab8b0 <MVMP6str_get_str@@Base+0x1300>
  7ff23b:	mov    0x30(%r15),%rax
  7ff23f:	lea    (%r14,%rax,1),%rcx
  7ff243:	cmp    0x38(%r15),%rcx
  7ff247:	jae    7ff230 <MVM_interp_run@@Base+0x155d0>
  7ff249:	jmp    7ff129 <MVM_interp_run@@Base+0x154c9>
  7ff24e:	xchg   %ax,%ax
  7ff250:	mov    0x30(%rsp),%rax
  7ff255:	movzwl 0x8(%r12),%ecx
  7ff25b:	mov    (%rax,%rcx,8),%r13
  7ff25f:	lea    0x1(%r13),%rcx
  7ff263:	cmp    $0xf,%rcx
  7ff267:	ja     7ff2b0 <MVM_interp_run@@Base+0x15650>
  7ff269:	movswq 0xa(%r12),%rcx
  7ff26f:	mov    0x10(%r15),%rdx
  7ff273:	shl    $0x7,%rcx
  7ff277:	add    0x538(%rdx),%rcx
  7ff27e:	mov    0x28(%rcx,%r13,8),%rbx
  7ff283:	movzwl (%r12),%ecx
  7ff288:	mov    %rbx,(%rax,%rcx,8)
  7ff28c:	mov    0x28(%rsp),%rax
  7ff291:	lea    0xc(%rax),%rcx
  7ff295:	add    $0xe,%rax
  7ff299:	mov    %rax,%r12
  7ff29c:	movzwl (%rcx),%eax
  7ff29f:	mov    %r12,0x28(%rsp)
  7ff2a4:	mov    %eax,%r13d
  7ff2a7:	jmp    *0x0(%rbp,%r13,8)
  7ff2ac:	nopl   0x0(%rax)
  7ff2b0:	movzwl 0x2(%r12),%ebp
  7ff2b6:	cmpq   $0x0,0x40(%r15)
  7ff2bb:	je     7ff2c8 <MVM_interp_run@@Base+0x15668>
  7ff2bd:	mov    %r15,%rdi
  7ff2c0:	vzeroupper
  7ff2c3:	call   7ab4b0 <MVMP6str_get_str@@Base+0xf00>
  7ff2c8:	test   %bp,%bp
  7ff2cb:	je     800363 <MVM_interp_run@@Base+0x16703>
  7ff2d1:	movzwl %bp,%eax
  7ff2d4:	mov    %eax,%ebx
  7ff2d6:	mov    0x30(%r15),%rax
  7ff2da:	lea    (%rbx,%rax,1),%rcx
  7ff2de:	cmp    0x38(%r15),%rcx
  7ff2e2:	jb     7ff309 <MVM_interp_run@@Base+0x156a9>
  7ff2e4:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ff2f0:	mov    %r15,%rdi
  7ff2f3:	vzeroupper
  7ff2f6:	call   7ab8b0 <MVMP6str_get_str@@Base+0x1300>
  7ff2fb:	mov    0x30(%r15),%rax
  7ff2ff:	lea    (%rbx,%rax,1),%rcx
  7ff303:	cmp    0x38(%r15),%rcx
  7ff307:	jae    7ff2f0 <MVM_interp_run@@Base+0x15690>
  7ff309:	mov    %rax,%rbx
  7ff30c:	mov    %rcx,0x30(%r15)
  7ff310:	mov    0x1a8(%r15),%rax
  7ff317:	mov    0x68(%rax),%rax
  7ff31b:	movzwl 0x4(%r12),%ecx
  7ff321:	mov    (%rax,%rcx,8),%rax
  7ff325:	mov    %rax,0x10(%rbx)
  7ff329:	mov    %bp,0xe(%rbx)
  7ff32d:	mov    (%r15),%eax
  7ff330:	mov    %eax,0x8(%rbx)
  7ff333:	mov    0x28(%rsp),%rax
  7ff338:	movzwl 0x6(%rax),%ebp
  7ff33c:	movslq %r13d,%rax
  7ff33f:	cmp    %r13,%rax
  7ff342:	jne    7ff360 <MVM_interp_run@@Base+0x15700>
  7ff344:	shl    $0x20,%r13
  7ff348:	mov    $0xffffffff,%eax
  7ff34d:	or     %rax,%r13
  7ff350:	mov    %r13,%rax
  7ff353:	jmp    7ff3a0 <MVM_interp_run@@Base+0x15740>
  7ff355:	data16 cs nopw 0x0(%rax,%rax,1)
  7ff360:	mov    0x70(%rsp),%rax
  7ff365:	mov    (%rax),%rdi
  7ff368:	mov    0x18(%rdi),%rax
  7ff36c:	mov    0x10(%rax),%r14
  7ff370:	mov    0x28(%rax),%rdx
  7ff374:	test   %r14,%r14
  7ff377:	je     7ff3e0 <MVM_interp_run@@Base+0x15780>
  7ff379:	add    $0x10001,%rdx
  7ff380:	mov    (%r14),%rsi
  7ff383:	mov    %rsi,0x10(%rax)
  7ff387:	mov    %rdx,0x28(%rax)
  7ff38b:	mov    %r14,%rdi
  7ff38e:	mov    %r13,%rsi
  7ff391:	vzeroupper
  7ff394:	call   9ced00 <mp_init_i64@plt>
  7ff399:	test   %eax,%eax
  7ff39b:	jne    7ff40b <MVM_interp_run@@Base+0x157ab>
  7ff39d:	mov    %r14,%rax
  7ff3a0:	mov    %ebp,%ecx
  7ff3a2:	mov    %rax,(%rbx,%rcx,1)
  7ff3a6:	mov    0x30(%rsp),%rax
  7ff3ab:	mov    0x28(%rsp),%r12
  7ff3b0:	lea    0x1d53d9(%rip),%rbp        # 9d4790 <MVM_zig_repr_ops@@Base+0xc48>
  7ff3b7:	movzwl (%r12),%ecx
  7ff3bc:	mov    %rbx,(%rax,%rcx,8)
  7ff3c0:	mov    0x28(%rsp),%rax
  7ff3c5:	lea    0xc(%rax),%rcx
  7ff3c9:	add    $0xe,%rax
  7ff3cd:	mov    %rax,%r12
  7ff3d0:	movzwl (%rcx),%eax
  7ff3d3:	mov    %r12,0x28(%rsp)
  7ff3d8:	mov    %eax,%r13d
  7ff3db:	jmp    *0x0(%rbp,%r13,8)
  7ff3e0:	xor    %eax,%eax
  7ff3e2:	mov    %eax,%ecx
  7ff3e4:	mov    $0x18,%esi
  7ff3e9:	mov    %rcx,%rdx
  7ff3ec:	vzeroupper
  7ff3ef:	call   9d2750 <_mi_malloc_generic@plt>
  7ff3f4:	mov    %rax,%r14
  7ff3f7:	test   %rax,%rax
  7ff3fa:	jne    7ff38b <MVM_interp_run@@Base+0x1572b>
  7ff3fc:	mov    $0x18,%edi
  7ff401:	call   9ccab0 <MVM_malloc_after_null@plt>
  7ff406:	mov    %rax,%r14
  7ff409:	jmp    7ff38b <MVM_interp_run@@Base+0x1572b>
  7ff40b:	mov    %eax,%ebp
  7ff40d:	mov    %r14,%rdi
  7ff410:	call   9cca80 <mi_free@plt>
  7ff415:	mov    %ebp,%edi
  7ff417:	call   9cec40 <mp_error_to_string@plt>
  7ff41c:	mov    %rax,%rcx
  7ff41f:	lea    -0x5b22a0(%rip),%rsi        # 24d186 <MVM_running_threads_context@@Base+0x20d15e>
  7ff426:	xor    %eax,%eax
  7ff428:	mov    %r15,%rdi
  7ff42b:	mov    %r13,%rdx
  7ff42e:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7ff433:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ff440:	mov    0x30(%rsp),%rax
  7ff445:	movzwl 0x8(%r12),%ecx
  7ff44b:	mov    (%rax,%rcx,8),%r13
  7ff44f:	cmp    $0xe,%r13
  7ff453:	ja     7ff4a0 <MVM_interp_run@@Base+0x15840>
  7ff455:	movswq 0xa(%r12),%rcx
  7ff45b:	mov    0x10(%r15),%rdx
  7ff45f:	shl    $0x7,%rcx
  7ff463:	add    0x538(%rdx),%rcx
  7ff46a:	mov    0x28(%rcx,%r13,8),%rbx
  7ff46f:	movzwl (%r12),%ecx
  7ff474:	mov    %rbx,(%rax,%rcx,8)
  7ff478:	mov    0x28(%rsp),%rax
  7ff47d:	lea    0xc(%rax),%rcx
  7ff481:	add    $0xe,%rax
  7ff485:	mov    %rax,%r12
  7ff488:	movzwl (%rcx),%eax
  7ff48b:	mov    %r12,0x28(%rsp)
  7ff490:	mov    %eax,%r13d
  7ff493:	jmp    *0x0(%rbp,%r13,8)
  7ff498:	nopl   0x0(%rax,%rax,1)
  7ff4a0:	movzwl 0x2(%r12),%ebp
  7ff4a6:	cmpq   $0x0,0x40(%r15)
  7ff4ab:	je     7ff4b8 <MVM_interp_run@@Base+0x15858>
  7ff4ad:	mov    %r15,%rdi
  7ff4b0:	vzeroupper
  7ff4b3:	call   7ab4b0 <MVMP6str_get_str@@Base+0xf00>
  7ff4b8:	test   %bp,%bp
  7ff4bb:	je     800363 <MVM_interp_run@@Base+0x16703>
  7ff4c1:	movzwl %bp,%eax
  7ff4c4:	mov    %eax,%ebx
  7ff4c6:	mov    0x30(%r15),%rax
  7ff4ca:	lea    (%rbx,%rax,1),%rcx
  7ff4ce:	cmp    0x38(%r15),%rcx
  7ff4d2:	jb     7ff4f9 <MVM_interp_run@@Base+0x15899>
  7ff4d4:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ff4e0:	mov    %r15,%rdi
  7ff4e3:	vzeroupper
  7ff4e6:	call   7ab8b0 <MVMP6str_get_str@@Base+0x1300>
  7ff4eb:	mov    0x30(%r15),%rax
  7ff4ef:	lea    (%rbx,%rax,1),%rcx
  7ff4f3:	cmp    0x38(%r15),%rcx
  7ff4f7:	jae    7ff4e0 <MVM_interp_run@@Base+0x15880>
  7ff4f9:	mov    %rax,%rbx
  7ff4fc:	mov    %rcx,0x30(%r15)
  7ff500:	mov    0x1a8(%r15),%rax
  7ff507:	mov    0x68(%rax),%rax
  7ff50b:	movzwl 0x4(%r12),%ecx
  7ff511:	mov    (%rax,%rcx,8),%rax
  7ff515:	mov    %rax,0x10(%rbx)
  7ff519:	mov    %bp,0xe(%rbx)
  7ff51d:	mov    (%r15),%eax
  7ff520:	mov    %eax,0x8(%rbx)
  7ff523:	mov    0x28(%rsp),%rax
  7ff528:	movzwl 0x6(%rax),%ebp
  7ff52c:	mov    $0xffffffff,%ecx
  7ff531:	lea    -0x7fffffff(%rcx),%rax
  7ff538:	cmp    %rax,%r13
  7ff53b:	jae    7ff550 <MVM_interp_run@@Base+0x158f0>
  7ff53d:	shl    $0x20,%r13
  7ff541:	or     %rcx,%r13
  7ff544:	mov    %r13,%rax
  7ff547:	jmp    7ff590 <MVM_interp_run@@Base+0x15930>
  7ff549:	nopl   0x0(%rax)
  7ff550:	mov    0x70(%rsp),%rax
  7ff555:	mov    (%rax),%rdi
  7ff558:	mov    0x18(%rdi),%rax
  7ff55c:	mov    0x10(%rax),%r14
  7ff560:	mov    0x28(%rax),%rdx
  7ff564:	test   %r14,%r14
  7ff567:	je     7ff5d0 <MVM_interp_run@@Base+0x15970>
  7ff569:	add    $0x10001,%rdx
  7ff570:	mov    (%r14),%rsi
  7ff573:	mov    %rsi,0x10(%rax)
  7ff577:	mov    %rdx,0x28(%rax)
  7ff57b:	mov    %r14,%rdi
  7ff57e:	mov    %r13,%rsi
  7ff581:	vzeroupper
  7ff584:	call   9ced50 <mp_init_u64@plt>
  7ff589:	test   %eax,%eax
  7ff58b:	jne    7ff5fb <MVM_interp_run@@Base+0x1599b>
  7ff58d:	mov    %r14,%rax
  7ff590:	mov    %ebp,%ecx
  7ff592:	mov    %rax,(%rbx,%rcx,1)
  7ff596:	mov    0x30(%rsp),%rax
  7ff59b:	mov    0x28(%rsp),%r12
  7ff5a0:	lea    0x1d51e9(%rip),%rbp        # 9d4790 <MVM_zig_repr_ops@@Base+0xc48>
  7ff5a7:	movzwl (%r12),%ecx
  7ff5ac:	mov    %rbx,(%rax,%rcx,8)
  7ff5b0:	mov    0x28(%rsp),%rax
  7ff5b5:	lea    0xc(%rax),%rcx
  7ff5b9:	add    $0xe,%rax
  7ff5bd:	mov    %rax,%r12
  7ff5c0:	movzwl (%rcx),%eax
  7ff5c3:	mov    %r12,0x28(%rsp)
  7ff5c8:	mov    %eax,%r13d
  7ff5cb:	jmp    *0x0(%rbp,%r13,8)
  7ff5d0:	xor    %eax,%eax
  7ff5d2:	mov    %eax,%ecx
  7ff5d4:	mov    $0x18,%esi
  7ff5d9:	mov    %rcx,%rdx
  7ff5dc:	vzeroupper
  7ff5df:	call   9d2750 <_mi_malloc_generic@plt>
  7ff5e4:	mov    %rax,%r14
  7ff5e7:	test   %rax,%rax
  7ff5ea:	jne    7ff57b <MVM_interp_run@@Base+0x1591b>
  7ff5ec:	mov    $0x18,%edi
  7ff5f1:	call   9ccab0 <MVM_malloc_after_null@plt>
  7ff5f6:	mov    %rax,%r14
  7ff5f9:	jmp    7ff57b <MVM_interp_run@@Base+0x1591b>
  7ff5fb:	mov    %eax,%ebp
  7ff5fd:	mov    %r14,%rdi
  7ff600:	call   9cca80 <mi_free@plt>
  7ff605:	mov    %ebp,%edi
  7ff607:	call   9cec40 <mp_error_to_string@plt>
  7ff60c:	mov    %rax,%rcx
  7ff60f:	lea    -0x5b250b(%rip),%rsi        # 24d10b <MVM_running_threads_context@@Base+0x20d0e3>
  7ff616:	jmp    7ff426 <MVM_interp_run@@Base+0x157c6>
  7ff61b:	mov    0x30(%rsp),%rax
  7ff620:	movzwl 0x2(%r12),%ecx
  7ff626:	mov    (%rax,%rcx,8),%rcx
  7ff62a:	movzwl 0x4(%r12),%edx
  7ff630:	mov    (%rcx,%rdx,1),%rcx
  7ff634:	mov    (%rcx),%rcx
  7ff637:	movzwl (%r12),%edx
  7ff63c:	mov    %rcx,(%rax,%rdx,8)
  7ff640:	mov    0x28(%rsp),%rax
  7ff645:	lea    0x6(%rax),%rcx
  7ff649:	add    $0x8,%rax
  7ff64d:	mov    %rax,%r12
  7ff650:	movzwl (%rcx),%eax
  7ff653:	mov    %r12,0x28(%rsp)
  7ff658:	mov    %eax,%r13d
  7ff65b:	jmp    *0x0(%rbp,%r13,8)
  7ff660:	mov    0x30(%rsp),%rax
  7ff665:	movzwl 0x2(%r12),%ecx
  7ff66b:	mov    (%rax,%rcx,8),%rcx
  7ff66f:	movzwl 0x4(%r12),%edx
  7ff675:	mov    (%rcx,%rdx,1),%rcx
  7ff679:	vmovsd (%rcx),%xmm0
  7ff67d:	movzwl (%r12),%ecx
  7ff682:	vmovsd %xmm0,(%rax,%rcx,8)
  7ff687:	mov    0x28(%rsp),%rax
  7ff68c:	lea    0x6(%rax),%rcx
  7ff690:	add    $0x8,%rax
  7ff694:	mov    %rax,%r12
  7ff697:	movzwl (%rcx),%eax
  7ff69a:	mov    %r12,0x28(%rsp)
  7ff69f:	mov    %eax,%r13d
  7ff6a2:	jmp    *0x0(%rbp,%r13,8)
  7ff6a7:	nopw   0x0(%rax,%rax,1)
  7ff6b0:	mov    0x30(%rsp),%rax
  7ff6b5:	movzwl (%r12),%ecx
  7ff6ba:	mov    (%rax,%rcx,8),%rcx
  7ff6be:	movzwl 0x4(%r12),%edx
  7ff6c4:	movzwl 0x2(%r12),%esi
  7ff6ca:	mov    (%rax,%rsi,8),%rax
  7ff6ce:	mov    (%rcx,%rdx,1),%rcx
  7ff6d2:	mov    %rax,(%rcx)
  7ff6d5:	lea    0x6(%r12),%rax
  7ff6da:	add    $0x8,%r12
  7ff6de:	movzwl (%rax),%eax
  7ff6e1:	mov    %r12,0x28(%rsp)
  7ff6e6:	mov    %eax,%r13d
  7ff6e9:	jmp    *0x0(%rbp,%r13,8)
  7ff6ee:	xchg   %ax,%ax
  7ff6f0:	mov    0x30(%rsp),%rax
  7ff6f5:	movzwl (%r12),%ecx
  7ff6fa:	mov    (%rax,%rcx,8),%rcx
  7ff6fe:	movzwl 0x4(%r12),%edx
  7ff704:	movzwl 0x2(%r12),%esi
  7ff70a:	vmovsd (%rax,%rsi,8),%xmm0
  7ff70f:	mov    (%rcx,%rdx,1),%rax
  7ff713:	vmovsd %xmm0,(%rax)
  7ff717:	lea    0x6(%r12),%rax
  7ff71c:	add    $0x8,%r12
  7ff720:	movzwl (%rax),%eax
  7ff723:	mov    %r12,0x28(%rsp)
  7ff728:	mov    %eax,%r13d
  7ff72b:	jmp    *0x0(%rbp,%r13,8)
  7ff730:	mov    0x30(%rsp),%rcx
  7ff735:	movzwl 0x6(%r12),%eax
  7ff73b:	mov    (%rcx,%rax,8),%rax
  7ff73f:	mov    0x20(%rax),%rsi
  7ff743:	movzwl 0x2(%r12),%eax
  7ff749:	movzwl 0x4(%r12),%edx
  7ff74f:	nop
  7ff750:	dec    %dx
  7ff753:	je     7ff770 <MVM_interp_run@@Base+0x15b10>
  7ff755:	mov    0x20(%rsi),%rsi
  7ff759:	test   %rsi,%rsi
  7ff75c:	jne    7ff750 <MVM_interp_run@@Base+0x15af0>
  7ff75e:	jmp    7ff88e <MVM_interp_run@@Base+0x15c2e>
  7ff763:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ff770:	mov    0x10(%rsi),%rdx
  7ff774:	mov    (%rdx,%rax,8),%rdx
  7ff778:	test   %rdx,%rdx
  7ff77b:	je     7ff7b0 <MVM_interp_run@@Base+0x15b50>
  7ff77d:	movzwl (%r12),%eax
  7ff782:	mov    %rdx,(%rcx,%rax,8)
  7ff786:	mov    0x28(%rsp),%rax
  7ff78b:	lea    0x8(%rax),%rcx
  7ff78f:	add    $0xa,%rax
  7ff793:	mov    %rax,%r12
  7ff796:	movzwl (%rcx),%eax
  7ff799:	mov    %r12,0x28(%rsp)
  7ff79e:	mov    %eax,%r13d
  7ff7a1:	jmp    *0x0(%rbp,%r13,8)
  7ff7a6:	cs nopw 0x0(%rax,%rax,1)
  7ff7b0:	mov    %eax,%edx
  7ff7b2:	mov    %r15,%rdi
  7ff7b5:	vzeroupper
  7ff7b8:	call   9cfb90 <MVM_frame_vivify_lexical@plt>
  7ff7bd:	mov    0x30(%rsp),%rcx
  7ff7c2:	mov    0x28(%rsp),%r12
  7ff7c7:	mov    %rax,%rdx
  7ff7ca:	movzwl (%r12),%eax
  7ff7cf:	mov    %rdx,(%rcx,%rax,8)
  7ff7d3:	mov    0x28(%rsp),%rax
  7ff7d8:	lea    0x8(%rax),%rcx
  7ff7dc:	add    $0xa,%rax
  7ff7e0:	mov    %rax,%r12
  7ff7e3:	movzwl (%rcx),%eax
  7ff7e6:	mov    %r12,0x28(%rsp)
  7ff7eb:	mov    %eax,%r13d
  7ff7ee:	jmp    *0x0(%rbp,%r13,8)
  7ff7f3:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ff800:	mov    0x30(%rsp),%rax
  7ff805:	movzwl 0x6(%r12),%ecx
  7ff80b:	mov    (%rax,%rcx,8),%rcx
  7ff80f:	mov    0x20(%rcx),%rcx
  7ff813:	movzwl 0x4(%r12),%edx
  7ff819:	nopl   0x0(%rax)
  7ff820:	dec    %dx
  7ff823:	je     7ff830 <MVM_interp_run@@Base+0x15bd0>
  7ff825:	mov    0x20(%rcx),%rcx
  7ff829:	test   %rcx,%rcx
  7ff82c:	jne    7ff820 <MVM_interp_run@@Base+0x15bc0>
  7ff82e:	jmp    7ff88e <MVM_interp_run@@Base+0x15c2e>
  7ff830:	movzwl (%r12),%edx
  7ff835:	mov    0x10(%rcx),%rcx
  7ff839:	movzwl 0x2(%r12),%esi
  7ff83f:	mov    (%rcx,%rsi,8),%rcx
  7ff843:	mov    %rcx,(%rax,%rdx,8)
  7ff847:	mov    0x28(%rsp),%rax
  7ff84c:	lea    0x8(%rax),%rcx
  7ff850:	add    $0xa,%rax
  7ff854:	mov    %rax,%r12
  7ff857:	movzwl (%rcx),%eax
  7ff85a:	mov    %r12,0x28(%rsp)
  7ff85f:	mov    %eax,%r13d
  7ff862:	jmp    *0x0(%rbp,%r13,8)
  7ff867:	mov    0x30(%rsp),%rax
  7ff86c:	movzwl 0x4(%r12),%ecx
  7ff872:	mov    (%rax,%rcx,8),%rcx
  7ff876:	mov    0x20(%rcx),%r13
  7ff87a:	movzwl 0x2(%r12),%ecx
  7ff880:	dec    %cx
  7ff883:	je     7ff89a <MVM_interp_run@@Base+0x15c3a>
  7ff885:	mov    0x20(%r13),%r13
  7ff889:	test   %r13,%r13
  7ff88c:	jne    7ff880 <MVM_interp_run@@Base+0x15c20>
  7ff88e:	lea    -0x59de00(%rip),%rsi        # 261a95 <MVM_running_threads_context@@Base+0x221a6d>
  7ff895:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7ff89a:	movzwl 0x6(%r12),%ecx
  7ff8a0:	mov    (%rax,%rcx,8),%rbx
  7ff8a4:	test   %rbx,%rbx
  7ff8a7:	je     7ff8df <MVM_interp_run@@Base+0x15c7f>
  7ff8a9:	movzbl 0xd(%r13),%eax
  7ff8ae:	mov    %eax,%ecx
  7ff8b0:	and    $0x2,%cl
  7ff8b3:	je     7ff8df <MVM_interp_run@@Base+0x15c7f>
  7ff8b5:	movzbl 0xd(%rbx),%ecx
  7ff8b9:	test   $0x2,%cl
  7ff8bc:	jne    7ff8df <MVM_interp_run@@Base+0x15c7f>
  7ff8be:	test   $0x4,%al
  7ff8c0:	jne    7ff8d9 <MVM_interp_run@@Base+0x15c79>
  7ff8c2:	mov    %r15,%rdi
  7ff8c5:	mov    %r13,%rsi
  7ff8c8:	vzeroupper
  7ff8cb:	call   7aaca0 <MVMP6str_get_str@@Base+0x6f0>
  7ff8d0:	movzbl 0xd(%rbx),%ecx
  7ff8d4:	mov    0x28(%rsp),%r12
  7ff8d9:	or     $0x20,%cl
  7ff8dc:	mov    %cl,0xd(%rbx)
  7ff8df:	mov    0x10(%r13),%rax
  7ff8e3:	movzwl (%r12),%ecx
  7ff8e8:	mov    %rbx,(%rax,%rcx,8)
  7ff8ec:	mov    0x28(%rsp),%rax
  7ff8f1:	lea    0x8(%rax),%rcx
  7ff8f5:	add    $0xa,%rax
  7ff8f9:	mov    %rax,%r12
  7ff8fc:	movzwl (%rcx),%eax
  7ff8ff:	mov    %r12,0x28(%rsp)
  7ff904:	mov    %eax,%r13d
  7ff907:	jmp    *0x0(%rbp,%r13,8)
  7ff90c:	nopl   0x0(%rax)
  7ff910:	mov    0x30(%rsp),%rax
  7ff915:	movzwl 0x4(%r12),%ecx
  7ff91b:	mov    (%rax,%rcx,8),%rcx
  7ff91f:	mov    0x20(%rcx),%rdx
  7ff923:	movzwl 0x2(%r12),%ecx
  7ff929:	nopl   0x0(%rax)
  7ff930:	dec    %cx
  7ff933:	je     7ff950 <MVM_interp_run@@Base+0x15cf0>
  7ff935:	mov    0x20(%rdx),%rdx
  7ff939:	test   %rdx,%rdx
  7ff93c:	jne    7ff930 <MVM_interp_run@@Base+0x15cd0>
  7ff93e:	jmp    7ff88e <MVM_interp_run@@Base+0x15c2e>
  7ff943:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ff950:	mov    0x10(%rdx),%rcx
  7ff954:	movzwl (%r12),%edx
  7ff959:	movzwl 0x6(%r12),%esi
  7ff95f:	mov    (%rax,%rsi,8),%rax
  7ff963:	mov    %rax,(%rcx,%rdx,8)
  7ff967:	mov    0x28(%rsp),%rax
  7ff96c:	lea    0x8(%rax),%rcx
  7ff970:	add    $0xa,%rax
  7ff974:	mov    %rax,%r12
  7ff977:	movzwl (%rcx),%eax
  7ff97a:	mov    %r12,0x28(%rsp)
  7ff97f:	mov    %eax,%r13d
  7ff982:	jmp    *0x0(%rbp,%r13,8)
  7ff987:	mov    0x1a8(%r15),%rax
  7ff98e:	mov    0x68(%rax),%rax
  7ff992:	movzwl 0x2(%r12),%ecx
  7ff998:	mov    (%rax,%rcx,8),%rsi
  7ff99c:	mov    0x4(%r12),%eax
  7ff9a1:	mov    0x70(%rsi),%rcx
  7ff9a5:	mov    (%rcx,%rax,8),%rcx
  7ff9a9:	test   %rcx,%rcx
  7ff9ac:	jne    7ff9c3 <MVM_interp_run@@Base+0x15d63>
  7ff9ae:	mov    %eax,%edx
  7ff9b0:	mov    %r15,%rdi
  7ff9b3:	vzeroupper
  7ff9b6:	call   9cfb20 <MVM_cu_obtain_string@plt>
  7ff9bb:	mov    0x28(%rsp),%r12
  7ff9c0:	mov    %rax,%rcx
  7ff9c3:	mov    0x30(%rsp),%rax
  7ff9c8:	jmp    7fe796 <MVM_interp_run@@Base+0x14b36>
  7ff9cd:	mov    0x1a8(%r15),%rax
  7ff9d4:	mov    0x68(%rax),%rax
  7ff9d8:	movzwl 0x2(%r12),%ecx
  7ff9de:	mov    (%rax,%rcx,8),%rsi
  7ff9e2:	mov    0x4(%r12),%rdx
  7ff9e7:	mov    0x18(%rsi),%rax
  7ff9eb:	cmp    0x10(%rax),%rdx
  7ff9ef:	setl   %cl
  7ff9f2:	test   %rdx,%rdx
  7ff9f5:	js     7ffa3a <MVM_interp_run@@Base+0x15dda>
  7ff9f7:	test   %cl,%cl
  7ff9f9:	je     7f2eb1 <MVM_interp_run@@Base+0x9251>
  7ff9ff:	mov    0x20(%rax),%rcx
  7ffa03:	mov    (%rcx,%rdx,8),%rdi
  7ffa07:	test   %rdi,%rdi
  7ffa0a:	je     7ffa27 <MVM_interp_run@@Base+0x15dc7>
  7ffa0c:	mov    0x90(%rax),%r8
  7ffa13:	mov    %rdi,%rax
  7ffa16:	test   %r8,%r8
  7ffa19:	je     7ffa87 <MVM_interp_run@@Base+0x15e27>
  7ffa1b:	mov    0xf0(%r8),%rax
  7ffa22:	test   %rax,%rax
  7ffa25:	je     7ffa34 <MVM_interp_run@@Base+0x15dd4>
  7ffa27:	mov    %r15,%rdi
  7ffa2a:	vzeroupper
  7ffa2d:	call   9d1550 <MVM_serialization_demand_object@plt>
  7ffa32:	jmp    7ffa87 <MVM_interp_run@@Base+0x15e27>
  7ffa34:	mov    (%rcx,%rdx,8),%rax
  7ffa38:	jmp    7ffa87 <MVM_interp_run@@Base+0x15e27>
  7ffa3a:	xor    %ecx,%ecx
  7ffa3c:	test   %cl,%cl
  7ffa3e:	jne    7ff9ff <MVM_interp_run@@Base+0x15d9f>
  7ffa40:	jmp    7f2eb1 <MVM_interp_run@@Base+0x9251>
  7ffa45:	mov    0x30(%rsp),%rax
  7ffa4a:	movzwl 0x2(%r12),%ecx
  7ffa50:	mov    (%rax,%rcx,8),%rsi
  7ffa54:	movzwl 0x4(%r12),%ecx
  7ffa5a:	mov    (%rax,%rcx,8),%rdx
  7ffa5e:	movzwl 0x8(%r12),%ecx
  7ffa64:	mov    (%rax,%rcx,8),%rcx
  7ffa68:	movzwl 0x6(%r12),%edi
  7ffa6e:	mov    (%rax,%rdi,8),%r8
  7ffa72:	movzwl 0xa(%r12),%edi
  7ffa78:	mov    (%rax,%rdi,8),%r9
  7ffa7c:	mov    %r15,%rdi
  7ffa7f:	vzeroupper
  7ffa82:	call   9d0900 <MVM_string_encode_to_buf_config@plt>
  7ffa87:	mov    0x30(%rsp),%rcx
  7ffa8c:	mov    0x28(%rsp),%rdx
  7ffa91:	movzwl (%rdx),%edx
  7ffa94:	mov    %rax,(%rcx,%rdx,8)
  7ffa98:	mov    0x28(%rsp),%rax
  7ffa9d:	lea    0xc(%rax),%rcx
  7ffaa1:	add    $0xe,%rax
  7ffaa5:	mov    %rax,%r12
  7ffaa8:	movzwl (%rcx),%eax
  7ffaab:	mov    %r12,0x28(%rsp)
  7ffab0:	mov    %eax,%r13d
  7ffab3:	jmp    *0x0(%rbp,%r13,8)
  7ffab8:	mov    0x1a8(%r15),%rcx
  7ffabf:	mov    0x70(%rcx),%rax
  7ffac3:	mov    0xd0(%rax),%rax
  7ffaca:	test   %rax,%rax
  7ffacd:	je     7ffb14 <MVM_interp_run@@Base+0x15eb4>
  7ffacf:	add    $0xfffffffffffffffe,%r12
  7ffad3:	mov    %r12,0x28(%rsp)
  7ffad8:	mov    0x38(%rsp),%rsi
  7ffadd:	mov    0x98(%rcx),%rdx
  7ffae4:	mov    %r15,%rdi
  7ffae7:	vzeroupper
  7ffaea:	call   *(%rax)
  7ffaec:	cmpq   $0x0,0x1a8(%r15)
  7ffaf4:	je     7eae0e <MVM_interp_run@@Base+0x11ae>
  7ffafa:	mov    0x298(%rsp),%rax
  7ffb02:	mov    (%rax),%rax
  7ffb05:	cmpb   $0xe,0x8(%rax)
  7ffb09:	jne    7fd120 <MVM_interp_run@@Base+0x134c0>
  7ffb0f:	jmp    7eae0e <MVM_interp_run@@Base+0x11ae>
  7ffb14:	lea    -0x59db71(%rip),%rsi        # 261faa <MVM_running_threads_context@@Base+0x221f82>
  7ffb1b:	xor    %eax,%eax
  7ffb1d:	mov    %r15,%rdi
  7ffb20:	vzeroupper
  7ffb23:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  7ffb28:	mov    0x30(%rsp),%rax
  7ffb2d:	movzwl 0x2(%r12),%ecx
  7ffb33:	vxorpd %xmm0,%xmm0,%xmm0
  7ffb37:	vcmpneqsd (%rax,%rcx,8),%xmm0,%xmm0
  7ffb3d:	vmovq  %xmm0,%rcx
  7ffb42:	and    $0x1,%ecx
  7ffb45:	movzwl (%r12),%edx
  7ffb4a:	mov    %rcx,(%rax,%rdx,8)
  7ffb4e:	mov    0x28(%rsp),%rax
  7ffb53:	lea    0x4(%rax),%rcx
  7ffb57:	add    $0x6,%rax
  7ffb5b:	mov    %rax,%r12
  7ffb5e:	movzwl (%rcx),%eax
  7ffb61:	mov    %r12,0x28(%rsp)
  7ffb66:	mov    %eax,%r13d
  7ffb69:	jmp    *0x0(%rbp,%r13,8)
  7ffb6e:	mov    0x30(%rsp),%rax
  7ffb73:	movzwl 0x2(%r12),%ecx
  7ffb79:	mov    (%rax,%rcx,8),%rcx
  7ffb7d:	cmpl   $0x4,0x18(%rcx)
  7ffb81:	jae    7ffbbd <MVM_interp_run@@Base+0x15f5d>
  7ffb83:	mov    0x28(%rcx),%rdx
  7ffb87:	inc    %rdx
  7ffb8a:	cmp    0x30(%rcx),%rdx
  7ffb8e:	setl   %cl
  7ffb91:	movzbl %cl,%ecx
  7ffb94:	movzwl (%r12),%edx
  7ffb99:	mov    %rcx,(%rax,%rdx,8)
  7ffb9d:	mov    0x28(%rsp),%rax
  7ffba2:	lea    0x4(%rax),%rcx
  7ffba6:	add    $0x6,%rax
  7ffbaa:	mov    %rax,%r12
  7ffbad:	movzwl (%rcx),%eax
  7ffbb0:	mov    %r12,0x28(%rsp)
  7ffbb5:	mov    %eax,%r13d
  7ffbb8:	jmp    *0x0(%rbp,%r13,8)
  7ffbbd:	jne    7ffbc8 <MVM_interp_run@@Base+0x15f68>
  7ffbbf:	cmpl   $0x0,0x2c(%rcx)
  7ffbc3:	setne  %cl
  7ffbc6:	jmp    7ffb91 <MVM_interp_run@@Base+0x15f31>
  7ffbc8:	lea    -0x59b9e0(%rip),%rsi        # 2641ef <MVM_running_threads_context@@Base+0x2241c7>
  7ffbcf:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  7ffbd4:	mov    0x30(%rsp),%rax
  7ffbd9:	movzwl 0x2(%r12),%ecx
  7ffbdf:	mov    (%rax,%rcx,8),%rcx
  7ffbe3:	mov    0x28(%rcx),%rdx
  7ffbe7:	inc    %rdx
  7ffbea:	xor    %esi,%esi
  7ffbec:	cmp    0x30(%rcx),%rdx
  7ffbf0:	setl   %cl
  7ffbf3:	mov    %cl,%sil
  7ffbf6:	mov    %esi,%ecx
  7ffbf8:	movzwl (%r12),%edx
  7ffbfd:	mov    %rcx,(%rax,%rdx,8)
  7ffc01:	mov    0x28(%rsp),%rax
  7ffc06:	lea    0x4(%rax),%rcx
  7ffc0a:	add    $0x6,%rax
  7ffc0e:	mov    %rax,%r12
  7ffc11:	movzwl (%rcx),%eax
  7ffc14:	mov    %r12,0x28(%rsp)
  7ffc19:	mov    %eax,%r13d
  7ffc1c:	jmp    *0x0(%rbp,%r13,8)
  7ffc21:	mov    0x30(%rsp),%rax
  7ffc26:	movzwl 0x2(%r12),%ecx
  7ffc2c:	mov    (%rax,%rcx,8),%rcx
  7ffc30:	xor    %edx,%edx
  7ffc32:	cmpl   $0x0,0x2c(%rcx)
  7ffc36:	setne  %cl
  7ffc39:	mov    %cl,%dl
  7ffc3b:	mov    %edx,%ecx
  7ffc3d:	movzwl (%r12),%edx
  7ffc42:	mov    %rcx,(%rax,%rdx,8)
  7ffc46:	mov    0x28(%rsp),%rax
  7ffc4b:	lea    0x4(%rax),%rcx
  7ffc4f:	add    $0x6,%rax
  7ffc53:	mov    %rax,%r12
  7ffc56:	movzwl (%rcx),%eax
  7ffc59:	mov    %r12,0x28(%rsp)
  7ffc5e:	mov    %eax,%r13d
  7ffc61:	jmp    *0x0(%rbp,%r13,8)
  7ffc66:	cs nopw 0x0(%rax,%rax,1)
  7ffc70:	mov    0x30(%rsp),%rax
  7ffc75:	movzwl (%r12),%ecx
  7ffc7a:	lea    (%rax,%rcx,8),%r8
  7ffc7e:	movzwl 0x2(%r12),%ecx
  7ffc84:	mov    (%rax,%rcx,8),%rsi
  7ffc88:	movzwl 0x4(%r12),%ecx
  7ffc8e:	mov    (%rax,%rcx,8),%rdx
  7ffc92:	movzwl 0x6(%r12),%ecx
  7ffc98:	mov    (%rax,%rcx,8),%rcx
  7ffc9c:	add    $0x8,%r12
  7ffca0:	mov    %r12,0x28(%rsp)
  7ffca5:	mov    0x10(%rsi),%rax
  7ffca9:	mov    0x38(%rax),%rax
  7ffcad:	mov    %r15,%rdi
  7ffcb0:	vzeroupper
  7ffcb3:	call   *0x98(%rax)
  7ffcb9:	mov    0x28(%rsp),%rax
  7ffcbe:	lea    0x2(%rax),%r12
  7ffcc2:	movzwl (%rax),%eax
  7ffcc5:	mov    %r12,0x28(%rsp)
  7ffcca:	mov    %eax,%r13d
  7ffccd:	jmp    *0x0(%rbp,%r13,8)
  7ffcd2:	mov    0x30(%rsp),%rax
  7ffcd7:	movzwl 0x2(%r12),%ecx
  7ffcdd:	mov    (%rax,%rcx,8),%rsi
  7ffce1:	mov    0x10(%rsi),%rax
  7ffce5:	mov    0x38(%rax),%rax
  7ffce9:	mov    %r15,%rdi
  7ffcec:	vzeroupper
  7ffcef:	call   *0xa0(%rax)
  7ffcf5:	jmp    7ea992 <MVM_interp_run@@Base+0xd32>
  7ffcfa:	nopw   0x0(%rax,%rax,1)
  7ffd00:	mov    0x30(%rsp),%rax
  7ffd05:	movzwl (%r12),%ecx
  7ffd0a:	mov    (%rax,%rcx,8),%rsi
  7ffd0e:	movzwl 0x2(%r12),%ecx
  7ffd14:	mov    (%rax,%rcx,8),%rdx
  7ffd18:	add    $0x4,%r12
  7ffd1c:	mov    %r12,0x28(%rsp)
  7ffd21:	mov    0x10(%rsi),%rax
  7ffd25:	mov    0x38(%rax),%rax
  7ffd29:	mov    %r15,%rdi
  7ffd2c:	vzeroupper
  7ffd2f:	call   *0xa8(%rax)
  7ffd35:	mov    0x28(%rsp),%rax
  7ffd3a:	lea    0x2(%rax),%r12
  7ffd3e:	movzwl (%rax),%eax
  7ffd41:	mov    %r12,0x28(%rsp)
  7ffd46:	mov    %eax,%r13d
  7ffd49:	jmp    *0x0(%rbp,%r13,8)
  7ffd4e:	mov    0x30(%rsp),%rcx
  7ffd53:	movzwl 0x6(%r12),%eax
  7ffd59:	mov    (%rcx,%rax,8),%rax
  7ffd5d:	mov    0x18(%rax),%rdx
  7ffd61:	add    $0x18,%rax
  7ffd65:	test   %rdx,%rdx
  7ffd68:	cmovne %rdx,%rax
  7ffd6c:	movzwl 0xa(%r12),%edx
  7ffd72:	mov    %edx,%ebx
  7ffd74:	movzwl 0x8(%r12),%edx
  7ffd7a:	mov    (%rcx,%rdx,8),%rcx
  7ffd7e:	mov    0x18(%rcx),%rdx
  7ffd82:	add    $0x18,%rcx
  7ffd86:	test   %rdx,%rdx
  7ffd89:	cmovne %rdx,%rcx
  7ffd8d:	cmpl   $0xffffffff,-0x18(%rax,%rbx,1)
  7ffd92:	jne    7ffe8e <MVM_interp_run@@Base+0x1622e>
  7ffd98:	cmpl   $0xffffffff,-0x18(%rcx,%rbx,1)
  7ffd9d:	jne    7ffe8e <MVM_interp_run@@Base+0x1622e>
  7ffda3:	movslq -0x14(%rax,%rbx,1),%rax
  7ffda8:	movslq -0x14(%rcx,%rbx,1),%r14
  7ffdad:	add    %rax,%r14
  7ffdb0:	movslq %r14d,%rax
  7ffdb3:	cmp    %r14,%rax
  7ffdb6:	jne    7ffe8e <MVM_interp_run@@Base+0x1622e>
  7ffdbc:	lea    -0xf(%r14),%rax
  7ffdc0:	cmp    $0xffffffffffffffef,%rax
  7ffdc4:	ja     7ffe6c <MVM_interp_run@@Base+0x1620c>
  7ffdca:	movzwl 0x2(%r12),%ebp
  7ffdd0:	cmpq   $0x0,0x40(%r15)
  7ffdd5:	je     7ffde2 <MVM_interp_run@@Base+0x16182>
  7ffdd7:	mov    %r15,%rdi
  7ffdda:	vzeroupper
  7ffddd:	call   7ab4b0 <MVMP6str_get_str@@Base+0xf00>
  7ffde2:	test   %bp,%bp
  7ffde5:	je     800363 <MVM_interp_run@@Base+0x16703>
  7ffdeb:	movzwl %bp,%eax
  7ffdee:	mov    %eax,%r15d
  7ffdf1:	mov    0x40(%rsp),%r13
  7ffdf6:	mov    0x30(%r13),%rax
  7ffdfa:	lea    (%r15,%rax,1),%rcx
  7ffdfe:	cmp    0x38(%r13),%rcx
  7ffe02:	jb     7ffe29 <MVM_interp_run@@Base+0x161c9>
  7ffe04:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ffe10:	mov    %r13,%rdi
  7ffe13:	vzeroupper
  7ffe16:	call   7ab8b0 <MVMP6str_get_str@@Base+0x1300>
  7ffe1b:	mov    0x30(%r13),%rax
  7ffe1f:	lea    (%r15,%rax,1),%rcx
  7ffe23:	cmp    0x38(%r13),%rcx
  7ffe27:	jae    7ffe10 <MVM_interp_run@@Base+0x161b0>
  7ffe29:	mov    %rcx,0x30(%r13)
  7ffe2d:	mov    0x1a8(%r13),%rcx
  7ffe34:	mov    0x68(%rcx),%rcx
  7ffe38:	movzwl 0x4(%r12),%edx
  7ffe3e:	mov    (%rcx,%rdx,8),%rcx
  7ffe42:	mov    %rcx,0x10(%rax)
  7ffe46:	mov    %bp,0xe(%rax)
  7ffe4a:	mov    0x0(%r13),%ecx
  7ffe4e:	mov    %ecx,0x8(%rax)
  7ffe51:	shl    $0x20,%r14
  7ffe55:	mov    $0xffffffff,%ecx
  7ffe5a:	or     %rcx,%r14
  7ffe5d:	mov    %r14,(%rax,%rbx,1)
  7ffe61:	mov    %rax,%r14
  7ffe64:	mov    %r13,%r15
  7ffe67:	jmp    7fff6e <MVM_interp_run@@Base+0x1630e>
  7ffe6c:	mov    0x10(%r15),%rax
  7ffe70:	movzwl 0xc(%r12),%ecx
  7ffe76:	shl    $0x7,%ecx
  7ffe79:	add    0x538(%rax),%rcx
  7ffe80:	mov    0x28(%rcx,%r14,8),%r14
  7ffe85:	test   %r14,%r14
  7ffe88:	jne    7fff75 <MVM_interp_run@@Base+0x16315>
  7ffe8e:	movzwl 0x2(%r12),%ebp
  7ffe94:	cmpq   $0x0,0x40(%r15)
  7ffe99:	je     7ffea6 <MVM_interp_run@@Base+0x16246>
  7ffe9b:	mov    %r15,%rdi
  7ffe9e:	vzeroupper
  7ffea1:	call   7ab4b0 <MVMP6str_get_str@@Base+0xf00>
  7ffea6:	test   %bp,%bp
  7ffea9:	je     800363 <MVM_interp_run@@Base+0x16703>
  7ffeaf:	movzwl %bp,%eax
  7ffeb2:	mov    %eax,%r14d
  7ffeb5:	mov    0x30(%r15),%rax
  7ffeb9:	lea    (%r14,%rax,1),%rcx
  7ffebd:	cmp    0x38(%r15),%rcx
  7ffec1:	jb     7ffee9 <MVM_interp_run@@Base+0x16289>
  7ffec3:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ffed0:	mov    %r15,%rdi
  7ffed3:	vzeroupper
  7ffed6:	call   7ab8b0 <MVMP6str_get_str@@Base+0x1300>
  7ffedb:	mov    0x30(%r15),%rax
  7ffedf:	lea    (%r14,%rax,1),%rcx
  7ffee3:	cmp    0x38(%r15),%rcx
  7ffee7:	jae    7ffed0 <MVM_interp_run@@Base+0x16270>
  7ffee9:	mov    %rax,%r14
  7ffeec:	mov    %rcx,0x30(%r15)
  7ffef0:	mov    0x1a8(%r15),%rax
  7ffef7:	mov    0x68(%rax),%rax
  7ffefb:	movzwl 0x4(%r12),%ecx
  7fff01:	mov    (%rax,%rcx,8),%rax
  7fff05:	mov    %rax,0x10(%r14)
  7fff09:	mov    %bp,0xe(%r14)
  7fff0e:	mov    (%r15),%eax
  7fff11:	mov    %eax,0x8(%r14)
  7fff15:	mov    0x30(%rsp),%rax
  7fff1a:	mov    0x28(%rsp),%rcx
  7fff1f:	movzwl 0x6(%rcx),%edx
  7fff23:	mov    (%rax,%rdx,8),%rdx
  7fff27:	mov    0x18(%rdx),%rsi
  7fff2b:	add    $0x18,%rdx
  7fff2f:	test   %rsi,%rsi
  7fff32:	cmovne %rsi,%rdx
  7fff36:	movzwl 0x8(%rcx),%ecx
  7fff3a:	mov    (%rax,%rcx,8),%rax
  7fff3e:	mov    0x18(%rax),%rcx
  7fff42:	add    $0x18,%rax
  7fff46:	test   %rcx,%rcx
  7fff49:	cmovne %rcx,%rax
  7fff4d:	lea    (%rdx,%rbx,1),%rsi
  7fff51:	add    $0xffffffffffffffe8,%rsi
  7fff55:	lea    (%rax,%rbx,1),%rdx
  7fff59:	add    $0xffffffffffffffe8,%rdx
  7fff5d:	mov    %rbx,%rcx
  7fff60:	add    %r14,%rcx
  7fff63:	mov    %r15,%rdi
  7fff66:	vzeroupper
  7fff69:	call   9d0980 <MVM_bigint_fallback_add@plt>
  7fff6e:	lea    0x1d481b(%rip),%rbp        # 9d4790 <MVM_zig_repr_ops@@Base+0xc48>
  7fff75:	mov    0x30(%rsp),%rax
  7fff7a:	mov    0x28(%rsp),%rcx
  7fff7f:	movzwl (%rcx),%ecx
  7fff82:	mov    %r14,(%rax,%rcx,8)
  7fff86:	mov    0x28(%rsp),%rax
  7fff8b:	lea    0xe(%rax),%rcx
  7fff8f:	add    $0x10,%rax
  7fff93:	mov    %rax,%r12
  7fff96:	movzwl (%rcx),%eax
  7fff99:	mov    %r12,0x28(%rsp)
  7fff9e:	mov    %eax,%r13d
  7fffa1:	jmp    *0x0(%rbp,%r13,8)
  7fffa6:	mov    0x30(%rsp),%rcx
  7fffab:	movzwl 0x6(%r12),%eax
  7fffb1:	mov    (%rcx,%rax,8),%rax
  7fffb5:	mov    0x18(%rax),%rdx
  7fffb9:	add    $0x18,%rax
  7fffbd:	test   %rdx,%rdx
  7fffc0:	cmovne %rdx,%rax
  7fffc4:	movzwl 0xa(%r12),%edx
  7fffca:	mov    %edx,%ebx
  7fffcc:	movzwl 0x8(%r12),%edx
  7fffd2:	mov    (%rcx,%rdx,8),%rcx
  7fffd6:	mov    0x18(%rcx),%rdx
  7fffda:	add    $0x18,%rcx
  7fffde:	test   %rdx,%rdx
  7fffe1:	cmovne %rdx,%rcx
  7fffe5:	cmpl   $0xffffffff,-0x18(%rax,%rbx,1)
  7fffea:	jne    8000a0 <MVM_interp_run@@Base+0x16440>
  7ffff0:	cmpl   $0xffffffff,-0x18(%rcx,%rbx,1)
  7ffff5:	jne    8000a0 <MVM_interp_run@@Base+0x16440>
  7ffffb:	movslq -0x14(%rax,%rbx,1),%r14
  800000:	movslq -0x14(%rcx,%rbx,1),%rax
  800005:	sub    %rax,%r14
  800008:	movslq %r14d,%rax
  80000b:	cmp    %r14,%rax
  80000e:	jne    8000a0 <MVM_interp_run@@Base+0x16440>
  800014:	lea    -0xf(%r14),%rax
  800018:	cmp    $0xffffffffffffffef,%rax
  80001c:	ja     80007e <MVM_interp_run@@Base+0x1641e>
  80001e:	movzwl 0x2(%r12),%ebp
  800024:	cmpq   $0x0,0x40(%r15)
  800029:	je     800036 <MVM_interp_run@@Base+0x163d6>
  80002b:	mov    %r15,%rdi
  80002e:	vzeroupper
  800031:	call   7ab4b0 <MVMP6str_get_str@@Base+0xf00>
  800036:	test   %bp,%bp
  800039:	je     800363 <MVM_interp_run@@Base+0x16703>
  80003f:	movzwl %bp,%eax
  800042:	mov    %eax,%r15d
  800045:	mov    0x40(%rsp),%r13
  80004a:	mov    0x30(%r13),%rax
  80004e:	lea    (%r15,%rax,1),%rcx
  800052:	cmp    0x38(%r13),%rcx
  800056:	jb     7ffe29 <MVM_interp_run@@Base+0x161c9>
  80005c:	nopl   0x0(%rax)
  800060:	mov    %r13,%rdi
  800063:	vzeroupper
  800066:	call   7ab8b0 <MVMP6str_get_str@@Base+0x1300>
  80006b:	mov    0x30(%r13),%rax
  80006f:	lea    (%r15,%rax,1),%rcx
  800073:	cmp    0x38(%r13),%rcx
  800077:	jae    800060 <MVM_interp_run@@Base+0x16400>
  800079:	jmp    7ffe29 <MVM_interp_run@@Base+0x161c9>
  80007e:	mov    0x10(%r15),%rax
  800082:	movzwl 0xc(%r12),%ecx
  800088:	shl    $0x7,%ecx
  80008b:	add    0x538(%rax),%rcx
  800092:	mov    0x28(%rcx,%r14,8),%r14
  800097:	test   %r14,%r14
  80009a:	jne    7fff75 <MVM_interp_run@@Base+0x16315>
  8000a0:	movzwl 0x2(%r12),%ebp
  8000a6:	cmpq   $0x0,0x40(%r15)
  8000ab:	je     8000b8 <MVM_interp_run@@Base+0x16458>
  8000ad:	mov    %r15,%rdi
  8000b0:	vzeroupper
  8000b3:	call   7ab4b0 <MVMP6str_get_str@@Base+0xf00>
  8000b8:	test   %bp,%bp
  8000bb:	je     800363 <MVM_interp_run@@Base+0x16703>
  8000c1:	movzwl %bp,%eax
  8000c4:	mov    %eax,%r14d
  8000c7:	mov    0x30(%r15),%rax
  8000cb:	lea    (%r14,%rax,1),%rcx
  8000cf:	cmp    0x38(%r15),%rcx
  8000d3:	jb     8000f9 <MVM_interp_run@@Base+0x16499>
  8000d5:	data16 cs nopw 0x0(%rax,%rax,1)
  8000e0:	mov    %r15,%rdi
  8000e3:	vzeroupper
  8000e6:	call   7ab8b0 <MVMP6str_get_str@@Base+0x1300>
  8000eb:	mov    0x30(%r15),%rax
  8000ef:	lea    (%r14,%rax,1),%rcx
  8000f3:	cmp    0x38(%r15),%rcx
  8000f7:	jae    8000e0 <MVM_interp_run@@Base+0x16480>
  8000f9:	mov    %rax,%r14
  8000fc:	mov    %rcx,0x30(%r15)
  800100:	mov    0x1a8(%r15),%rax
  800107:	mov    0x68(%rax),%rax
  80010b:	movzwl 0x4(%r12),%ecx
  800111:	mov    (%rax,%rcx,8),%rax
  800115:	mov    %rax,0x10(%r14)
  800119:	mov    %bp,0xe(%r14)
  80011e:	mov    (%r15),%eax
  800121:	mov    %eax,0x8(%r14)
  800125:	mov    0x30(%rsp),%rax
  80012a:	mov    0x28(%rsp),%rcx
  80012f:	movzwl 0x6(%rcx),%edx
  800133:	mov    (%rax,%rdx,8),%rdx
  800137:	mov    0x18(%rdx),%rsi
  80013b:	add    $0x18,%rdx
  80013f:	test   %rsi,%rsi
  800142:	cmovne %rsi,%rdx
  800146:	movzwl 0x8(%rcx),%ecx
  80014a:	mov    (%rax,%rcx,8),%rax
  80014e:	mov    0x18(%rax),%rcx
  800152:	add    $0x18,%rax
  800156:	test   %rcx,%rcx
  800159:	cmovne %rcx,%rax
  80015d:	lea    (%rdx,%rbx,1),%rsi
  800161:	add    $0xffffffffffffffe8,%rsi
  800165:	lea    (%rax,%rbx,1),%rdx
  800169:	add    $0xffffffffffffffe8,%rdx
  80016d:	mov    %rbx,%rcx
  800170:	add    %r14,%rcx
  800173:	mov    %r15,%rdi
  800176:	vzeroupper
  800179:	call   9d0990 <MVM_bigint_fallback_sub@plt>
  80017e:	jmp    7fff6e <MVM_interp_run@@Base+0x1630e>
  800183:	mov    0x30(%rsp),%rcx
  800188:	movzwl 0x6(%r12),%eax
  80018e:	mov    (%rcx,%rax,8),%rax
  800192:	mov    0x18(%rax),%rdx
  800196:	add    $0x18,%rax
  80019a:	test   %rdx,%rdx
  80019d:	cmovne %rdx,%rax
  8001a1:	movzwl 0xa(%r12),%edx
  8001a7:	mov    %edx,%ebx
  8001a9:	movzwl 0x8(%r12),%edx
  8001af:	mov    (%rcx,%rdx,8),%rcx
  8001b3:	mov    0x18(%rcx),%rdx
  8001b7:	add    $0x18,%rcx
  8001bb:	test   %rdx,%rdx
  8001be:	cmovne %rdx,%rcx
  8001c2:	cmpl   $0xffffffff,-0x18(%rax,%rbx,1)
  8001c7:	jne    800280 <MVM_interp_run@@Base+0x16620>
  8001cd:	cmpl   $0xffffffff,-0x18(%rcx,%rbx,1)
  8001d2:	jne    800280 <MVM_interp_run@@Base+0x16620>
  8001d8:	movslq -0x14(%rax,%rbx,1),%rax
  8001dd:	movslq -0x14(%rcx,%rbx,1),%r14
  8001e2:	imul   %rax,%r14
  8001e6:	movslq %r14d,%rax
  8001e9:	cmp    %r14,%rax
  8001ec:	jne    800280 <MVM_interp_run@@Base+0x16620>
  8001f2:	lea    -0xf(%r14),%rax
  8001f6:	cmp    $0xffffffffffffffef,%rax
  8001fa:	ja     80025e <MVM_interp_run@@Base+0x165fe>
  8001fc:	movzwl 0x2(%r12),%ebp
  800202:	cmpq   $0x0,0x40(%r15)
  800207:	je     800214 <MVM_interp_run@@Base+0x165b4>
  800209:	mov    %r15,%rdi
  80020c:	vzeroupper
  80020f:	call   7ab4b0 <MVMP6str_get_str@@Base+0xf00>
  800214:	test   %bp,%bp
  800217:	je     800363 <MVM_interp_run@@Base+0x16703>
  80021d:	movzwl %bp,%eax
  800220:	mov    %eax,%r15d
  800223:	mov    0x40(%rsp),%r13
  800228:	mov    0x30(%r13),%rax
  80022c:	lea    (%r15,%rax,1),%rcx
  800230:	cmp    0x38(%r13),%rcx
  800234:	jb     7ffe29 <MVM_interp_run@@Base+0x161c9>
  80023a:	nopw   0x0(%rax,%rax,1)
  800240:	mov    %r13,%rdi
  800243:	vzeroupper
  800246:	call   7ab8b0 <MVMP6str_get_str@@Base+0x1300>
  80024b:	mov    0x30(%r13),%rax
  80024f:	lea    (%r15,%rax,1),%rcx
  800253:	cmp    0x38(%r13),%rcx
  800257:	jae    800240 <MVM_interp_run@@Base+0x165e0>
  800259:	jmp    7ffe29 <MVM_interp_run@@Base+0x161c9>
  80025e:	mov    0x10(%r15),%rax
  800262:	movzwl 0xc(%r12),%ecx
  800268:	shl    $0x7,%ecx
  80026b:	add    0x538(%rax),%rcx
  800272:	mov    0x28(%rcx,%r14,8),%r14
  800277:	test   %r14,%r14
  80027a:	jne    7fff75 <MVM_interp_run@@Base+0x16315>
  800280:	movzwl 0x2(%r12),%ebp
  800286:	cmpq   $0x0,0x40(%r15)
  80028b:	je     800298 <MVM_interp_run@@Base+0x16638>
  80028d:	mov    %r15,%rdi
  800290:	vzeroupper
  800293:	call   7ab4b0 <MVMP6str_get_str@@Base+0xf00>
  800298:	test   %bp,%bp
  80029b:	je     800363 <MVM_interp_run@@Base+0x16703>
  8002a1:	movzwl %bp,%eax
  8002a4:	mov    %eax,%r14d
  8002a7:	mov    0x30(%r15),%rax
  8002ab:	lea    (%r14,%rax,1),%rcx
  8002af:	cmp    0x38(%r15),%rcx
  8002b3:	jb     8002d9 <MVM_interp_run@@Base+0x16679>
  8002b5:	data16 cs nopw 0x0(%rax,%rax,1)
  8002c0:	mov    %r15,%rdi
  8002c3:	vzeroupper
  8002c6:	call   7ab8b0 <MVMP6str_get_str@@Base+0x1300>
  8002cb:	mov    0x30(%r15),%rax
  8002cf:	lea    (%r14,%rax,1),%rcx
  8002d3:	cmp    0x38(%r15),%rcx
  8002d7:	jae    8002c0 <MVM_interp_run@@Base+0x16660>
  8002d9:	mov    %rax,%r14
  8002dc:	mov    %rcx,0x30(%r15)
  8002e0:	mov    0x1a8(%r15),%rax
  8002e7:	mov    0x68(%rax),%rax
  8002eb:	movzwl 0x4(%r12),%ecx
  8002f1:	mov    (%rax,%rcx,8),%rax
  8002f5:	mov    %rax,0x10(%r14)
  8002f9:	mov    %bp,0xe(%r14)
  8002fe:	mov    (%r15),%eax
  800301:	mov    %eax,0x8(%r14)
  800305:	mov    0x30(%rsp),%rax
  80030a:	mov    0x28(%rsp),%rcx
  80030f:	movzwl 0x6(%rcx),%edx
  800313:	mov    (%rax,%rdx,8),%rdx
  800317:	mov    0x18(%rdx),%rsi
  80031b:	add    $0x18,%rdx
  80031f:	test   %rsi,%rsi
  800322:	cmovne %rsi,%rdx
  800326:	movzwl 0x8(%rcx),%ecx
  80032a:	mov    (%rax,%rcx,8),%rax
  80032e:	mov    0x18(%rax),%rcx
  800332:	add    $0x18,%rax
  800336:	test   %rcx,%rcx
  800339:	cmovne %rcx,%rax
  80033d:	lea    (%rdx,%rbx,1),%rsi
  800341:	add    $0xffffffffffffffe8,%rsi
  800345:	lea    (%rax,%rbx,1),%rdx
  800349:	add    $0xffffffffffffffe8,%rdx
  80034d:	mov    %rbx,%rcx
  800350:	add    %r14,%rcx
  800353:	mov    %r15,%rdi
  800356:	vzeroupper
  800359:	call   9d09a0 <MVM_bigint_fallback_mul@plt>
  80035e:	jmp    7fff6e <MVM_interp_run@@Base+0x1630e>
  800363:	lea    -0x5c0166(%rip),%rsi        # 240204 <MVM_running_threads_context@@Base+0x2001dc>
  80036a:	xor    %eax,%eax
  80036c:	mov    $0xf,%edi
  800371:	vzeroupper
  800374:	call   9ccb80 <MVM_panic@plt>
  800379:	mov    0x30(%rsp),%rax
  80037e:	movzwl 0x2(%r12),%ecx
  800384:	mov    (%rax,%rcx,8),%rax
  800388:	mov    0x18(%rax),%rcx
  80038c:	add    $0x18,%rax
  800390:	test   %rcx,%rcx
  800393:	cmovne %rcx,%rax
  800397:	movzwl 0x4(%r12),%ecx
  80039d:	mov    -0x18(%rax,%rcx,1),%rax
  8003a2:	cmp    $0xffffffff,%eax
  8003a5:	jne    8003ad <MVM_interp_run@@Base+0x1674d>
  8003a7:	shr    $0x20,%rax
  8003ab:	jmp    8003b0 <MVM_interp_run@@Base+0x16750>
  8003ad:	cmpl   $0x0,(%rax)
  8003b0:	setne  %al
  8003b3:	movzbl %al,%eax
  8003b6:	jmp    7fe855 <MVM_interp_run@@Base+0x14bf5>
  8003bb:	nopl   0x0(%rax,%rax,1)
  8003c0:	mov    0x30(%rsp),%rax
  8003c5:	movzwl (%r12),%ecx
  8003ca:	mov    (%rax,%rcx,8),%rsi
  8003ce:	movswl 0xa(%r12),%edx
  8003d4:	mov    0x2(%r12),%rcx
  8003d9:	mov    %rcx,0x578(%rsp)
  8003e1:	mov    %rax,0x580(%rsp)
  8003e9:	lea    0xc(%r12),%rax
  8003ee:	mov    %rax,0x588(%rsp)
  8003f6:	mov    0x1a8(%r15),%rax
  8003fd:	movb   $0x0,0x88(%rax)
  800404:	movzwl 0x8(%rcx),%ecx
  800408:	lea    0xc(%r12,%rcx,2),%rcx
  80040d:	mov    %rcx,0x28(%rsp)
  800412:	mov    %rcx,0x78(%rax)
  800416:	mov    %rsp,%rax
  800419:	mov    0x588(%rsp),%rcx
  800421:	mov    %rcx,0x10(%rax)
  800425:	vmovups 0x578(%rsp),%xmm0
  80042e:	vmovups %xmm0,(%rax)
  800432:	mov    %r15,%rdi
  800435:	vzeroupper
  800438:	call   9ccbc0 <MVM_frame_dispatch@plt>
  80043d:	mov    0x28(%rsp),%rax
  800442:	lea    0x2(%rax),%r12
  800446:	movzwl (%rax),%eax
  800449:	mov    %r12,0x28(%rsp)
  80044e:	mov    %eax,%r13d
  800451:	jmp    *0x0(%rbp,%r13,8)
  800456:	cs nopw 0x0(%rax,%rax,1)
  800460:	mov    0x30(%rsp),%rax
  800465:	movzwl 0x2(%r12),%ecx
  80046b:	mov    (%rax,%rcx,8),%rsi
  80046f:	movswl 0xc(%r12),%edx
  800475:	mov    0x4(%r12),%rcx
  80047a:	mov    %rcx,0x560(%rsp)
  800482:	mov    %rax,0x568(%rsp)
  80048a:	lea    0xe(%r12),%rdi
  80048f:	mov    %rdi,0x570(%rsp)
  800497:	movzwl (%r12),%edi
  80049c:	lea    (%rax,%rdi,8),%rax
  8004a0:	mov    0x1a8(%r15),%rdi
  8004a7:	mov    %rax,0x80(%rdi)
  8004ae:	movb   $0x2,0x88(%rdi)
  8004b5:	movzwl 0x8(%rcx),%eax
  8004b9:	lea    0xe(%r12,%rax,2),%rax
  8004be:	mov    %rax,0x28(%rsp)
  8004c3:	mov    %rax,0x78(%rdi)
  8004c7:	mov    %rsp,%rax
  8004ca:	mov    0x570(%rsp),%rcx
  8004d2:	mov    %rcx,0x10(%rax)
  8004d6:	vmovups 0x560(%rsp),%xmm0
  8004df:	vmovups %xmm0,(%rax)
  8004e3:	mov    %r15,%rdi
  8004e6:	vzeroupper
  8004e9:	call   9ccbc0 <MVM_frame_dispatch@plt>
  8004ee:	mov    0x28(%rsp),%rax
  8004f3:	lea    0x2(%rax),%r12
  8004f7:	movzwl (%rax),%eax
  8004fa:	mov    %r12,0x28(%rsp)
  8004ff:	mov    %eax,%r13d
  800502:	jmp    *0x0(%rbp,%r13,8)
  800507:	nopw   0x0(%rax,%rax,1)
  800510:	mov    0x30(%rsp),%rax
  800515:	movzwl 0x2(%r12),%ecx
  80051b:	mov    (%rax,%rcx,8),%rsi
  80051f:	movswl 0xc(%r12),%edx
  800525:	mov    0x4(%r12),%rcx
  80052a:	mov    %rcx,0x548(%rsp)
  800532:	mov    %rax,0x550(%rsp)
  80053a:	lea    0xe(%r12),%rdi
  80053f:	mov    %rdi,0x558(%rsp)
  800547:	movzwl (%r12),%edi
  80054c:	lea    (%rax,%rdi,8),%rax
  800550:	mov    0x1a8(%r15),%rdi
  800557:	mov    %rax,0x80(%rdi)
  80055e:	movb   $0x20,0x88(%rdi)
  800565:	movzwl 0x8(%rcx),%eax
  800569:	lea    0xe(%r12,%rax,2),%rax
  80056e:	mov    %rax,0x28(%rsp)
  800573:	mov    %rax,0x78(%rdi)
  800577:	mov    %rsp,%rax
  80057a:	mov    0x558(%rsp),%rcx
  800582:	mov    %rcx,0x10(%rax)
  800586:	vmovups 0x548(%rsp),%xmm0
  80058f:	vmovups %xmm0,(%rax)
  800593:	mov    %r15,%rdi
  800596:	vzeroupper
  800599:	call   9ccbc0 <MVM_frame_dispatch@plt>
  80059e:	mov    0x28(%rsp),%rax
  8005a3:	lea    0x2(%rax),%r12
  8005a7:	movzwl (%rax),%eax
  8005aa:	mov    %r12,0x28(%rsp)
  8005af:	mov    %eax,%r13d
  8005b2:	jmp    *0x0(%rbp,%r13,8)
  8005b7:	nopw   0x0(%rax,%rax,1)
  8005c0:	mov    0x30(%rsp),%rax
  8005c5:	movzwl 0x2(%r12),%ecx
  8005cb:	mov    (%rax,%rcx,8),%rsi
  8005cf:	movswl 0xc(%r12),%edx
  8005d5:	mov    0x4(%r12),%rcx
  8005da:	mov    %rcx,0x530(%rsp)
  8005e2:	mov    %rax,0x538(%rsp)
  8005ea:	lea    0xe(%r12),%rdi
  8005ef:	mov    %rdi,0x540(%rsp)
  8005f7:	movzwl (%r12),%edi
  8005fc:	lea    (%rax,%rdi,8),%rax
  800600:	mov    0x1a8(%r15),%rdi
  800607:	mov    %rax,0x80(%rdi)
  80060e:	movb   $0x4,0x88(%rdi)
  800615:	movzwl 0x8(%rcx),%eax
  800619:	lea    0xe(%r12,%rax,2),%rax
  80061e:	mov    %rax,0x28(%rsp)
  800623:	mov    %rax,0x78(%rdi)
  800627:	mov    %rsp,%rax
  80062a:	mov    0x540(%rsp),%rcx
  800632:	mov    %rcx,0x10(%rax)
  800636:	vmovups 0x530(%rsp),%xmm0
  80063f:	vmovups %xmm0,(%rax)
  800643:	mov    %r15,%rdi
  800646:	vzeroupper
  800649:	call   9ccbc0 <MVM_frame_dispatch@plt>
  80064e:	mov    0x28(%rsp),%rax
  800653:	lea    0x2(%rax),%r12
  800657:	movzwl (%rax),%eax
  80065a:	mov    %r12,0x28(%rsp)
  80065f:	mov    %eax,%r13d
  800662:	jmp    *0x0(%rbp,%r13,8)
  800667:	nopw   0x0(%rax,%rax,1)
  800670:	mov    0x30(%rsp),%rax
  800675:	movzwl 0x2(%r12),%ecx
  80067b:	mov    (%rax,%rcx,8),%rsi
  80067f:	movswl 0xc(%r12),%edx
  800685:	mov    0x4(%r12),%rcx
  80068a:	mov    %rcx,0x518(%rsp)
  800692:	mov    %rax,0x520(%rsp)
  80069a:	lea    0xe(%r12),%rdi
  80069f:	mov    %rdi,0x528(%rsp)
  8006a7:	movzwl (%r12),%edi
  8006ac:	lea    (%rax,%rdi,8),%rax
  8006b0:	mov    0x1a8(%r15),%rdi
  8006b7:	mov    %rax,0x80(%rdi)
  8006be:	movb   $0x8,0x88(%rdi)
  8006c5:	movzwl 0x8(%rcx),%eax
  8006c9:	lea    0xe(%r12,%rax,2),%rax
  8006ce:	mov    %rax,0x28(%rsp)
  8006d3:	mov    %rax,0x78(%rdi)
  8006d7:	mov    %rsp,%rax
  8006da:	mov    0x528(%rsp),%rcx
  8006e2:	mov    %rcx,0x10(%rax)
  8006e6:	vmovups 0x518(%rsp),%xmm0
  8006ef:	vmovups %xmm0,(%rax)
  8006f3:	mov    %r15,%rdi
  8006f6:	vzeroupper
  8006f9:	call   9ccbc0 <MVM_frame_dispatch@plt>
  8006fe:	mov    0x28(%rsp),%rax
  800703:	lea    0x2(%rax),%r12
  800707:	movzwl (%rax),%eax
  80070a:	mov    %r12,0x28(%rsp)
  80070f:	mov    %eax,%r13d
  800712:	jmp    *0x0(%rbp,%r13,8)
  800717:	nopw   0x0(%rax,%rax,1)
  800720:	mov    0x30(%rsp),%rax
  800725:	movzwl 0x2(%r12),%ecx
  80072b:	mov    (%rax,%rcx,8),%rsi
  80072f:	movswl 0xc(%r12),%edx
  800735:	mov    0x4(%r12),%rcx
  80073a:	mov    %rcx,0x500(%rsp)
  800742:	mov    %rax,0x508(%rsp)
  80074a:	lea    0xe(%r12),%rdi
  80074f:	mov    %rdi,0x510(%rsp)
  800757:	movzwl (%r12),%edi
  80075c:	lea    (%rax,%rdi,8),%rax
  800760:	mov    0x1a8(%r15),%rdi
  800767:	mov    %rax,0x80(%rdi)
  80076e:	movb   $0x1,0x88(%rdi)
  800775:	movzwl 0x8(%rcx),%eax
  800779:	lea    0xe(%r12,%rax,2),%rax
  80077e:	mov    %rax,0x28(%rsp)
  800783:	mov    %rax,0x78(%rdi)
  800787:	mov    %rsp,%rax
  80078a:	mov    0x510(%rsp),%rcx
  800792:	mov    %rcx,0x10(%rax)
  800796:	vmovups 0x500(%rsp),%xmm0
  80079f:	vmovups %xmm0,(%rax)
  8007a3:	mov    %r15,%rdi
  8007a6:	vzeroupper
  8007a9:	call   9ccbc0 <MVM_frame_dispatch@plt>
  8007ae:	mov    0x28(%rsp),%rax
  8007b3:	lea    0x2(%rax),%r12
  8007b7:	movzwl (%rax),%eax
  8007ba:	mov    %r12,0x28(%rsp)
  8007bf:	mov    %eax,%r13d
  8007c2:	jmp    *0x0(%rbp,%r13,8)
  8007c7:	nopw   0x0(%rax,%rax,1)
  8007d0:	mov    0x30(%rsp),%rax
  8007d5:	movzwl (%r12),%ecx
  8007da:	mov    (%rax,%rcx,8),%rcx
  8007de:	mov    0x2(%r12),%rdx
  8007e3:	mov    %rdx,0x4e8(%rsp)
  8007eb:	mov    %rax,0x4f0(%rsp)
  8007f3:	lea    0xa(%r12),%rax
  8007f8:	mov    %rax,0x4f8(%rsp)
  800800:	mov    0x1a8(%r15),%rax
  800807:	movb   $0x0,0x88(%rax)
  80080e:	movzwl 0x8(%rdx),%edx
  800812:	lea    0xa(%r12,%rdx,2),%rdx
  800817:	mov    %rdx,0x28(%rsp)
  80081c:	mov    %rdx,0x78(%rax)
  800820:	mov    %rsp,%rax
  800823:	mov    0x4f8(%rsp),%rdx
  80082b:	mov    %rdx,0x10(%rax)
  80082f:	vmovups 0x4e8(%rsp),%xmm0
  800838:	vmovups %xmm0,(%rax)
  80083c:	mov    %r15,%rdi
  80083f:	vzeroupper
  800842:	call   *0x18(%rcx)
  800845:	mov    0x28(%rsp),%rax
  80084a:	lea    0x2(%rax),%r12
  80084e:	movzwl (%rax),%eax
  800851:	mov    %r12,0x28(%rsp)
  800856:	mov    %eax,%r13d
  800859:	jmp    *0x0(%rbp,%r13,8)
  80085e:	xchg   %ax,%ax
  800860:	mov    0x30(%rsp),%rax
  800865:	movzwl 0x2(%r12),%ecx
  80086b:	mov    (%rax,%rcx,8),%rcx
  80086f:	mov    0x4(%r12),%rdx
  800874:	mov    %rdx,0x4d0(%rsp)
  80087c:	mov    %rax,0x4d8(%rsp)
  800884:	lea    0xc(%r12),%rsi
  800889:	mov    %rsi,0x4e0(%rsp)
  800891:	movzwl (%r12),%esi
  800896:	lea    (%rax,%rsi,8),%rax
  80089a:	mov    0x1a8(%r15),%rsi
  8008a1:	mov    %rax,0x80(%rsi)
  8008a8:	movb   $0x2,0x88(%rsi)
  8008af:	movzwl 0x8(%rdx),%eax
  8008b3:	lea    0xc(%r12,%rax,2),%rax
  8008b8:	mov    %rax,0x28(%rsp)
  8008bd:	mov    %rax,0x78(%rsi)
  8008c1:	mov    %rsp,%rax
  8008c4:	mov    0x4e0(%rsp),%rdx
  8008cc:	mov    %rdx,0x10(%rax)
  8008d0:	vmovups 0x4d0(%rsp),%xmm0
  8008d9:	vmovups %xmm0,(%rax)
  8008dd:	mov    %r15,%rdi
  8008e0:	vzeroupper
  8008e3:	call   *0x18(%rcx)
  8008e6:	mov    0x28(%rsp),%rax
  8008eb:	lea    0x2(%rax),%r12
  8008ef:	movzwl (%rax),%eax
  8008f2:	mov    %r12,0x28(%rsp)
  8008f7:	mov    %eax,%r13d
  8008fa:	jmp    *0x0(%rbp,%r13,8)
  8008ff:	nop
  800900:	mov    0x30(%rsp),%rax
  800905:	movzwl 0x2(%r12),%ecx
  80090b:	mov    (%rax,%rcx,8),%rcx
  80090f:	mov    0x4(%r12),%rdx
  800914:	mov    %rdx,0x4b8(%rsp)
  80091c:	mov    %rax,0x4c0(%rsp)
  800924:	lea    0xc(%r12),%rsi
  800929:	mov    %rsi,0x4c8(%rsp)
  800931:	movzwl (%r12),%esi
  800936:	lea    (%rax,%rsi,8),%rax
  80093a:	mov    0x1a8(%r15),%rsi
  800941:	mov    %rax,0x80(%rsi)
  800948:	movb   $0x20,0x88(%rsi)
  80094f:	movzwl 0x8(%rdx),%eax
  800953:	lea    0xc(%r12,%rax,2),%rax
  800958:	mov    %rax,0x28(%rsp)
  80095d:	mov    %rax,0x78(%rsi)
  800961:	mov    %rsp,%rax
  800964:	mov    0x4c8(%rsp),%rdx
  80096c:	mov    %rdx,0x10(%rax)
  800970:	vmovups 0x4b8(%rsp),%xmm0
  800979:	vmovups %xmm0,(%rax)
  80097d:	mov    %r15,%rdi
  800980:	vzeroupper
  800983:	call   *0x18(%rcx)
  800986:	mov    0x28(%rsp),%rax
  80098b:	lea    0x2(%rax),%r12
  80098f:	movzwl (%rax),%eax
  800992:	mov    %r12,0x28(%rsp)
  800997:	mov    %eax,%r13d
  80099a:	jmp    *0x0(%rbp,%r13,8)
  80099f:	nop
  8009a0:	mov    0x30(%rsp),%rax
  8009a5:	movzwl 0x2(%r12),%ecx
  8009ab:	mov    (%rax,%rcx,8),%rcx
  8009af:	mov    0x4(%r12),%rdx
  8009b4:	mov    %rdx,0x4a0(%rsp)
  8009bc:	mov    %rax,0x4a8(%rsp)
  8009c4:	lea    0xc(%r12),%rsi
  8009c9:	mov    %rsi,0x4b0(%rsp)
  8009d1:	movzwl (%r12),%esi
  8009d6:	lea    (%rax,%rsi,8),%rax
  8009da:	mov    0x1a8(%r15),%rsi
  8009e1:	mov    %rax,0x80(%rsi)
  8009e8:	movb   $0x4,0x88(%rsi)
  8009ef:	movzwl 0x8(%rdx),%eax
  8009f3:	lea    0xc(%r12,%rax,2),%rax
  8009f8:	mov    %rax,0x28(%rsp)
  8009fd:	mov    %rax,0x78(%rsi)
  800a01:	mov    %rsp,%rax
  800a04:	mov    0x4b0(%rsp),%rdx
  800a0c:	mov    %rdx,0x10(%rax)
  800a10:	vmovups 0x4a0(%rsp),%xmm0
  800a19:	vmovups %xmm0,(%rax)
  800a1d:	mov    %r15,%rdi
  800a20:	vzeroupper
  800a23:	call   *0x18(%rcx)
  800a26:	mov    0x28(%rsp),%rax
  800a2b:	lea    0x2(%rax),%r12
  800a2f:	movzwl (%rax),%eax
  800a32:	mov    %r12,0x28(%rsp)
  800a37:	mov    %eax,%r13d
  800a3a:	jmp    *0x0(%rbp,%r13,8)
  800a3f:	nop
  800a40:	mov    0x30(%rsp),%rax
  800a45:	movzwl 0x2(%r12),%ecx
  800a4b:	mov    (%rax,%rcx,8),%rcx
  800a4f:	mov    0x4(%r12),%rdx
  800a54:	mov    %rdx,0x488(%rsp)
  800a5c:	mov    %rax,0x490(%rsp)
  800a64:	lea    0xc(%r12),%rsi
  800a69:	mov    %rsi,0x498(%rsp)
  800a71:	movzwl (%r12),%esi
  800a76:	lea    (%rax,%rsi,8),%rax
  800a7a:	mov    0x1a8(%r15),%rsi
  800a81:	mov    %rax,0x80(%rsi)
  800a88:	movb   $0x8,0x88(%rsi)
  800a8f:	movzwl 0x8(%rdx),%eax
  800a93:	lea    0xc(%r12,%rax,2),%rax
  800a98:	mov    %rax,0x28(%rsp)
  800a9d:	mov    %rax,0x78(%rsi)
  800aa1:	mov    %rsp,%rax
  800aa4:	mov    0x498(%rsp),%rdx
  800aac:	mov    %rdx,0x10(%rax)
  800ab0:	vmovups 0x488(%rsp),%xmm0
  800ab9:	vmovups %xmm0,(%rax)
  800abd:	mov    %r15,%rdi
  800ac0:	vzeroupper
  800ac3:	call   *0x18(%rcx)
  800ac6:	mov    0x28(%rsp),%rax
  800acb:	lea    0x2(%rax),%r12
  800acf:	movzwl (%rax),%eax
  800ad2:	mov    %r12,0x28(%rsp)
  800ad7:	mov    %eax,%r13d
  800ada:	jmp    *0x0(%rbp,%r13,8)
  800adf:	nop
  800ae0:	mov    0x30(%rsp),%rax
  800ae5:	movzwl 0x2(%r12),%ecx
  800aeb:	mov    (%rax,%rcx,8),%rcx
  800aef:	mov    0x4(%r12),%rdx
  800af4:	mov    %rdx,0x470(%rsp)
  800afc:	mov    %rax,0x478(%rsp)
  800b04:	lea    0xc(%r12),%rsi
  800b09:	mov    %rsi,0x480(%rsp)
  800b11:	movzwl (%r12),%esi
  800b16:	lea    (%rax,%rsi,8),%rax
  800b1a:	mov    0x1a8(%r15),%rsi
  800b21:	mov    %rax,0x80(%rsi)
  800b28:	movb   $0x1,0x88(%rsi)
  800b2f:	movzwl 0x8(%rdx),%eax
  800b33:	lea    0xc(%r12,%rax,2),%rax
  800b38:	mov    %rax,0x28(%rsp)
  800b3d:	mov    %rax,0x78(%rsi)
  800b41:	mov    %rsp,%rax
  800b44:	mov    0x480(%rsp),%rdx
  800b4c:	mov    %rdx,0x10(%rax)
  800b50:	vmovups 0x470(%rsp),%xmm0
  800b59:	vmovups %xmm0,(%rax)
  800b5d:	mov    %r15,%rdi
  800b60:	vzeroupper
  800b63:	call   *0x18(%rcx)
  800b66:	mov    0x28(%rsp),%rax
  800b6b:	lea    0x2(%rax),%r12
  800b6f:	movzwl (%rax),%eax
  800b72:	mov    %r12,0x28(%rsp)
  800b77:	mov    %eax,%r13d
  800b7a:	jmp    *0x0(%rbp,%r13,8)
  800b7f:	nop
  800b80:	mov    0x30(%rsp),%rax
  800b85:	movzwl (%r12),%ecx
  800b8a:	mov    (%rax,%rcx,8),%rdx
  800b8e:	mov    0x2(%r12),%rcx
  800b93:	mov    %rcx,0x458(%rsp)
  800b9b:	mov    %rax,0x460(%rsp)
  800ba3:	lea    0xa(%r12),%rsi
  800ba8:	mov    %rsi,0x468(%rsp)
  800bb0:	movzwl 0xa(%r12),%esi
  800bb6:	mov    (%rax,%rsi,8),%rsi
  800bba:	mov    0x1a8(%r15),%rax
  800bc1:	movb   $0x0,0x88(%rax)
  800bc8:	movzwl 0x8(%rcx),%ecx
  800bcc:	lea    0xa(%r12,%rcx,2),%rcx
  800bd1:	mov    %rcx,0x28(%rsp)
  800bd6:	mov    %rcx,0x78(%rax)
  800bda:	mov    %rsp,%rax
  800bdd:	mov    0x468(%rsp),%rcx
  800be5:	mov    %rcx,0x10(%rax)
  800be9:	vmovups 0x458(%rsp),%xmm0
  800bf2:	vmovups %xmm0,(%rax)
  800bf6:	mov    %r15,%rdi
  800bf9:	vzeroupper
  800bfc:	call   9d09b0 <MVM_nativecall_dispatch@plt>
  800c01:	mov    0x28(%rsp),%rax
  800c06:	lea    0x2(%rax),%r12
  800c0a:	movzwl (%rax),%eax
  800c0d:	mov    %r12,0x28(%rsp)
  800c12:	mov    %eax,%r13d
  800c15:	jmp    *0x0(%rbp,%r13,8)
  800c1a:	nopw   0x0(%rax,%rax,1)
  800c20:	mov    0x30(%rsp),%rax
  800c25:	movzwl 0x2(%r12),%ecx
  800c2b:	mov    (%rax,%rcx,8),%rdx
  800c2f:	mov    0x4(%r12),%rcx
  800c34:	mov    %rcx,0x440(%rsp)
  800c3c:	mov    %rax,0x448(%rsp)
  800c44:	lea    0xc(%r12),%rsi
  800c49:	mov    %rsi,0x450(%rsp)
  800c51:	movzwl 0xc(%r12),%esi
  800c57:	mov    (%rax,%rsi,8),%rsi
  800c5b:	movzwl (%r12),%edi
  800c60:	lea    (%rax,%rdi,8),%rax
  800c64:	mov    0x1a8(%r15),%rdi
  800c6b:	mov    %rax,0x80(%rdi)
  800c72:	movb   $0x2,0x88(%rdi)
  800c79:	movzwl 0x8(%rcx),%eax
  800c7d:	lea    0xc(%r12,%rax,2),%rax
  800c82:	mov    %rax,0x28(%rsp)
  800c87:	mov    %rax,0x78(%rdi)
  800c8b:	mov    %rsp,%rax
  800c8e:	mov    0x450(%rsp),%rcx
  800c96:	mov    %rcx,0x10(%rax)
  800c9a:	vmovups 0x440(%rsp),%xmm0
  800ca3:	vmovups %xmm0,(%rax)
  800ca7:	mov    %r15,%rdi
  800caa:	vzeroupper
  800cad:	call   9d09b0 <MVM_nativecall_dispatch@plt>
  800cb2:	mov    0x28(%rsp),%rax
  800cb7:	lea    0x2(%rax),%r12
  800cbb:	movzwl (%rax),%eax
  800cbe:	mov    %r12,0x28(%rsp)
  800cc3:	mov    %eax,%r13d
  800cc6:	jmp    *0x0(%rbp,%r13,8)
  800ccb:	nopl   0x0(%rax,%rax,1)
  800cd0:	mov    0x30(%rsp),%rax
  800cd5:	movzwl 0x2(%r12),%ecx
  800cdb:	mov    (%rax,%rcx,8),%rdx
  800cdf:	mov    0x4(%r12),%rcx
  800ce4:	mov    %rcx,0x428(%rsp)
  800cec:	mov    %rax,0x430(%rsp)
  800cf4:	lea    0xc(%r12),%rsi
  800cf9:	mov    %rsi,0x438(%rsp)
  800d01:	movzwl 0xc(%r12),%esi
  800d07:	mov    (%rax,%rsi,8),%rsi
  800d0b:	movzwl (%r12),%edi
  800d10:	lea    (%rax,%rdi,8),%rax
  800d14:	mov    0x1a8(%r15),%rdi
  800d1b:	mov    %rax,0x80(%rdi)
  800d22:	movb   $0x20,0x88(%rdi)
  800d29:	movzwl 0x8(%rcx),%eax
  800d2d:	lea    0xc(%r12,%rax,2),%rax
  800d32:	mov    %rax,0x28(%rsp)
  800d37:	mov    %rax,0x78(%rdi)
  800d3b:	mov    %rsp,%rax
  800d3e:	mov    0x438(%rsp),%rcx
  800d46:	mov    %rcx,0x10(%rax)
  800d4a:	vmovups 0x428(%rsp),%xmm0
  800d53:	vmovups %xmm0,(%rax)
  800d57:	mov    %r15,%rdi
  800d5a:	vzeroupper
  800d5d:	call   9d09b0 <MVM_nativecall_dispatch@plt>
  800d62:	mov    0x28(%rsp),%rax
  800d67:	lea    0x2(%rax),%r12
  800d6b:	movzwl (%rax),%eax
  800d6e:	mov    %r12,0x28(%rsp)
  800d73:	mov    %eax,%r13d
  800d76:	jmp    *0x0(%rbp,%r13,8)
  800d7b:	nopl   0x0(%rax,%rax,1)
  800d80:	mov    0x30(%rsp),%rax
  800d85:	movzwl 0x2(%r12),%ecx
  800d8b:	mov    (%rax,%rcx,8),%rdx
  800d8f:	mov    0x4(%r12),%rcx
  800d94:	mov    %rcx,0x410(%rsp)
  800d9c:	mov    %rax,0x418(%rsp)
  800da4:	lea    0xc(%r12),%rsi
  800da9:	mov    %rsi,0x420(%rsp)
  800db1:	movzwl 0xc(%r12),%esi
  800db7:	mov    (%rax,%rsi,8),%rsi
  800dbb:	movzwl (%r12),%edi
  800dc0:	lea    (%rax,%rdi,8),%rax
  800dc4:	mov    0x1a8(%r15),%rdi
  800dcb:	mov    %rax,0x80(%rdi)
  800dd2:	movb   $0x4,0x88(%rdi)
  800dd9:	movzwl 0x8(%rcx),%eax
  800ddd:	lea    0xc(%r12,%rax,2),%rax
  800de2:	mov    %rax,0x28(%rsp)
  800de7:	mov    %rax,0x78(%rdi)
  800deb:	mov    %rsp,%rax
  800dee:	mov    0x420(%rsp),%rcx
  800df6:	mov    %rcx,0x10(%rax)
  800dfa:	vmovups 0x410(%rsp),%xmm0
  800e03:	vmovups %xmm0,(%rax)
  800e07:	mov    %r15,%rdi
  800e0a:	vzeroupper
  800e0d:	call   9d09b0 <MVM_nativecall_dispatch@plt>
  800e12:	mov    0x28(%rsp),%rax
  800e17:	lea    0x2(%rax),%r12
  800e1b:	movzwl (%rax),%eax
  800e1e:	mov    %r12,0x28(%rsp)
  800e23:	mov    %eax,%r13d
  800e26:	jmp    *0x0(%rbp,%r13,8)
  800e2b:	nopl   0x0(%rax,%rax,1)
  800e30:	mov    0x30(%rsp),%rax
  800e35:	movzwl 0x2(%r12),%ecx
  800e3b:	mov    (%rax,%rcx,8),%rdx
  800e3f:	mov    0x4(%r12),%rcx
  800e44:	mov    %rcx,0x3f8(%rsp)
  800e4c:	mov    %rax,0x400(%rsp)
  800e54:	lea    0xc(%r12),%rsi
  800e59:	mov    %rsi,0x408(%rsp)
  800e61:	movzwl 0xc(%r12),%esi
  800e67:	mov    (%rax,%rsi,8),%rsi
  800e6b:	movzwl (%r12),%edi
  800e70:	lea    (%rax,%rdi,8),%rax
  800e74:	mov    0x1a8(%r15),%rdi
  800e7b:	mov    %rax,0x80(%rdi)
  800e82:	movb   $0x8,0x88(%rdi)
  800e89:	movzwl 0x8(%rcx),%eax
  800e8d:	lea    0xc(%r12,%rax,2),%rax
  800e92:	mov    %rax,0x28(%rsp)
  800e97:	mov    %rax,0x78(%rdi)
  800e9b:	mov    %rsp,%rax
  800e9e:	mov    0x408(%rsp),%rcx
  800ea6:	mov    %rcx,0x10(%rax)
  800eaa:	vmovups 0x3f8(%rsp),%xmm0
  800eb3:	vmovups %xmm0,(%rax)
  800eb7:	mov    %r15,%rdi
  800eba:	vzeroupper
  800ebd:	call   9d09b0 <MVM_nativecall_dispatch@plt>
  800ec2:	mov    0x28(%rsp),%rax
  800ec7:	lea    0x2(%rax),%r12
  800ecb:	movzwl (%rax),%eax
  800ece:	mov    %r12,0x28(%rsp)
  800ed3:	mov    %eax,%r13d
  800ed6:	jmp    *0x0(%rbp,%r13,8)
  800edb:	nopl   0x0(%rax,%rax,1)
  800ee0:	mov    0x30(%rsp),%rax
  800ee5:	movzwl 0x2(%r12),%ecx
  800eeb:	mov    (%rax,%rcx,8),%rdx
  800eef:	mov    0x4(%r12),%rcx
  800ef4:	mov    %rcx,0x3e0(%rsp)
  800efc:	mov    %rax,0x3e8(%rsp)
  800f04:	lea    0xc(%r12),%rsi
  800f09:	mov    %rsi,0x3f0(%rsp)
  800f11:	movzwl 0xc(%r12),%esi
  800f17:	mov    (%rax,%rsi,8),%rsi
  800f1b:	movzwl (%r12),%edi
  800f20:	lea    (%rax,%rdi,8),%rax
  800f24:	mov    0x1a8(%r15),%rdi
  800f2b:	mov    %rax,0x80(%rdi)
  800f32:	movb   $0x1,0x88(%rdi)
  800f39:	movzwl 0x8(%rcx),%eax
  800f3d:	lea    0xc(%r12,%rax,2),%rax
  800f42:	mov    %rax,0x28(%rsp)
  800f47:	mov    %rax,0x78(%rdi)
  800f4b:	mov    %rsp,%rax
  800f4e:	mov    0x3f0(%rsp),%rcx
  800f56:	mov    %rcx,0x10(%rax)
  800f5a:	vmovups 0x3e0(%rsp),%xmm0
  800f63:	vmovups %xmm0,(%rax)
  800f67:	mov    %r15,%rdi
  800f6a:	vzeroupper
  800f6d:	call   9d09b0 <MVM_nativecall_dispatch@plt>
  800f72:	mov    0x28(%rsp),%rax
  800f77:	lea    0x2(%rax),%r12
  800f7b:	movzwl (%rax),%eax
  800f7e:	mov    %r12,0x28(%rsp)
  800f83:	mov    %eax,%r13d
  800f86:	jmp    *0x0(%rbp,%r13,8)
  800f8b:	nopl   0x0(%rax,%rax,1)
  800f90:	mov    0x10(%r15),%rax
  800f94:	mov    0x708(%rax),%rax
  800f9b:	mov    0x30(%rsp),%rcx
  800fa0:	movzwl (%r12),%edx
  800fa5:	mov    %rax,(%rcx,%rdx,8)
  800fa9:	mov    0x28(%rsp),%rax
  800fae:	movzwl 0x4(%rax),%ecx
  800fb2:	lea    0x6(%rax,%rcx,2),%rdx
  800fb7:	lea    0x8(%rax,%rcx,2),%r12
  800fbc:	movzwl (%rdx),%eax
  800fbf:	mov    %r12,0x28(%rsp)
  800fc4:	mov    %eax,%r13d
  800fc7:	jmp    *0x0(%rbp,%r13,8)
  800fcc:	nopl   0x0(%rax)
  800fd0:	mov    0x1a8(%r15),%rax
  800fd7:	mov    0x30(%rax),%rsi
  800fdb:	xor    %eax,%eax
  800fdd:	mov    %eax,%edx
  800fdf:	mov    %r15,%rdi
  800fe2:	vzeroupper
  800fe5:	call   9d09c0 <MVM_profile_log_enter@plt>
  800fea:	mov    0x28(%rsp),%rax
  800fef:	lea    0x2(%rax),%r12
  800ff3:	movzwl (%rax),%eax
  800ff6:	mov    %r12,0x28(%rsp)
  800ffb:	mov    %eax,%r13d
  800ffe:	jmp    *0x0(%rbp,%r13,8)
  801003:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  801010:	mov    0x1a8(%r15),%rax
  801017:	mov    0x30(%rax),%rsi
  80101b:	mov    $0x1,%edx
  801020:	mov    %r15,%rdi
  801023:	vzeroupper
  801026:	call   9d09c0 <MVM_profile_log_enter@plt>
  80102b:	mov    0x28(%rsp),%rax
  801030:	lea    0x2(%rax),%r12
  801034:	movzwl (%rax),%eax
  801037:	mov    %r12,0x28(%rsp)
  80103c:	mov    %eax,%r13d
  80103f:	jmp    *0x0(%rbp,%r13,8)
  801044:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  801050:	mov    0x1a8(%r15),%rax
  801057:	mov    0x68(%rax),%rax
  80105b:	movzwl (%r12),%ecx
  801060:	mov    (%rax,%rcx,8),%rsi
  801064:	mov    $0x2,%edx
  801069:	mov    %r15,%rdi
  80106c:	vzeroupper
  80106f:	call   9d09c0 <MVM_profile_log_enter@plt>
  801074:	mov    0x28(%rsp),%rax
  801079:	lea    0x2(%rax),%rcx
  80107d:	add    $0x4,%rax
  801081:	mov    %rax,%r12
  801084:	movzwl (%rcx),%eax
  801087:	mov    %r12,0x28(%rsp)
  80108c:	mov    %eax,%r13d
  80108f:	jmp    *0x0(%rbp,%r13,8)
  801094:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  8010a0:	mov    0x30(%rsp),%rax
  8010a5:	movzwl (%r12),%ecx
  8010aa:	mov    (%rax,%rcx,8),%rsi
  8010ae:	mov    %r15,%rdi
  8010b1:	vzeroupper
  8010b4:	call   9d09d0 <MVM_profile_log_enter_native@plt>
  8010b9:	mov    0x28(%rsp),%rax
  8010be:	lea    0x2(%rax),%rcx
  8010c2:	add    $0x4,%rax
  8010c6:	mov    %rax,%r12
  8010c9:	movzwl (%rcx),%eax
  8010cc:	mov    %r12,0x28(%rsp)
  8010d1:	mov    %eax,%r13d
  8010d4:	jmp    *0x0(%rbp,%r13,8)
  8010d9:	nopl   0x0(%rax)
  8010e0:	mov    %r15,%rdi
  8010e3:	vzeroupper
  8010e6:	call   953760 <MVM_profile_log_exit@@Base+0x10>
  8010eb:	mov    0x28(%rsp),%rax
  8010f0:	lea    0x2(%rax),%r12
  8010f4:	movzwl (%rax),%eax
  8010f7:	mov    %r12,0x28(%rsp)
  8010fc:	mov    %eax,%r13d
  8010ff:	jmp    *0x0(%rbp,%r13,8)
  801104:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  801110:	mov    0x30(%rsp),%rax
  801115:	movzwl (%r12),%ecx
  80111a:	mov    (%rax,%rcx,8),%rsi
  80111e:	mov    %r15,%rdi
  801121:	vzeroupper
  801124:	call   9d09e0 <MVM_profile_log_allocated@plt>
  801129:	mov    0x28(%rsp),%rax
  80112e:	lea    0x2(%rax),%rcx
  801132:	add    $0x4,%rax
  801136:	mov    %rax,%r12
  801139:	movzwl (%rcx),%eax
  80113c:	mov    %r12,0x28(%rsp)
  801141:	mov    %eax,%r13d
  801144:	jmp    *0x0(%rbp,%r13,8)
  801149:	nopl   0x0(%rax)
  801150:	mov    0x1a8(%r15),%rax
  801157:	mov    0x68(%rax),%rax
  80115b:	movzwl (%r12),%ecx
  801160:	mov    (%rax,%rcx,8),%rsi
  801164:	mov    %r15,%rdi
  801167:	vzeroupper
  80116a:	call   9d09f0 <MVM_profile_log_scalar_replaced@plt>
  80116f:	mov    0x28(%rsp),%rax
  801174:	lea    0x2(%rax),%rcx
  801178:	add    $0x4,%rax
  80117c:	mov    %rax,%r12
  80117f:	movzwl (%rcx),%eax
  801182:	mov    %r12,0x28(%rsp)
  801187:	mov    %eax,%r13d
  80118a:	jmp    *0x0(%rbp,%r13,8)
  80118f:	nop
  801190:	mov    0x30(%rsp),%rax
  801195:	movzwl (%r12),%ecx
  80119a:	mov    (%rax,%rcx,8),%rsi
  80119e:	movswl 0x2(%r12),%edx
  8011a4:	add    $0x4,%r12
  8011a8:	mov    %r12,0x28(%rsp)
  8011ad:	mov    %r15,%rdi
  8011b0:	vzeroupper
  8011b3:	call   9d0a00 <MVM_cross_thread_write_check@plt>
  8011b8:	mov    0x28(%rsp),%rax
  8011bd:	lea    0x2(%rax),%r12
  8011c1:	movzwl (%rax),%eax
  8011c4:	mov    %r12,0x28(%rsp)
  8011c9:	mov    %eax,%r13d
  8011cc:	jmp    *0x0(%rbp,%r13,8)
  8011d1:	mov    0x1a8(%r15),%rsi
  8011d8:	mov    %r15,%rdi
  8011db:	vzeroupper
  8011de:	call   9d0a10 <MVM_context_from_frame_non_traversable@plt>
  8011e3:	jmp    7ec563 <MVM_interp_run@@Base+0x2903>
  8011e8:	lea    -0x43c35d(%rip),%rsi        # 3c4e92 <MVM_running_threads_context@@Base+0x384e6a>
  8011ef:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  8011f4:	lea    -0x43c3f1(%rip),%rsi        # 3c4e0a <MVM_running_threads_context@@Base+0x384de2>
  8011fb:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  801200:	lea    -0x43c3d1(%rip),%rsi        # 3c4e36 <MVM_running_threads_context@@Base+0x384e0e>
  801207:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  80120c:	lea    -0x43c3b1(%rip),%rsi        # 3c4e62 <MVM_running_threads_context@@Base+0x384e3a>
  801213:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  801218:	lea    -0x43c446(%rip),%rsi        # 3c4dd9 <MVM_running_threads_context@@Base+0x384db1>
  80121f:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  801224:	lea    -0x43c486(%rip),%rsi        # 3c4da5 <MVM_running_threads_context@@Base+0x384d7d>
  80122b:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  801230:	lea    -0x43c31e(%rip),%rsi        # 3c4f19 <MVM_running_threads_context@@Base+0x384ef1>
  801237:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  80123c:	lea    -0x43c357(%rip),%rsi        # 3c4eec <MVM_running_threads_context@@Base+0x384ec4>
  801243:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  801248:	lea    -0x43c392(%rip),%rsi        # 3c4ebd <MVM_running_threads_context@@Base+0x384e95>
  80124f:	jmp    7e9d52 <MVM_interp_run@@Base+0xf2>
  801254:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  801260:	mov    0x38(%rsp),%rsi
  801265:	mov    (%r12),%eax
  801269:	mov    0x70(%rsi),%rcx
  80126d:	mov    (%rcx,%rax,8),%rcx
  801271:	mov    %r12,%rdx
  801274:	test   %rcx,%rcx
  801277:	jne    80128e <MVM_interp_run@@Base+0x1762e>
  801279:	mov    %eax,%edx
  80127b:	mov    %r15,%rdi
  80127e:	vzeroupper
  801281:	call   9cfb20 <MVM_cu_obtain_string@plt>
  801286:	mov    0x28(%rsp),%rdx
  80128b:	mov    %rax,%rcx
  80128e:	mov    %rcx,%rsi
  801291:	mov    0x4(%rdx),%ebp
  801294:	movzwl 0x8(%rdx),%eax
  801298:	mov    0xc(%rdx),%rcx
  80129c:	mov    0x10(%r15),%rdi
  8012a0:	mov    0xb28(%rdi),%edi
  8012a6:	test   %edi,%edi
  8012a8:	je     801390 <MVM_interp_run@@Base+0x17730>
  8012ae:	cmp    $0x2,%edi
  8012b1:	jne    80139a <MVM_interp_run@@Base+0x1773a>
  8012b7:	movb   $0x1,(%rcx,%rax,1)
  8012bb:	mov    %rsp,%rax
  8012be:	movl   $0x0,(%rax)
  8012c4:	xor    %eax,%eax
  8012c6:	mov    %eax,%ecx
  8012c8:	lea    0xa0(%rsp),%rdx
  8012d0:	mov    $0xffffffffffffffff,%r8
  8012d7:	mov    %r15,%rdi
  8012da:	mov    %rcx,%r9
  8012dd:	vzeroupper
  8012e0:	call   9d1c40 <MVM_string_utf8_encode_substr@plt>
  8012e5:	mov    0xa0(%rsp),%rbx
  8012ed:	lea    0x1(%rbx),%rcx
  8012f1:	cmp    $0x1,%rcx
  8012f5:	mov    %rbx,%r14
  8012f8:	adc    $0x1,%r14
  8012fc:	mov    0x70(%rsp),%rcx
  801301:	mov    (%rcx),%rdi
  801304:	mov    %rax,%rsi
  801307:	mov    %r14,%rdx
  80130a:	xor    %ecx,%ecx
  80130c:	call   9d26f0 <_mi_theap_realloc_zero@plt>
  801311:	test   %rax,%rax
  801314:	je     8013f6 <MVM_interp_run@@Base+0x17796>
  80131a:	mov    %rax,%r14
  80131d:	movb   $0x0,(%rax,%rbx,1)
  801321:	lea    -0x42db9e(%rip),%rdx        # 3d378a <MVM_running_threads_context@@Base+0x393762>
  801328:	xor    %eax,%eax
  80132a:	lea    0xa0(%rsp),%rdi
  801332:	mov    $0xff,%esi
  801337:	mov    %r14,%rcx
  80133a:	mov    %ebp,%r8d
  80133d:	call   9cdb30 <snprintf@plt>
  801342:	test   %eax,%eax
  801344:	jle    80135e <MVM_interp_run@@Base+0x176fe>
  801346:	mov    0x10(%r15),%rax
  80134a:	mov    0xb20(%rax),%rsi
  801351:	lea    0xa0(%rsp),%rdi
  801359:	call   9d1f70 <fputs@plt>
  80135e:	mov    %r14,%rdi
  801361:	call   9cca80 <mi_free@plt>
  801366:	mov    0x28(%rsp),%rdx
  80136b:	lea    0x14(%rdx),%rax
  80136f:	add    $0x16,%rdx
  801373:	mov    %rdx,%r12
  801376:	lea    0x1d3413(%rip),%rbp        # 9d4790 <MVM_zig_repr_ops@@Base+0xc48>
  80137d:	movzwl (%rax),%eax
  801380:	mov    %rdx,0x28(%rsp)
  801385:	mov    %eax,%r13d
  801388:	jmp    *0x0(%rbp,%r13,8)
  80138d:	nopl   (%rax)
  801390:	cmpb   $0x0,(%rcx,%rax,1)
  801394:	je     8012b7 <MVM_interp_run@@Base+0x17657>
  80139a:	lea    0x14(%rdx),%rax
  80139e:	add    $0x16,%rdx
  8013a2:	mov    %rdx,%r12
  8013a5:	lea    0x1d33e4(%rip),%rbp        # 9d4790 <MVM_zig_repr_ops@@Base+0xc48>
  8013ac:	movzwl (%rax),%eax
  8013af:	mov    %rdx,0x28(%rsp)
  8013b4:	mov    %eax,%r13d
  8013b7:	jmp    *0x0(%rbp,%r13,8)
  8013bc:	nopl   0x0(%rax)
  8013c0:	mov    (%r12),%esi
  8013c4:	mov    0x4(%r12),%edx
  8013c9:	add    $0x8,%r12
  8013cd:	mov    %r12,0x28(%rsp)
  8013d2:	mov    %r15,%rdi
  8013d5:	vzeroupper
  8013d8:	call   9d0a20 <MVM_debugserver_breakpoint_check@plt>
  8013dd:	mov    0x28(%rsp),%rax
  8013e2:	lea    0x2(%rax),%r12
  8013e6:	movzwl (%rax),%eax
  8013e9:	mov    %r12,0x28(%rsp)
  8013ee:	mov    %eax,%r13d
  8013f1:	jmp    *0x0(%rbp,%r13,8)
  8013f6:	mov    %r14,%rdi
  8013f9:	call   9cca40 <MVM_panic_allocation_failed@plt>
  8013fe:	int3
  8013ff:	int3
