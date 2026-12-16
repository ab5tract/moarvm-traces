
.superpowers/pb/po-c-base/lib/libmoar.so:     file format elf64-x86-64


Disassembly of section .text:

00000000007e9e60 <MVM_interp_run@@Base>:
  7e9e60:	push   %rbp
  7e9e61:	push   %r15
  7e9e63:	push   %r14
  7e9e65:	push   %r13
  7e9e67:	push   %r12
  7e9e69:	push   %rbx
  7e9e6a:	sub    $0x628,%rsp
  7e9e71:	mov    %rcx,0x3b0(%rsp)
  7e9e79:	mov    %rsi,%rax
  7e9e7c:	mov    %rdi,%r15
  7e9e7f:	movq   $0x0,0x28(%rsp)
  7e9e88:	movq   $0x0,0x48(%rsp)
  7e9e91:	movq   $0x0,0x30(%rsp)
  7e9e9a:	movq   $0x0,0x38(%rsp)
  7e9ea3:	lea    0xc0(%rdi),%rcx
  7e9eaa:	mov    %rcx,0x2d0(%rsp)
  7e9eb2:	lea    0x28(%rsp),%rcx
  7e9eb7:	mov    %rcx,0xc0(%rdi)
  7e9ebe:	lea    0x48(%rsp),%rcx
  7e9ec3:	mov    %rcx,0xc8(%rdi)
  7e9eca:	lea    0x30(%rsp),%rcx
  7e9ecf:	mov    %rcx,0xd0(%rdi)
  7e9ed6:	lea    0x38(%rsp),%rcx
  7e9edb:	mov    %rcx,0xd8(%rdi)
  7e9ee2:	mov    %rdx,%rsi
  7e9ee5:	call   *%rax
  7e9ee7:	cmpq   $0x0,0x28(%rsp)
  7e9eed:	je     7eb01e <MVM_interp_run@@Base+0x11be>
  7e9ef3:	lea    0xe0(%r15),%rdi
  7e9efa:	call   9d0010 <_setjmp@plt>
  7e9eff:	lea    0x1c8(%r15),%rax
  7e9f06:	mov    %rax,0x298(%rsp)
  7e9f0e:	lea    0x2d109b(%rip),%rdi        # abafb0 <OP_INFO_TABLE@@Base+0xcec0>
  7e9f15:	call   9d2f60 <__tls_get_addr@plt>
  7e9f1a:	lea    0x0(%rax),%rax
  7e9f21:	mov    %rax,0x70(%rsp)
  7e9f26:	mov    0x28(%rsp),%rax
  7e9f2b:	lea    0x2(%rax),%r12
  7e9f2f:	lea    0x1eacda(%rip),%rbp        # 9d4c10 <MVM_zig_repr_ops@@Base+0xc48>
  7e9f36:	mov    %r15,0x40(%rsp)
  7e9f3b:	movzwl (%rax),%eax
  7e9f3e:	mov    %r12,0x28(%rsp)
  7e9f43:	mov    %eax,%r13d
  7e9f46:	jmp    *0x0(%rbp,%r13,8)
  7e9f4b:	lea    -0x4f26a6(%rip),%rsi        # 2f78ac <MVM_running_threads_context@@Base+0x2b7884>
  7e9f52:	xor    %eax,%eax
  7e9f54:	mov    %r15,%rdi
  7e9f57:	vzeroupper
  7e9f5a:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7e9f5f:	nop
  7e9f60:	mov    0x2(%r12),%rax
  7e9f65:	mov    0x30(%rsp),%rcx
  7e9f6a:	movzwl (%r12),%edx
  7e9f6f:	mov    %rax,(%rcx,%rdx,8)
  7e9f73:	mov    0x28(%rsp),%rax
  7e9f78:	lea    0xa(%rax),%rcx
  7e9f7c:	add    $0xc,%rax
  7e9f80:	mov    %rax,%r12
  7e9f83:	movzwl (%rcx),%eax
  7e9f86:	mov    %r12,0x28(%rsp)
  7e9f8b:	mov    %eax,%r13d
  7e9f8e:	jmp    *0x0(%rbp,%r13,8)
  7e9f93:	lea    -0x4f25df(%rip),%rsi        # 2f79bb <MVM_running_threads_context@@Base+0x2b7993>
  7e9f9a:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7e9f9c:	nopl   0x0(%rax)
  7e9fa0:	vmovsd 0x2(%r12),%xmm0
  7e9fa7:	mov    0x30(%rsp),%rax
  7e9fac:	movzwl (%r12),%ecx
  7e9fb1:	vmovsd %xmm0,(%rax,%rcx,8)
  7e9fb6:	mov    0x28(%rsp),%rax
  7e9fbb:	lea    0xa(%rax),%rcx
  7e9fbf:	add    $0xc,%rax
  7e9fc3:	mov    %rax,%r12
  7e9fc6:	movzwl (%rcx),%eax
  7e9fc9:	mov    %r12,0x28(%rsp)
  7e9fce:	mov    %eax,%r13d
  7e9fd1:	jmp    *0x0(%rbp,%r13,8)
  7e9fd6:	mov    0x38(%rsp),%rsi
  7e9fdb:	mov    0x2(%r12),%eax
  7e9fe0:	mov    0x70(%rsi),%rcx
  7e9fe4:	mov    (%rcx,%rax,8),%rcx
  7e9fe8:	test   %rcx,%rcx
  7e9feb:	jne    7ea002 <MVM_interp_run@@Base+0x1a2>
  7e9fed:	mov    %eax,%edx
  7e9fef:	mov    %r15,%rdi
  7e9ff2:	vzeroupper
  7e9ff5:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7e9ffa:	mov    0x28(%rsp),%r12
  7e9fff:	mov    %rax,%rcx
  7ea002:	mov    0x30(%rsp),%rax
  7ea007:	movzwl (%r12),%edx
  7ea00c:	mov    %rcx,(%rax,%rdx,8)
  7ea010:	mov    0x28(%rsp),%rax
  7ea015:	lea    0x6(%rax),%rcx
  7ea019:	add    $0x8,%rax
  7ea01d:	mov    %rax,%r12
  7ea020:	movzwl (%rcx),%eax
  7ea023:	mov    %r12,0x28(%rsp)
  7ea028:	mov    %eax,%r13d
  7ea02b:	jmp    *0x0(%rbp,%r13,8)
  7ea030:	mov    0x30(%rsp),%rax
  7ea035:	movzwl (%r12),%ecx
  7ea03a:	movzwl 0x2(%r12),%edx
  7ea040:	mov    (%rax,%rdx,8),%rdx
  7ea044:	mov    %rdx,(%rax,%rcx,8)
  7ea048:	mov    0x28(%rsp),%rax
  7ea04d:	lea    0x4(%rax),%rcx
  7ea051:	add    $0x6,%rax
  7ea055:	mov    %rax,%r12
  7ea058:	movzwl (%rcx),%eax
  7ea05b:	mov    %r12,0x28(%rsp)
  7ea060:	mov    %eax,%r13d
  7ea063:	jmp    *0x0(%rbp,%r13,8)
  7ea068:	mov    0x30(%rsp),%rax
  7ea06d:	movzwl 0x2(%r12),%ecx
  7ea073:	movzbl (%rax,%rcx,8),%ecx
  7ea077:	movzwl (%r12),%edx
  7ea07c:	mov    %rcx,(%rax,%rdx,8)
  7ea080:	mov    0x28(%rsp),%rax
  7ea085:	lea    0x4(%rax),%rcx
  7ea089:	add    $0x6,%rax
  7ea08d:	mov    %rax,%r12
  7ea090:	movzwl (%rcx),%eax
  7ea093:	mov    %r12,0x28(%rsp)
  7ea098:	mov    %eax,%r13d
  7ea09b:	jmp    *0x0(%rbp,%r13,8)
  7ea0a0:	mov    0x30(%rsp),%rax
  7ea0a5:	movzwl 0x2(%r12),%ecx
  7ea0ab:	movzwl (%rax,%rcx,8),%ecx
  7ea0af:	movzwl (%r12),%edx
  7ea0b4:	mov    %rcx,(%rax,%rdx,8)
  7ea0b8:	mov    0x28(%rsp),%rax
  7ea0bd:	lea    0x4(%rax),%rcx
  7ea0c1:	add    $0x6,%rax
  7ea0c5:	mov    %rax,%r12
  7ea0c8:	movzwl (%rcx),%eax
  7ea0cb:	mov    %r12,0x28(%rsp)
  7ea0d0:	mov    %eax,%r13d
  7ea0d3:	jmp    *0x0(%rbp,%r13,8)
  7ea0d8:	mov    0x30(%rsp),%rax
  7ea0dd:	movzwl 0x2(%r12),%ecx
  7ea0e3:	mov    (%rax,%rcx,8),%ecx
  7ea0e6:	movzwl (%r12),%edx
  7ea0eb:	mov    %rcx,(%rax,%rdx,8)
  7ea0ef:	mov    0x28(%rsp),%rax
  7ea0f4:	lea    0x4(%rax),%rcx
  7ea0f8:	add    $0x6,%rax
  7ea0fc:	mov    %rax,%r12
  7ea0ff:	movzwl (%rcx),%eax
  7ea102:	mov    %r12,0x28(%rsp)
  7ea107:	mov    %eax,%r13d
  7ea10a:	jmp    *0x0(%rbp,%r13,8)
  7ea10f:	mov    0x30(%rsp),%rax
  7ea114:	movzwl 0x2(%r12),%ecx
  7ea11a:	movsbq (%rax,%rcx,8),%rcx
  7ea11f:	movzwl (%r12),%edx
  7ea124:	mov    %rcx,(%rax,%rdx,8)
  7ea128:	mov    0x28(%rsp),%rax
  7ea12d:	lea    0x4(%rax),%rcx
  7ea131:	add    $0x6,%rax
  7ea135:	mov    %rax,%r12
  7ea138:	movzwl (%rcx),%eax
  7ea13b:	mov    %r12,0x28(%rsp)
  7ea140:	mov    %eax,%r13d
  7ea143:	jmp    *0x0(%rbp,%r13,8)
  7ea148:	mov    0x30(%rsp),%rax
  7ea14d:	movzwl 0x2(%r12),%ecx
  7ea153:	movswq (%rax,%rcx,8),%rcx
  7ea158:	movzwl (%r12),%edx
  7ea15d:	mov    %rcx,(%rax,%rdx,8)
  7ea161:	mov    0x28(%rsp),%rax
  7ea166:	lea    0x4(%rax),%rcx
  7ea16a:	add    $0x6,%rax
  7ea16e:	mov    %rax,%r12
  7ea171:	movzwl (%rcx),%eax
  7ea174:	mov    %r12,0x28(%rsp)
  7ea179:	mov    %eax,%r13d
  7ea17c:	jmp    *0x0(%rbp,%r13,8)
  7ea181:	mov    0x30(%rsp),%rax
  7ea186:	movzwl 0x2(%r12),%ecx
  7ea18c:	movslq (%rax,%rcx,8),%rcx
  7ea190:	movzwl (%r12),%edx
  7ea195:	mov    %rcx,(%rax,%rdx,8)
  7ea199:	mov    0x28(%rsp),%rax
  7ea19e:	lea    0x4(%rax),%rcx
  7ea1a2:	add    $0x6,%rax
  7ea1a6:	mov    %rax,%r12
  7ea1a9:	movzwl (%rcx),%eax
  7ea1ac:	mov    %r12,0x28(%rsp)
  7ea1b1:	mov    %eax,%r13d
  7ea1b4:	jmp    *0x0(%rbp,%r13,8)
  7ea1b9:	mov    0x30(%rsp),%rax
  7ea1be:	movzwl 0x2(%r12),%ecx
  7ea1c4:	movzbl (%rax,%rcx,8),%ecx
  7ea1c8:	movzwl (%r12),%edx
  7ea1cd:	mov    %cl,(%rax,%rdx,8)
  7ea1d0:	mov    0x28(%rsp),%rax
  7ea1d5:	lea    0x4(%rax),%rcx
  7ea1d9:	add    $0x6,%rax
  7ea1dd:	mov    %rax,%r12
  7ea1e0:	movzwl (%rcx),%eax
  7ea1e3:	mov    %r12,0x28(%rsp)
  7ea1e8:	mov    %eax,%r13d
  7ea1eb:	jmp    *0x0(%rbp,%r13,8)
  7ea1f0:	mov    0x30(%rsp),%rax
  7ea1f5:	movzwl 0x2(%r12),%ecx
  7ea1fb:	movzwl (%rax,%rcx,8),%ecx
  7ea1ff:	movzwl (%r12),%edx
  7ea204:	mov    %cx,(%rax,%rdx,8)
  7ea208:	mov    0x28(%rsp),%rax
  7ea20d:	lea    0x4(%rax),%rcx
  7ea211:	add    $0x6,%rax
  7ea215:	mov    %rax,%r12
  7ea218:	movzwl (%rcx),%eax
  7ea21b:	mov    %r12,0x28(%rsp)
  7ea220:	mov    %eax,%r13d
  7ea223:	jmp    *0x0(%rbp,%r13,8)
  7ea228:	mov    0x30(%rsp),%rax
  7ea22d:	movzwl 0x2(%r12),%ecx
  7ea233:	mov    (%rax,%rcx,8),%ecx
  7ea236:	movzwl (%r12),%edx
  7ea23b:	mov    %ecx,(%rax,%rdx,8)
  7ea23e:	mov    0x28(%rsp),%rax
  7ea243:	lea    0x4(%rax),%rcx
  7ea247:	add    $0x6,%rax
  7ea24b:	mov    %rax,%r12
  7ea24e:	movzwl (%rcx),%eax
  7ea251:	mov    %r12,0x28(%rsp)
  7ea256:	mov    %eax,%r13d
  7ea259:	jmp    *0x0(%rbp,%r13,8)
  7ea25e:	mov    0x30(%rsp),%rax
  7ea263:	movzwl 0x2(%r12),%ecx
  7ea269:	vmovss (%rax,%rcx,8),%xmm0
  7ea26e:	vcvtss2sd %xmm0,%xmm0,%xmm0
  7ea272:	movzwl (%r12),%ecx
  7ea277:	vmovsd %xmm0,(%rax,%rcx,8)
  7ea27c:	mov    0x28(%rsp),%rax
  7ea281:	lea    0x4(%rax),%rcx
  7ea285:	add    $0x6,%rax
  7ea289:	mov    %rax,%r12
  7ea28c:	movzwl (%rcx),%eax
  7ea28f:	mov    %r12,0x28(%rsp)
  7ea294:	mov    %eax,%r13d
  7ea297:	jmp    *0x0(%rbp,%r13,8)
  7ea29c:	nopl   0x0(%rax)
  7ea2a0:	mov    0x30(%rsp),%rax
  7ea2a5:	movzwl 0x2(%r12),%ecx
  7ea2ab:	vmovsd (%rax,%rcx,8),%xmm0
  7ea2b0:	vcvtsd2ss %xmm0,%xmm0,%xmm0
  7ea2b4:	movzwl (%r12),%ecx
  7ea2b9:	vmovss %xmm0,(%rax,%rcx,8)
  7ea2be:	mov    0x28(%rsp),%rax
  7ea2c3:	lea    0x4(%rax),%rcx
  7ea2c7:	add    $0x6,%rax
  7ea2cb:	mov    %rax,%r12
  7ea2ce:	movzwl (%rcx),%eax
  7ea2d1:	mov    %r12,0x28(%rsp)
  7ea2d6:	mov    %eax,%r13d
  7ea2d9:	jmp    *0x0(%rbp,%r13,8)
  7ea2de:	mov    (%r12),%eax
  7ea2e2:	add    0x48(%rsp),%rax
  7ea2e7:	mov    %rax,0x28(%rsp)
  7ea2ec:	mov    0x40(%r15),%rax
  7ea2f0:	test   %rax,%rax
  7ea2f3:	je     7ea300 <MVM_interp_run@@Base+0x4a0>
  7ea2f5:	mov    %r15,%rdi
  7ea2f8:	vzeroupper
  7ea2fb:	call   7ab6b0 <MVMP6str_get_str@@Base+0xf00>
  7ea300:	mov    0x28(%rsp),%rax
  7ea305:	lea    0x2(%rax),%r12
  7ea309:	movzwl (%rax),%eax
  7ea30c:	mov    %r12,0x28(%rsp)
  7ea311:	mov    %eax,%r13d
  7ea314:	jmp    *0x0(%rbp,%r13,8)
  7ea319:	mov    0x30(%rsp),%rax
  7ea31e:	movzwl (%r12),%ecx
  7ea323:	cmpq   $0x0,(%rax,%rcx,8)
  7ea328:	je     7ea43e <MVM_interp_run@@Base+0x5de>
  7ea32e:	mov    0x2(%r12),%eax
  7ea333:	jmp    7ea2e2 <MVM_interp_run@@Base+0x482>
  7ea335:	mov    0x30(%rsp),%rax
  7ea33a:	movzwl (%r12),%ecx
  7ea33f:	vmovsd (%rax,%rcx,8),%xmm0
  7ea344:	vxorpd %xmm1,%xmm1,%xmm1
  7ea348:	vucomisd %xmm1,%xmm0
  7ea34c:	jne    7ea32e <MVM_interp_run@@Base+0x4ce>
  7ea34e:	jp     7ea32e <MVM_interp_run@@Base+0x4ce>
  7ea350:	jmp    7ea43e <MVM_interp_run@@Base+0x5de>
  7ea355:	mov    0x30(%rsp),%rax
  7ea35a:	movzwl (%r12),%ecx
  7ea35f:	vmovsd (%rax,%rcx,8),%xmm0
  7ea364:	vxorpd %xmm1,%xmm1,%xmm1
  7ea368:	vucomisd %xmm1,%xmm0
  7ea36c:	jne    7ea43e <MVM_interp_run@@Base+0x5de>
  7ea372:	jp     7ea43e <MVM_interp_run@@Base+0x5de>
  7ea378:	jmp    7ea32e <MVM_interp_run@@Base+0x4ce>
  7ea37a:	mov    0x30(%rsp),%rax
  7ea37f:	movzwl (%r12),%ecx
  7ea384:	mov    (%rax,%rcx,8),%rax
  7ea388:	test   %rax,%rax
  7ea38b:	je     7ea43e <MVM_interp_run@@Base+0x5de>
  7ea391:	testb  $0x1,0xc(%rax)
  7ea395:	je     7ea3fa <MVM_interp_run@@Base+0x59a>
  7ea397:	lea    -0x59ea90(%rip),%rsi        # 24b90e <MVM_running_threads_context@@Base+0x20b8e6>
  7ea39e:	lea    -0x5a257c(%rip),%rdx        # 247e29 <MVM_running_threads_context@@Base+0x207e01>
  7ea3a5:	lea    -0x5a3ead(%rip),%rcx        # 2464ff <MVM_running_threads_context@@Base+0x2064d7>
  7ea3ac:	xor    %eax,%eax
  7ea3ae:	mov    %r15,%rdi
  7ea3b1:	vzeroupper
  7ea3b4:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7ea3b9:	mov    0x30(%rsp),%rax
  7ea3be:	movzwl (%r12),%ecx
  7ea3c3:	mov    (%rax,%rcx,8),%rax
  7ea3c7:	test   %rax,%rax
  7ea3ca:	je     7ea32e <MVM_interp_run@@Base+0x4ce>
  7ea3d0:	testb  $0x1,0xc(%rax)
  7ea3d4:	jne    7ea397 <MVM_interp_run@@Base+0x537>
  7ea3d6:	cmpl   $0x0,0x24(%rax)
  7ea3da:	jne    7ea43e <MVM_interp_run@@Base+0x5de>
  7ea3dc:	jmp    7ea32e <MVM_interp_run@@Base+0x4ce>
  7ea3e1:	mov    0x30(%rsp),%rax
  7ea3e6:	movzwl (%r12),%ecx
  7ea3eb:	mov    (%rax,%rcx,8),%rax
  7ea3ef:	test   %rax,%rax
  7ea3f2:	je     7ea43e <MVM_interp_run@@Base+0x5de>
  7ea3f4:	testb  $0x1,0xc(%rax)
  7ea3f8:	jne    7ea43e <MVM_interp_run@@Base+0x5de>
  7ea3fa:	cmpl   $0x0,0x24(%rax)
  7ea3fe:	jne    7ea32e <MVM_interp_run@@Base+0x4ce>
  7ea404:	jmp    7ea43e <MVM_interp_run@@Base+0x5de>
  7ea406:	mov    0x30(%rsp),%rax
  7ea40b:	movzwl (%r12),%ecx
  7ea410:	mov    (%rax,%rcx,8),%rax
  7ea414:	test   %rax,%rax
  7ea417:	je     7ea32e <MVM_interp_run@@Base+0x4ce>
  7ea41d:	testb  $0x1,0xc(%rax)
  7ea421:	jne    7ea32e <MVM_interp_run@@Base+0x4ce>
  7ea427:	jmp    7ea3d6 <MVM_interp_run@@Base+0x576>
  7ea429:	mov    0x30(%rsp),%rax
  7ea42e:	movzwl (%r12),%ecx
  7ea433:	cmpq   $0x0,(%rax,%rcx,8)
  7ea438:	je     7ea32e <MVM_interp_run@@Base+0x4ce>
  7ea43e:	add    $0x6,%r12
  7ea442:	mov    %r12,%rax
  7ea445:	jmp    7ea2e7 <MVM_interp_run@@Base+0x487>
  7ea44a:	mov    (%r12),%rax
  7ea44e:	mov    0x30(%rsp),%rcx
  7ea453:	movzwl 0x8(%r12),%edx
  7ea459:	mov    (%rcx,%rdx,8),%rcx
  7ea45d:	add    $0xa,%r12
  7ea461:	mov    %r12,0x28(%rsp)
  7ea466:	test   %rcx,%rcx
  7ea469:	js     7ea492 <MVM_interp_run@@Base+0x632>
  7ea46b:	cmp    %rax,%rcx
  7ea46e:	jge    7ea492 <MVM_interp_run@@Base+0x632>
  7ea470:	lea    (%rcx,%rcx,2),%rax
  7ea474:	shl    $0x21,%rax
  7ea478:	movabs $0x200000000,%rcx
  7ea482:	add    %rax,%rcx
  7ea485:	sar    $0x20,%rcx
  7ea489:	mov    (%r12,%rcx,1),%eax
  7ea48d:	jmp    7ea2e2 <MVM_interp_run@@Base+0x482>
  7ea492:	lea    (%rax,%rax,2),%rax
  7ea496:	lea    (%r12,%rax,2),%rax
  7ea49a:	jmp    7ea2e7 <MVM_interp_run@@Base+0x487>
  7ea49f:	nop
  7ea4a0:	mov    0x20(%rsi),%rsi
  7ea4a4:	test   %rsi,%rsi
  7ea4a7:	je     7ffb7e <MVM_interp_run@@Base+0x15d1e>
  7ea4ad:	dec    %cx
  7ea4b0:	jne    7ea4a0 <MVM_interp_run@@Base+0x640>
  7ea4b2:	jmp    7ea4cc <MVM_interp_run@@Base+0x66c>
  7ea4b4:	mov    0x1a8(%r15),%rsi
  7ea4bb:	movzwl 0x2(%r12),%eax
  7ea4c1:	movzwl 0x4(%r12),%ecx
  7ea4c7:	test   %cx,%cx
  7ea4ca:	jne    7ea4a0 <MVM_interp_run@@Base+0x640>
  7ea4cc:	mov    0x70(%rsi),%rcx
  7ea4d0:	test   %rcx,%rcx
  7ea4d3:	je     7ea52b <MVM_interp_run@@Base+0x6cb>
  7ea4d5:	mov    0xb8(%rcx),%rcx
  7ea4dc:	test   %rcx,%rcx
  7ea4df:	je     7ea52b <MVM_interp_run@@Base+0x6cb>
  7ea4e1:	cmpw   $0x8,(%rcx,%rax,2)
  7ea4e6:	jne    7ea53a <MVM_interp_run@@Base+0x6da>
  7ea4e8:	mov    0x10(%rsi),%rcx
  7ea4ec:	mov    (%rcx,%rax,8),%rcx
  7ea4f0:	test   %rcx,%rcx
  7ea4f3:	jne    7ea50a <MVM_interp_run@@Base+0x6aa>
  7ea4f5:	mov    %eax,%edx
  7ea4f7:	mov    %r15,%rdi
  7ea4fa:	vzeroupper
  7ea4fd:	call   9d0020 <MVM_frame_vivify_lexical@plt>
  7ea502:	mov    0x28(%rsp),%r12
  7ea507:	mov    %rax,%rcx
  7ea50a:	mov    %rcx,%rsi
  7ea50d:	mov    0x30(%rsp),%rax
  7ea512:	movzwl (%r12),%ecx
  7ea517:	mov    %rsi,(%rax,%rcx,8)
  7ea51b:	mov    0x1a8(%r15),%rax
  7ea522:	cmpq   $0x0,0x70(%rax)
  7ea527:	jne    7ea590 <MVM_interp_run@@Base+0x730>
  7ea529:	jmp    7ea54a <MVM_interp_run@@Base+0x6ea>
  7ea52b:	mov    0x30(%rsi),%rcx
  7ea52f:	mov    0x40(%rcx),%rcx
  7ea533:	cmpw   $0x8,(%rcx,%rax,2)
  7ea538:	je     7ea4e8 <MVM_interp_run@@Base+0x688>
  7ea53a:	mov    0x30(%rsp),%rcx
  7ea53f:	movzwl (%r12),%edx
  7ea544:	mov    0x10(%rsi),%rsi
  7ea548:	jmp    7ea588 <MVM_interp_run@@Base+0x728>
  7ea54a:	cmpl   $0x0,0x94(%rax)
  7ea551:	je     7ea590 <MVM_interp_run@@Base+0x730>
  7ea553:	cmpq   $0x0,0x1f0(%r15)
  7ea55b:	je     7ea590 <MVM_interp_run@@Base+0x730>
  7ea55d:	mov    %r15,%rdi
  7ea560:	vzeroupper
  7ea563:	call   9d0030 <MVM_spesh_log_type@plt>
  7ea568:	mov    0x28(%rsp),%rax
  7ea56d:	lea    0x6(%rax),%rcx
  7ea571:	add    $0x8,%rax
  7ea575:	mov    %rax,%r12
  7ea578:	movzwl (%rcx),%eax
  7ea57b:	mov    %r12,0x28(%rsp)
  7ea580:	mov    %eax,%r13d
  7ea583:	jmp    *0x0(%rbp,%r13,8)
  7ea588:	mov    (%rsi,%rax,8),%rax
  7ea58c:	mov    %rax,(%rcx,%rdx,8)
  7ea590:	mov    0x28(%rsp),%rax
  7ea595:	lea    0x6(%rax),%rcx
  7ea599:	add    $0x8,%rax
  7ea59d:	mov    %rax,%r12
  7ea5a0:	movzwl (%rcx),%eax
  7ea5a3:	mov    %r12,0x28(%rsp)
  7ea5a8:	mov    %eax,%r13d
  7ea5ab:	jmp    *0x0(%rbp,%r13,8)
  7ea5b0:	mov    0x1a8(%r15),%rdx
  7ea5b7:	mov    0x70(%rdx),%rax
  7ea5bb:	test   %rax,%rax
  7ea5be:	je     7ea5cc <MVM_interp_run@@Base+0x76c>
  7ea5c0:	mov    0xb0(%rax),%rax
  7ea5c7:	test   %rax,%rax
  7ea5ca:	jne    7ea5d4 <MVM_interp_run@@Base+0x774>
  7ea5cc:	mov    0x30(%rdx),%rax
  7ea5d0:	mov    0x38(%rax),%rax
  7ea5d4:	mov    %rax,%rcx
  7ea5d7:	movzwl 0x2(%r12),%esi
  7ea5dd:	movzwl 0x4(%r12),%eax
  7ea5e3:	movzwl (%rcx,%rax,2),%ecx
  7ea5e7:	test   %si,%si
  7ea5ea:	je     7ea602 <MVM_interp_run@@Base+0x7a2>
  7ea5ec:	nopl   0x0(%rax)
  7ea5f0:	mov    0x20(%rdx),%rdx
  7ea5f4:	test   %rdx,%rdx
  7ea5f7:	je     7fda8a <MVM_interp_run@@Base+0x13c2a>
  7ea5fd:	dec    %si
  7ea600:	jne    7ea5f0 <MVM_interp_run@@Base+0x790>
  7ea602:	mov    %rdx,%r13
  7ea605:	add    $0xfffffff9,%ecx
  7ea608:	cmp    $0x1,%cx
  7ea60c:	ja     7ea67f <MVM_interp_run@@Base+0x81f>
  7ea60e:	mov    0x30(%rsp),%rcx
  7ea613:	mov    (%rcx,%rax,8),%rbx
  7ea617:	test   %rbx,%rbx
  7ea61a:	je     7ea652 <MVM_interp_run@@Base+0x7f2>
  7ea61c:	movzbl 0xd(%r13),%eax
  7ea621:	mov    %eax,%ecx
  7ea623:	and    $0x2,%cl
  7ea626:	je     7ea652 <MVM_interp_run@@Base+0x7f2>
  7ea628:	movzbl 0xd(%rbx),%ecx
  7ea62c:	test   $0x2,%cl
  7ea62f:	jne    7ea652 <MVM_interp_run@@Base+0x7f2>
  7ea631:	test   $0x4,%al
  7ea633:	jne    7ea64c <MVM_interp_run@@Base+0x7ec>
  7ea635:	mov    %r15,%rdi
  7ea638:	mov    %r13,%rsi
  7ea63b:	vzeroupper
  7ea63e:	call   7aaea0 <MVMP6str_get_str@@Base+0x6f0>
  7ea643:	movzbl 0xd(%rbx),%ecx
  7ea647:	mov    0x28(%rsp),%r12
  7ea64c:	or     $0x20,%cl
  7ea64f:	mov    %cl,0xd(%rbx)
  7ea652:	mov    0x10(%r13),%rax
  7ea656:	movzwl (%r12),%ecx
  7ea65b:	mov    %rbx,(%rax,%rcx,8)
  7ea65f:	mov    0x28(%rsp),%rax
  7ea664:	lea    0x6(%rax),%rcx
  7ea668:	add    $0x8,%rax
  7ea66c:	mov    %rax,%r12
  7ea66f:	movzwl (%rcx),%eax
  7ea672:	mov    %r12,0x28(%rsp)
  7ea677:	mov    %eax,%r13d
  7ea67a:	jmp    *0x0(%rbp,%r13,8)
  7ea67f:	mov    0x10(%r13),%rcx
  7ea683:	movzwl (%r12),%edx
  7ea688:	mov    0x30(%rsp),%rsi
  7ea68d:	jmp    7ea588 <MVM_interp_run@@Base+0x728>
  7ea692:	mov    0x38(%rsp),%rsi
  7ea697:	mov    0x2(%r12),%eax
  7ea69c:	mov    0x70(%rsi),%rcx
  7ea6a0:	mov    (%rcx,%rax,8),%rcx
  7ea6a4:	test   %rcx,%rcx
  7ea6a7:	jne    7ea6b9 <MVM_interp_run@@Base+0x859>
  7ea6a9:	mov    %eax,%edx
  7ea6ab:	mov    %r15,%rdi
  7ea6ae:	vzeroupper
  7ea6b1:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7ea6b6:	mov    %rax,%rcx
  7ea6b9:	mov    %rcx,%rsi
  7ea6bc:	mov    %r15,%rdi
  7ea6bf:	mov    $0x4,%edx
  7ea6c4:	vzeroupper
  7ea6c7:	call   9d0040 <MVM_frame_find_lexical_by_name@plt>
  7ea6cc:	mov    (%rax),%rax
  7ea6cf:	mov    0x30(%rsp),%rcx
  7ea6d4:	mov    0x28(%rsp),%rdx
  7ea6d9:	movzwl (%rdx),%edx
  7ea6dc:	jmp    7ea58c <MVM_interp_run@@Base+0x72c>
  7ea6e1:	mov    0x38(%rsp),%rsi
  7ea6e6:	mov    0x2(%r12),%eax
  7ea6eb:	mov    0x70(%rsi),%rcx
  7ea6ef:	mov    (%rcx,%rax,8),%rcx
  7ea6f3:	test   %rcx,%rcx
  7ea6f6:	jne    7ea708 <MVM_interp_run@@Base+0x8a8>
  7ea6f8:	mov    %eax,%edx
  7ea6fa:	mov    %r15,%rdi
  7ea6fd:	vzeroupper
  7ea700:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7ea705:	mov    %rax,%rcx
  7ea708:	mov    %rcx,%rsi
  7ea70b:	mov    %r15,%rdi
  7ea70e:	mov    $0x6,%edx
  7ea713:	vzeroupper
  7ea716:	call   9d0040 <MVM_frame_find_lexical_by_name@plt>
  7ea71b:	vmovsd (%rax),%xmm0
  7ea71f:	mov    0x30(%rsp),%rax
  7ea724:	mov    0x28(%rsp),%rcx
  7ea729:	movzwl (%rcx),%ecx
  7ea72c:	vmovsd %xmm0,(%rax,%rcx,8)
  7ea731:	mov    0x28(%rsp),%rax
  7ea736:	lea    0x6(%rax),%rcx
  7ea73a:	add    $0x8,%rax
  7ea73e:	mov    %rax,%r12
  7ea741:	movzwl (%rcx),%eax
  7ea744:	mov    %r12,0x28(%rsp)
  7ea749:	mov    %eax,%r13d
  7ea74c:	jmp    *0x0(%rbp,%r13,8)
  7ea751:	mov    0x38(%rsp),%rsi
  7ea756:	mov    0x2(%r12),%eax
  7ea75b:	mov    0x70(%rsi),%rcx
  7ea75f:	mov    (%rcx,%rax,8),%rcx
  7ea763:	test   %rcx,%rcx
  7ea766:	jne    7ea778 <MVM_interp_run@@Base+0x918>
  7ea768:	mov    %eax,%edx
  7ea76a:	mov    %r15,%rdi
  7ea76d:	vzeroupper
  7ea770:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7ea775:	mov    %rax,%rcx
  7ea778:	mov    %rcx,%rsi
  7ea77b:	mov    %r15,%rdi
  7ea77e:	mov    $0x7,%edx
  7ea783:	jmp    7ea6c4 <MVM_interp_run@@Base+0x864>
  7ea788:	mov    0x38(%rsp),%rsi
  7ea78d:	mov    0x2(%r12),%eax
  7ea792:	mov    0x70(%rsi),%rcx
  7ea796:	mov    (%rcx,%rax,8),%rcx
  7ea79a:	test   %rcx,%rcx
  7ea79d:	jne    7ea7af <MVM_interp_run@@Base+0x94f>
  7ea79f:	mov    %eax,%edx
  7ea7a1:	mov    %r15,%rdi
  7ea7a4:	vzeroupper
  7ea7a7:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7ea7ac:	mov    %rax,%rcx
  7ea7af:	mov    %rcx,%rdx
  7ea7b2:	mov    0x1a8(%r15),%rax
  7ea7b9:	mov    %rax,0xa0(%rsp)
  7ea7c1:	movq   $0x0,0xb8(%rsp)
  7ea7cd:	movw   $0x0,0xc2(%rsp)
  7ea7d7:	movb   $0x0,0xc4(%rsp)
  7ea7df:	movl   $0xfffffffe,0xb4(%rsp)
  7ea7ea:	mov    0x60(%r15),%eax
  7ea7ee:	cmp    $0xf,%rax
  7ea7f2:	ja     7ea891 <MVM_interp_run@@Base+0xa31>
  7ea7f8:	mov    0x70(%r15),%rsi
  7ea7fc:	lea    0xa0(%rsp),%rdi
  7ea804:	mov    %rdi,(%rsi,%rax,8)
  7ea808:	inc    %eax
  7ea80a:	mov    %eax,0x60(%r15)
  7ea80e:	cmp    $0xf,%eax
  7ea811:	ja     7ea8b7 <MVM_interp_run@@Base+0xa57>
  7ea817:	mov    0x70(%r15),%rcx
  7ea81b:	mov    %eax,%esi
  7ea81d:	lea    0xb8(%rsp),%rdi
  7ea825:	mov    %rdi,(%rcx,%rsi,8)
  7ea829:	inc    %eax
  7ea82b:	mov    %eax,0x60(%r15)
  7ea82f:	movw   $0x1,0xc0(%rsp)
  7ea839:	lea    0xa0(%rsp),%rsi
  7ea841:	mov    %r15,%rdi
  7ea844:	mov    $0x8,%ecx
  7ea849:	vzeroupper
  7ea84c:	call   9d0fa0 <MVM_frame_lexical_lookup_using_frame_walker@plt>
  7ea851:	test   %rax,%rax
  7ea854:	je     7ea881 <MVM_interp_run@@Base+0xa21>
  7ea856:	mov    (%rax),%rsi
  7ea859:	mov    0x30(%rsp),%rax
  7ea85e:	mov    0x28(%rsp),%rcx
  7ea863:	movzwl (%rcx),%ecx
  7ea866:	mov    %rsi,(%rax,%rcx,8)
  7ea86a:	mov    0x1a8(%r15),%rax
  7ea871:	cmpq   $0x0,0x70(%rax)
  7ea876:	jne    7ea590 <MVM_interp_run@@Base+0x730>
  7ea87c:	jmp    7ea54a <MVM_interp_run@@Base+0x6ea>
  7ea881:	mov    0x10(%r15),%rax
  7ea885:	mov    0x708(%rax),%rax
  7ea88c:	jmp    7ea6cf <MVM_interp_run@@Base+0x86f>
  7ea891:	lea    0xa0(%rsp),%rsi
  7ea899:	mov    %r15,%rdi
  7ea89c:	mov    %rdx,%rbx
  7ea89f:	vzeroupper
  7ea8a2:	call   7ab120 <MVMP6str_get_str@@Base+0x970>
  7ea8a7:	mov    %rbx,%rdx
  7ea8aa:	mov    0x60(%r15),%eax
  7ea8ae:	cmp    $0xf,%eax
  7ea8b1:	jbe    7ea817 <MVM_interp_run@@Base+0x9b7>
  7ea8b7:	mov    %r15,%rdi
  7ea8ba:	lea    0xb8(%rsp),%rsi
  7ea8c2:	mov    %rdx,%rbx
  7ea8c5:	vzeroupper
  7ea8c8:	call   7ab120 <MVMP6str_get_str@@Base+0x970>
  7ea8cd:	mov    %rbx,%rdx
  7ea8d0:	jmp    7ea82f <MVM_interp_run@@Base+0x9cf>
  7ea8d5:	data16 cs nopw 0x0(%rax,%rax,1)
  7ea8e0:	mov    0x38(%rsp),%rsi
  7ea8e5:	mov    (%r12),%eax
  7ea8e9:	mov    0x70(%rsi),%rcx
  7ea8ed:	mov    (%rcx,%rax,8),%rcx
  7ea8f1:	test   %rcx,%rcx
  7ea8f4:	jne    7ea90b <MVM_interp_run@@Base+0xaab>
  7ea8f6:	mov    %eax,%edx
  7ea8f8:	mov    %r15,%rdi
  7ea8fb:	vzeroupper
  7ea8fe:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7ea903:	mov    0x28(%rsp),%r12
  7ea908:	mov    %rax,%rcx
  7ea90b:	mov    %rcx,%rsi
  7ea90e:	mov    0x30(%rsp),%rax
  7ea913:	movzwl 0x4(%r12),%ecx
  7ea919:	mov    (%rax,%rcx,8),%rcx
  7ea91d:	mov    %r15,%rdi
  7ea920:	mov    $0x4,%edx
  7ea925:	vzeroupper
  7ea928:	call   9d0050 <MVM_frame_bind_lexical_by_name@plt>
  7ea92d:	mov    0x28(%rsp),%rax
  7ea932:	lea    0x6(%rax),%rcx
  7ea936:	add    $0x8,%rax
  7ea93a:	mov    %rax,%r12
  7ea93d:	movzwl (%rcx),%eax
  7ea940:	mov    %r12,0x28(%rsp)
  7ea945:	mov    %eax,%r13d
  7ea948:	jmp    *0x0(%rbp,%r13,8)
  7ea94d:	nopl   (%rax)
  7ea950:	mov    0x38(%rsp),%rsi
  7ea955:	mov    (%r12),%eax
  7ea959:	mov    0x70(%rsi),%rcx
  7ea95d:	mov    (%rcx,%rax,8),%rcx
  7ea961:	test   %rcx,%rcx
  7ea964:	jne    7ea97b <MVM_interp_run@@Base+0xb1b>
  7ea966:	mov    %eax,%edx
  7ea968:	mov    %r15,%rdi
  7ea96b:	vzeroupper
  7ea96e:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7ea973:	mov    0x28(%rsp),%r12
  7ea978:	mov    %rax,%rcx
  7ea97b:	mov    %rcx,%rsi
  7ea97e:	mov    0x30(%rsp),%rax
  7ea983:	movzwl 0x4(%r12),%ecx
  7ea989:	mov    (%rax,%rcx,8),%rcx
  7ea98d:	mov    %r15,%rdi
  7ea990:	mov    $0x6,%edx
  7ea995:	vzeroupper
  7ea998:	call   9d0050 <MVM_frame_bind_lexical_by_name@plt>
  7ea99d:	mov    0x28(%rsp),%rax
  7ea9a2:	lea    0x6(%rax),%rcx
  7ea9a6:	add    $0x8,%rax
  7ea9aa:	mov    %rax,%r12
  7ea9ad:	movzwl (%rcx),%eax
  7ea9b0:	mov    %r12,0x28(%rsp)
  7ea9b5:	mov    %eax,%r13d
  7ea9b8:	jmp    *0x0(%rbp,%r13,8)
  7ea9bd:	nopl   (%rax)
  7ea9c0:	mov    0x38(%rsp),%rsi
  7ea9c5:	mov    (%r12),%eax
  7ea9c9:	mov    0x70(%rsi),%rcx
  7ea9cd:	mov    (%rcx,%rax,8),%rcx
  7ea9d1:	test   %rcx,%rcx
  7ea9d4:	jne    7ea9eb <MVM_interp_run@@Base+0xb8b>
  7ea9d6:	mov    %eax,%edx
  7ea9d8:	mov    %r15,%rdi
  7ea9db:	vzeroupper
  7ea9de:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7ea9e3:	mov    0x28(%rsp),%r12
  7ea9e8:	mov    %rax,%rcx
  7ea9eb:	mov    %rcx,%rsi
  7ea9ee:	mov    0x30(%rsp),%rax
  7ea9f3:	movzwl 0x4(%r12),%ecx
  7ea9f9:	mov    (%rax,%rcx,8),%rcx
  7ea9fd:	mov    %r15,%rdi
  7eaa00:	mov    $0x7,%edx
  7eaa05:	vzeroupper
  7eaa08:	call   9d0050 <MVM_frame_bind_lexical_by_name@plt>
  7eaa0d:	mov    0x28(%rsp),%rax
  7eaa12:	lea    0x6(%rax),%rcx
  7eaa16:	add    $0x8,%rax
  7eaa1a:	mov    %rax,%r12
  7eaa1d:	movzwl (%rcx),%eax
  7eaa20:	mov    %r12,0x28(%rsp)
  7eaa25:	mov    %eax,%r13d
  7eaa28:	jmp    *0x0(%rbp,%r13,8)
  7eaa2d:	nopl   (%rax)
  7eaa30:	mov    0x38(%rsp),%rsi
  7eaa35:	mov    (%r12),%eax
  7eaa39:	mov    0x70(%rsi),%rcx
  7eaa3d:	mov    (%rcx,%rax,8),%rcx
  7eaa41:	test   %rcx,%rcx
  7eaa44:	jne    7eaa5b <MVM_interp_run@@Base+0xbfb>
  7eaa46:	mov    %eax,%edx
  7eaa48:	mov    %r15,%rdi
  7eaa4b:	vzeroupper
  7eaa4e:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7eaa53:	mov    0x28(%rsp),%r12
  7eaa58:	mov    %rax,%rcx
  7eaa5b:	mov    %rcx,%rsi
  7eaa5e:	mov    0x30(%rsp),%rax
  7eaa63:	movzwl 0x4(%r12),%ecx
  7eaa69:	mov    (%rax,%rcx,8),%rcx
  7eaa6d:	mov    %r15,%rdi
  7eaa70:	mov    $0x8,%edx
  7eaa75:	vzeroupper
  7eaa78:	call   9d0050 <MVM_frame_bind_lexical_by_name@plt>
  7eaa7d:	mov    0x28(%rsp),%rax
  7eaa82:	lea    0x6(%rax),%rcx
  7eaa86:	add    $0x8,%rax
  7eaa8a:	mov    %rax,%r12
  7eaa8d:	movzwl (%rcx),%eax
  7eaa90:	mov    %r12,0x28(%rsp)
  7eaa95:	mov    %eax,%r13d
  7eaa98:	jmp    *0x0(%rbp,%r13,8)
  7eaa9d:	lea    -0x4f324e(%rip),%rsi        # 2f7856 <MVM_running_threads_context@@Base+0x2b782e>
  7eaaa4:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7eaaa9:	mov    0x1a8(%r15),%rax
  7eaab0:	mov    0x28(%rax),%rax
  7eaab4:	test   %rax,%rax
  7eaab7:	je     7eab59 <MVM_interp_run@@Base+0xcf9>
  7eaabd:	mov    0x30(%rsp),%rcx
  7eaac2:	movzwl 0x2(%r12),%edx
  7eaac8:	mov    (%rcx,%rdx,8),%rdx
  7eaacc:	mov    %rax,0xa0(%rsp)
  7eaad4:	movq   $0x0,0xb8(%rsp)
  7eaae0:	movw   $0x0,0xc2(%rsp)
  7eaaea:	movb   $0x0,0xc4(%rsp)
  7eaaf2:	movl   $0xfffffffe,0xb4(%rsp)
  7eaafd:	mov    0x60(%r15),%eax
  7eab01:	cmp    $0xf,%rax
  7eab05:	ja     7eab65 <MVM_interp_run@@Base+0xd05>
  7eab07:	mov    0x70(%r15),%rsi
  7eab0b:	lea    0xa0(%rsp),%rdi
  7eab13:	mov    %rdi,(%rsi,%rax,8)
  7eab17:	inc    %eax
  7eab19:	mov    %eax,0x60(%r15)
  7eab1d:	cmp    $0xf,%eax
  7eab20:	ja     7eab87 <MVM_interp_run@@Base+0xd27>
  7eab22:	mov    0x70(%r15),%rcx
  7eab26:	mov    %eax,%esi
  7eab28:	lea    0xb8(%rsp),%rdi
  7eab30:	mov    %rdi,(%rcx,%rsi,8)
  7eab34:	inc    %eax
  7eab36:	mov    %eax,0x60(%r15)
  7eab3a:	movw   $0x100,0xc0(%rsp)
  7eab44:	lea    0xa0(%rsp),%rsi
  7eab4c:	mov    %r15,%rdi
  7eab4f:	vzeroupper
  7eab52:	call   9d0fd0 <MVM_frame_getdynlex_with_frame_walker@plt>
  7eab57:	jmp    7eaba2 <MVM_interp_run@@Base+0xd42>
  7eab59:	lea    -0x58a4a1(%rip),%rsi        # 2606bf <MVM_running_threads_context@@Base+0x220697>
  7eab60:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7eab65:	lea    0xa0(%rsp),%rsi
  7eab6d:	mov    %r15,%rdi
  7eab70:	mov    %rdx,%rbx
  7eab73:	vzeroupper
  7eab76:	call   7ab120 <MVMP6str_get_str@@Base+0x970>
  7eab7b:	mov    %rbx,%rdx
  7eab7e:	mov    0x60(%r15),%eax
  7eab82:	cmp    $0xf,%eax
  7eab85:	jbe    7eab22 <MVM_interp_run@@Base+0xcc2>
  7eab87:	mov    %r15,%rdi
  7eab8a:	lea    0xb8(%rsp),%rsi
  7eab92:	mov    %rdx,%rbx
  7eab95:	vzeroupper
  7eab98:	call   7ab120 <MVMP6str_get_str@@Base+0x970>
  7eab9d:	mov    %rbx,%rdx
  7eaba0:	jmp    7eab3a <MVM_interp_run@@Base+0xcda>
  7eaba2:	mov    0x30(%rsp),%rcx
  7eaba7:	mov    0x28(%rsp),%rdx
  7eabac:	movzwl (%rdx),%edx
  7eabaf:	mov    %rax,(%rcx,%rdx,8)
  7eabb3:	mov    0x28(%rsp),%rax
  7eabb8:	lea    0x4(%rax),%rcx
  7eabbc:	add    $0x6,%rax
  7eabc0:	mov    %rax,%r12
  7eabc3:	movzwl (%rcx),%eax
  7eabc6:	mov    %r12,0x28(%rsp)
  7eabcb:	mov    %eax,%r13d
  7eabce:	jmp    *0x0(%rbp,%r13,8)
  7eabd3:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7eabe0:	mov    0x30(%rsp),%rax
  7eabe5:	movzwl (%r12),%ecx
  7eabea:	mov    (%rax,%rcx,8),%rsi
  7eabee:	movzwl 0x2(%r12),%ecx
  7eabf4:	mov    (%rax,%rcx,8),%rdx
  7eabf8:	mov    0x1a8(%r15),%rax
  7eabff:	mov    0x28(%rax),%rcx
  7eac03:	mov    %r15,%rdi
  7eac06:	vzeroupper
  7eac09:	call   9d0060 <MVM_frame_binddynlex@plt>
  7eac0e:	mov    0x28(%rsp),%rax
  7eac13:	lea    0x4(%rax),%rcx
  7eac17:	add    $0x6,%rax
  7eac1b:	mov    %rax,%r12
  7eac1e:	movzwl (%rcx),%eax
  7eac21:	mov    %r12,0x28(%rsp)
  7eac26:	mov    %eax,%r13d
  7eac29:	jmp    *0x0(%rbp,%r13,8)
  7eac2e:	xchg   %ax,%ax
  7eac30:	mov    0x30(%rsp),%rdx
  7eac35:	movzwl (%r12),%eax
  7eac3a:	mov    (%rdx,%rax,8),%r14
  7eac3e:	mov    0x38(%rsp),%rsi
  7eac43:	mov    0x2(%r12),%eax
  7eac48:	mov    0x70(%rsi),%rcx
  7eac4c:	mov    (%rcx,%rax,8),%r13
  7eac50:	mov    %r12,%rcx
  7eac53:	test   %r13,%r13
  7eac56:	jne    7eac72 <MVM_interp_run@@Base+0xe12>
  7eac58:	mov    %eax,%edx
  7eac5a:	mov    %r15,%rdi
  7eac5d:	vzeroupper
  7eac60:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7eac65:	mov    %rax,%r13
  7eac68:	mov    0x30(%rsp),%rdx
  7eac6d:	mov    0x28(%rsp),%rcx
  7eac72:	movswl 0x8(%rcx),%ebp
  7eac76:	cmp    $0x3,%ebp
  7eac79:	jae    7eae86 <MVM_interp_run@@Base+0x1026>
  7eac7f:	testb  $0x1,0xc(%r14)
  7eac84:	jne    7eae6a <MVM_interp_run@@Base+0x100a>
  7eac8a:	mov    %rdx,%rax
  7eac8d:	mov    0x10(%r14),%rdx
  7eac91:	mov    0x10(%rdx),%rdx
  7eac95:	cmpl   $0x6,0x1c8(%rdx)
  7eac9c:	jne    7eae6a <MVM_interp_run@@Base+0x100a>
  7eaca2:	movzwl 0x6(%rcx),%ecx
  7eaca6:	mov    (%rax,%rcx,8),%rax
  7eacaa:	mov    %rax,0x398(%rsp)
  7eacb2:	mov    0x18(%r14),%r12
  7eacb6:	cmpb   $0x0,0xac(%r12)
  7eacbf:	jne    7eacd6 <MVM_interp_run@@Base+0xe76>
  7eacc1:	mov    0x20(%r12),%rsi
  7eacc6:	mov    %r15,%rdi
  7eacc9:	mov    %r12,%rdx
  7eaccc:	xor    %ecx,%ecx
  7eacce:	vzeroupper
  7eacd1:	call   9d0070 <MVM_bytecode_finish_frame@plt>
  7eacd6:	mov    0x88(%r12),%eax
  7eacde:	mov    %eax,%r15d
  7eace1:	test   %r15,%r15
  7eace4:	je     7eae27 <MVM_interp_run@@Base+0xfc7>
  7eacea:	mov    0x48(%r12),%rsi
  7eacef:	mov    0x50(%r12),%r14
  7eacf4:	test   %rsi,%rsi
  7eacf7:	je     7ead50 <MVM_interp_run@@Base+0xef0>
  7eacf9:	test   %r13,%r13
  7eacfc:	je     7eae9c <MVM_interp_run@@Base+0x103c>
  7ead02:	mov    0x40(%rsp),%rdi
  7ead07:	mov    0x10(%rdi),%rax
  7ead0b:	cmp    0x708(%rax),%r13
  7ead12:	je     7eae76 <MVM_interp_run@@Base+0x1016>
  7ead18:	mov    0x10(%r13),%rax
  7ead1c:	mov    0x10(%rax),%rax
  7ead20:	cmpl   $0x0,0x1c8(%rax)
  7ead27:	jne    7eae76 <MVM_interp_run@@Base+0x1016>
  7ead2d:	testb  $0x1,0xc(%r13)
  7ead32:	jne    7eae76 <MVM_interp_run@@Base+0x1016>
  7ead38:	mov    %r14,%rdx
  7ead3b:	mov    %r13,%rcx
  7ead3e:	vzeroupper
  7ead41:	call   7d3760 <MVM_index_hash_fetch@@Base+0x90>
  7ead46:	cmp    $0xffffffff,%eax
  7ead49:	jne    7ead9b <MVM_interp_run@@Base+0xf3b>
  7ead4b:	jmp    7eae27 <MVM_interp_run@@Base+0xfc7>
  7ead50:	xor    %eax,%eax
  7ead52:	mov    %eax,%ebx
  7ead54:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ead60:	mov    (%r14,%rbx,8),%rdx
  7ead64:	mov    0x40(%rsp),%rdi
  7ead69:	mov    %r13,%rsi
  7ead6c:	vzeroupper
  7ead6f:	call   9cfb30 <MVM_string_equal@plt>
  7ead74:	test   %rax,%rax
  7ead77:	jne    7ead90 <MVM_interp_run@@Base+0xf30>
  7ead79:	inc    %rbx
  7ead7c:	cmp    %rbx,%r15
  7ead7f:	jne    7ead60 <MVM_interp_run@@Base+0xf00>
  7ead81:	jmp    7eae27 <MVM_interp_run@@Base+0xfc7>
  7ead86:	cs nopw 0x0(%rax,%rax,1)
  7ead90:	mov    %ebx,%eax
  7ead92:	cmp    $0xffffffff,%eax
  7ead95:	je     7eae27 <MVM_interp_run@@Base+0xfc7>
  7ead9b:	mov    0x40(%r12),%rcx
  7eada0:	mov    %eax,%eax
  7eada2:	mov    %eax,%r14d
  7eada5:	cmpw   $0x8,(%rcx,%r14,2)
  7eadab:	jne    7eae27 <MVM_interp_run@@Base+0xfc7>
  7eadad:	mov    0x398(%rsp),%rbx
  7eadb5:	test   %rbx,%rbx
  7eadb8:	mov    0x40(%rsp),%r15
  7eadbd:	je     7eadee <MVM_interp_run@@Base+0xf8e>
  7eadbf:	movzbl 0xd(%r12),%eax
  7eadc5:	mov    %eax,%ecx
  7eadc7:	and    $0x2,%cl
  7eadca:	je     7eadee <MVM_interp_run@@Base+0xf8e>
  7eadcc:	movzbl 0xd(%rbx),%ecx
  7eadd0:	test   $0x2,%cl
  7eadd3:	jne    7eadee <MVM_interp_run@@Base+0xf8e>
  7eadd5:	test   $0x4,%al
  7eadd7:	jne    7eade8 <MVM_interp_run@@Base+0xf88>
  7eadd9:	mov    %r15,%rdi
  7eaddc:	mov    %r12,%rsi
  7eaddf:	call   7aaea0 <MVMP6str_get_str@@Base+0x6f0>
  7eade4:	movzbl 0xd(%rbx),%ecx
  7eade8:	or     $0x20,%cl
  7eadeb:	mov    %cl,0xd(%rbx)
  7eadee:	mov    0x58(%r12),%rax
  7eadf3:	mov    %rbx,(%rax,%r14,8)
  7eadf7:	mov    0x60(%r12),%rcx
  7eadfc:	mov    %bpl,(%rcx,%r14,1)
  7eae00:	mov    0x28(%rsp),%rax
  7eae05:	lea    0xa(%rax),%rcx
  7eae09:	add    $0xc,%rax
  7eae0d:	mov    %rax,%r12
  7eae10:	lea    0x1e9df9(%rip),%rbp        # 9d4c10 <MVM_zig_repr_ops@@Base+0xc48>
  7eae17:	movzwl (%rcx),%eax
  7eae1a:	mov    %r12,0x28(%rsp)
  7eae1f:	mov    %eax,%r13d
  7eae22:	jmp    *0x0(%rbp,%r13,8)
  7eae27:	mov    0x40(%rsp),%rbx
  7eae2c:	mov    %rbx,%rdi
  7eae2f:	mov    %r13,%rsi
  7eae32:	vzeroupper
  7eae35:	call   9cd710 <MVM_string_utf8_encode_C_string@plt>
  7eae3a:	mov    %rax,%rcx
  7eae3d:	mov    %rax,0x5b0(%rsp)
  7eae45:	movq   $0x0,0x5b8(%rsp)
  7eae51:	lea    -0x41a2c1(%rip),%rdx        # 3d0b97 <MVM_running_threads_context@@Base+0x390b6f>
  7eae58:	xor    %eax,%eax
  7eae5a:	lea    0x5b0(%rsp),%rsi
  7eae62:	mov    %rbx,%rdi
  7eae65:	call   9cd720 <MVM_exception_throw_adhoc_free@plt>
  7eae6a:	lea    -0x58db89(%rip),%rsi        # 25d2e8 <MVM_running_threads_context@@Base+0x21d2c0>
  7eae71:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7eae76:	mov    %r13,%rsi
  7eae79:	mov    0x40(%rsp),%rdi
  7eae7e:	vzeroupper
  7eae81:	call   7d3710 <MVM_index_hash_fetch@@Base+0x40>
  7eae86:	lea    -0x41b50c(%rip),%rsi        # 3cf981 <MVM_running_threads_context@@Base+0x38f959>
  7eae8d:	xor    %eax,%eax
  7eae8f:	mov    %r15,%rdi
  7eae92:	mov    %ebp,%edx
  7eae94:	vzeroupper
  7eae97:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7eae9c:	xor    %eax,%eax
  7eae9e:	mov    %eax,%esi
  7eaea0:	mov    0x40(%rsp),%rdi
  7eaea5:	vzeroupper
  7eaea8:	call   7d3710 <MVM_index_hash_fetch@@Base+0x40>
  7eaead:	mov    0x30(%rsp),%rax
  7eaeb2:	movzwl 0x2(%r12),%ecx
  7eaeb8:	mov    (%rax,%rcx,8),%rsi
  7eaebc:	mov    0x10(%rsi),%rcx
  7eaec0:	mov    0x10(%rcx),%rcx
  7eaec4:	cmpl   $0x10,0x1c8(%rcx)
  7eaecb:	jne    7eaeed <MVM_interp_run@@Base+0x108d>
  7eaecd:	testb  $0x1,0xc(%rsi)
  7eaed1:	jne    7eaeed <MVM_interp_run@@Base+0x108d>
  7eaed3:	movzwl 0x4(%r12),%ecx
  7eaed9:	mov    (%rax,%rcx,8),%rdx
  7eaedd:	mov    %r15,%rdi
  7eaee0:	vzeroupper
  7eaee3:	call   9d0080 <MVM_context_lexical_primspec@plt>
  7eaee8:	jmp    7ea6cf <MVM_interp_run@@Base+0x86f>
  7eaeed:	lea    -0x5a897b(%rip),%rsi        # 242579 <MVM_running_threads_context@@Base+0x202551>
  7eaef4:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7eaef9:	mov    0x30(%rsp),%rax
  7eaefe:	movzwl (%r12),%ecx
  7eaf03:	mov    (%rax,%rcx,8),%rsi
  7eaf07:	mov    %r15,%rdi
  7eaf0a:	xor    %edx,%edx
  7eaf0c:	vzeroupper
  7eaf0f:	call   9cfc90 <MVM_args_set_result_int@plt>
  7eaf14:	mov    %r15,%rdi
  7eaf17:	call   9cfe20 <MVM_frame_try_return@plt>
  7eaf1c:	test   %rax,%rax
  7eaf1f:	jne    7ea300 <MVM_interp_run@@Base+0x4a0>
  7eaf25:	jmp    7eb01e <MVM_interp_run@@Base+0x11be>
  7eaf2a:	nopw   0x0(%rax,%rax,1)
  7eaf30:	mov    0x30(%rsp),%rax
  7eaf35:	movzwl (%r12),%ecx
  7eaf3a:	mov    (%rax,%rcx,8),%rsi
  7eaf3e:	mov    %r15,%rdi
  7eaf41:	xor    %edx,%edx
  7eaf43:	vzeroupper
  7eaf46:	call   9cfca0 <MVM_args_set_result_uint@plt>
  7eaf4b:	mov    %r15,%rdi
  7eaf4e:	call   9cfe20 <MVM_frame_try_return@plt>
  7eaf53:	test   %rax,%rax
  7eaf56:	je     7eb01e <MVM_interp_run@@Base+0x11be>
  7eaf5c:	mov    0x28(%rsp),%rax
  7eaf61:	lea    0x2(%rax),%r12
  7eaf65:	movzwl (%rax),%eax
  7eaf68:	mov    %r12,0x28(%rsp)
  7eaf6d:	mov    %eax,%r13d
  7eaf70:	jmp    *0x0(%rbp,%r13,8)
  7eaf75:	mov    0x30(%rsp),%rax
  7eaf7a:	movzwl (%r12),%ecx
  7eaf7f:	vmovsd (%rax,%rcx,8),%xmm0
  7eaf84:	mov    %r15,%rdi
  7eaf87:	xor    %esi,%esi
  7eaf89:	vzeroupper
  7eaf8c:	call   9cfcd0 <MVM_args_set_result_num@plt>
  7eaf91:	mov    %r15,%rdi
  7eaf94:	call   9cfe20 <MVM_frame_try_return@plt>
  7eaf99:	test   %rax,%rax
  7eaf9c:	jne    7ea300 <MVM_interp_run@@Base+0x4a0>
  7eafa2:	jmp    7eb01e <MVM_interp_run@@Base+0x11be>
  7eafa4:	mov    0x30(%rsp),%rax
  7eafa9:	movzwl (%r12),%ecx
  7eafae:	mov    (%rax,%rcx,8),%rsi
  7eafb2:	mov    %r15,%rdi
  7eafb5:	xor    %edx,%edx
  7eafb7:	vzeroupper
  7eafba:	call   9cfcf0 <MVM_args_set_result_str@plt>
  7eafbf:	mov    %r15,%rdi
  7eafc2:	call   9cfe20 <MVM_frame_try_return@plt>
  7eafc7:	test   %rax,%rax
  7eafca:	jne    7ea300 <MVM_interp_run@@Base+0x4a0>
  7eafd0:	jmp    7eb01e <MVM_interp_run@@Base+0x11be>
  7eafd2:	mov    0x30(%rsp),%rax
  7eafd7:	movzwl (%r12),%ecx
  7eafdc:	mov    (%rax,%rcx,8),%rsi
  7eafe0:	mov    %r15,%rdi
  7eafe3:	xor    %edx,%edx
  7eafe5:	vzeroupper
  7eafe8:	call   9cfc70 <MVM_args_set_result_obj@plt>
  7eafed:	mov    %r15,%rdi
  7eaff0:	call   9cfe20 <MVM_frame_try_return@plt>
  7eaff5:	test   %rax,%rax
  7eaff8:	jne    7ea300 <MVM_interp_run@@Base+0x4a0>
  7eaffe:	jmp    7eb01e <MVM_interp_run@@Base+0x11be>
  7eb000:	mov    %r15,%rdi
  7eb003:	xor    %esi,%esi
  7eb005:	vzeroupper
  7eb008:	call   9cfd10 <MVM_args_assert_void_return_ok@plt>
  7eb00d:	mov    %r15,%rdi
  7eb010:	call   9cfe20 <MVM_frame_try_return@plt>
  7eb015:	test   %rax,%rax
  7eb018:	jne    7ea300 <MVM_interp_run@@Base+0x4a0>
  7eb01e:	cmpl   $0x0,0x31c(%r15)
  7eb026:	je     7eb061 <MVM_interp_run@@Base+0x1201>
  7eb028:	mov    0x28(%rsp),%rax
  7eb02d:	mov    0x3b0(%rsp),%rdx
  7eb035:	mov    (%rdx),%rcx
  7eb038:	mov    %rax,(%rcx)
  7eb03b:	mov    0x48(%rsp),%rax
  7eb040:	mov    0x8(%rdx),%rcx
  7eb044:	mov    %rax,(%rcx)
  7eb047:	mov    0x30(%rsp),%rax
  7eb04c:	mov    0x10(%rdx),%rcx
  7eb050:	mov    %rax,(%rcx)
  7eb053:	mov    0x38(%rsp),%rax
  7eb058:	mov    0x18(%rdx),%rcx
  7eb05c:	mov    %rax,(%rcx)
  7eb05f:	jmp    7eb071 <MVM_interp_run@@Base+0x1211>
  7eb061:	vxorps %xmm0,%xmm0,%xmm0
  7eb065:	mov    0x2d0(%rsp),%rax
  7eb06d:	vmovups %ymm0,(%rax)
  7eb071:	lock orl $0x0,-0x40(%rsp)
  7eb077:	add    $0x628,%rsp
  7eb07e:	pop    %rbx
  7eb07f:	pop    %r12
  7eb081:	pop    %r13
  7eb083:	pop    %r14
  7eb085:	pop    %r15
  7eb087:	pop    %rbp
  7eb088:	vzeroupper
  7eb08b:	ret
  7eb08c:	mov    0x30(%rsp),%rax
  7eb091:	movzwl 0x2(%r12),%ecx
  7eb097:	mov    (%rax,%rcx,8),%rcx
  7eb09b:	movzwl 0x4(%r12),%edx
  7eb0a1:	xor    %esi,%esi
  7eb0a3:	cmp    (%rax,%rdx,8),%rcx
  7eb0a7:	sete   %cl
  7eb0aa:	mov    %cl,%sil
  7eb0ad:	mov    %esi,%ecx
  7eb0af:	movzwl (%r12),%edx
  7eb0b4:	mov    %rcx,(%rax,%rdx,8)
  7eb0b8:	mov    0x28(%rsp),%rax
  7eb0bd:	lea    0x6(%rax),%rcx
  7eb0c1:	add    $0x8,%rax
  7eb0c5:	mov    %rax,%r12
  7eb0c8:	movzwl (%rcx),%eax
  7eb0cb:	mov    %r12,0x28(%rsp)
  7eb0d0:	mov    %eax,%r13d
  7eb0d3:	jmp    *0x0(%rbp,%r13,8)
  7eb0d8:	mov    0x30(%rsp),%rax
  7eb0dd:	movzwl 0x2(%r12),%ecx
  7eb0e3:	mov    (%rax,%rcx,8),%rcx
  7eb0e7:	movzwl 0x4(%r12),%edx
  7eb0ed:	xor    %esi,%esi
  7eb0ef:	cmp    (%rax,%rdx,8),%rcx
  7eb0f3:	setne  %cl
  7eb0f6:	jmp    7eb0aa <MVM_interp_run@@Base+0x124a>
  7eb0f8:	mov    0x30(%rsp),%rax
  7eb0fd:	movzwl 0x2(%r12),%ecx
  7eb103:	mov    (%rax,%rcx,8),%rcx
  7eb107:	movzwl 0x4(%r12),%edx
  7eb10d:	xor    %esi,%esi
  7eb10f:	cmp    (%rax,%rdx,8),%rcx
  7eb113:	setl   %cl
  7eb116:	jmp    7eb0aa <MVM_interp_run@@Base+0x124a>
  7eb118:	mov    0x30(%rsp),%rax
  7eb11d:	movzwl 0x2(%r12),%ecx
  7eb123:	mov    (%rax,%rcx,8),%rcx
  7eb127:	movzwl 0x4(%r12),%edx
  7eb12d:	xor    %esi,%esi
  7eb12f:	cmp    (%rax,%rdx,8),%rcx
  7eb133:	setb   %cl
  7eb136:	jmp    7eb0aa <MVM_interp_run@@Base+0x124a>
  7eb13b:	mov    0x30(%rsp),%rax
  7eb140:	movzwl 0x2(%r12),%ecx
  7eb146:	mov    (%rax,%rcx,8),%rcx
  7eb14a:	movzwl 0x4(%r12),%edx
  7eb150:	xor    %esi,%esi
  7eb152:	cmp    (%rax,%rdx,8),%rcx
  7eb156:	setle  %cl
  7eb159:	jmp    7eb0aa <MVM_interp_run@@Base+0x124a>
  7eb15e:	mov    0x30(%rsp),%rax
  7eb163:	movzwl 0x2(%r12),%ecx
  7eb169:	mov    (%rax,%rcx,8),%rcx
  7eb16d:	movzwl 0x4(%r12),%edx
  7eb173:	xor    %esi,%esi
  7eb175:	cmp    (%rax,%rdx,8),%rcx
  7eb179:	setbe  %cl
  7eb17c:	jmp    7eb0aa <MVM_interp_run@@Base+0x124a>
  7eb181:	mov    0x30(%rsp),%rax
  7eb186:	movzwl 0x2(%r12),%ecx
  7eb18c:	mov    (%rax,%rcx,8),%rcx
  7eb190:	movzwl 0x4(%r12),%edx
  7eb196:	xor    %esi,%esi
  7eb198:	cmp    (%rax,%rdx,8),%rcx
  7eb19c:	setg   %cl
  7eb19f:	jmp    7eb0aa <MVM_interp_run@@Base+0x124a>
  7eb1a4:	mov    0x30(%rsp),%rax
  7eb1a9:	movzwl 0x2(%r12),%ecx
  7eb1af:	mov    (%rax,%rcx,8),%rcx
  7eb1b3:	movzwl 0x4(%r12),%edx
  7eb1b9:	xor    %esi,%esi
  7eb1bb:	cmp    (%rax,%rdx,8),%rcx
  7eb1bf:	seta   %cl
  7eb1c2:	jmp    7eb0aa <MVM_interp_run@@Base+0x124a>
  7eb1c7:	mov    0x30(%rsp),%rax
  7eb1cc:	movzwl 0x2(%r12),%ecx
  7eb1d2:	mov    (%rax,%rcx,8),%rcx
  7eb1d6:	movzwl 0x4(%r12),%edx
  7eb1dc:	xor    %esi,%esi
  7eb1de:	cmp    (%rax,%rdx,8),%rcx
  7eb1e2:	setge  %cl
  7eb1e5:	jmp    7eb0aa <MVM_interp_run@@Base+0x124a>
  7eb1ea:	mov    0x30(%rsp),%rax
  7eb1ef:	movzwl 0x2(%r12),%ecx
  7eb1f5:	mov    (%rax,%rcx,8),%rcx
  7eb1f9:	movzwl 0x4(%r12),%edx
  7eb1ff:	xor    %esi,%esi
  7eb201:	cmp    (%rax,%rdx,8),%rcx
  7eb205:	setae  %cl
  7eb208:	jmp    7eb0aa <MVM_interp_run@@Base+0x124a>
  7eb20d:	mov    0x30(%rsp),%rax
  7eb212:	movzwl 0x2(%r12),%ecx
  7eb218:	mov    (%rax,%rcx,8),%rcx
  7eb21c:	movzwl 0x4(%r12),%edx
  7eb222:	cmp    (%rax,%rdx,8),%rcx
  7eb226:	setl   %cl
  7eb229:	setg   %dl
  7eb22c:	sub    %cl,%dl
  7eb22e:	movsbq %dl,%rcx
  7eb232:	movzwl (%r12),%edx
  7eb237:	mov    %rcx,(%rax,%rdx,8)
  7eb23b:	mov    0x28(%rsp),%rax
  7eb240:	lea    0x6(%rax),%rcx
  7eb244:	add    $0x8,%rax
  7eb248:	mov    %rax,%r12
  7eb24b:	movzwl (%rcx),%eax
  7eb24e:	mov    %r12,0x28(%rsp)
  7eb253:	mov    %eax,%r13d
  7eb256:	jmp    *0x0(%rbp,%r13,8)
  7eb25b:	mov    0x30(%rsp),%rax
  7eb260:	movzwl 0x2(%r12),%ecx
  7eb266:	mov    (%rax,%rcx,8),%rcx
  7eb26a:	movzwl 0x4(%r12),%edx
  7eb270:	cmp    (%rax,%rdx,8),%rcx
  7eb274:	seta   %cl
  7eb277:	sbb    $0x0,%cl
  7eb27a:	movsbq %cl,%rcx
  7eb27e:	movzwl (%r12),%edx
  7eb283:	mov    %rcx,(%rax,%rdx,8)
  7eb287:	mov    0x28(%rsp),%rax
  7eb28c:	lea    0x6(%rax),%rcx
  7eb290:	add    $0x8,%rax
  7eb294:	mov    %rax,%r12
  7eb297:	movzwl (%rcx),%eax
  7eb29a:	mov    %r12,0x28(%rsp)
  7eb29f:	mov    %eax,%r13d
  7eb2a2:	jmp    *0x0(%rbp,%r13,8)
  7eb2a7:	mov    0x30(%rsp),%rax
  7eb2ac:	movzwl 0x2(%r12),%ecx
  7eb2b2:	movzwl 0x4(%r12),%edx
  7eb2b8:	mov    (%rax,%rdx,8),%rdx
  7eb2bc:	add    (%rax,%rcx,8),%rdx
  7eb2c0:	movzwl (%r12),%ecx
  7eb2c5:	mov    %rdx,(%rax,%rcx,8)
  7eb2c9:	mov    0x28(%rsp),%rax
  7eb2ce:	lea    0x6(%rax),%rcx
  7eb2d2:	add    $0x8,%rax
  7eb2d6:	mov    %rax,%r12
  7eb2d9:	movzwl (%rcx),%eax
  7eb2dc:	mov    %r12,0x28(%rsp)
  7eb2e1:	mov    %eax,%r13d
  7eb2e4:	jmp    *0x0(%rbp,%r13,8)
  7eb2e9:	mov    0x30(%rsp),%rax
  7eb2ee:	movzwl 0x2(%r12),%ecx
  7eb2f4:	mov    (%rax,%rcx,8),%rcx
  7eb2f8:	movzwl 0x4(%r12),%edx
  7eb2fe:	sub    (%rax,%rdx,8),%rcx
  7eb302:	movzwl (%r12),%edx
  7eb307:	mov    %rcx,(%rax,%rdx,8)
  7eb30b:	mov    0x28(%rsp),%rax
  7eb310:	lea    0x6(%rax),%rcx
  7eb314:	add    $0x8,%rax
  7eb318:	mov    %rax,%r12
  7eb31b:	movzwl (%rcx),%eax
  7eb31e:	mov    %r12,0x28(%rsp)
  7eb323:	mov    %eax,%r13d
  7eb326:	jmp    *0x0(%rbp,%r13,8)
  7eb32b:	mov    0x30(%rsp),%rax
  7eb330:	movzwl 0x2(%r12),%ecx
  7eb336:	movzwl 0x4(%r12),%edx
  7eb33c:	mov    (%rax,%rdx,8),%rdx
  7eb340:	imul   (%rax,%rcx,8),%rdx
  7eb345:	movzwl (%r12),%ecx
  7eb34a:	mov    %rdx,(%rax,%rcx,8)
  7eb34e:	mov    0x28(%rsp),%rax
  7eb353:	lea    0x6(%rax),%rcx
  7eb357:	add    $0x8,%rax
  7eb35b:	mov    %rax,%r12
  7eb35e:	movzwl (%rcx),%eax
  7eb361:	mov    %r12,0x28(%rsp)
  7eb366:	mov    %eax,%r13d
  7eb369:	jmp    *0x0(%rbp,%r13,8)
  7eb36e:	xchg   %ax,%ax
  7eb370:	mov    0x30(%rsp),%rsi
  7eb375:	movzwl 0x4(%r12),%eax
  7eb37b:	mov    (%rsi,%rax,8),%rdi
  7eb37f:	test   %rdi,%rdi
  7eb382:	je     7eb3f4 <MVM_interp_run@@Base+0x1594>
  7eb384:	movzwl 0x2(%r12),%eax
  7eb38a:	mov    (%rsi,%rax,8),%rcx
  7eb38e:	mov    %rcx,%rax
  7eb391:	or     %rdi,%rax
  7eb394:	shr    $0x20,%rax
  7eb398:	je     7eb3b0 <MVM_interp_run@@Base+0x1550>
  7eb39a:	mov    %rcx,%rax
  7eb39d:	cqto
  7eb39f:	idiv   %rdi
  7eb3a2:	jmp    7eb3b6 <MVM_interp_run@@Base+0x1556>
  7eb3a4:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7eb3b0:	mov    %ecx,%eax
  7eb3b2:	xor    %edx,%edx
  7eb3b4:	div    %edi
  7eb3b6:	xor    %rcx,%rdi
  7eb3b9:	cmp    $0x1,%rdx
  7eb3bd:	mov    %rax,%rcx
  7eb3c0:	adc    $0xffffffffffffffff,%rcx
  7eb3c4:	test   %rdi,%rdi
  7eb3c7:	cmovns %rax,%rcx
  7eb3cb:	movzwl (%r12),%eax
  7eb3d0:	mov    %rcx,(%rsi,%rax,8)
  7eb3d4:	mov    0x28(%rsp),%rax
  7eb3d9:	lea    0x6(%rax),%rcx
  7eb3dd:	add    $0x8,%rax
  7eb3e1:	mov    %rax,%r12
  7eb3e4:	movzwl (%rcx),%eax
  7eb3e7:	mov    %r12,0x28(%rsp)
  7eb3ec:	mov    %eax,%r13d
  7eb3ef:	jmp    *0x0(%rbp,%r13,8)
  7eb3f4:	lea    -0x59a18a(%rip),%rsi        # 251271 <MVM_running_threads_context@@Base+0x211249>
  7eb3fb:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7eb400:	mov    0x30(%rsp),%rcx
  7eb405:	movzwl 0x2(%r12),%eax
  7eb40b:	mov    (%rcx,%rax,8),%rax
  7eb40f:	movzwl 0x4(%r12),%edx
  7eb415:	mov    (%rcx,%rdx,8),%rsi
  7eb419:	mov    %rax,%rdx
  7eb41c:	or     %rsi,%rdx
  7eb41f:	shr    $0x20,%rdx
  7eb423:	je     7eb42c <MVM_interp_run@@Base+0x15cc>
  7eb425:	xor    %edx,%edx
  7eb427:	div    %rsi
  7eb42a:	jmp    7eb430 <MVM_interp_run@@Base+0x15d0>
  7eb42c:	xor    %edx,%edx
  7eb42e:	div    %esi
  7eb430:	movzwl (%r12),%edx
  7eb435:	jmp    7ea58c <MVM_interp_run@@Base+0x72c>
  7eb43a:	mov    0x30(%rsp),%rcx
  7eb43f:	movzwl 0x4(%r12),%eax
  7eb445:	mov    (%rcx,%rax,8),%rsi
  7eb449:	test   %rsi,%rsi
  7eb44c:	je     7eb46e <MVM_interp_run@@Base+0x160e>
  7eb44e:	movzwl 0x2(%r12),%eax
  7eb454:	mov    (%rcx,%rax,8),%rax
  7eb458:	mov    %rax,%rdx
  7eb45b:	or     %rsi,%rdx
  7eb45e:	shr    $0x20,%rdx
  7eb462:	je     7eb47a <MVM_interp_run@@Base+0x161a>
  7eb464:	cqto
  7eb466:	idiv   %rsi
  7eb469:	mov    %rdx,%rax
  7eb46c:	jmp    7eb430 <MVM_interp_run@@Base+0x15d0>
  7eb46e:	lea    -0x59a217(%rip),%rsi        # 25125e <MVM_running_threads_context@@Base+0x211236>
  7eb475:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7eb47a:	xor    %edx,%edx
  7eb47c:	div    %esi
  7eb47e:	mov    %edx,%eax
  7eb480:	jmp    7eb430 <MVM_interp_run@@Base+0x15d0>
  7eb482:	mov    0x30(%rsp),%rcx
  7eb487:	movzwl 0x2(%r12),%eax
  7eb48d:	mov    (%rcx,%rax,8),%rax
  7eb491:	movzwl 0x4(%r12),%edx
  7eb497:	mov    (%rcx,%rdx,8),%rsi
  7eb49b:	mov    %rax,%rdx
  7eb49e:	or     %rsi,%rdx
  7eb4a1:	shr    $0x20,%rdx
  7eb4a5:	je     7eb47a <MVM_interp_run@@Base+0x161a>
  7eb4a7:	xor    %edx,%edx
  7eb4a9:	div    %rsi
  7eb4ac:	mov    %rdx,%rax
  7eb4af:	jmp    7eb430 <MVM_interp_run@@Base+0x15d0>
  7eb4b4:	mov    0x30(%rsp),%rax
  7eb4b9:	movzwl 0x2(%r12),%ecx
  7eb4bf:	xor    %edx,%edx
  7eb4c1:	sub    (%rax,%rcx,8),%rdx
  7eb4c5:	movzwl (%r12),%ecx
  7eb4ca:	mov    %rdx,(%rax,%rcx,8)
  7eb4ce:	mov    0x28(%rsp),%rax
  7eb4d3:	lea    0x4(%rax),%rcx
  7eb4d7:	add    $0x6,%rax
  7eb4db:	mov    %rax,%r12
  7eb4de:	movzwl (%rcx),%eax
  7eb4e1:	mov    %r12,0x28(%rsp)
  7eb4e6:	mov    %eax,%r13d
  7eb4e9:	jmp    *0x0(%rbp,%r13,8)
  7eb4ee:	mov    0x30(%rsp),%rax
  7eb4f3:	movzwl 0x2(%r12),%ecx
  7eb4f9:	mov    (%rax,%rcx,8),%rcx
  7eb4fd:	mov    %rcx,%rdx
  7eb500:	neg    %rdx
  7eb503:	cmovs  %rcx,%rdx
  7eb507:	movzwl (%r12),%ecx
  7eb50c:	mov    %rdx,(%rax,%rcx,8)
  7eb510:	mov    0x28(%rsp),%rax
  7eb515:	lea    0x4(%rax),%rcx
  7eb519:	add    $0x6,%rax
  7eb51d:	mov    %rax,%r12
  7eb520:	movzwl (%rcx),%eax
  7eb523:	mov    %r12,0x28(%rsp)
  7eb528:	mov    %eax,%r13d
  7eb52b:	jmp    *0x0(%rbp,%r13,8)
  7eb530:	mov    0x30(%rsp),%rax
  7eb535:	movzwl (%r12),%ecx
  7eb53a:	incq   (%rax,%rcx,8)
  7eb53e:	mov    0x28(%rsp),%rax
  7eb543:	lea    0x2(%rax),%rcx
  7eb547:	add    $0x4,%rax
  7eb54b:	mov    %rax,%r12
  7eb54e:	movzwl (%rcx),%eax
  7eb551:	mov    %r12,0x28(%rsp)
  7eb556:	mov    %eax,%r13d
  7eb559:	jmp    *0x0(%rbp,%r13,8)
  7eb55e:	mov    0x30(%rsp),%rax
  7eb563:	movzwl (%r12),%ecx
  7eb568:	decq   (%rax,%rcx,8)
  7eb56c:	mov    0x28(%rsp),%rax
  7eb571:	lea    0x2(%rax),%rcx
  7eb575:	add    $0x4,%rax
  7eb579:	mov    %rax,%r12
  7eb57c:	movzwl (%rcx),%eax
  7eb57f:	mov    %r12,0x28(%rsp)
  7eb584:	mov    %eax,%r13d
  7eb587:	jmp    *0x0(%rbp,%r13,8)
  7eb58c:	mov    0x30(%rsp),%rax
  7eb591:	movzwl 0x2(%r12),%ecx
  7eb597:	movzwl 0x4(%r12),%edx
  7eb59d:	mov    (%rax,%rdx,8),%rdx
  7eb5a1:	and    (%rax,%rcx,8),%rdx
  7eb5a5:	movzwl (%r12),%ecx
  7eb5aa:	mov    %rdx,(%rax,%rcx,8)
  7eb5ae:	mov    0x28(%rsp),%rax
  7eb5b3:	lea    0x6(%rax),%rcx
  7eb5b7:	add    $0x8,%rax
  7eb5bb:	mov    %rax,%r12
  7eb5be:	movzwl (%rcx),%eax
  7eb5c1:	mov    %r12,0x28(%rsp)
  7eb5c6:	mov    %eax,%r13d
  7eb5c9:	jmp    *0x0(%rbp,%r13,8)
  7eb5ce:	mov    0x30(%rsp),%rax
  7eb5d3:	movzwl 0x2(%r12),%ecx
  7eb5d9:	movzwl 0x4(%r12),%edx
  7eb5df:	mov    (%rax,%rdx,8),%rdx
  7eb5e3:	or     (%rax,%rcx,8),%rdx
  7eb5e7:	movzwl (%r12),%ecx
  7eb5ec:	mov    %rdx,(%rax,%rcx,8)
  7eb5f0:	mov    0x28(%rsp),%rax
  7eb5f5:	lea    0x6(%rax),%rcx
  7eb5f9:	add    $0x8,%rax
  7eb5fd:	mov    %rax,%r12
  7eb600:	movzwl (%rcx),%eax
  7eb603:	mov    %r12,0x28(%rsp)
  7eb608:	mov    %eax,%r13d
  7eb60b:	jmp    *0x0(%rbp,%r13,8)
  7eb610:	mov    0x30(%rsp),%rax
  7eb615:	movzwl 0x2(%r12),%ecx
  7eb61b:	movzwl 0x4(%r12),%edx
  7eb621:	mov    (%rax,%rdx,8),%rdx
  7eb625:	xor    (%rax,%rcx,8),%rdx
  7eb629:	movzwl (%r12),%ecx
  7eb62e:	mov    %rdx,(%rax,%rcx,8)
  7eb632:	mov    0x28(%rsp),%rax
  7eb637:	lea    0x6(%rax),%rcx
  7eb63b:	add    $0x8,%rax
  7eb63f:	mov    %rax,%r12
  7eb642:	movzwl (%rcx),%eax
  7eb645:	mov    %r12,0x28(%rsp)
  7eb64a:	mov    %eax,%r13d
  7eb64d:	jmp    *0x0(%rbp,%r13,8)
  7eb652:	mov    0x30(%rsp),%rax
  7eb657:	movzwl 0x2(%r12),%ecx
  7eb65d:	mov    (%rax,%rcx,8),%rcx
  7eb661:	not    %rcx
  7eb664:	movzwl (%r12),%edx
  7eb669:	mov    %rcx,(%rax,%rdx,8)
  7eb66d:	mov    0x28(%rsp),%rax
  7eb672:	lea    0x4(%rax),%rcx
  7eb676:	add    $0x6,%rax
  7eb67a:	mov    %rax,%r12
  7eb67d:	movzwl (%rcx),%eax
  7eb680:	mov    %r12,0x28(%rsp)
  7eb685:	mov    %eax,%r13d
  7eb688:	jmp    *0x0(%rbp,%r13,8)
  7eb68d:	mov    0x30(%rsp),%rax
  7eb692:	movzwl 0x2(%r12),%ecx
  7eb698:	mov    (%rax,%rcx,8),%rcx
  7eb69c:	not    %rcx
  7eb69f:	movzwl (%r12),%edx
  7eb6a4:	mov    %rcx,(%rax,%rdx,8)
  7eb6a8:	mov    0x28(%rsp),%rax
  7eb6ad:	lea    0x4(%rax),%rcx
  7eb6b1:	add    $0x6,%rax
  7eb6b5:	mov    %rax,%r12
  7eb6b8:	movzwl (%rcx),%eax
  7eb6bb:	mov    %r12,0x28(%rsp)
  7eb6c0:	mov    %eax,%r13d
  7eb6c3:	jmp    *0x0(%rbp,%r13,8)
  7eb6c8:	mov    0x30(%rsp),%rax
  7eb6cd:	movzwl 0x2(%r12),%ecx
  7eb6d3:	movzwl 0x4(%r12),%edx
  7eb6d9:	movzbl (%rax,%rdx,8),%edx
  7eb6dd:	shlx   %rdx,(%rax,%rcx,8),%rcx
  7eb6e3:	movzwl (%r12),%edx
  7eb6e8:	mov    %rcx,(%rax,%rdx,8)
  7eb6ec:	mov    0x28(%rsp),%rax
  7eb6f1:	lea    0x6(%rax),%rcx
  7eb6f5:	add    $0x8,%rax
  7eb6f9:	mov    %rax,%r12
  7eb6fc:	movzwl (%rcx),%eax
  7eb6ff:	mov    %r12,0x28(%rsp)
  7eb704:	mov    %eax,%r13d
  7eb707:	jmp    *0x0(%rbp,%r13,8)
  7eb70c:	mov    0x30(%rsp),%rax
  7eb711:	movzwl 0x2(%r12),%ecx
  7eb717:	movzwl 0x4(%r12),%edx
  7eb71d:	movzbl (%rax,%rdx,8),%edx
  7eb721:	sarx   %rdx,(%rax,%rcx,8),%rcx
  7eb727:	movzwl (%r12),%edx
  7eb72c:	mov    %rcx,(%rax,%rdx,8)
  7eb730:	mov    0x28(%rsp),%rax
  7eb735:	lea    0x6(%rax),%rcx
  7eb739:	add    $0x8,%rax
  7eb73d:	mov    %rax,%r12
  7eb740:	movzwl (%rcx),%eax
  7eb743:	mov    %r12,0x28(%rsp)
  7eb748:	mov    %eax,%r13d
  7eb74b:	jmp    *0x0(%rbp,%r13,8)
  7eb750:	mov    0x30(%rsp),%rax
  7eb755:	movzwl 0x4(%r12),%ecx
  7eb75b:	mov    (%rax,%rcx,8),%rsi
  7eb75f:	test   %rsi,%rsi
  7eb762:	js     7eb7a9 <MVM_interp_run@@Base+0x1949>
  7eb764:	je     7eb7af <MVM_interp_run@@Base+0x194f>
  7eb766:	movzwl 0x2(%r12),%ecx
  7eb76c:	mov    (%rax,%rcx,8),%rdx
  7eb770:	mov    $0x1,%ecx
  7eb775:	mov    %rsi,%rdi
  7eb778:	mov    %rcx,%r8
  7eb77b:	nopl   0x0(%rax,%rax,1)
  7eb780:	mov    %rdi,%r9
  7eb783:	test   $0x1,%dil
  7eb787:	mov    %rdx,%rsi
  7eb78a:	cmove  %rcx,%rdx
  7eb78e:	imul   %rdx,%r8
  7eb792:	shr    $1,%r9
  7eb795:	imul   %rsi,%rsi
  7eb799:	mov    %rsi,%rdx
  7eb79c:	mov    %r8,%rsi
  7eb79f:	test   %r9,%r9
  7eb7a2:	mov    %r9,%rdi
  7eb7a5:	jne    7eb780 <MVM_interp_run@@Base+0x1920>
  7eb7a7:	jmp    7eb7b4 <MVM_interp_run@@Base+0x1954>
  7eb7a9:	xor    %ecx,%ecx
  7eb7ab:	mov    %ecx,%esi
  7eb7ad:	jmp    7eb7b4 <MVM_interp_run@@Base+0x1954>
  7eb7af:	mov    $0x1,%esi
  7eb7b4:	movzwl (%r12),%ecx
  7eb7b9:	mov    %rsi,(%rax,%rcx,8)
  7eb7bd:	mov    0x28(%rsp),%rax
  7eb7c2:	lea    0x6(%rax),%rcx
  7eb7c6:	add    $0x8,%rax
  7eb7ca:	mov    %rax,%r12
  7eb7cd:	movzwl (%rcx),%eax
  7eb7d0:	mov    %r12,0x28(%rsp)
  7eb7d5:	mov    %eax,%r13d
  7eb7d8:	jmp    *0x0(%rbp,%r13,8)
  7eb7dd:	mov    0x30(%rsp),%rax
  7eb7e2:	movzwl 0x2(%r12),%ecx
  7eb7e8:	xor    %edx,%edx
  7eb7ea:	cmpq   $0x0,(%rax,%rcx,8)
  7eb7ef:	sete   %cl
  7eb7f2:	mov    %cl,%dl
  7eb7f4:	mov    %edx,%ecx
  7eb7f6:	movzwl (%r12),%edx
  7eb7fb:	mov    %rcx,(%rax,%rdx,8)
  7eb7ff:	mov    0x28(%rsp),%rax
  7eb804:	lea    0x4(%rax),%rcx
  7eb808:	add    $0x6,%rax
  7eb80c:	mov    %rax,%r12
  7eb80f:	movzwl (%rcx),%eax
  7eb812:	mov    %r12,0x28(%rsp)
  7eb817:	mov    %eax,%r13d
  7eb81a:	jmp    *0x0(%rbp,%r13,8)
  7eb81f:	mov    0x30(%rsp),%rax
  7eb824:	movzwl 0x2(%r12),%ecx
  7eb82a:	mov    (%rax,%rcx,8),%rcx
  7eb82e:	mov    %rcx,%rdx
  7eb831:	neg    %rdx
  7eb834:	cmovs  %rcx,%rdx
  7eb838:	movzwl 0x4(%r12),%esi
  7eb83e:	mov    (%rax,%rsi,8),%rdi
  7eb842:	mov    %rdi,%rsi
  7eb845:	neg    %rsi
  7eb848:	cmovs  %rdi,%rsi
  7eb84c:	test   %rcx,%rcx
  7eb84f:	je     7eb7b4 <MVM_interp_run@@Base+0x1954>
  7eb855:	test   %rdi,%rdi
  7eb858:	je     7eb8c2 <MVM_interp_run@@Base+0x1a62>
  7eb85a:	xor    %r8d,%r8d
  7eb85d:	tzcnt  %rcx,%r8
  7eb862:	tzcnt  %rdi,%rdi
  7eb867:	cmp    %rdi,%r8
  7eb86a:	mov    %rdi,%rcx
  7eb86d:	mov    %edi,%r9d
  7eb870:	cmovb  %r8,%rcx
  7eb874:	shrx   %r8,%rdx,%rdi
  7eb879:	shrx   %r9,%rsi,%rdx
  7eb87e:	cmp    %rdi,%rdx
  7eb881:	je     7eb8b8 <MVM_interp_run@@Base+0x1a58>
  7eb883:	mov    %rdi,%rsi
  7eb886:	cs nopw 0x0(%rax,%rax,1)
  7eb890:	mov    %rdx,%rdi
  7eb893:	sub    %rsi,%rdi
  7eb896:	cmovb  %rdx,%rsi
  7eb89a:	xor    %edx,%edx
  7eb89c:	tzcnt  %rdi,%rdx
  7eb8a1:	mov    %rdi,%r8
  7eb8a4:	neg    %r8
  7eb8a7:	cmovs  %rdi,%r8
  7eb8ab:	shrx   %rdx,%r8,%rdx
  7eb8b0:	cmp    %rsi,%rdx
  7eb8b3:	mov    %rsi,%rdi
  7eb8b6:	jne    7eb890 <MVM_interp_run@@Base+0x1a30>
  7eb8b8:	shlx   %rcx,%rdi,%rsi
  7eb8bd:	jmp    7eb7b4 <MVM_interp_run@@Base+0x1954>
  7eb8c2:	mov    %rdx,%rsi
  7eb8c5:	jmp    7eb7b4 <MVM_interp_run@@Base+0x1954>
  7eb8ca:	nopw   0x0(%rax,%rax,1)
  7eb8d0:	mov    0x30(%rsp),%rsi
  7eb8d5:	movzwl 0x2(%r12),%eax
  7eb8db:	mov    (%rsi,%rax,8),%rcx
  7eb8df:	movzwl 0x4(%r12),%eax
  7eb8e5:	mov    (%rsi,%rax,8),%rdi
  7eb8e9:	mov    %rcx,%rax
  7eb8ec:	mov    %rdi,%r8
  7eb8ef:	test   %rdi,%rdi
  7eb8f2:	jne    7eb926 <MVM_interp_run@@Base+0x1ac6>
  7eb8f4:	mov    %rax,%r8
  7eb8f7:	mov    %rcx,%rax
  7eb8fa:	or     %r8,%rax
  7eb8fd:	shr    $0x20,%rax
  7eb901:	je     7eb940 <MVM_interp_run@@Base+0x1ae0>
  7eb903:	mov    %rcx,%rax
  7eb906:	cqto
  7eb908:	idiv   %r8
  7eb90b:	jmp    7eb947 <MVM_interp_run@@Base+0x1ae7>
  7eb90d:	nopl   (%rax)
  7eb910:	cqto
  7eb912:	idiv   %r8
  7eb915:	mov    %rdx,%rax
  7eb918:	mov    %rax,%rdx
  7eb91b:	mov    %r8,%rax
  7eb91e:	test   %rdx,%rdx
  7eb921:	mov    %rdx,%r8
  7eb924:	je     7eb8f4 <MVM_interp_run@@Base+0x1a94>
  7eb926:	mov    %rax,%rdx
  7eb929:	or     %r8,%rdx
  7eb92c:	shr    $0x20,%rdx
  7eb930:	jne    7eb910 <MVM_interp_run@@Base+0x1ab0>
  7eb932:	xor    %edx,%edx
  7eb934:	div    %r8d
  7eb937:	mov    %edx,%eax
  7eb939:	jmp    7eb918 <MVM_interp_run@@Base+0x1ab8>
  7eb93b:	nopl   0x0(%rax,%rax,1)
  7eb940:	mov    %ecx,%eax
  7eb942:	xor    %edx,%edx
  7eb944:	div    %r8d
  7eb947:	imul   %rdi,%rax
  7eb94b:	movzwl (%r12),%ecx
  7eb950:	mov    %rax,(%rsi,%rcx,8)
  7eb954:	mov    0x28(%rsp),%rax
  7eb959:	lea    0x6(%rax),%rcx
  7eb95d:	add    $0x8,%rax
  7eb961:	mov    %rax,%r12
  7eb964:	movzwl (%rcx),%eax
  7eb967:	mov    %r12,0x28(%rsp)
  7eb96c:	mov    %eax,%r13d
  7eb96f:	jmp    *0x0(%rbp,%r13,8)
  7eb974:	mov    0x30(%rsp),%rax
  7eb979:	movzwl 0x2(%r12),%ecx
  7eb97f:	movzwl 0x4(%r12),%edx
  7eb985:	vmovsd (%rax,%rdx,8),%xmm0
  7eb98a:	vcmpeqsd (%rax,%rcx,8),%xmm0,%xmm0
  7eb990:	vmovq  %xmm0,%rcx
  7eb995:	and    $0x1,%ecx
  7eb998:	movzwl (%r12),%edx
  7eb99d:	mov    %rcx,(%rax,%rdx,8)
  7eb9a1:	mov    0x28(%rsp),%rax
  7eb9a6:	lea    0x6(%rax),%rcx
  7eb9aa:	add    $0x8,%rax
  7eb9ae:	mov    %rax,%r12
  7eb9b1:	movzwl (%rcx),%eax
  7eb9b4:	mov    %r12,0x28(%rsp)
  7eb9b9:	mov    %eax,%r13d
  7eb9bc:	jmp    *0x0(%rbp,%r13,8)
  7eb9c1:	mov    0x30(%rsp),%rax
  7eb9c6:	movzwl 0x2(%r12),%ecx
  7eb9cc:	movzwl 0x4(%r12),%edx
  7eb9d2:	vmovsd (%rax,%rdx,8),%xmm0
  7eb9d7:	vcmpneqsd (%rax,%rcx,8),%xmm0,%xmm0
  7eb9dd:	jmp    7eb990 <MVM_interp_run@@Base+0x1b30>
  7eb9df:	mov    0x30(%rsp),%rax
  7eb9e4:	movzwl 0x2(%r12),%ecx
  7eb9ea:	movzwl 0x4(%r12),%edx
  7eb9f0:	vmovsd (%rax,%rdx,8),%xmm0
  7eb9f5:	xor    %edx,%edx
  7eb9f7:	vucomisd (%rax,%rcx,8),%xmm0
  7eb9fc:	seta   %cl
  7eb9ff:	mov    %cl,%dl
  7eba01:	mov    %edx,%ecx
  7eba03:	movzwl (%r12),%edx
  7eba08:	mov    %rcx,(%rax,%rdx,8)
  7eba0c:	mov    0x28(%rsp),%rax
  7eba11:	lea    0x6(%rax),%rcx
  7eba15:	add    $0x8,%rax
  7eba19:	mov    %rax,%r12
  7eba1c:	movzwl (%rcx),%eax
  7eba1f:	mov    %r12,0x28(%rsp)
  7eba24:	mov    %eax,%r13d
  7eba27:	jmp    *0x0(%rbp,%r13,8)
  7eba2c:	mov    0x30(%rsp),%rax
  7eba31:	movzwl 0x2(%r12),%ecx
  7eba37:	movzwl 0x4(%r12),%edx
  7eba3d:	vmovsd (%rax,%rdx,8),%xmm0
  7eba42:	xor    %edx,%edx
  7eba44:	vucomisd (%rax,%rcx,8),%xmm0
  7eba49:	setae  %cl
  7eba4c:	jmp    7eb9ff <MVM_interp_run@@Base+0x1b9f>
  7eba4e:	mov    0x30(%rsp),%rax
  7eba53:	movzwl 0x2(%r12),%ecx
  7eba59:	vmovsd (%rax,%rcx,8),%xmm0
  7eba5e:	movzwl 0x4(%r12),%ecx
  7eba64:	jmp    7eb9f5 <MVM_interp_run@@Base+0x1b95>
  7eba66:	mov    0x30(%rsp),%rax
  7eba6b:	movzwl 0x2(%r12),%ecx
  7eba71:	vmovsd (%rax,%rcx,8),%xmm0
  7eba76:	movzwl 0x4(%r12),%ecx
  7eba7c:	jmp    7eba42 <MVM_interp_run@@Base+0x1be2>
  7eba7e:	mov    0x30(%rsp),%rax
  7eba83:	movzwl 0x2(%r12),%ecx
  7eba89:	vmovsd (%rax,%rcx,8),%xmm0
  7eba8e:	movzwl 0x4(%r12),%ecx
  7eba94:	vmovsd (%rax,%rcx,8),%xmm1
  7eba99:	xor    %ecx,%ecx
  7eba9b:	vucomisd %xmm1,%xmm0
  7eba9f:	seta   %dl
  7ebaa2:	mov    %dl,%cl
  7ebaa4:	xor    %edx,%edx
  7ebaa6:	vucomisd %xmm0,%xmm1
  7ebaaa:	seta   %sil
  7ebaae:	mov    %sil,%dl
  7ebab1:	sub    %rdx,%rcx
  7ebab4:	movzwl (%r12),%edx
  7ebab9:	mov    %rcx,(%rax,%rdx,8)
  7ebabd:	mov    0x28(%rsp),%rax
  7ebac2:	lea    0x6(%rax),%rcx
  7ebac6:	add    $0x8,%rax
  7ebaca:	mov    %rax,%r12
  7ebacd:	movzwl (%rcx),%eax
  7ebad0:	mov    %r12,0x28(%rsp)
  7ebad5:	mov    %eax,%r13d
  7ebad8:	jmp    *0x0(%rbp,%r13,8)
  7ebadd:	mov    0x30(%rsp),%rax
  7ebae2:	movzwl 0x2(%r12),%ecx
  7ebae8:	vmovsd (%rax,%rcx,8),%xmm0
  7ebaed:	movzwl 0x4(%r12),%ecx
  7ebaf3:	vaddsd (%rax,%rcx,8),%xmm0,%xmm0
  7ebaf8:	movzwl (%r12),%ecx
  7ebafd:	vmovsd %xmm0,(%rax,%rcx,8)
  7ebb02:	mov    0x28(%rsp),%rax
  7ebb07:	lea    0x6(%rax),%rcx
  7ebb0b:	add    $0x8,%rax
  7ebb0f:	mov    %rax,%r12
  7ebb12:	movzwl (%rcx),%eax
  7ebb15:	mov    %r12,0x28(%rsp)
  7ebb1a:	mov    %eax,%r13d
  7ebb1d:	jmp    *0x0(%rbp,%r13,8)
  7ebb22:	mov    0x30(%rsp),%rax
  7ebb27:	movzwl 0x2(%r12),%ecx
  7ebb2d:	vmovsd (%rax,%rcx,8),%xmm0
  7ebb32:	movzwl 0x4(%r12),%ecx
  7ebb38:	vsubsd (%rax,%rcx,8),%xmm0,%xmm0
  7ebb3d:	movzwl (%r12),%ecx
  7ebb42:	vmovsd %xmm0,(%rax,%rcx,8)
  7ebb47:	mov    0x28(%rsp),%rax
  7ebb4c:	lea    0x6(%rax),%rcx
  7ebb50:	add    $0x8,%rax
  7ebb54:	mov    %rax,%r12
  7ebb57:	movzwl (%rcx),%eax
  7ebb5a:	mov    %r12,0x28(%rsp)
  7ebb5f:	mov    %eax,%r13d
  7ebb62:	jmp    *0x0(%rbp,%r13,8)
  7ebb67:	mov    0x30(%rsp),%rax
  7ebb6c:	movzwl 0x2(%r12),%ecx
  7ebb72:	vmovsd (%rax,%rcx,8),%xmm0
  7ebb77:	movzwl 0x4(%r12),%ecx
  7ebb7d:	vmulsd (%rax,%rcx,8),%xmm0,%xmm0
  7ebb82:	movzwl (%r12),%ecx
  7ebb87:	vmovsd %xmm0,(%rax,%rcx,8)
  7ebb8c:	mov    0x28(%rsp),%rax
  7ebb91:	lea    0x6(%rax),%rcx
  7ebb95:	add    $0x8,%rax
  7ebb99:	mov    %rax,%r12
  7ebb9c:	movzwl (%rcx),%eax
  7ebb9f:	mov    %r12,0x28(%rsp)
  7ebba4:	mov    %eax,%r13d
  7ebba7:	jmp    *0x0(%rbp,%r13,8)
  7ebbac:	mov    0x30(%rsp),%rax
  7ebbb1:	movzwl 0x2(%r12),%ecx
  7ebbb7:	vmovsd (%rax,%rcx,8),%xmm0
  7ebbbc:	movzwl 0x4(%r12),%ecx
  7ebbc2:	vdivsd (%rax,%rcx,8),%xmm0,%xmm0
  7ebbc7:	movzwl (%r12),%ecx
  7ebbcc:	vmovsd %xmm0,(%rax,%rcx,8)
  7ebbd1:	mov    0x28(%rsp),%rax
  7ebbd6:	lea    0x6(%rax),%rcx
  7ebbda:	add    $0x8,%rax
  7ebbde:	mov    %rax,%r12
  7ebbe1:	movzwl (%rcx),%eax
  7ebbe4:	mov    %r12,0x28(%rsp)
  7ebbe9:	mov    %eax,%r13d
  7ebbec:	jmp    *0x0(%rbp,%r13,8)
  7ebbf1:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ebc00:	mov    0x30(%rsp),%rax
  7ebc05:	movzwl 0x2(%r12),%ecx
  7ebc0b:	vmovsd (%rax,%rcx,8),%xmm0
  7ebc10:	movzwl 0x4(%r12),%ecx
  7ebc16:	vmovsd (%rax,%rcx,8),%xmm1
  7ebc1b:	vdivsd %xmm1,%xmm0,%xmm2
  7ebc1f:	vroundsd $0x9,%xmm2,%xmm2,%xmm2
  7ebc25:	vfnmadd213sd %xmm0,%xmm1,%xmm2
  7ebc2a:	vxorpd %xmm3,%xmm3,%xmm3
  7ebc2e:	vcmpeqsd %xmm3,%xmm1,%xmm1
  7ebc33:	vblendvpd %xmm1,%xmm0,%xmm2,%xmm0
  7ebc39:	movzwl (%r12),%ecx
  7ebc3e:	vmovlpd %xmm0,(%rax,%rcx,8)
  7ebc43:	mov    0x28(%rsp),%rax
  7ebc48:	lea    0x6(%rax),%rcx
  7ebc4c:	add    $0x8,%rax
  7ebc50:	mov    %rax,%r12
  7ebc53:	movzwl (%rcx),%eax
  7ebc56:	mov    %r12,0x28(%rsp)
  7ebc5b:	mov    %eax,%r13d
  7ebc5e:	jmp    *0x0(%rbp,%r13,8)
  7ebc63:	mov    0x30(%rsp),%rax
  7ebc68:	movzwl 0x2(%r12),%ecx
  7ebc6e:	movabs $0x8000000000000000,%rdx
  7ebc78:	xor    (%rax,%rcx,8),%rdx
  7ebc7c:	movzwl (%r12),%ecx
  7ebc81:	mov    %rdx,(%rax,%rcx,8)
  7ebc85:	mov    0x28(%rsp),%rax
  7ebc8a:	lea    0x4(%rax),%rcx
  7ebc8e:	add    $0x6,%rax
  7ebc92:	mov    %rax,%r12
  7ebc95:	movzwl (%rcx),%eax
  7ebc98:	mov    %r12,0x28(%rsp)
  7ebc9d:	mov    %eax,%r13d
  7ebca0:	jmp    *0x0(%rbp,%r13,8)
  7ebca5:	mov    0x30(%rsp),%rax
  7ebcaa:	movzwl 0x2(%r12),%ecx
  7ebcb0:	mov    $0x3f,%dl
  7ebcb2:	bzhi   %rdx,(%rax,%rcx,8),%rcx
  7ebcb8:	movzwl (%r12),%edx
  7ebcbd:	mov    %rcx,(%rax,%rdx,8)
  7ebcc1:	mov    0x28(%rsp),%rax
  7ebcc6:	lea    0x4(%rax),%rcx
  7ebcca:	add    $0x6,%rax
  7ebcce:	mov    %rax,%r12
  7ebcd1:	movzwl (%rcx),%eax
  7ebcd4:	mov    %r12,0x28(%rsp)
  7ebcd9:	mov    %eax,%r13d
  7ebcdc:	jmp    *0x0(%rbp,%r13,8)
  7ebce1:	mov    0x30(%rsp),%rbx
  7ebce6:	movzwl 0x2(%r12),%eax
  7ebcec:	vmovsd (%rbx,%rax,8),%xmm0
  7ebcf1:	movzwl 0x4(%r12),%eax
  7ebcf7:	vmovsd (%rbx,%rax,8),%xmm1
  7ebcfc:	vzeroupper
  7ebcff:	call   9d0090 <pow@plt>
  7ebd04:	movzwl (%r12),%eax
  7ebd09:	vmovsd %xmm0,(%rbx,%rax,8)
  7ebd0e:	mov    0x28(%rsp),%rax
  7ebd13:	lea    0x6(%rax),%rcx
  7ebd17:	add    $0x8,%rax
  7ebd1b:	mov    %rax,%r12
  7ebd1e:	movzwl (%rcx),%eax
  7ebd21:	mov    %r12,0x28(%rsp)
  7ebd26:	mov    %eax,%r13d
  7ebd29:	jmp    *0x0(%rbp,%r13,8)
  7ebd2e:	mov    0x30(%rsp),%rax
  7ebd33:	movzwl 0x2(%r12),%ecx
  7ebd39:	vmovsd (%rax,%rcx,8),%xmm0
  7ebd3e:	vroundsd $0xa,%xmm0,%xmm0,%xmm0
  7ebd44:	movzwl (%r12),%ecx
  7ebd49:	vmovsd %xmm0,(%rax,%rcx,8)
  7ebd4e:	mov    0x28(%rsp),%rax
  7ebd53:	lea    0x4(%rax),%rcx
  7ebd57:	add    $0x6,%rax
  7ebd5b:	mov    %rax,%r12
  7ebd5e:	movzwl (%rcx),%eax
  7ebd61:	mov    %r12,0x28(%rsp)
  7ebd66:	mov    %eax,%r13d
  7ebd69:	jmp    *0x0(%rbp,%r13,8)
  7ebd6e:	mov    0x30(%rsp),%rax
  7ebd73:	movzwl 0x2(%r12),%ecx
  7ebd79:	vmovsd (%rax,%rcx,8),%xmm0
  7ebd7e:	vroundsd $0x9,%xmm0,%xmm0,%xmm0
  7ebd84:	movzwl (%r12),%ecx
  7ebd89:	vmovsd %xmm0,(%rax,%rcx,8)
  7ebd8e:	mov    0x28(%rsp),%rax
  7ebd93:	lea    0x4(%rax),%rcx
  7ebd97:	add    $0x6,%rax
  7ebd9b:	mov    %rax,%r12
  7ebd9e:	movzwl (%rcx),%eax
  7ebda1:	mov    %r12,0x28(%rsp)
  7ebda6:	mov    %eax,%r13d
  7ebda9:	jmp    *0x0(%rbp,%r13,8)
  7ebdae:	mov    0x30(%rsp),%rbx
  7ebdb3:	movzwl 0x2(%r12),%eax
  7ebdb9:	vmovsd (%rbx,%rax,8),%xmm0
  7ebdbe:	vzeroupper
  7ebdc1:	call   7a9980 <uv_exepath@@Base+0x2630>
  7ebdc6:	movzwl (%r12),%eax
  7ebdcb:	vmovsd %xmm0,(%rbx,%rax,8)
  7ebdd0:	mov    0x28(%rsp),%rax
  7ebdd5:	lea    0x4(%rax),%rcx
  7ebdd9:	add    $0x6,%rax
  7ebddd:	mov    %rax,%r12
  7ebde0:	movzwl (%rcx),%eax
  7ebde3:	mov    %r12,0x28(%rsp)
  7ebde8:	mov    %eax,%r13d
  7ebdeb:	jmp    *0x0(%rbp,%r13,8)
  7ebdf0:	mov    0x30(%rsp),%rbx
  7ebdf5:	movzwl 0x2(%r12),%eax
  7ebdfb:	vmovsd (%rbx,%rax,8),%xmm0
  7ebe00:	vzeroupper
  7ebe03:	call   9d00a0 <asin@plt>
  7ebe08:	movzwl (%r12),%eax
  7ebe0d:	vmovsd %xmm0,(%rbx,%rax,8)
  7ebe12:	mov    0x28(%rsp),%rax
  7ebe17:	lea    0x4(%rax),%rcx
  7ebe1b:	add    $0x6,%rax
  7ebe1f:	mov    %rax,%r12
  7ebe22:	movzwl (%rcx),%eax
  7ebe25:	mov    %r12,0x28(%rsp)
  7ebe2a:	mov    %eax,%r13d
  7ebe2d:	jmp    *0x0(%rbp,%r13,8)
  7ebe32:	mov    0x30(%rsp),%rbx
  7ebe37:	movzwl 0x2(%r12),%eax
  7ebe3d:	vmovsd (%rbx,%rax,8),%xmm0
  7ebe42:	vzeroupper
  7ebe45:	call   7aa190 <uv_exepath@@Base+0x2e40>
  7ebe4a:	movzwl (%r12),%eax
  7ebe4f:	vmovsd %xmm0,(%rbx,%rax,8)
  7ebe54:	mov    0x28(%rsp),%rax
  7ebe59:	lea    0x4(%rax),%rcx
  7ebe5d:	add    $0x6,%rax
  7ebe61:	mov    %rax,%r12
  7ebe64:	movzwl (%rcx),%eax
  7ebe67:	mov    %r12,0x28(%rsp)
  7ebe6c:	mov    %eax,%r13d
  7ebe6f:	jmp    *0x0(%rbp,%r13,8)
  7ebe74:	mov    0x30(%rsp),%rbx
  7ebe79:	movzwl 0x2(%r12),%eax
  7ebe7f:	vmovsd (%rbx,%rax,8),%xmm0
  7ebe84:	vzeroupper
  7ebe87:	call   9d00b0 <acos@plt>
  7ebe8c:	movzwl (%r12),%eax
  7ebe91:	vmovsd %xmm0,(%rbx,%rax,8)
  7ebe96:	mov    0x28(%rsp),%rax
  7ebe9b:	lea    0x4(%rax),%rcx
  7ebe9f:	add    $0x6,%rax
  7ebea3:	mov    %rax,%r12
  7ebea6:	movzwl (%rcx),%eax
  7ebea9:	mov    %r12,0x28(%rsp)
  7ebeae:	mov    %eax,%r13d
  7ebeb1:	jmp    *0x0(%rbp,%r13,8)
  7ebeb6:	mov    0x30(%rsp),%rbx
  7ebebb:	movzwl 0x2(%r12),%eax
  7ebec1:	vmovsd (%rbx,%rax,8),%xmm0
  7ebec6:	vzeroupper
  7ebec9:	call   7a8f40 <uv_exepath@@Base+0x1bf0>
  7ebece:	movzwl (%r12),%eax
  7ebed3:	vmovsd %xmm0,(%rbx,%rax,8)
  7ebed8:	mov    0x28(%rsp),%rax
  7ebedd:	lea    0x4(%rax),%rcx
  7ebee1:	add    $0x6,%rax
  7ebee5:	mov    %rax,%r12
  7ebee8:	movzwl (%rcx),%eax
  7ebeeb:	mov    %r12,0x28(%rsp)
  7ebef0:	mov    %eax,%r13d
  7ebef3:	jmp    *0x0(%rbp,%r13,8)
  7ebef8:	mov    0x30(%rsp),%rbx
  7ebefd:	movzwl 0x2(%r12),%eax
  7ebf03:	vmovsd (%rbx,%rax,8),%xmm0
  7ebf08:	vzeroupper
  7ebf0b:	call   9d00c0 <atan@plt>
  7ebf10:	movzwl (%r12),%eax
  7ebf15:	vmovsd %xmm0,(%rbx,%rax,8)
  7ebf1a:	mov    0x28(%rsp),%rax
  7ebf1f:	lea    0x4(%rax),%rcx
  7ebf23:	add    $0x6,%rax
  7ebf27:	mov    %rax,%r12
  7ebf2a:	movzwl (%rcx),%eax
  7ebf2d:	mov    %r12,0x28(%rsp)
  7ebf32:	mov    %eax,%r13d
  7ebf35:	jmp    *0x0(%rbp,%r13,8)
  7ebf3a:	mov    0x30(%rsp),%rbx
  7ebf3f:	movzwl 0x2(%r12),%eax
  7ebf45:	vmovsd (%rbx,%rax,8),%xmm0
  7ebf4a:	movzwl 0x4(%r12),%eax
  7ebf50:	vmovsd (%rbx,%rax,8),%xmm1
  7ebf55:	vzeroupper
  7ebf58:	call   9d00d0 <atan2@plt>
  7ebf5d:	movzwl (%r12),%eax
  7ebf62:	vmovsd %xmm0,(%rbx,%rax,8)
  7ebf67:	mov    0x28(%rsp),%rax
  7ebf6c:	lea    0x6(%rax),%rcx
  7ebf70:	add    $0x8,%rax
  7ebf74:	mov    %rax,%r12
  7ebf77:	movzwl (%rcx),%eax
  7ebf7a:	mov    %r12,0x28(%rsp)
  7ebf7f:	mov    %eax,%r13d
  7ebf82:	jmp    *0x0(%rbp,%r13,8)
  7ebf87:	mov    0x30(%rsp),%rbx
  7ebf8c:	movzwl 0x2(%r12),%eax
  7ebf92:	vmovsd (%rbx,%rax,8),%xmm0
  7ebf97:	vzeroupper
  7ebf9a:	call   9d00e0 <sinh@plt>
  7ebf9f:	movzwl (%r12),%eax
  7ebfa4:	vmovsd %xmm0,(%rbx,%rax,8)
  7ebfa9:	mov    0x28(%rsp),%rax
  7ebfae:	lea    0x4(%rax),%rcx
  7ebfb2:	add    $0x6,%rax
  7ebfb6:	mov    %rax,%r12
  7ebfb9:	movzwl (%rcx),%eax
  7ebfbc:	mov    %r12,0x28(%rsp)
  7ebfc1:	mov    %eax,%r13d
  7ebfc4:	jmp    *0x0(%rbp,%r13,8)
  7ebfc9:	mov    0x30(%rsp),%rbx
  7ebfce:	movzwl 0x2(%r12),%eax
  7ebfd4:	vmovsd (%rbx,%rax,8),%xmm0
  7ebfd9:	vzeroupper
  7ebfdc:	call   9d00f0 <cosh@plt>
  7ebfe1:	movzwl (%r12),%eax
  7ebfe6:	vmovsd %xmm0,(%rbx,%rax,8)
  7ebfeb:	mov    0x28(%rsp),%rax
  7ebff0:	lea    0x4(%rax),%rcx
  7ebff4:	add    $0x6,%rax
  7ebff8:	mov    %rax,%r12
  7ebffb:	movzwl (%rcx),%eax
  7ebffe:	mov    %r12,0x28(%rsp)
  7ec003:	mov    %eax,%r13d
  7ec006:	jmp    *0x0(%rbp,%r13,8)
  7ec00b:	mov    0x30(%rsp),%rbx
  7ec010:	movzwl 0x2(%r12),%eax
  7ec016:	vmovsd (%rbx,%rax,8),%xmm0
  7ec01b:	vzeroupper
  7ec01e:	call   9d0100 <tanh@plt>
  7ec023:	movzwl (%r12),%eax
  7ec028:	vmovsd %xmm0,(%rbx,%rax,8)
  7ec02d:	mov    0x28(%rsp),%rax
  7ec032:	lea    0x4(%rax),%rcx
  7ec036:	add    $0x6,%rax
  7ec03a:	mov    %rax,%r12
  7ec03d:	movzwl (%rcx),%eax
  7ec040:	mov    %r12,0x28(%rsp)
  7ec045:	mov    %eax,%r13d
  7ec048:	jmp    *0x0(%rbp,%r13,8)
  7ec04d:	mov    0x30(%rsp),%rbx
  7ec052:	movzwl 0x2(%r12),%eax
  7ec058:	vmovsd (%rbx,%rax,8),%xmm0
  7ec05d:	vxorpd %xmm1,%xmm1,%xmm1
  7ec061:	vucomisd %xmm1,%xmm0
  7ec065:	jb     7ec095 <MVM_interp_run@@Base+0x2235>
  7ec067:	vsqrtsd %xmm0,%xmm0,%xmm0
  7ec06b:	movzwl (%r12),%eax
  7ec070:	vmovsd %xmm0,(%rbx,%rax,8)
  7ec075:	mov    0x28(%rsp),%rax
  7ec07a:	lea    0x4(%rax),%rcx
  7ec07e:	add    $0x6,%rax
  7ec082:	mov    %rax,%r12
  7ec085:	movzwl (%rcx),%eax
  7ec088:	mov    %r12,0x28(%rsp)
  7ec08d:	mov    %eax,%r13d
  7ec090:	jmp    *0x0(%rbp,%r13,8)
  7ec095:	vzeroupper
  7ec098:	call   7a97d0 <uv_exepath@@Base+0x2480>
  7ec09d:	movzwl (%r12),%eax
  7ec0a2:	vmovsd %xmm0,(%rbx,%rax,8)
  7ec0a7:	mov    0x28(%rsp),%rax
  7ec0ac:	lea    0x4(%rax),%rcx
  7ec0b0:	add    $0x6,%rax
  7ec0b4:	mov    %rax,%r12
  7ec0b7:	movzwl (%rcx),%eax
  7ec0ba:	mov    %r12,0x28(%rsp)
  7ec0bf:	mov    %eax,%r13d
  7ec0c2:	jmp    *0x0(%rbp,%r13,8)
  7ec0c7:	mov    0x30(%rsp),%rbx
  7ec0cc:	movzwl 0x2(%r12),%eax
  7ec0d2:	vmovsd (%rbx,%rax,8),%xmm0
  7ec0d7:	vzeroupper
  7ec0da:	call   7a9c50 <uv_exepath@@Base+0x2900>
  7ec0df:	movzwl (%r12),%eax
  7ec0e4:	vmovsd %xmm0,(%rbx,%rax,8)
  7ec0e9:	mov    0x28(%rsp),%rax
  7ec0ee:	lea    0x4(%rax),%rcx
  7ec0f2:	add    $0x6,%rax
  7ec0f6:	mov    %rax,%r12
  7ec0f9:	movzwl (%rcx),%eax
  7ec0fc:	mov    %r12,0x28(%rsp)
  7ec101:	mov    %eax,%r13d
  7ec104:	jmp    *0x0(%rbp,%r13,8)
  7ec109:	mov    0x30(%rsp),%rbx
  7ec10e:	movzwl 0x2(%r12),%eax
  7ec114:	vmovsd (%rbx,%rax,8),%xmm0
  7ec119:	vzeroupper
  7ec11c:	call   7aa020 <uv_exepath@@Base+0x2cd0>
  7ec121:	movzwl (%r12),%eax
  7ec126:	vmovsd %xmm0,(%rbx,%rax,8)
  7ec12b:	mov    0x28(%rsp),%rax
  7ec130:	lea    0x4(%rax),%rcx
  7ec134:	add    $0x6,%rax
  7ec138:	mov    %rax,%r12
  7ec13b:	movzwl (%rcx),%eax
  7ec13e:	mov    %r12,0x28(%rsp)
  7ec143:	mov    %eax,%r13d
  7ec146:	jmp    *0x0(%rbp,%r13,8)
  7ec14b:	mov    0x30(%rsp),%rax
  7ec150:	movzwl 0x2(%r12),%ecx
  7ec156:	vxorps %xmm15,%xmm15,%xmm15
  7ec15b:	vcvtsi2sdq (%rax,%rcx,8),%xmm15,%xmm0
  7ec161:	movzwl (%r12),%ecx
  7ec166:	vmovsd %xmm0,(%rax,%rcx,8)
  7ec16b:	mov    0x28(%rsp),%rax
  7ec170:	lea    0x4(%rax),%rcx
  7ec174:	add    $0x6,%rax
  7ec178:	mov    %rax,%r12
  7ec17b:	movzwl (%rcx),%eax
  7ec17e:	mov    %r12,0x28(%rsp)
  7ec183:	mov    %eax,%r13d
  7ec186:	jmp    *0x0(%rbp,%r13,8)
  7ec18b:	mov    0x30(%rsp),%rax
  7ec190:	movzwl 0x2(%r12),%ecx
  7ec196:	vcvttsd2si (%rax,%rcx,8),%rcx
  7ec19c:	movzwl (%r12),%edx
  7ec1a1:	mov    %rcx,(%rax,%rdx,8)
  7ec1a5:	mov    0x28(%rsp),%rax
  7ec1aa:	lea    0x4(%rax),%rcx
  7ec1ae:	add    $0x6,%rax
  7ec1b2:	mov    %rax,%r12
  7ec1b5:	movzwl (%rcx),%eax
  7ec1b8:	mov    %r12,0x28(%rsp)
  7ec1bd:	mov    %eax,%r13d
  7ec1c0:	jmp    *0x0(%rbp,%r13,8)
  7ec1c5:	mov    0x30(%rsp),%rax
  7ec1ca:	movzwl 0x2(%r12),%ecx
  7ec1d0:	mov    (%rax,%rcx,8),%rsi
  7ec1d4:	mov    %r15,%rdi
  7ec1d7:	vzeroupper
  7ec1da:	call   9d0110 <MVM_coerce_i_s@plt>
  7ec1df:	jmp    7eaba2 <MVM_interp_run@@Base+0xd42>
  7ec1e4:	mov    0x30(%rsp),%rax
  7ec1e9:	movzwl 0x2(%r12),%ecx
  7ec1ef:	vmovsd (%rax,%rcx,8),%xmm0
  7ec1f4:	mov    %r15,%rdi
  7ec1f7:	vzeroupper
  7ec1fa:	call   9d0120 <MVM_coerce_n_s@plt>
  7ec1ff:	jmp    7eaba2 <MVM_interp_run@@Base+0xd42>
  7ec204:	mov    0x30(%rsp),%rax
  7ec209:	movzwl 0x2(%r12),%ecx
  7ec20f:	mov    (%rax,%rcx,8),%rsi
  7ec213:	mov    %r15,%rdi
  7ec216:	vzeroupper
  7ec219:	call   9d0130 <MVM_coerce_s_i@plt>
  7ec21e:	jmp    7eaba2 <MVM_interp_run@@Base+0xd42>
  7ec223:	mov    0x30(%rsp),%rax
  7ec228:	movzwl 0x2(%r12),%ecx
  7ec22e:	mov    (%rax,%rcx,8),%rsi
  7ec232:	mov    %r15,%rdi
  7ec235:	vzeroupper
  7ec238:	call   9d0140 <MVM_coerce_s_u@plt>
  7ec23d:	jmp    7f708f <MVM_interp_run@@Base+0xd22f>
  7ec242:	mov    0x30(%rsp),%rax
  7ec247:	movzwl 0x2(%r12),%ecx
  7ec24d:	mov    (%rax,%rcx,8),%rsi
  7ec251:	mov    %r15,%rdi
  7ec254:	vzeroupper
  7ec257:	call   9d0150 <MVM_coerce_s_n@plt>
  7ec25c:	mov    0x30(%rsp),%rax
  7ec261:	mov    0x28(%rsp),%rcx
  7ec266:	movzwl (%rcx),%ecx
  7ec269:	vmovsd %xmm0,(%rax,%rcx,8)
  7ec26e:	mov    0x28(%rsp),%rax
  7ec273:	lea    0x4(%rax),%rcx
  7ec277:	add    $0x6,%rax
  7ec27b:	mov    %rax,%r12
  7ec27e:	movzwl (%rcx),%eax
  7ec281:	mov    %r12,0x28(%rsp)
  7ec286:	mov    %eax,%r13d
  7ec289:	jmp    *0x0(%rbp,%r13,8)
  7ec28e:	lea    -0x596fb9(%rip),%rsi        # 2552dc <MVM_running_threads_context@@Base+0x2152b4>
  7ec295:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7ec29a:	mov    0x1a8(%r15),%rdx
  7ec2a1:	movzwl (%r12),%ecx
  7ec2a6:	movzwl 0x2(%r12),%eax
  7ec2ac:	mov    0x40(%rdx),%rdx
  7ec2b0:	movzwl 0xc(%rdx),%edx
  7ec2b4:	cmp    %cx,%dx
  7ec2b7:	jb     7ec2d7 <MVM_interp_run@@Base+0x2477>
  7ec2b9:	cmp    %ax,%dx
  7ec2bc:	ja     7ec2d7 <MVM_interp_run@@Base+0x2477>
  7ec2be:	lea    0x4(%r12),%rax
  7ec2c3:	add    $0x6,%r12
  7ec2c7:	movzwl (%rax),%eax
  7ec2ca:	mov    %r12,0x28(%rsp)
  7ec2cf:	mov    %eax,%r13d
  7ec2d2:	jmp    *0x0(%rbp,%r13,8)
  7ec2d7:	movzwl %dx,%r9d
  7ec2db:	cmp    %ax,%dx
  7ec2de:	lea    -0x5abe0b(%rip),%rdi        # 2404da <MVM_running_threads_context@@Base+0x2004b2>
  7ec2e5:	lea    -0x5aae89(%rip),%rdx        # 241463 <MVM_running_threads_context@@Base+0x20143b>
  7ec2ec:	cmova  %rdi,%rdx
  7ec2f0:	cmp    %ax,%cx
  7ec2f3:	jne    7ec320 <MVM_interp_run@@Base+0x24c0>
  7ec2f5:	cmp    $0x1,%ecx
  7ec2f8:	lea    -0x416b11(%rip),%rax        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7ec2ff:	lea    -0x59ee85(%rip),%r8        # 24d481 <MVM_running_threads_context@@Base+0x20d459>
  7ec306:	cmove  %rax,%r8
  7ec30a:	lea    -0x586617(%rip),%rsi        # 265cfa <MVM_running_threads_context@@Base+0x225cd2>
  7ec311:	xor    %eax,%eax
  7ec313:	mov    0x40(%rsp),%rdi
  7ec318:	vzeroupper
  7ec31b:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7ec320:	movzwl %ax,%r10d
  7ec324:	cmp    $0xffff,%r10d
  7ec32b:	jne    7ec346 <MVM_interp_run@@Base+0x24e6>
  7ec32d:	lea    -0x58674c(%rip),%rsi        # 265be8 <MVM_running_threads_context@@Base+0x225bc0>
  7ec334:	xor    %eax,%eax
  7ec336:	mov    0x40(%rsp),%rdi
  7ec33b:	mov    %r9d,%r8d
  7ec33e:	vzeroupper
  7ec341:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7ec346:	mov    %ecx,%eax
  7ec348:	inc    %eax
  7ec34a:	cmp    %r10d,%eax
  7ec34d:	lea    -0x59e25f(%rip),%rax        # 24e0f5 <MVM_running_threads_context@@Base+0x20e0cd>
  7ec354:	lea    -0x59b14b(%rip),%r8        # 251210 <MVM_running_threads_context@@Base+0x2111e8>
  7ec35b:	cmove  %rax,%r8
  7ec35f:	mov    %rsp,%rax
  7ec362:	mov    %r9d,(%rax)
  7ec365:	lea    -0x5866b0(%rip),%rsi        # 265cbc <MVM_running_threads_context@@Base+0x225c94>
  7ec36c:	xor    %eax,%eax
  7ec36e:	mov    0x40(%rsp),%rdi
  7ec373:	mov    %r10d,%r9d
  7ec376:	vzeroupper
  7ec379:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7ec37e:	mov    0x1a8(%r15),%rsi
  7ec385:	add    $0x40,%rsi
  7ec389:	movzwl 0x2(%r12),%edx
  7ec38f:	mov    %r15,%rdi
  7ec392:	vzeroupper
  7ec395:	call   9cfba0 <MVM_args_get_required_pos_num@plt>
  7ec39a:	jmp    7f045f <MVM_interp_run@@Base+0x65ff>
  7ec39f:	mov    0x1a8(%r15),%rsi
  7ec3a6:	add    $0x40,%rsi
  7ec3aa:	movzwl 0x2(%r12),%edx
  7ec3b0:	mov    %r15,%rdi
  7ec3b3:	vzeroupper
  7ec3b6:	call   9cfbc0 <MVM_args_get_required_pos_str@plt>
  7ec3bb:	jmp    7ef194 <MVM_interp_run@@Base+0x5334>
  7ec3c0:	movzwl 0x2(%r12),%edx
  7ec3c6:	mov    0x1a8(%r15),%rsi
  7ec3cd:	add    $0x40,%rsi
  7ec3d1:	mov    %r15,%rdi
  7ec3d4:	vzeroupper
  7ec3d7:	call   9cfb60 <MVM_args_get_required_pos_obj@plt>
  7ec3dc:	jmp    7ef194 <MVM_interp_run@@Base+0x5334>
  7ec3e1:	mov    0x1a8(%r15),%rsi
  7ec3e8:	add    $0x40,%rsi
  7ec3ec:	movzwl 0x2(%r12),%edx
  7ec3f2:	mov    %r15,%rdi
  7ec3f5:	vzeroupper
  7ec3f8:	call   9cfb90 <MVM_args_get_optional_pos_int@plt>
  7ec3fd:	test   $0xff00,%edx
  7ec403:	je     7ec437 <MVM_interp_run@@Base+0x25d7>
  7ec405:	mov    0x30(%rsp),%rcx
  7ec40a:	mov    0x28(%rsp),%rdx
  7ec40f:	movzwl (%rdx),%edx
  7ec412:	mov    %rax,(%rcx,%rdx,8)
  7ec416:	mov    0x28(%rsp),%rax
  7ec41b:	mov    0x4(%rax),%eax
  7ec41e:	add    0x48(%rsp),%rax
  7ec423:	lea    0x2(%rax),%r12
  7ec427:	movzwl (%rax),%eax
  7ec42a:	mov    %r12,0x28(%rsp)
  7ec42f:	mov    %eax,%r13d
  7ec432:	jmp    *0x0(%rbp,%r13,8)
  7ec437:	mov    0x28(%rsp),%rax
  7ec43c:	add    $0x8,%rax
  7ec440:	lea    0x2(%rax),%r12
  7ec444:	movzwl (%rax),%eax
  7ec447:	mov    %r12,0x28(%rsp)
  7ec44c:	mov    %eax,%r13d
  7ec44f:	jmp    *0x0(%rbp,%r13,8)
  7ec454:	mov    0x1a8(%r15),%rsi
  7ec45b:	add    $0x40,%rsi
  7ec45f:	movzwl 0x2(%r12),%edx
  7ec465:	mov    %r15,%rdi
  7ec468:	vzeroupper
  7ec46b:	call   9cfbb0 <MVM_args_get_optional_pos_num@plt>
  7ec470:	jmp    7ec3fd <MVM_interp_run@@Base+0x259d>
  7ec472:	mov    0x1a8(%r15),%rsi
  7ec479:	add    $0x40,%rsi
  7ec47d:	movzwl 0x2(%r12),%edx
  7ec483:	mov    %r15,%rdi
  7ec486:	vzeroupper
  7ec489:	call   9cfbd0 <MVM_args_get_optional_pos_str@plt>
  7ec48e:	jmp    7ec3fd <MVM_interp_run@@Base+0x259d>
  7ec493:	movzwl 0x2(%r12),%edx
  7ec499:	mov    0x1a8(%r15),%rsi
  7ec4a0:	add    $0x40,%rsi
  7ec4a4:	mov    %r15,%rdi
  7ec4a7:	vzeroupper
  7ec4aa:	call   9cfb70 <MVM_args_get_optional_pos_obj@plt>
  7ec4af:	jmp    7ec3fd <MVM_interp_run@@Base+0x259d>
  7ec4b4:	mov    0x1a8(%r15),%rbx
  7ec4bb:	mov    0x38(%rsp),%rsi
  7ec4c0:	mov    0x2(%r12),%eax
  7ec4c5:	mov    0x70(%rsi),%rcx
  7ec4c9:	mov    (%rcx,%rax,8),%rdx
  7ec4cd:	test   %rdx,%rdx
  7ec4d0:	jne    7ec4e2 <MVM_interp_run@@Base+0x2682>
  7ec4d2:	mov    %eax,%edx
  7ec4d4:	mov    %r15,%rdi
  7ec4d7:	vzeroupper
  7ec4da:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7ec4df:	mov    %rax,%rdx
  7ec4e2:	mov    %rbx,%rsi
  7ec4e5:	add    $0x40,%rsi
  7ec4e9:	mov    %r15,%rdi
  7ec4ec:	mov    $0x1,%ecx
  7ec4f1:	vzeroupper
  7ec4f4:	call   9cfc10 <MVM_args_get_named_int@plt>
  7ec4f9:	jmp    7f0262 <MVM_interp_run@@Base+0x6402>
  7ec4fe:	mov    0x1a8(%r15),%rbx
  7ec505:	mov    0x38(%rsp),%rsi
  7ec50a:	mov    0x2(%r12),%eax
  7ec50f:	mov    0x70(%rsi),%rcx
  7ec513:	mov    (%rcx,%rax,8),%rdx
  7ec517:	test   %rdx,%rdx
  7ec51a:	jne    7ec52c <MVM_interp_run@@Base+0x26cc>
  7ec51c:	mov    %eax,%edx
  7ec51e:	mov    %r15,%rdi
  7ec521:	vzeroupper
  7ec524:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7ec529:	mov    %rax,%rdx
  7ec52c:	mov    %rbx,%rsi
  7ec52f:	add    $0x40,%rsi
  7ec533:	mov    %r15,%rdi
  7ec536:	mov    $0x1,%ecx
  7ec53b:	vzeroupper
  7ec53e:	call   9cfc20 <MVM_args_get_named_num@plt>
  7ec543:	jmp    7f0262 <MVM_interp_run@@Base+0x6402>
  7ec548:	mov    0x1a8(%r15),%rbx
  7ec54f:	mov    0x38(%rsp),%rsi
  7ec554:	mov    0x2(%r12),%eax
  7ec559:	mov    0x70(%rsi),%rcx
  7ec55d:	mov    (%rcx,%rax,8),%rdx
  7ec561:	test   %rdx,%rdx
  7ec564:	jne    7ec576 <MVM_interp_run@@Base+0x2716>
  7ec566:	mov    %eax,%edx
  7ec568:	mov    %r15,%rdi
  7ec56b:	vzeroupper
  7ec56e:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7ec573:	mov    %rax,%rdx
  7ec576:	mov    %rbx,%rsi
  7ec579:	add    $0x40,%rsi
  7ec57d:	mov    %r15,%rdi
  7ec580:	mov    $0x1,%ecx
  7ec585:	vzeroupper
  7ec588:	call   9cfc30 <MVM_args_get_named_str@plt>
  7ec58d:	jmp    7f0262 <MVM_interp_run@@Base+0x6402>
  7ec592:	mov    0x1a8(%r15),%rbx
  7ec599:	mov    0x38(%rsp),%rsi
  7ec59e:	mov    0x2(%r12),%eax
  7ec5a3:	mov    0x70(%rsi),%rcx
  7ec5a7:	mov    (%rcx,%rax,8),%rdx
  7ec5ab:	test   %rdx,%rdx
  7ec5ae:	jne    7ec5c0 <MVM_interp_run@@Base+0x2760>
  7ec5b0:	mov    %eax,%edx
  7ec5b2:	mov    %r15,%rdi
  7ec5b5:	vzeroupper
  7ec5b8:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7ec5bd:	mov    %rax,%rdx
  7ec5c0:	mov    %rbx,%rsi
  7ec5c3:	add    $0x40,%rsi
  7ec5c7:	mov    %r15,%rdi
  7ec5ca:	mov    $0x1,%ecx
  7ec5cf:	vzeroupper
  7ec5d2:	call   9cfc00 <MVM_args_get_named_obj@plt>
  7ec5d7:	jmp    7f0262 <MVM_interp_run@@Base+0x6402>
  7ec5dc:	mov    0x1a8(%r15),%rbx
  7ec5e3:	mov    0x38(%rsp),%rsi
  7ec5e8:	mov    0x2(%r12),%eax
  7ec5ed:	mov    0x70(%rsi),%rcx
  7ec5f1:	mov    (%rcx,%rax,8),%rdx
  7ec5f5:	test   %rdx,%rdx
  7ec5f8:	jne    7ec60a <MVM_interp_run@@Base+0x27aa>
  7ec5fa:	mov    %eax,%edx
  7ec5fc:	mov    %r15,%rdi
  7ec5ff:	vzeroupper
  7ec602:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7ec607:	mov    %rax,%rdx
  7ec60a:	mov    %rbx,%rsi
  7ec60d:	add    $0x40,%rsi
  7ec611:	mov    %r15,%rdi
  7ec614:	xor    %ecx,%ecx
  7ec616:	vzeroupper
  7ec619:	call   9cfc10 <MVM_args_get_named_int@plt>
  7ec61e:	test   $0xff00,%edx
  7ec624:	je     7ec658 <MVM_interp_run@@Base+0x27f8>
  7ec626:	mov    0x30(%rsp),%rcx
  7ec62b:	mov    0x28(%rsp),%rdx
  7ec630:	movzwl (%rdx),%edx
  7ec633:	mov    %rax,(%rcx,%rdx,8)
  7ec637:	mov    0x28(%rsp),%rax
  7ec63c:	mov    0x6(%rax),%eax
  7ec63f:	add    0x48(%rsp),%rax
  7ec644:	lea    0x2(%rax),%r12
  7ec648:	movzwl (%rax),%eax
  7ec64b:	mov    %r12,0x28(%rsp)
  7ec650:	mov    %eax,%r13d
  7ec653:	jmp    *0x0(%rbp,%r13,8)
  7ec658:	mov    0x28(%rsp),%rax
  7ec65d:	add    $0xa,%rax
  7ec661:	lea    0x2(%rax),%r12
  7ec665:	movzwl (%rax),%eax
  7ec668:	mov    %r12,0x28(%rsp)
  7ec66d:	mov    %eax,%r13d
  7ec670:	jmp    *0x0(%rbp,%r13,8)
  7ec675:	mov    0x1a8(%r15),%rbx
  7ec67c:	mov    0x38(%rsp),%rsi
  7ec681:	mov    0x2(%r12),%eax
  7ec686:	mov    0x70(%rsi),%rcx
  7ec68a:	mov    (%rcx,%rax,8),%rdx
  7ec68e:	test   %rdx,%rdx
  7ec691:	jne    7ec6a3 <MVM_interp_run@@Base+0x2843>
  7ec693:	mov    %eax,%edx
  7ec695:	mov    %r15,%rdi
  7ec698:	vzeroupper
  7ec69b:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7ec6a0:	mov    %rax,%rdx
  7ec6a3:	mov    %rbx,%rsi
  7ec6a6:	add    $0x40,%rsi
  7ec6aa:	mov    %r15,%rdi
  7ec6ad:	xor    %ecx,%ecx
  7ec6af:	vzeroupper
  7ec6b2:	call   9cfc20 <MVM_args_get_named_num@plt>
  7ec6b7:	jmp    7ec61e <MVM_interp_run@@Base+0x27be>
  7ec6bc:	mov    0x1a8(%r15),%rbx
  7ec6c3:	mov    0x38(%rsp),%rsi
  7ec6c8:	mov    0x2(%r12),%eax
  7ec6cd:	mov    0x70(%rsi),%rcx
  7ec6d1:	mov    (%rcx,%rax,8),%rdx
  7ec6d5:	test   %rdx,%rdx
  7ec6d8:	jne    7ec6ea <MVM_interp_run@@Base+0x288a>
  7ec6da:	mov    %eax,%edx
  7ec6dc:	mov    %r15,%rdi
  7ec6df:	vzeroupper
  7ec6e2:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7ec6e7:	mov    %rax,%rdx
  7ec6ea:	mov    %rbx,%rsi
  7ec6ed:	add    $0x40,%rsi
  7ec6f1:	mov    %r15,%rdi
  7ec6f4:	xor    %ecx,%ecx
  7ec6f6:	vzeroupper
  7ec6f9:	call   9cfc30 <MVM_args_get_named_str@plt>
  7ec6fe:	jmp    7ec61e <MVM_interp_run@@Base+0x27be>
  7ec703:	mov    0x1a8(%r15),%rbx
  7ec70a:	mov    0x38(%rsp),%rsi
  7ec70f:	mov    0x2(%r12),%eax
  7ec714:	mov    0x70(%rsi),%rcx
  7ec718:	mov    (%rcx,%rax,8),%rdx
  7ec71c:	test   %rdx,%rdx
  7ec71f:	jne    7ec731 <MVM_interp_run@@Base+0x28d1>
  7ec721:	mov    %eax,%edx
  7ec723:	mov    %r15,%rdi
  7ec726:	vzeroupper
  7ec729:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7ec72e:	mov    %rax,%rdx
  7ec731:	mov    %rbx,%rsi
  7ec734:	add    $0x40,%rsi
  7ec738:	mov    %r15,%rdi
  7ec73b:	xor    %ecx,%ecx
  7ec73d:	vzeroupper
  7ec740:	call   9cfc00 <MVM_args_get_named_obj@plt>
  7ec745:	jmp    7ec61e <MVM_interp_run@@Base+0x27be>
  7ec74a:	movzwl 0x2(%r12),%edx
  7ec750:	xor    %eax,%eax
  7ec752:	mov    %eax,%esi
  7ec754:	mov    %r15,%rdi
  7ec757:	vzeroupper
  7ec75a:	call   9cfd20 <MVM_args_slurpy_positional@plt>
  7ec75f:	jmp    7ef194 <MVM_interp_run@@Base+0x5334>
  7ec764:	xor    %eax,%eax
  7ec766:	mov    %eax,%esi
  7ec768:	mov    %r15,%rdi
  7ec76b:	vzeroupper
  7ec76e:	call   9cfd30 <MVM_args_slurpy_named@plt>
  7ec773:	mov    0x30(%rsp),%rcx
  7ec778:	mov    0x28(%rsp),%rdx
  7ec77d:	movzwl (%rdx),%edx
  7ec780:	mov    %rax,(%rcx,%rdx,8)
  7ec784:	mov    0x28(%rsp),%rax
  7ec789:	lea    0x2(%rax),%rcx
  7ec78d:	add    $0x4,%rax
  7ec791:	mov    %rax,%r12
  7ec794:	movzwl (%rcx),%eax
  7ec797:	mov    %r12,0x28(%rsp)
  7ec79c:	mov    %eax,%r13d
  7ec79f:	jmp    *0x0(%rbp,%r13,8)
  7ec7a4:	mov    0x38(%rsp),%rax
  7ec7a9:	mov    0x28(%rax),%rax
  7ec7ad:	movzwl 0x2(%r12),%ecx
  7ec7b3:	mov    (%rax,%rcx,8),%rax
  7ec7b7:	mov    0x30(%rsp),%rcx
  7ec7bc:	movzwl (%r12),%edx
  7ec7c1:	jmp    7ef1a1 <MVM_interp_run@@Base+0x5341>
  7ec7c6:	mov    0x30(%rsp),%rax
  7ec7cb:	mov    0x1a8(%r15),%rcx
  7ec7d2:	test   %rcx,%rcx
  7ec7d5:	setne  %dl
  7ec7d8:	je     7ec87d <MVM_interp_run@@Base+0x2a1d>
  7ec7de:	movzwl 0x2(%r12),%esi
  7ec7e4:	mov    (%rax,%rsi,8),%r8
  7ec7e8:	test   %r8,%r8
  7ec7eb:	jle    7ec841 <MVM_interp_run@@Base+0x29e1>
  7ec7ed:	mov    %rcx,%rsi
  7ec7f0:	mov    0x28(%rsi),%rcx
  7ec7f4:	test   %rcx,%rcx
  7ec7f7:	setne  %dil
  7ec7fb:	je     7ec80c <MVM_interp_run@@Base+0x29ac>
  7ec7fd:	mov    %r8,%rdx
  7ec800:	dec    %r8
  7ec803:	mov    %rcx,%rsi
  7ec806:	cmp    $0x1,%rdx
  7ec80a:	ja     7ec7f0 <MVM_interp_run@@Base+0x2990>
  7ec80c:	test   %dil,%dil
  7ec80f:	je     7ec848 <MVM_interp_run@@Base+0x29e8>
  7ec811:	add    $0x38,%rcx
  7ec815:	mov    (%rcx),%rcx
  7ec818:	movzwl (%r12),%edx
  7ec81d:	mov    %rcx,(%rax,%rdx,8)
  7ec821:	mov    0x28(%rsp),%rax
  7ec826:	lea    0x4(%rax),%rcx
  7ec82a:	add    $0x6,%rax
  7ec82e:	mov    %rax,%r12
  7ec831:	movzwl (%rcx),%eax
  7ec834:	mov    %r12,0x28(%rsp)
  7ec839:	mov    %eax,%r13d
  7ec83c:	jmp    *0x0(%rbp,%r13,8)
  7ec841:	mov    %edx,%edi
  7ec843:	test   %dil,%dil
  7ec846:	jne    7ec811 <MVM_interp_run@@Base+0x29b1>
  7ec848:	mov    $0x708,%ecx
  7ec84d:	add    0x10(%r15),%rcx
  7ec851:	mov    (%rcx),%rcx
  7ec854:	movzwl (%r12),%edx
  7ec859:	mov    %rcx,(%rax,%rdx,8)
  7ec85d:	mov    0x28(%rsp),%rax
  7ec862:	lea    0x4(%rax),%rcx
  7ec866:	add    $0x6,%rax
  7ec86a:	mov    %rax,%r12
  7ec86d:	movzwl (%rcx),%eax
  7ec870:	mov    %r12,0x28(%rsp)
  7ec875:	mov    %eax,%r13d
  7ec878:	jmp    *0x0(%rbp,%r13,8)
  7ec87d:	mov    %edx,%edi
  7ec87f:	test   %dil,%dil
  7ec882:	jne    7ec811 <MVM_interp_run@@Base+0x29b1>
  7ec884:	jmp    7ec848 <MVM_interp_run@@Base+0x29e8>
  7ec886:	cs nopw 0x0(%rax,%rax,1)
  7ec890:	mov    0x30(%rsp),%rax
  7ec895:	movzwl (%r12),%ecx
  7ec89a:	mov    (%rax,%rcx,8),%rsi
  7ec89e:	mov    %r15,%rdi
  7ec8a1:	vzeroupper
  7ec8a4:	call   9d0160 <MVM_frame_capturelex@plt>
  7ec8a9:	mov    0x28(%rsp),%rax
  7ec8ae:	lea    0x2(%rax),%rcx
  7ec8b2:	add    $0x4,%rax
  7ec8b6:	mov    %rax,%r12
  7ec8b9:	movzwl (%rcx),%eax
  7ec8bc:	mov    %r12,0x28(%rsp)
  7ec8c1:	mov    %eax,%r13d
  7ec8c4:	jmp    *0x0(%rbp,%r13,8)
  7ec8c9:	mov    0x30(%rsp),%rax
  7ec8ce:	movzwl 0x2(%r12),%ecx
  7ec8d4:	mov    (%rax,%rcx,8),%rsi
  7ec8d8:	mov    %r15,%rdi
  7ec8db:	vzeroupper
  7ec8de:	call   9d0170 <MVM_frame_takeclosure@plt>
  7ec8e3:	jmp    7ef194 <MVM_interp_run@@Base+0x5334>
  7ec8e8:	mov    0x1d0(%r15),%rax
  7ec8ef:	test   %rax,%rax
  7ec8f2:	je     7ec8fa <MVM_interp_run@@Base+0x2a9a>
  7ec8f4:	add    $0x18,%rax
  7ec8f8:	jmp    7ec903 <MVM_interp_run@@Base+0x2aa3>
  7ec8fa:	mov    $0x708,%eax
  7ec8ff:	add    0x10(%r15),%rax
  7ec903:	mov    (%rax),%rax
  7ec906:	mov    0x30(%rsp),%rcx
  7ec90b:	movzwl (%r12),%edx
  7ec910:	mov    %rax,(%rcx,%rdx,8)
  7ec914:	mov    0x28(%rsp),%rax
  7ec919:	lea    0x2(%rax),%rcx
  7ec91d:	add    $0x4,%rax
  7ec921:	mov    %rax,%r12
  7ec924:	movzwl (%rcx),%eax
  7ec927:	mov    %r12,0x28(%rsp)
  7ec92c:	mov    %eax,%r13d
  7ec92f:	jmp    *0x0(%rbp,%r13,8)
  7ec934:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ec940:	mov    0x30(%rsp),%rax
  7ec945:	movzwl (%r12),%ecx
  7ec94a:	mov    (%rax,%rcx,8),%r13
  7ec94e:	mov    0x10(%r13),%rcx
  7ec952:	mov    0x10(%rcx),%rdx
  7ec956:	testb  $0x1,0xc(%r13)
  7ec95b:	jne    7ec9c8 <MVM_interp_run@@Base+0x2b68>
  7ec95d:	cmpl   $0x15,0x1c8(%rdx)
  7ec964:	jne    7ec9c8 <MVM_interp_run@@Base+0x2b68>
  7ec966:	movzwl 0x2(%r12),%ecx
  7ec96c:	mov    (%rax,%rcx,8),%rbx
  7ec970:	test   %rbx,%rbx
  7ec973:	je     7ec9ab <MVM_interp_run@@Base+0x2b4b>
  7ec975:	movzbl 0xd(%r13),%eax
  7ec97a:	mov    %eax,%ecx
  7ec97c:	and    $0x2,%cl
  7ec97f:	je     7ec9ab <MVM_interp_run@@Base+0x2b4b>
  7ec981:	movzbl 0xd(%rbx),%ecx
  7ec985:	test   $0x2,%cl
  7ec988:	jne    7ec9ab <MVM_interp_run@@Base+0x2b4b>
  7ec98a:	test   $0x4,%al
  7ec98c:	jne    7ec9a5 <MVM_interp_run@@Base+0x2b45>
  7ec98e:	mov    %r15,%rdi
  7ec991:	mov    %r13,%rsi
  7ec994:	vzeroupper
  7ec997:	call   7aaea0 <MVMP6str_get_str@@Base+0x6f0>
  7ec99c:	movzbl 0xd(%rbx),%ecx
  7ec9a0:	mov    0x28(%rsp),%r12
  7ec9a5:	or     $0x20,%cl
  7ec9a8:	mov    %cl,0xd(%rbx)
  7ec9ab:	mov    %rbx,0x18(%r13)
  7ec9af:	lea    0x4(%r12),%rax
  7ec9b4:	add    $0x6,%r12
  7ec9b8:	movzwl (%rax),%eax
  7ec9bb:	mov    %r12,0x28(%rsp)
  7ec9c0:	mov    %eax,%r13d
  7ec9c3:	jmp    *0x0(%rbp,%r13,8)
  7ec9c8:	mov    0x1c0(%rdx),%rdx
  7ec9cf:	mov    0x98(%rcx),%rax
  7ec9d6:	test   %rax,%rax
  7ec9d9:	lea    -0x4171f2(%rip),%rcx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7ec9e0:	cmovne %rax,%rcx
  7ec9e4:	lea    -0x41ee59(%rip),%rsi        # 3cdb92 <MVM_running_threads_context@@Base+0x38db6a>
  7ec9eb:	jmp    7ea3ac <MVM_interp_run@@Base+0x54c>
  7ec9f0:	mov    0x30(%rsp),%rax
  7ec9f5:	movzwl (%r12),%ecx
  7ec9fa:	mov    (%rax,%rcx,8),%r13
  7ec9fe:	mov    0x10(%r13),%rcx
  7eca02:	mov    0x10(%rcx),%rdx
  7eca06:	testb  $0x1,0xc(%r13)
  7eca0b:	jne    7eca78 <MVM_interp_run@@Base+0x2c18>
  7eca0d:	cmpl   $0x15,0x1c8(%rdx)
  7eca14:	jne    7eca78 <MVM_interp_run@@Base+0x2c18>
  7eca16:	movzwl 0x2(%r12),%ecx
  7eca1c:	mov    (%rax,%rcx,8),%rbx
  7eca20:	test   %rbx,%rbx
  7eca23:	je     7eca5b <MVM_interp_run@@Base+0x2bfb>
  7eca25:	movzbl 0xd(%r13),%eax
  7eca2a:	mov    %eax,%ecx
  7eca2c:	and    $0x2,%cl
  7eca2f:	je     7eca5b <MVM_interp_run@@Base+0x2bfb>
  7eca31:	movzbl 0xd(%rbx),%ecx
  7eca35:	test   $0x2,%cl
  7eca38:	jne    7eca5b <MVM_interp_run@@Base+0x2bfb>
  7eca3a:	test   $0x4,%al
  7eca3c:	jne    7eca55 <MVM_interp_run@@Base+0x2bf5>
  7eca3e:	mov    %r15,%rdi
  7eca41:	mov    %r13,%rsi
  7eca44:	vzeroupper
  7eca47:	call   7aaea0 <MVMP6str_get_str@@Base+0x6f0>
  7eca4c:	movzbl 0xd(%rbx),%ecx
  7eca50:	mov    0x28(%rsp),%r12
  7eca55:	or     $0x20,%cl
  7eca58:	mov    %cl,0xd(%rbx)
  7eca5b:	mov    %rbx,0x20(%r13)
  7eca5f:	lea    0x4(%r12),%rax
  7eca64:	add    $0x6,%r12
  7eca68:	movzwl (%rax),%eax
  7eca6b:	mov    %r12,0x28(%rsp)
  7eca70:	mov    %eax,%r13d
  7eca73:	jmp    *0x0(%rbp,%r13,8)
  7eca78:	mov    0x1c0(%rdx),%rdx
  7eca7f:	mov    0x98(%rcx),%rax
  7eca86:	test   %rax,%rax
  7eca89:	lea    -0x4172a2(%rip),%rcx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7eca90:	cmovne %rax,%rcx
  7eca94:	lea    -0x41ee77(%rip),%rsi        # 3cdc24 <MVM_running_threads_context@@Base+0x38dbfc>
  7eca9b:	jmp    7ea3ac <MVM_interp_run@@Base+0x54c>
  7ecaa0:	mov    0x30(%rsp),%rax
  7ecaa5:	movzwl (%r12),%ecx
  7ecaaa:	mov    (%rax,%rcx,8),%rcx
  7ecaae:	mov    0x10(%rcx),%rsi
  7ecab2:	mov    0x10(%rsi),%rdx
  7ecab6:	testb  $0x1,0xc(%rcx)
  7ecaba:	jne    7ecaea <MVM_interp_run@@Base+0x2c8a>
  7ecabc:	cmpl   $0x15,0x1c8(%rdx)
  7ecac3:	jne    7ecaea <MVM_interp_run@@Base+0x2c8a>
  7ecac5:	movzwl 0x2(%r12),%edx
  7ecacb:	mov    (%rax,%rdx,8),%eax
  7ecace:	mov    %eax,0x28(%rcx)
  7ecad1:	lea    0x4(%r12),%rax
  7ecad6:	add    $0x6,%r12
  7ecada:	movzwl (%rax),%eax
  7ecadd:	mov    %r12,0x28(%rsp)
  7ecae2:	mov    %eax,%r13d
  7ecae5:	jmp    *0x0(%rbp,%r13,8)
  7ecaea:	mov    0x1c0(%rdx),%rdx
  7ecaf1:	mov    0x98(%rsi),%rax
  7ecaf8:	test   %rax,%rax
  7ecafb:	lea    -0x417314(%rip),%rcx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7ecb02:	cmovne %rax,%rcx
  7ecb06:	lea    -0x41efd9(%rip),%rsi        # 3cdb34 <MVM_running_threads_context@@Base+0x38db0c>
  7ecb0d:	jmp    7ea3ac <MVM_interp_run@@Base+0x54c>
  7ecb12:	mov    0x30(%rsp),%rax
  7ecb17:	movzwl 0x2(%r12),%ecx
  7ecb1d:	mov    (%rax,%rcx,8),%rcx
  7ecb21:	mov    0x10(%rcx),%rsi
  7ecb25:	mov    0x10(%rsi),%rdx
  7ecb29:	testb  $0x1,0xc(%rcx)
  7ecb2d:	jne    7ecb65 <MVM_interp_run@@Base+0x2d05>
  7ecb2f:	cmpl   $0x15,0x1c8(%rdx)
  7ecb36:	jne    7ecb65 <MVM_interp_run@@Base+0x2d05>
  7ecb38:	mov    0x18(%rcx),%rcx
  7ecb3c:	movzwl (%r12),%edx
  7ecb41:	mov    %rcx,(%rax,%rdx,8)
  7ecb45:	mov    0x28(%rsp),%rax
  7ecb4a:	lea    0x4(%rax),%rcx
  7ecb4e:	add    $0x6,%rax
  7ecb52:	mov    %rax,%r12
  7ecb55:	movzwl (%rcx),%eax
  7ecb58:	mov    %r12,0x28(%rsp)
  7ecb5d:	mov    %eax,%r13d
  7ecb60:	jmp    *0x0(%rbp,%r13,8)
  7ecb65:	mov    0x1c0(%rdx),%rdx
  7ecb6c:	mov    0x98(%rsi),%rax
  7ecb73:	test   %rax,%rax
  7ecb76:	lea    -0x41738f(%rip),%rcx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7ecb7d:	cmovne %rax,%rcx
  7ecb81:	lea    -0x41f024(%rip),%rsi        # 3cdb64 <MVM_running_threads_context@@Base+0x38db3c>
  7ecb88:	jmp    7ea3ac <MVM_interp_run@@Base+0x54c>
  7ecb8d:	mov    0x30(%rsp),%rax
  7ecb92:	movzwl 0x2(%r12),%ecx
  7ecb98:	mov    (%rax,%rcx,8),%rcx
  7ecb9c:	mov    0x10(%rcx),%rsi
  7ecba0:	mov    0x10(%rsi),%rdx
  7ecba4:	testb  $0x1,0xc(%rcx)
  7ecba8:	jne    7ecbe9 <MVM_interp_run@@Base+0x2d89>
  7ecbaa:	cmpl   $0x15,0x1c8(%rdx)
  7ecbb1:	jne    7ecbe9 <MVM_interp_run@@Base+0x2d89>
  7ecbb3:	mov    0x20(%rcx),%rcx
  7ecbb7:	test   %rcx,%rcx
  7ecbba:	je     7ef225 <MVM_interp_run@@Base+0x53c5>
  7ecbc0:	movzwl (%r12),%edx
  7ecbc5:	mov    %rcx,(%rax,%rdx,8)
  7ecbc9:	mov    0x28(%rsp),%rax
  7ecbce:	lea    0x4(%rax),%rcx
  7ecbd2:	add    $0x6,%rax
  7ecbd6:	mov    %rax,%r12
  7ecbd9:	movzwl (%rcx),%eax
  7ecbdc:	mov    %r12,0x28(%rsp)
  7ecbe1:	mov    %eax,%r13d
  7ecbe4:	jmp    *0x0(%rbp,%r13,8)
  7ecbe9:	mov    0x1c0(%rdx),%rdx
  7ecbf0:	mov    0x98(%rsi),%rax
  7ecbf7:	test   %rax,%rax
  7ecbfa:	lea    -0x417413(%rip),%rcx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7ecc01:	cmovne %rax,%rcx
  7ecc05:	lea    -0x41f016(%rip),%rsi        # 3cdbf6 <MVM_running_threads_context@@Base+0x38dbce>
  7ecc0c:	jmp    7ea3ac <MVM_interp_run@@Base+0x54c>
  7ecc11:	mov    0x30(%rsp),%rax
  7ecc16:	movzwl 0x2(%r12),%ecx
  7ecc1c:	mov    (%rax,%rcx,8),%rcx
  7ecc20:	mov    0x10(%rcx),%rsi
  7ecc24:	mov    0x10(%rsi),%rdx
  7ecc28:	testb  $0x1,0xc(%rcx)
  7ecc2c:	jne    7ecc64 <MVM_interp_run@@Base+0x2e04>
  7ecc2e:	cmpl   $0x15,0x1c8(%rdx)
  7ecc35:	jne    7ecc64 <MVM_interp_run@@Base+0x2e04>
  7ecc37:	movslq 0x28(%rcx),%rcx
  7ecc3b:	movzwl (%r12),%edx
  7ecc40:	mov    %rcx,(%rax,%rdx,8)
  7ecc44:	mov    0x28(%rsp),%rax
  7ecc49:	lea    0x4(%rax),%rcx
  7ecc4d:	add    $0x6,%rax
  7ecc51:	mov    %rax,%r12
  7ecc54:	movzwl (%rcx),%eax
  7ecc57:	mov    %r12,0x28(%rsp)
  7ecc5c:	mov    %eax,%r13d
  7ecc5f:	jmp    *0x0(%rbp,%r13,8)
  7ecc64:	mov    0x1c0(%rdx),%rdx
  7ecc6b:	mov    0x98(%rsi),%rax
  7ecc72:	test   %rax,%rax
  7ecc75:	lea    -0x41748e(%rip),%rcx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7ecc7c:	cmovne %rax,%rcx
  7ecc80:	lea    -0x41f182(%rip),%rsi        # 3cdb05 <MVM_running_threads_context@@Base+0x38dadd>
  7ecc87:	jmp    7ea3ac <MVM_interp_run@@Base+0x54c>
  7ecc8c:	nopl   0x0(%rax)
  7ecc90:	mov    0x30(%rsp),%rax
  7ecc95:	movzwl (%r12),%ecx
  7ecc9a:	lea    (%rax,%rcx,8),%rcx
  7ecc9e:	movzwl 0x2(%r12),%edx
  7ecca4:	mov    (%rax,%rdx,8),%rdx
  7ecca8:	add    $0x4,%r12
  7eccac:	mov    %r12,0x28(%rsp)
  7eccb1:	mov    %r15,%rdi
  7eccb4:	xor    %esi,%esi
  7eccb6:	vzeroupper
  7eccb9:	call   9cfe90 <MVM_exception_throwobj@plt>
  7eccbe:	mov    0x28(%rsp),%rax
  7eccc3:	lea    0x2(%rax),%r12
  7eccc7:	movzwl (%rax),%eax
  7eccca:	mov    %r12,0x28(%rsp)
  7ecccf:	mov    %eax,%r13d
  7eccd2:	jmp    *0x0(%rbp,%r13,8)
  7eccd7:	nopw   0x0(%rax,%rax,1)
  7ecce0:	mov    0x30(%rsp),%rax
  7ecce5:	movzwl (%r12),%ecx
  7eccea:	lea    (%rax,%rcx,8),%rcx
  7eccee:	movzwl 0x2(%r12),%edx
  7eccf4:	mov    (%rax,%rdx,8),%rdx
  7eccf8:	add    $0x4,%r12
  7eccfc:	mov    %r12,0x28(%rsp)
  7ecd01:	mov    %r15,%rdi
  7ecd04:	mov    $0x1,%esi
  7ecd09:	vzeroupper
  7ecd0c:	call   9cfe90 <MVM_exception_throwobj@plt>
  7ecd11:	mov    0x28(%rsp),%rax
  7ecd16:	lea    0x2(%rax),%r12
  7ecd1a:	movzwl (%rax),%eax
  7ecd1d:	mov    %r12,0x28(%rsp)
  7ecd22:	mov    %eax,%r13d
  7ecd25:	jmp    *0x0(%rbp,%r13,8)
  7ecd2a:	nopw   0x0(%rax,%rax,1)
  7ecd30:	mov    0x30(%rsp),%rax
  7ecd35:	movzwl (%r12),%ecx
  7ecd3a:	lea    (%rax,%rcx,8),%rcx
  7ecd3e:	movzwl 0x2(%r12),%edx
  7ecd44:	mov    (%rax,%rdx,8),%rdx
  7ecd48:	add    $0x4,%r12
  7ecd4c:	mov    %r12,0x28(%rsp)
  7ecd51:	mov    %r15,%rdi
  7ecd54:	mov    $0x2,%esi
  7ecd59:	vzeroupper
  7ecd5c:	call   9cfe90 <MVM_exception_throwobj@plt>
  7ecd61:	mov    0x28(%rsp),%rax
  7ecd66:	lea    0x2(%rax),%r12
  7ecd6a:	movzwl (%rax),%eax
  7ecd6d:	mov    %r12,0x28(%rsp)
  7ecd72:	mov    %eax,%r13d
  7ecd75:	jmp    *0x0(%rbp,%r13,8)
  7ecd7a:	mov    0x2(%r12),%ebp
  7ecd7f:	add    $0x4,%r12
  7ecd83:	mov    %r12,0x28(%rsp)
  7ecd88:	mov    0x1a8(%r15),%rdx
  7ecd8f:	xor    %eax,%eax
  7ecd91:	mov    %eax,%r9d
  7ecd94:	lea    0xa0(%rsp),%rdi
  7ecd9c:	mov    %r15,%rsi
  7ecd9f:	xor    %ecx,%ecx
  7ecda1:	mov    %ebp,%r8d
  7ecda4:	vzeroupper
  7ecda7:	call   7e7b30 <MVM_dump_backtrace@@Base+0xd0>
  7ecdac:	cmpq   $0x0,0xa0(%rsp)
  7ecdb5:	je     7ecdfe <MVM_interp_run@@Base+0x2f9e>
  7ecdb7:	mov    %rsp,%rax
  7ecdba:	vmovups 0xa0(%rsp),%ymm0
  7ecdc3:	vmovups %ymm0,(%rax)
  7ecdc7:	xor    %eax,%eax
  7ecdc9:	mov    %eax,%ecx
  7ecdcb:	mov    %r15,%rdi
  7ecdce:	mov    %rcx,%rsi
  7ecdd1:	mov    %ebp,%edx
  7ecdd3:	mov    %rcx,%r8
  7ecdd6:	vzeroupper
  7ecdd9:	call   7e86c0 <MVM_dump_backtrace@@Base+0xc60>
  7ecdde:	mov    0x28(%rsp),%rax
  7ecde3:	lea    0x2(%rax),%r12
  7ecde7:	lea    0x1e7e22(%rip),%rbp        # 9d4c10 <MVM_zig_repr_ops@@Base+0xc48>
  7ecdee:	movzwl (%rax),%eax
  7ecdf1:	mov    %r12,0x28(%rsp)
  7ecdf6:	mov    %eax,%r13d
  7ecdf9:	jmp    *0x0(%rbp,%r13,8)
  7ecdfe:	mov    %r15,%rdi
  7ece01:	mov    %ebp,%esi
  7ece03:	call   7e8fe0 <MVM_oops@@Base+0x2a0>
  7ece08:	nopl   0x0(%rax,%rax,1)
  7ece10:	mov    0x2(%r12),%edx
  7ece15:	add    $0x4,%r12
  7ece19:	mov    %r12,0x28(%rsp)
  7ece1e:	mov    %r15,%rdi
  7ece21:	mov    $0x1,%esi
  7ece26:	vzeroupper
  7ece29:	call   9cfe70 <MVM_exception_throwcat@plt>
  7ece2e:	mov    0x28(%rsp),%rax
  7ece33:	lea    0x2(%rax),%r12
  7ece37:	movzwl (%rax),%eax
  7ece3a:	mov    %r12,0x28(%rsp)
  7ece3f:	mov    %eax,%r13d
  7ece42:	jmp    *0x0(%rbp,%r13,8)
  7ece47:	mov    0x2(%r12),%ebp
  7ece4c:	add    $0x4,%r12
  7ece50:	mov    %r12,0x28(%rsp)
  7ece55:	mov    0x1a8(%r15),%rdx
  7ece5c:	xor    %eax,%eax
  7ece5e:	mov    %eax,%r9d
  7ece61:	lea    0xa0(%rsp),%rdi
  7ece69:	mov    %r15,%rsi
  7ece6c:	mov    $0x2,%ecx
  7ece71:	jmp    7ecda1 <MVM_interp_run@@Base+0x2f41>
  7ece76:	cs nopw 0x0(%rax,%rax,1)
  7ece80:	mov    0x30(%rsp),%rax
  7ece85:	movzwl (%r12),%ecx
  7ece8a:	lea    (%rax,%rcx,8),%rdx
  7ece8e:	movzwl 0x2(%r12),%ecx
  7ece94:	mov    (%rax,%rcx,8),%rsi
  7ece98:	add    $0x4,%r12
  7ece9c:	mov    %r12,0x28(%rsp)
  7ecea1:	mov    %r15,%rdi
  7ecea4:	vzeroupper
  7ecea7:	call   9cfe80 <MVM_exception_die@plt>
  7eceac:	mov    0x28(%rsp),%rax
  7eceb1:	lea    0x2(%rax),%r12
  7eceb5:	movzwl (%rax),%eax
  7eceb8:	mov    %r12,0x28(%rsp)
  7ecebd:	mov    %eax,%r13d
  7ecec0:	jmp    *0x0(%rbp,%r13,8)
  7ecec5:	data16 cs nopw 0x0(%rax,%rax,1)
  7eced0:	mov    0x30(%rsp),%rax
  7eced5:	movzwl (%r12),%ecx
  7eceda:	mov    (%rax,%rcx,8),%rdx
  7ecede:	xor    %eax,%eax
  7ecee0:	mov    %eax,%ecx
  7ecee2:	mov    %r15,%rdi
  7ecee5:	xor    %esi,%esi
  7ecee7:	vzeroupper
  7eceea:	call   9cfe90 <MVM_exception_throwobj@plt>
  7eceef:	mov    0x28(%rsp),%rax
  7ecef4:	lea    0x2(%rax),%r12
  7ecef8:	movzwl (%rax),%eax
  7ecefb:	mov    %r12,0x28(%rsp)
  7ecf00:	mov    %eax,%r13d
  7ecf03:	jmp    *0x0(%rbp,%r13,8)
  7ecf08:	nopl   0x0(%rax,%rax,1)
  7ecf10:	mov    0x30(%rsp),%rax
  7ecf15:	movzwl (%r12),%ecx
  7ecf1a:	mov    (%rax,%rcx,8),%rsi
  7ecf1e:	mov    %r15,%rdi
  7ecf21:	vzeroupper
  7ecf24:	call   9cfeb0 <MVM_exception_resume@plt>
  7ecf29:	mov    0x28(%rsp),%rax
  7ecf2e:	lea    0x2(%rax),%r12
  7ecf32:	movzwl (%rax),%eax
  7ecf35:	mov    %r12,0x28(%rsp)
  7ecf3a:	mov    %eax,%r13d
  7ecf3d:	jmp    *0x0(%rbp,%r13,8)
  7ecf42:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ecf50:	mov    0x1d8(%r15),%rax
  7ecf57:	test   %rax,%rax
  7ecf5a:	jne    7ecf67 <MVM_interp_run@@Base+0x3107>
  7ecf5c:	mov    0x10(%r15),%rax
  7ecf60:	mov    0x708(%rax),%rax
  7ecf67:	mov    0x30(%rsp),%rcx
  7ecf6c:	movzwl (%r12),%edx
  7ecf71:	mov    %rax,(%rcx,%rdx,8)
  7ecf75:	movq   $0x0,0x1d8(%r15)
  7ecf80:	mov    0x28(%rsp),%rax
  7ecf85:	lea    0x2(%rax),%rcx
  7ecf89:	add    $0x4,%rax
  7ecf8d:	mov    %rax,%r12
  7ecf90:	movzwl (%rcx),%eax
  7ecf93:	mov    %r12,0x28(%rsp)
  7ecf98:	mov    %eax,%r13d
  7ecf9b:	jmp    *0x0(%rbp,%r13,8)
  7ecfa0:	mov    0x30(%rsp),%rax
  7ecfa5:	movzwl 0x2(%r12),%ecx
  7ecfab:	mov    (%rax,%rcx,8),%rsi
  7ecfaf:	mov    %r15,%rdi
  7ecfb2:	vzeroupper
  7ecfb5:	call   9cfe50 <MVM_exception_backtrace_strings@plt>
  7ecfba:	jmp    7ef194 <MVM_interp_run@@Base+0x5334>
  7ecfbf:	mov    0x1a8(%r15),%rax
  7ecfc6:	mov    %rsp,%rcx
  7ecfc9:	mov    0x50(%rax),%rdx
  7ecfcd:	mov    %rdx,0x10(%rcx)
  7ecfd1:	vmovups 0x40(%rax),%xmm0
  7ecfd6:	vmovups %xmm0,(%rcx)
  7ecfda:	mov    %r15,%rdi
  7ecfdd:	vzeroupper
  7ecfe0:	call   9cfdc0 <MVM_capture_from_args@plt>
  7ecfe5:	jmp    7ec773 <MVM_interp_run@@Base+0x2913>
  7ecfea:	mov    0x30(%rsp),%rax
  7ecfef:	movzwl 0x2(%r12),%ecx
  7ecff5:	mov    (%rax,%rcx,8),%rcx
  7ecff9:	mov    0x10(%rcx),%rdx
  7ecffd:	mov    0x10(%rdx),%rdx
  7ed001:	cmpl   $0x2c,0x1c8(%rdx)
  7ed008:	jne    7ed041 <MVM_interp_run@@Base+0x31e1>
  7ed00a:	testb  $0x1,0xc(%rcx)
  7ed00e:	jne    7ed04d <MVM_interp_run@@Base+0x31ed>
  7ed010:	mov    0x18(%rcx),%rcx
  7ed014:	movzwl 0xc(%rcx),%ecx
  7ed018:	movzwl (%r12),%edx
  7ed01d:	mov    %rcx,(%rax,%rdx,8)
  7ed021:	mov    0x28(%rsp),%rax
  7ed026:	lea    0x4(%rax),%rcx
  7ed02a:	add    $0x6,%rax
  7ed02e:	mov    %rax,%r12
  7ed031:	movzwl (%rcx),%eax
  7ed034:	mov    %r12,0x28(%rsp)
  7ed039:	mov    %eax,%r13d
  7ed03c:	jmp    *0x0(%rbp,%r13,8)
  7ed041:	lea    -0x58dbe3(%rip),%rsi        # 25f465 <MVM_running_threads_context@@Base+0x21f43d>
  7ed048:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7ed04d:	lea    -0x5a6d7a(%rip),%rsi        # 2462da <MVM_running_threads_context@@Base+0x2062b2>
  7ed054:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7ed059:	mov    0x30(%rsp),%rax
  7ed05e:	movzwl 0x2(%r12),%ecx
  7ed064:	mov    (%rax,%rcx,8),%rsi
  7ed068:	mov    0x10(%rsi),%rcx
  7ed06c:	mov    0x10(%rcx),%rcx
  7ed070:	cmpl   $0x2c,0x1c8(%rcx)
  7ed077:	jne    7ed041 <MVM_interp_run@@Base+0x31e1>
  7ed079:	testb  $0x1,0xc(%rsi)
  7ed07d:	jne    7ed04d <MVM_interp_run@@Base+0x31ed>
  7ed07f:	movzwl 0x4(%r12),%ecx
  7ed085:	mov    (%rax,%rcx,8),%rcx
  7ed089:	mov    %ecx,%edx
  7ed08b:	mov    0x18(%rsi),%rdi
  7ed08f:	movzwl 0xc(%rdi),%ecx
  7ed093:	cmp    %ecx,%edx
  7ed095:	jae    7ed0be <MVM_interp_run@@Base+0x325e>
  7ed097:	mov    %edx,%edx
  7ed099:	mov    %edx,%ecx
  7ed09b:	mov    (%rdi),%rdx
  7ed09e:	movzbl (%rdx,%rcx,1),%edx
  7ed0a2:	and    $0xffffff8f,%edx
  7ed0a5:	cmp    $0x1,%edx
  7ed0a8:	je     7ed0d2 <MVM_interp_run@@Base+0x3272>
  7ed0aa:	lea    -0x587928(%rip),%rsi        # 265789 <MVM_running_threads_context@@Base+0x225761>
  7ed0b1:	xor    %eax,%eax
  7ed0b3:	mov    %r15,%rdi
  7ed0b6:	vzeroupper
  7ed0b9:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7ed0be:	lea    -0x5911db(%rip),%rsi        # 25beea <MVM_running_threads_context@@Base+0x21bec2>
  7ed0c5:	xor    %eax,%eax
  7ed0c7:	mov    %r15,%rdi
  7ed0ca:	vzeroupper
  7ed0cd:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7ed0d2:	mov    0x20(%rsi),%rdx
  7ed0d6:	mov    (%rdx,%rcx,8),%rcx
  7ed0da:	movzwl (%r12),%edx
  7ed0df:	mov    %rcx,(%rax,%rdx,8)
  7ed0e3:	mov    0x28(%rsp),%rax
  7ed0e8:	lea    0x6(%rax),%rcx
  7ed0ec:	add    $0x8,%rax
  7ed0f0:	mov    %rax,%r12
  7ed0f3:	movzwl (%rcx),%eax
  7ed0f6:	mov    %r12,0x28(%rsp)
  7ed0fb:	mov    %eax,%r13d
  7ed0fe:	jmp    *0x0(%rbp,%r13,8)
  7ed103:	mov    0x30(%rsp),%rax
  7ed108:	movzwl 0x2(%r12),%ecx
  7ed10e:	mov    (%rax,%rcx,8),%rsi
  7ed112:	mov    0x10(%rsi),%rcx
  7ed116:	mov    0x10(%rcx),%rcx
  7ed11a:	cmpl   $0x2c,0x1c8(%rcx)
  7ed121:	jne    7ed041 <MVM_interp_run@@Base+0x31e1>
  7ed127:	testb  $0x1,0xc(%rsi)
  7ed12b:	jne    7ed04d <MVM_interp_run@@Base+0x31ed>
  7ed131:	movzwl 0x4(%r12),%ecx
  7ed137:	mov    (%rax,%rcx,8),%rcx
  7ed13b:	mov    %ecx,%edx
  7ed13d:	mov    0x18(%rsi),%rdi
  7ed141:	movzwl 0xc(%rdi),%ecx
  7ed145:	cmp    %ecx,%edx
  7ed147:	jae    7ed166 <MVM_interp_run@@Base+0x3306>
  7ed149:	mov    %edx,%edx
  7ed14b:	mov    %edx,%ecx
  7ed14d:	mov    (%rdi),%rdx
  7ed150:	testb  $0x82,(%rdx,%rcx,1)
  7ed154:	jne    7ed0d2 <MVM_interp_run@@Base+0x3272>
  7ed15a:	lea    -0x592ba2(%rip),%rsi        # 25a5bf <MVM_running_threads_context@@Base+0x21a597>
  7ed161:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7ed166:	lea    -0x592b6e(%rip),%rsi        # 25a5ff <MVM_running_threads_context@@Base+0x21a5d7>
  7ed16d:	jmp    7ed0c5 <MVM_interp_run@@Base+0x3265>
  7ed172:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ed180:	mov    0x30(%rsp),%rax
  7ed185:	movzwl 0x2(%r12),%ecx
  7ed18b:	mov    (%rax,%rcx,8),%rsi
  7ed18f:	mov    0x10(%rsi),%rcx
  7ed193:	mov    0x10(%rcx),%rcx
  7ed197:	cmpl   $0x2c,0x1c8(%rcx)
  7ed19e:	jne    7ed041 <MVM_interp_run@@Base+0x31e1>
  7ed1a4:	testb  $0x1,0xc(%rsi)
  7ed1a8:	jne    7ed04d <MVM_interp_run@@Base+0x31ed>
  7ed1ae:	movzwl 0x4(%r12),%ecx
  7ed1b4:	mov    (%rax,%rcx,8),%rcx
  7ed1b8:	mov    %ecx,%edx
  7ed1ba:	mov    0x18(%rsi),%rdi
  7ed1be:	movzwl 0xc(%rdi),%ecx
  7ed1c2:	cmp    %ecx,%edx
  7ed1c4:	jae    7ed20c <MVM_interp_run@@Base+0x33ac>
  7ed1c6:	mov    %edx,%edx
  7ed1c8:	mov    %edx,%ecx
  7ed1ca:	mov    (%rdi),%rdx
  7ed1cd:	movzbl (%rdx,%rcx,1),%edx
  7ed1d1:	and    $0x8f,%dl
  7ed1d4:	cmp    $0x4,%dl
  7ed1d7:	jne    7ed218 <MVM_interp_run@@Base+0x33b8>
  7ed1d9:	mov    0x20(%rsi),%rdx
  7ed1dd:	vmovsd (%rdx,%rcx,8),%xmm0
  7ed1e2:	movzwl (%r12),%ecx
  7ed1e7:	vmovsd %xmm0,(%rax,%rcx,8)
  7ed1ec:	mov    0x28(%rsp),%rax
  7ed1f1:	lea    0x6(%rax),%rcx
  7ed1f5:	add    $0x8,%rax
  7ed1f9:	mov    %rax,%r12
  7ed1fc:	movzwl (%rcx),%eax
  7ed1ff:	mov    %r12,0x28(%rsp)
  7ed204:	mov    %eax,%r13d
  7ed207:	jmp    *0x0(%rbp,%r13,8)
  7ed20c:	lea    -0x59863f(%rip),%rsi        # 254bd4 <MVM_running_threads_context@@Base+0x214bac>
  7ed213:	jmp    7ed0c5 <MVM_interp_run@@Base+0x3265>
  7ed218:	lea    -0x598689(%rip),%rsi        # 254b96 <MVM_running_threads_context@@Base+0x214b6e>
  7ed21f:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7ed224:	mov    0x30(%rsp),%rax
  7ed229:	movzwl 0x2(%r12),%ecx
  7ed22f:	mov    (%rax,%rcx,8),%rsi
  7ed233:	mov    0x10(%rsi),%rcx
  7ed237:	mov    0x10(%rcx),%rcx
  7ed23b:	cmpl   $0x2c,0x1c8(%rcx)
  7ed242:	jne    7ed041 <MVM_interp_run@@Base+0x31e1>
  7ed248:	testb  $0x1,0xc(%rsi)
  7ed24c:	jne    7ed04d <MVM_interp_run@@Base+0x31ed>
  7ed252:	movzwl 0x4(%r12),%ecx
  7ed258:	mov    (%rax,%rcx,8),%rcx
  7ed25c:	mov    %ecx,%edx
  7ed25e:	mov    0x18(%rsi),%rdi
  7ed262:	movzwl 0xc(%rdi),%ecx
  7ed266:	cmp    %ecx,%edx
  7ed268:	jae    7ed28d <MVM_interp_run@@Base+0x342d>
  7ed26a:	mov    %edx,%edx
  7ed26c:	mov    %edx,%ecx
  7ed26e:	mov    (%rdi),%rdx
  7ed271:	movzbl (%rdx,%rcx,1),%edx
  7ed275:	and    $0x8f,%dl
  7ed278:	cmp    $0x8,%dl
  7ed27b:	je     7ed0d2 <MVM_interp_run@@Base+0x3272>
  7ed281:	lea    -0x5a1d38(%rip),%rsi        # 24b550 <MVM_running_threads_context@@Base+0x20b528>
  7ed288:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7ed28d:	lea    -0x5a1d06(%rip),%rsi        # 24b58e <MVM_running_threads_context@@Base+0x20b566>
  7ed294:	jmp    7ed0c5 <MVM_interp_run@@Base+0x3265>
  7ed299:	mov    0x30(%rsp),%rax
  7ed29e:	movzwl 0x2(%r12),%ecx
  7ed2a4:	mov    (%rax,%rcx,8),%rcx
  7ed2a8:	mov    0x10(%rcx),%rdx
  7ed2ac:	mov    0x10(%rdx),%rdx
  7ed2b0:	cmpl   $0x2c,0x1c8(%rdx)
  7ed2b7:	jne    7ed041 <MVM_interp_run@@Base+0x31e1>
  7ed2bd:	testb  $0x1,0xc(%rcx)
  7ed2c1:	jne    7ed04d <MVM_interp_run@@Base+0x31ed>
  7ed2c7:	movzwl 0x4(%r12),%edx
  7ed2cd:	mov    (%rax,%rdx,8),%rdx
  7ed2d1:	mov    0x18(%rcx),%rsi
  7ed2d5:	movzwl 0xc(%rsi),%ecx
  7ed2d9:	cmp    %ecx,%edx
  7ed2db:	jae    7ed339 <MVM_interp_run@@Base+0x34d9>
  7ed2dd:	mov    %edx,%edx
  7ed2df:	mov    %edx,%ecx
  7ed2e1:	mov    (%rsi),%rdx
  7ed2e4:	movzbl (%rdx,%rcx,1),%ecx
  7ed2e8:	and    $0xffffff8f,%ecx
  7ed2eb:	xor    %edx,%edx
  7ed2ed:	popcnt %ecx,%edx
  7ed2f1:	cmp    $0x1,%edx
  7ed2f4:	jne    7ed345 <MVM_interp_run@@Base+0x34e5>
  7ed2f6:	tzcnt  %rcx,%rcx
  7ed2fb:	mov    %ecx,%edx
  7ed2fd:	dec    %edx
  7ed2ff:	cmp    $0x6,%edx
  7ed302:	ja     7ed345 <MVM_interp_run@@Base+0x34e5>
  7ed304:	lea    -0x3bc0bb(%rip),%rdx        # 431250 <ltm_prime_tab@@Base+0x587b0>
  7ed30b:	mov    -0x8(%rdx,%rcx,8),%rcx
  7ed310:	movzwl (%r12),%edx
  7ed315:	mov    %rcx,(%rax,%rdx,8)
  7ed319:	mov    0x28(%rsp),%rax
  7ed31e:	lea    0x6(%rax),%rcx
  7ed322:	add    $0x8,%rax
  7ed326:	mov    %rax,%r12
  7ed329:	movzwl (%rcx),%eax
  7ed32c:	mov    %r12,0x28(%rsp)
  7ed331:	mov    %eax,%r13d
  7ed334:	jmp    *0x0(%rbp,%r13,8)
  7ed339:	lea    -0x585f55(%rip),%rsi        # 2673eb <MVM_running_threads_context@@Base+0x2273c3>
  7ed340:	jmp    7ed0c5 <MVM_interp_run@@Base+0x3265>
  7ed345:	xor    %ecx,%ecx
  7ed347:	movzwl (%r12),%edx
  7ed34c:	mov    %rcx,(%rax,%rdx,8)
  7ed350:	mov    0x28(%rsp),%rax
  7ed355:	lea    0x6(%rax),%rcx
  7ed359:	add    $0x8,%rax
  7ed35d:	mov    %rax,%r12
  7ed360:	movzwl (%rcx),%eax
  7ed363:	mov    %r12,0x28(%rsp)
  7ed368:	mov    %eax,%r13d
  7ed36b:	jmp    *0x0(%rbp,%r13,8)
  7ed370:	mov    0x30(%rsp),%rax
  7ed375:	movzwl 0x2(%r12),%ecx
  7ed37b:	mov    (%rax,%rcx,8),%rcx
  7ed37f:	mov    0x10(%rcx),%rdx
  7ed383:	mov    0x10(%rdx),%rdx
  7ed387:	cmpl   $0x2c,0x1c8(%rdx)
  7ed38e:	jne    7ed041 <MVM_interp_run@@Base+0x31e1>
  7ed394:	testb  $0x1,0xc(%rcx)
  7ed398:	jne    7ed04d <MVM_interp_run@@Base+0x31ed>
  7ed39e:	mov    0x18(%rcx),%rbx
  7ed3a2:	movzwl 0x8(%rbx),%ecx
  7ed3a6:	movzwl 0xc(%rbx),%edx
  7ed3aa:	cmp    %dx,%cx
  7ed3ad:	je     7ed345 <MVM_interp_run@@Base+0x34e5>
  7ed3af:	movzwl 0x4(%r12),%esi
  7ed3b5:	mov    (%rax,%rsi,8),%r14
  7ed3b9:	sub    %edx,%ecx
  7ed3bb:	mov    %ecx,%r15d
  7ed3be:	xor    %eax,%eax
  7ed3c0:	mov    %eax,%r12d
  7ed3c3:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ed3d0:	mov    0x10(%rbx),%rax
  7ed3d4:	mov    (%rax,%r12,8),%rsi
  7ed3d8:	mov    0x40(%rsp),%rdi
  7ed3dd:	mov    %r14,%rdx
  7ed3e0:	vzeroupper
  7ed3e3:	call   9cfb30 <MVM_string_equal@plt>
  7ed3e8:	test   %rax,%rax
  7ed3eb:	jne    7ed3f9 <MVM_interp_run@@Base+0x3599>
  7ed3ed:	inc    %r12
  7ed3f0:	cmp    %r12,%r15
  7ed3f3:	jne    7ed3d0 <MVM_interp_run@@Base+0x3570>
  7ed3f5:	xor    %eax,%eax
  7ed3f7:	jmp    7ed3fe <MVM_interp_run@@Base+0x359e>
  7ed3f9:	mov    $0x1,%eax
  7ed3fe:	mov    %rax,%rcx
  7ed401:	mov    0x30(%rsp),%rax
  7ed406:	mov    0x28(%rsp),%r12
  7ed40b:	mov    0x40(%rsp),%r15
  7ed410:	movzwl (%r12),%edx
  7ed415:	mov    %rcx,(%rax,%rdx,8)
  7ed419:	mov    0x28(%rsp),%rax
  7ed41e:	lea    0x6(%rax),%rcx
  7ed422:	add    $0x8,%rax
  7ed426:	mov    %rax,%r12
  7ed429:	movzwl (%rcx),%eax
  7ed42c:	mov    %r12,0x28(%rsp)
  7ed431:	mov    %eax,%r13d
  7ed434:	jmp    *0x0(%rbp,%r13,8)
  7ed439:	mov    0x30(%rsp),%rax
  7ed43e:	movzwl 0x2(%r12),%ecx
  7ed444:	mov    (%rax,%rcx,8),%rcx
  7ed448:	mov    0x10(%rcx),%rdx
  7ed44c:	mov    0x10(%rdx),%rdx
  7ed450:	cmpl   $0x2c,0x1c8(%rdx)
  7ed457:	jne    7ed041 <MVM_interp_run@@Base+0x31e1>
  7ed45d:	testb  $0x1,0xc(%rcx)
  7ed461:	jne    7ed04d <MVM_interp_run@@Base+0x31ed>
  7ed467:	mov    0x18(%rcx),%rcx
  7ed46b:	movzwl 0x8(%rcx),%edx
  7ed46f:	xor    %esi,%esi
  7ed471:	cmp    0xc(%rcx),%dx
  7ed475:	setne  %cl
  7ed478:	mov    %cl,%sil
  7ed47b:	mov    %esi,%ecx
  7ed47d:	movzwl (%r12),%edx
  7ed482:	mov    %rcx,(%rax,%rdx,8)
  7ed486:	mov    0x28(%rsp),%rax
  7ed48b:	lea    0x4(%rax),%rcx
  7ed48f:	add    $0x6,%rax
  7ed493:	mov    %rax,%r12
  7ed496:	movzwl (%rcx),%eax
  7ed499:	mov    %r12,0x28(%rsp)
  7ed49e:	mov    %eax,%r13d
  7ed4a1:	jmp    *0x0(%rbp,%r13,8)
  7ed4a6:	lea    -0x598298(%rip),%rsi        # 255215 <MVM_running_threads_context@@Base+0x2151ed>
  7ed4ad:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7ed4b2:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ed4c0:	mov    0x30(%rsp),%rax
  7ed4c5:	movzwl (%r12),%ecx
  7ed4ca:	movq   $0x0,(%rax,%rcx,8)
  7ed4d2:	mov    0x28(%rsp),%rax
  7ed4d7:	lea    0x2(%rax),%rcx
  7ed4db:	add    $0x4,%rax
  7ed4df:	mov    %rax,%r12
  7ed4e2:	movzwl (%rcx),%eax
  7ed4e5:	mov    %r12,0x28(%rsp)
  7ed4ea:	mov    %eax,%r13d
  7ed4ed:	jmp    *0x0(%rbp,%r13,8)
  7ed4f2:	mov    0x30(%rsp),%rax
  7ed4f7:	movzwl 0x2(%r12),%ecx
  7ed4fd:	xor    %edx,%edx
  7ed4ff:	cmpq   $0x0,(%rax,%rcx,8)
  7ed504:	sete   %cl
  7ed507:	mov    %cl,%dl
  7ed509:	mov    %edx,%ecx
  7ed50b:	movzwl (%r12),%edx
  7ed510:	mov    %rcx,(%rax,%rdx,8)
  7ed514:	mov    0x28(%rsp),%rax
  7ed519:	lea    0x4(%rax),%rcx
  7ed51d:	add    $0x6,%rax
  7ed521:	mov    %rax,%r12
  7ed524:	movzwl (%rcx),%eax
  7ed527:	mov    %r12,0x28(%rsp)
  7ed52c:	mov    %eax,%r13d
  7ed52f:	jmp    *0x0(%rbp,%r13,8)
  7ed534:	mov    0x30(%rsp),%rax
  7ed539:	movzwl 0x2(%r12),%ecx
  7ed53f:	mov    (%rax,%rcx,8),%rsi
  7ed543:	movzwl 0x4(%r12),%ecx
  7ed549:	mov    (%rax,%rcx,8),%rdx
  7ed54d:	mov    %r15,%rdi
  7ed550:	vzeroupper
  7ed553:	call   9cfb30 <MVM_string_equal@plt>
  7ed558:	xor    $0x1,%rax
  7ed55c:	jmp    7f0262 <MVM_interp_run@@Base+0x6402>
  7ed561:	mov    0x30(%rsp),%rax
  7ed566:	movzwl 0x2(%r12),%ecx
  7ed56c:	mov    (%rax,%rcx,8),%rsi
  7ed570:	movzwl 0x4(%r12),%ecx
  7ed576:	mov    (%rax,%rcx,8),%rdx
  7ed57a:	mov    %r15,%rdi
  7ed57d:	vzeroupper
  7ed580:	call   9d01a0 <MVM_string_compare@plt>
  7ed585:	xor    %ecx,%ecx
  7ed587:	cmp    $0x1,%rax
  7ed58b:	sete   %al
  7ed58e:	mov    %al,%cl
  7ed590:	mov    %ecx,%eax
  7ed592:	jmp    7f0262 <MVM_interp_run@@Base+0x6402>
  7ed597:	mov    0x30(%rsp),%rax
  7ed59c:	movzwl 0x2(%r12),%ecx
  7ed5a2:	mov    (%rax,%rcx,8),%rsi
  7ed5a6:	movzwl 0x4(%r12),%ecx
  7ed5ac:	mov    (%rax,%rcx,8),%rdx
  7ed5b0:	mov    %r15,%rdi
  7ed5b3:	vzeroupper
  7ed5b6:	call   9d01a0 <MVM_string_compare@plt>
  7ed5bb:	not    %rax
  7ed5be:	shr    $0x3f,%rax
  7ed5c2:	jmp    7f0262 <MVM_interp_run@@Base+0x6402>
  7ed5c7:	mov    0x30(%rsp),%rax
  7ed5cc:	movzwl 0x2(%r12),%ecx
  7ed5d2:	mov    (%rax,%rcx,8),%rsi
  7ed5d6:	movzwl 0x4(%r12),%ecx
  7ed5dc:	mov    (%rax,%rcx,8),%rdx
  7ed5e0:	mov    %r15,%rdi
  7ed5e3:	vzeroupper
  7ed5e6:	call   9d01a0 <MVM_string_compare@plt>
  7ed5eb:	xor    %ecx,%ecx
  7ed5ed:	cmp    $0xffffffffffffffff,%rax
  7ed5f1:	jmp    7ed58b <MVM_interp_run@@Base+0x372b>
  7ed5f3:	mov    0x30(%rsp),%rax
  7ed5f8:	movzwl 0x2(%r12),%ecx
  7ed5fe:	mov    (%rax,%rcx,8),%rsi
  7ed602:	movzwl 0x4(%r12),%ecx
  7ed608:	mov    (%rax,%rcx,8),%rdx
  7ed60c:	mov    %r15,%rdi
  7ed60f:	vzeroupper
  7ed612:	call   9d01a0 <MVM_string_compare@plt>
  7ed617:	xor    %ecx,%ecx
  7ed619:	test   %rax,%rax
  7ed61c:	setle  %al
  7ed61f:	jmp    7ed58e <MVM_interp_run@@Base+0x372e>
  7ed624:	mov    0x30(%rsp),%rax
  7ed629:	movzwl 0x2(%r12),%ecx
  7ed62f:	mov    (%rax,%rcx,8),%rsi
  7ed633:	movzwl 0x4(%r12),%ecx
  7ed639:	mov    (%rax,%rcx,8),%rdx
  7ed63d:	mov    %r15,%rdi
  7ed640:	vzeroupper
  7ed643:	call   9d01a0 <MVM_string_compare@plt>
  7ed648:	jmp    7f0262 <MVM_interp_run@@Base+0x6402>
  7ed64d:	mov    0x30(%rsp),%rax
  7ed652:	movzwl 0x2(%r12),%ecx
  7ed658:	mov    (%rax,%rcx,8),%rsi
  7ed65c:	movzwl 0x4(%r12),%ecx
  7ed662:	mov    (%rax,%rcx,8),%rdx
  7ed666:	movzwl 0x6(%r12),%ecx
  7ed66c:	mov    (%rax,%rcx,8),%rcx
  7ed670:	mov    %r15,%rdi
  7ed673:	vzeroupper
  7ed676:	call   9d01b0 <MVM_string_equal_at@plt>
  7ed67b:	jmp    7f0121 <MVM_interp_run@@Base+0x62c1>
  7ed680:	mov    0x30(%rsp),%rax
  7ed685:	movzwl 0x2(%r12),%ecx
  7ed68b:	mov    (%rax,%rcx,8),%rsi
  7ed68f:	movzwl 0x4(%r12),%ecx
  7ed695:	mov    (%rax,%rcx,8),%rdx
  7ed699:	movzwl 0x6(%r12),%ecx
  7ed69f:	mov    (%rax,%rcx,8),%rcx
  7ed6a3:	mov    %r15,%rdi
  7ed6a6:	xor    %r8d,%r8d
  7ed6a9:	mov    $0x1,%r9d
  7ed6af:	vzeroupper
  7ed6b2:	call   921050 <MVM_string_equal_at_ignore_case@@Base+0x10>
  7ed6b7:	jmp    7f0121 <MVM_interp_run@@Base+0x62c1>
  7ed6bc:	nopl   0x0(%rax)
  7ed6c0:	mov    0x30(%rsp),%rax
  7ed6c5:	movzwl 0x2(%r12),%ecx
  7ed6cb:	mov    (%rax,%rcx,8),%rsi
  7ed6cf:	movzwl 0x4(%r12),%ecx
  7ed6d5:	mov    (%rax,%rcx,8),%rdx
  7ed6d9:	movzwl 0x6(%r12),%ecx
  7ed6df:	mov    (%rax,%rcx,8),%rcx
  7ed6e3:	movzwl 0x8(%r12),%edi
  7ed6e9:	mov    (%rax,%rdi,8),%r8
  7ed6ed:	movzwl 0xa(%r12),%edi
  7ed6f3:	mov    (%rax,%rdi,8),%r9
  7ed6f7:	mov    %r15,%rdi
  7ed6fa:	vzeroupper
  7ed6fd:	call   9d01c0 <MVM_string_have_at@plt>
  7ed702:	mov    0x30(%rsp),%rcx
  7ed707:	mov    0x28(%rsp),%rdx
  7ed70c:	movzwl (%rdx),%edx
  7ed70f:	mov    %rax,(%rcx,%rdx,8)
  7ed713:	mov    0x28(%rsp),%rax
  7ed718:	lea    0xc(%rax),%rcx
  7ed71c:	add    $0xe,%rax
  7ed720:	mov    %rax,%r12
  7ed723:	movzwl (%rcx),%eax
  7ed726:	mov    %r12,0x28(%rsp)
  7ed72b:	mov    %eax,%r13d
  7ed72e:	jmp    *0x0(%rbp,%r13,8)
  7ed733:	mov    0x30(%rsp),%rax
  7ed738:	movzwl 0x2(%r12),%ecx
  7ed73e:	mov    (%rax,%rcx,8),%rsi
  7ed742:	movzwl 0x4(%r12),%ecx
  7ed748:	mov    (%rax,%rcx,8),%rdx
  7ed74c:	mov    %r15,%rdi
  7ed74f:	vzeroupper
  7ed752:	call   9d01d0 <MVM_string_concatenate@plt>
  7ed757:	jmp    7f0262 <MVM_interp_run@@Base+0x6402>
  7ed75c:	mov    0x30(%rsp),%rax
  7ed761:	movzwl 0x2(%r12),%ecx
  7ed767:	mov    (%rax,%rcx,8),%rsi
  7ed76b:	movzwl 0x4(%r12),%ecx
  7ed771:	mov    (%rax,%rcx,8),%rdx
  7ed775:	mov    %r15,%rdi
  7ed778:	vzeroupper
  7ed77b:	call   9d01e0 <MVM_string_repeat@plt>
  7ed780:	jmp    7f0262 <MVM_interp_run@@Base+0x6402>
  7ed785:	mov    0x30(%rsp),%rax
  7ed78a:	movzwl 0x2(%r12),%ecx
  7ed790:	mov    (%rax,%rcx,8),%rsi
  7ed794:	movzwl 0x4(%r12),%ecx
  7ed79a:	mov    (%rax,%rcx,8),%rdx
  7ed79e:	movzwl 0x6(%r12),%ecx
  7ed7a4:	mov    (%rax,%rcx,8),%rcx
  7ed7a8:	mov    %r15,%rdi
  7ed7ab:	vzeroupper
  7ed7ae:	call   9d01f0 <MVM_string_substring@plt>
  7ed7b3:	jmp    7f0121 <MVM_interp_run@@Base+0x62c1>
  7ed7b8:	mov    0x30(%rsp),%rax
  7ed7bd:	movzwl 0x2(%r12),%ecx
  7ed7c3:	mov    (%rax,%rcx,8),%rsi
  7ed7c7:	movzwl 0x4(%r12),%ecx
  7ed7cd:	mov    (%rax,%rcx,8),%rdx
  7ed7d1:	movzwl 0x6(%r12),%ecx
  7ed7d7:	mov    (%rax,%rcx,8),%rcx
  7ed7db:	mov    %r15,%rdi
  7ed7de:	vzeroupper
  7ed7e1:	call   9d0200 <MVM_string_index@plt>
  7ed7e6:	jmp    7f0121 <MVM_interp_run@@Base+0x62c1>
  7ed7eb:	nopl   0x0(%rax,%rax,1)
  7ed7f0:	mov    0x30(%rsp),%rbx
  7ed7f5:	movzwl 0x2(%r12),%eax
  7ed7fb:	mov    (%rbx,%rax,8),%rax
  7ed7ff:	test   %rax,%rax
  7ed802:	je     7eded0 <MVM_interp_run@@Base+0x4070>
  7ed808:	testb  $0x1,0xc(%rax)
  7ed80c:	jne    7edeea <MVM_interp_run@@Base+0x408a>
  7ed812:	mov    0x24(%rax),%ecx
  7ed815:	xor    %edx,%edx
  7ed817:	test   %ecx,%ecx
  7ed819:	je     7ed860 <MVM_interp_run@@Base+0x3a00>
  7ed81b:	cmpw   $0x3,0x20(%rax)
  7ed820:	jne    7ed890 <MVM_interp_run@@Base+0x3a30>
  7ed822:	mov    0x18(%rax),%r11
  7ed826:	mov    (%r11),%rdx
  7ed829:	lea    0x18(%rdx),%rcx
  7ed82d:	add    $0x20,%rdx
  7ed831:	movzwl 0x22(%rax),%eax
  7ed835:	dec    %eax
  7ed837:	mov    %eax,%edi
  7ed839:	mov    0x8(%r11),%r9d
  7ed83d:	mov    0x10(%r11),%r10d
  7ed841:	mov    0xc(%r11),%eax
  7ed845:	add    $0x18,%r11
  7ed849:	mov    %rdx,%r8
  7ed84c:	mov    %r10d,%esi
  7ed84f:	mov    %r11,%rdx
  7ed852:	jmp    7ed8ad <MVM_interp_run@@Base+0x3a4d>
  7ed854:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ed860:	mov    %edx,%eax
  7ed862:	movzwl (%r12),%ecx
  7ed867:	mov    %rax,(%rbx,%rcx,8)
  7ed86b:	mov    0x28(%rsp),%rax
  7ed870:	lea    0x4(%rax),%rcx
  7ed874:	add    $0x6,%rax
  7ed878:	mov    %rax,%r12
  7ed87b:	movzwl (%rcx),%eax
  7ed87e:	mov    %r12,0x28(%rsp)
  7ed883:	mov    %eax,%r13d
  7ed886:	jmp    *0x0(%rbp,%r13,8)
  7ed88b:	nopl   0x0(%rax,%rax,1)
  7ed890:	lea    0x18(%rax),%rsi
  7ed894:	mov    %rax,%r8
  7ed897:	add    $0x20,%r8
  7ed89b:	mov    %edx,%r10d
  7ed89e:	mov    %edx,%edi
  7ed8a0:	mov    %ecx,%eax
  7ed8a2:	mov    %rsi,%rcx
  7ed8a5:	mov    %edx,%r9d
  7ed8a8:	mov    %edx,%esi
  7ed8aa:	mov    %r10,%rdx
  7ed8ad:	mov    (%rcx),%r10
  7ed8b0:	mov    %r10,0xa0(%rsp)
  7ed8b8:	xor    %ecx,%ecx
  7ed8ba:	cmp    %eax,%r9d
  7ed8bd:	jb     7ed900 <MVM_interp_run@@Base+0x3aa0>
  7ed8bf:	test   %esi,%esi
  7ed8c1:	jne    7ed900 <MVM_interp_run@@Base+0x3aa0>
  7ed8c3:	test   %di,%di
  7ed8c6:	jne    7ed900 <MVM_interp_run@@Base+0x3aa0>
  7ed8c8:	mov    %ecx,%eax
  7ed8ca:	movzwl (%r12),%ecx
  7ed8cf:	mov    %rax,(%rbx,%rcx,8)
  7ed8d3:	mov    0x28(%rsp),%rax
  7ed8d8:	lea    0x4(%rax),%rcx
  7ed8dc:	add    $0x6,%rax
  7ed8e0:	mov    %rax,%r12
  7ed8e3:	movzwl (%rcx),%eax
  7ed8e6:	mov    %r12,0x28(%rsp)
  7ed8eb:	mov    %eax,%r13d
  7ed8ee:	jmp    *0x0(%rbp,%r13,8)
  7ed8f3:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ed900:	mov    %r12,0x3a0(%rsp)
  7ed908:	mov    %rbx,0x3a8(%rsp)
  7ed910:	movzwl (%r8),%r8d
  7ed914:	mov    %r10,0x268(%rsp)
  7ed91c:	mov    %r10,0x260(%rsp)
  7ed924:	mov    %r10,0x270(%rsp)
  7ed92c:	mov    %ecx,0x6c(%rsp)
  7ed930:	mov    %r8d,%ecx
  7ed933:	mov    %r8w,0x50(%rsp)
  7ed939:	mov    %r9d,0x68(%rsp)
  7ed93e:	mov    %eax,0x64(%rsp)
  7ed942:	mov    %r9d,%ebx
  7ed945:	mov    %esi,%r13d
  7ed948:	mov    %edi,%r11d
  7ed94b:	mov    %rdx,%r8
  7ed94e:	xchg   %ax,%ax
  7ed950:	mov    %eax,0x2ac(%rsp)
  7ed957:	mov    %r8,%r10
  7ed95a:	mov    %r13d,%r15d
  7ed95d:	mov    0x64(%rsp),%r8d
  7ed962:	mov    0x68(%rsp),%eax
  7ed966:	mov    %eax,0x2b0(%rsp)
  7ed96d:	mov    %r11d,%r13d
  7ed970:	movzwl 0x50(%rsp),%r14d
  7ed976:	mov    0x6c(%rsp),%eax
  7ed97a:	mov    %eax,0x2b4(%rsp)
  7ed981:	mov    0x260(%rsp),%r11
  7ed989:	mov    0x268(%rsp),%rax
  7ed991:	mov    0x270(%rsp),%r12
  7ed999:	mov    %rax,0x2c8(%rsp)
  7ed9a1:	mov    %r11,%rax
  7ed9a4:	mov    %rdx,0x2c0(%rsp)
  7ed9ac:	mov    %di,0x62(%rsp)
  7ed9b1:	mov    %r9d,%r11d
  7ed9b4:	mov    0x2ac(%rsp),%ebp
  7ed9bb:	mov    %ecx,%edi
  7ed9bd:	mov    %esi,%r9d
  7ed9c0:	mov    %r10,%rcx
  7ed9c3:	mov    %r15d,%edx
  7ed9c6:	mov    0x2b0(%rsp),%r10d
  7ed9ce:	mov    %r13w,0x52(%rsp)
  7ed9d4:	mov    %edx,%esi
  7ed9d6:	mov    %rcx,0x278(%rsp)
  7ed9de:	mov    %di,0x54(%rsp)
  7ed9e3:	mov    %ebp,%edi
  7ed9e5:	mov    %r11d,%r15d
  7ed9e8:	movzwl 0x62(%rsp),%ebp
  7ed9ed:	mov    0x2c0(%rsp),%r11
  7ed9f5:	mov    0x2c8(%rsp),%rcx
  7ed9fd:	mov    %r12,0x280(%rsp)
  7eda05:	mov    %r9d,%edx
  7eda08:	mov    %edi,%r9d
  7eda0b:	mov    %esi,%edi
  7eda0d:	mov    %r10d,%esi
  7eda10:	mov    %r8d,%r10d
  7eda13:	mov    0x40(%rsp),%r8
  7eda18:	mov    %r9d,0x80(%rsp)
  7eda20:	mov    %edi,0x98(%rsp)
  7eda27:	mov    %edx,%r12d
  7eda2a:	nopw   0x0(%rax,%rax,1)
  7eda30:	cmp    %r10d,%esi
  7eda33:	jae    7eda55 <MVM_interp_run@@Base+0x3bf5>
  7eda35:	cmp    $0x5,%r14w
  7eda3a:	ja     7eda30 <MVM_interp_run@@Base+0x3bd0>
  7eda3c:	movzwl %r14w,%edx
  7eda40:	lea    -0x40c23f(%rip),%rdi        # 3e1808 <ltm_prime_tab@@Base+0x8d68>
  7eda47:	movslq (%rdi,%rdx,4),%rdx
  7eda4b:	add    %rdi,%rdx
  7eda4e:	movzwl 0x54(%rsp),%edi
  7eda53:	jmp    *%rdx
  7eda55:	mov    0x98(%rsp),%r13d
  7eda5d:	test   %r13d,%r13d
  7eda60:	je     7eda6d <MVM_interp_run@@Base+0x3c0d>
  7eda62:	mov    %r13d,%edx
  7eda65:	dec    %edx
  7eda67:	mov    %edx,%edi
  7eda69:	mov    %ebx,%esi
  7eda6b:	jmp    7eda20 <MVM_interp_run@@Base+0x3bc0>
  7eda6d:	movzwl 0x52(%rsp),%edx
  7eda72:	test   %dx,%dx
  7eda75:	je     7edefd <MVM_interp_run@@Base+0x409d>
  7eda7b:	mov    0x278(%rsp),%rsi
  7eda83:	mov    (%rsi),%rax
  7eda86:	mov    0x18(%rax),%rax
  7eda8a:	mov    %rax,0xa0(%rsp)
  7eda92:	mov    (%rsi),%rcx
  7eda95:	movzwl 0x20(%rcx),%edi
  7eda99:	mov    0x8(%rsi),%r11d
  7eda9d:	mov    0xc(%rsi),%ebp
  7edaa0:	mov    0x10(%rsi),%r9d
  7edaa4:	mov    %edx,%ecx
  7edaa6:	dec    %ecx
  7edaa8:	mov    %ecx,%edx
  7edaaa:	add    $0x18,%rsi
  7edaae:	mov    %rax,0x2c8(%rsp)
  7edab6:	mov    %rax,%r12
  7edab9:	mov    %rsi,%rcx
  7edabc:	mov    %rsi,0x2c0(%rsp)
  7edac4:	mov    %edx,%r13d
  7edac7:	mov    %dx,0x62(%rsp)
  7edacc:	mov    %r11d,%ebx
  7edacf:	mov    %r11d,%r10d
  7edad2:	mov    %ebp,%r8d
  7edad5:	mov    %edi,%r14d
  7edad8:	mov    %r9d,%edx
  7edadb:	jmp    7ed9ce <MVM_interp_run@@Base+0x3b6e>
  7edae0:	mov    %r12d,0xb8(%rsp)
  7edae8:	mov    %di,0xa8(%rsp)
  7edaf0:	mov    %r9d,0xb0(%rsp)
  7edaf8:	mov    %r15d,0xb4(%rsp)
  7edb00:	mov    %bp,0xaa(%rsp)
  7edb08:	mov    %r11,0xc0(%rsp)
  7edb10:	mov    %esi,%edx
  7edb12:	inc    %edx
  7edb14:	mov    %edx,0xac(%rsp)
  7edb1b:	mov    %esi,%esi
  7edb1d:	mov    0xa0(%rsp,%rsi,4),%edi
  7edb24:	jmp    7edbb1 <MVM_interp_run@@Base+0x3d51>
  7edb29:	mov    %r12d,0xb8(%rsp)
  7edb31:	mov    %di,0xa8(%rsp)
  7edb39:	mov    %r9d,0xb0(%rsp)
  7edb41:	mov    %r15d,0xb4(%rsp)
  7edb49:	mov    %bp,0xaa(%rsp)
  7edb51:	mov    %r11,0xc0(%rsp)
  7edb59:	mov    %esi,%edx
  7edb5b:	inc    %edx
  7edb5d:	mov    %edx,0xac(%rsp)
  7edb64:	mov    %esi,%esi
  7edb66:	movsbl 0xa0(%rsp,%rsi,1),%edi
  7edb6e:	jmp    7edbb1 <MVM_interp_run@@Base+0x3d51>
  7edb70:	mov    %r12d,0xb8(%rsp)
  7edb78:	mov    %di,0xa8(%rsp)
  7edb80:	mov    %r9d,0xb0(%rsp)
  7edb88:	mov    %r15d,0xb4(%rsp)
  7edb90:	mov    %bp,0xaa(%rsp)
  7edb98:	mov    %r11,0xc0(%rsp)
  7edba0:	mov    %esi,%edx
  7edba2:	inc    %edx
  7edba4:	mov    %edx,0xac(%rsp)
  7edbab:	mov    %esi,%esi
  7edbad:	movsbl (%rax,%rsi,1),%edi
  7edbb1:	mov    %rcx,%r13
  7edbb4:	jmp    7edc56 <MVM_interp_run@@Base+0x3df6>
  7edbb9:	mov    %r12d,0xb8(%rsp)
  7edbc1:	mov    %di,0xa8(%rsp)
  7edbc9:	mov    %r9d,0xb0(%rsp)
  7edbd1:	mov    %r15d,0xb4(%rsp)
  7edbd9:	mov    %bp,0xaa(%rsp)
  7edbe1:	mov    %r11,0xc0(%rsp)
  7edbe9:	mov    %esi,%eax
  7edbeb:	lea    0x1(%rax),%ecx
  7edbee:	mov    %ecx,0xac(%rsp)
  7edbf5:	mov    %esi,%esi
  7edbf7:	mov    %esi,%eax
  7edbf9:	mov    0x280(%rsp),%rdx
  7edc01:	mov    (%rdx,%rax,4),%edi
  7edc04:	mov    %rdx,%r13
  7edc07:	mov    %rdx,%rax
  7edc0a:	jmp    7edc58 <MVM_interp_run@@Base+0x3df8>
  7edc0c:	mov    %r12d,0xb8(%rsp)
  7edc14:	mov    %di,0xa8(%rsp)
  7edc1c:	mov    %r9d,0xb0(%rsp)
  7edc24:	mov    %r15d,0xb4(%rsp)
  7edc2c:	mov    %bp,0xaa(%rsp)
  7edc34:	mov    %r11,0xc0(%rsp)
  7edc3c:	mov    %esi,%eax
  7edc3e:	lea    0x1(%rax),%edx
  7edc41:	mov    %edx,0xac(%rsp)
  7edc48:	mov    %esi,%esi
  7edc4a:	mov    %esi,%eax
  7edc4c:	movsbl (%rcx,%rax,1),%edi
  7edc50:	mov    %rcx,%r13
  7edc53:	mov    %rcx,%rax
  7edc56:	mov    %edx,%ecx
  7edc58:	mov    %r12d,0x7c(%rsp)
  7edc5d:	mov    %r15d,0x84(%rsp)
  7edc65:	mov    %bp,0x56(%rsp)
  7edc6a:	mov    %r11,0x290(%rsp)
  7edc72:	mov    0x278(%rsp),%r9
  7edc7a:	mov    %ecx,%r15d
  7edc7d:	mov    %rax,%r11
  7edc80:	mov    $0x1,%eax
  7edc85:	test   %edi,%edi
  7edc87:	mov    0x280(%rsp),%rsi
  7edc8f:	jns    7edcba <MVM_interp_run@@Base+0x3e5a>
  7edc91:	mov    0x10(%r8),%rax
  7edc95:	mov    0x5b0(%rax),%rax
  7edc9c:	mov    %edi,%edx
  7edc9e:	not    %edx
  7edca0:	mov    0x38(%rax),%ecx
  7edca3:	cmp    %edx,%ecx
  7edca5:	jbe    7edeb8 <MVM_interp_run@@Base+0x4058>
  7edcab:	mov    (%rax),%rax
  7edcae:	mov    %edx,%edx
  7edcb0:	mov    %edx,%ecx
  7edcb2:	lea    (%rcx,%rcx,8),%rcx
  7edcb6:	mov    0x4(%rax,%rcx,8),%eax
  7edcba:	mov    0x2b4(%rsp),%ebp
  7edcc1:	add    %eax,%ebp
  7edcc3:	mov    %rsi,0x270(%rsp)
  7edccb:	mov    %r13,0x268(%rsp)
  7edcd3:	mov    %r11,0x260(%rsp)
  7edcdb:	mov    %ebp,0x6c(%rsp)
  7edcdf:	mov    %r14w,0x50(%rsp)
  7edce5:	mov    %r11,0x380(%rsp)
  7edced:	movzwl 0x52(%rsp),%r11d
  7edcf3:	mov    %r15d,0x68(%rsp)
  7edcf8:	mov    %r10d,0x64(%rsp)
  7edcfd:	mov    %ebx,0x9c(%rsp)
  7edd04:	mov    0x98(%rsp),%r12d
  7edd0c:	mov    %r13,0x2b8(%rsp)
  7edd14:	mov    %r12d,%r13d
  7edd17:	mov    %r9,%r8
  7edd1a:	mov    0x7c(%rsp),%esi
  7edd1e:	movzwl 0x54(%rsp),%ecx
  7edd23:	mov    0x80(%rsp),%eax
  7edd2a:	mov    0x84(%rsp),%r9d
  7edd32:	movzwl 0x56(%rsp),%edi
  7edd37:	mov    0x290(%rsp),%rdx
  7edd3f:	mov    %r15d,0x94(%rsp)
  7edd47:	cmp    %r10d,%r15d
  7edd4a:	mov    %r10d,%r15d
  7edd4d:	mov    0x380(%rsp),%r10
  7edd55:	jb     7ed950 <MVM_interp_run@@Base+0x3af0>
  7edd5b:	mov    0x280(%rsp),%rax
  7edd63:	mov    %rax,0x270(%rsp)
  7edd6b:	mov    0x2b8(%rsp),%rax
  7edd73:	mov    %rax,0x268(%rsp)
  7edd7b:	mov    %r10,0x260(%rsp)
  7edd83:	mov    %ebp,0x6c(%rsp)
  7edd87:	mov    %r14w,0x50(%rsp)
  7edd8d:	movzwl 0x52(%rsp),%r11d
  7edd93:	mov    0x94(%rsp),%eax
  7edd9a:	mov    %eax,0x68(%rsp)
  7edd9e:	mov    %r15d,0x64(%rsp)
  7edda3:	mov    0x9c(%rsp),%ebx
  7eddaa:	mov    %r12d,%r13d
  7eddad:	mov    0x278(%rsp),%r8
  7eddb5:	mov    0x7c(%rsp),%esi
  7eddb9:	movzwl 0x54(%rsp),%ecx
  7eddbe:	mov    0x80(%rsp),%eax
  7eddc5:	mov    0x84(%rsp),%r9d
  7eddcd:	movzwl 0x56(%rsp),%edi
  7eddd2:	mov    0x290(%rsp),%rdx
  7eddda:	test   %r12d,%r12d
  7edddd:	jne    7ed950 <MVM_interp_run@@Base+0x3af0>
  7edde3:	mov    0x280(%rsp),%rax
  7eddeb:	mov    %rax,0x270(%rsp)
  7eddf3:	mov    0x2b8(%rsp),%rax
  7eddfb:	mov    %rax,0x268(%rsp)
  7ede03:	mov    %r10,0x260(%rsp)
  7ede0b:	mov    %r14w,0x50(%rsp)
  7ede11:	mov    0x94(%rsp),%eax
  7ede18:	mov    %eax,0x68(%rsp)
  7ede1c:	mov    %r15d,0x64(%rsp)
  7ede21:	mov    0x9c(%rsp),%ebx
  7ede28:	mov    %r12d,%r13d
  7ede2b:	mov    0x278(%rsp),%r8
  7ede33:	mov    0x7c(%rsp),%esi
  7ede37:	movzwl 0x54(%rsp),%ecx
  7ede3c:	mov    0x80(%rsp),%eax
  7ede43:	mov    0x84(%rsp),%r9d
  7ede4b:	movzwl 0x56(%rsp),%edi
  7ede50:	mov    0x290(%rsp),%rdx
  7ede58:	mov    %ebp,0x6c(%rsp)
  7ede5c:	movzwl 0x52(%rsp),%r14d
  7ede62:	mov    %r14d,%r11d
  7ede65:	test   %r14w,%r14w
  7ede69:	jne    7ed950 <MVM_interp_run@@Base+0x3af0>
  7ede6f:	mov    %ebp,%ebp
  7ede71:	mov    %ebp,%eax
  7ede73:	mov    0x40(%rsp),%r15
  7ede78:	lea    0x1e6d91(%rip),%rbp        # 9d4c10 <MVM_zig_repr_ops@@Base+0xc48>
  7ede7f:	mov    0x3a8(%rsp),%rbx
  7ede87:	mov    0x3a0(%rsp),%r12
  7ede8f:	movzwl (%r12),%ecx
  7ede94:	mov    %rax,(%rbx,%rcx,8)
  7ede98:	mov    0x28(%rsp),%rax
  7ede9d:	lea    0x4(%rax),%rcx
  7edea1:	add    $0x6,%rax
  7edea5:	mov    %rax,%r12
  7edea8:	movzwl (%rcx),%eax
  7edeab:	mov    %r12,0x28(%rsp)
  7edeb0:	mov    %eax,%r13d
  7edeb3:	jmp    *0x0(%rbp,%r13,8)
  7edeb8:	mov    %edi,%edx
  7edeba:	neg    %edx
  7edebc:	lea    -0x429254(%rip),%rsi        # 3c4c6f <MVM_running_threads_context@@Base+0x384c47>
  7edec3:	xor    %eax,%eax
  7edec5:	mov    %r8,%rdi
  7edec8:	vzeroupper
  7edecb:	call   9cd6b0 <MVM_oops@plt>
  7eded0:	lea    -0x5a25c9(%rip),%rsi        # 24b90e <MVM_running_threads_context@@Base+0x20b8e6>
  7eded7:	lea    -0x5a2ff1(%rip),%rdx        # 24aeed <MVM_running_threads_context@@Base+0x20aec5>
  7edede:	lea    -0x597cd9(%rip),%rcx        # 25620c <MVM_running_threads_context@@Base+0x2161e4>
  7edee5:	jmp    7ea3ac <MVM_interp_run@@Base+0x54c>
  7edeea:	lea    -0x5a25e3(%rip),%rsi        # 24b90e <MVM_running_threads_context@@Base+0x20b8e6>
  7edef1:	lea    -0x5a300b(%rip),%rdx        # 24aeed <MVM_running_threads_context@@Base+0x20aec5>
  7edef8:	jmp    7ea3a5 <MVM_interp_run@@Base+0x545>
  7edefd:	lea    -0x5a0634(%rip),%rsi        # 24d8d0 <MVM_running_threads_context@@Base+0x20d8a8>
  7edf04:	xor    %eax,%eax
  7edf06:	mov    0x40(%rsp),%rdi
  7edf0b:	vzeroupper
  7edf0e:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7edf13:	mov    0x30(%rsp),%rax
  7edf18:	movzwl 0x2(%r12),%ecx
  7edf1e:	mov    (%rax,%rcx,8),%rsi
  7edf22:	test   %rsi,%rsi
  7edf25:	je     7edf71 <MVM_interp_run@@Base+0x4111>
  7edf27:	testb  $0x1,0xc(%rsi)
  7edf2b:	jne    7edf8b <MVM_interp_run@@Base+0x412b>
  7edf2d:	movzwl 0x4(%r12),%ecx
  7edf33:	mov    (%rax,%rcx,8),%rcx
  7edf37:	mov    0x24(%rsi),%edx
  7edf3a:	test   %rcx,%rcx
  7edf3d:	js     7edf5b <MVM_interp_run@@Base+0x40fb>
  7edf3f:	mov    %edx,%eax
  7edf41:	cmp    %rax,%rcx
  7edf44:	jae    7edf5b <MVM_interp_run@@Base+0x40fb>
  7edf46:	mov    %r15,%rdi
  7edf49:	mov    %rcx,%rdx
  7edf4c:	vzeroupper
  7edf4f:	call   91c1f0 <MVM_string_substrings_equal_nocheck@@Base+0xb80>
  7edf54:	cltq
  7edf56:	jmp    7f0262 <MVM_interp_run@@Base+0x6402>
  7edf5b:	dec    %edx
  7edf5d:	lea    -0x58ad35(%rip),%rsi        # 26322f <MVM_running_threads_context@@Base+0x223207>
  7edf64:	xor    %eax,%eax
  7edf66:	mov    %r15,%rdi
  7edf69:	vzeroupper
  7edf6c:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7edf71:	lea    -0x5a266a(%rip),%rsi        # 24b90e <MVM_running_threads_context@@Base+0x20b8e6>
  7edf78:	lea    -0x5a75e8(%rip),%rdx        # 246997 <MVM_running_threads_context@@Base+0x20696f>
  7edf7f:	lea    -0x597d7a(%rip),%rcx        # 25620c <MVM_running_threads_context@@Base+0x2161e4>
  7edf86:	jmp    7ea3ac <MVM_interp_run@@Base+0x54c>
  7edf8b:	lea    -0x5a2684(%rip),%rsi        # 24b90e <MVM_running_threads_context@@Base+0x20b8e6>
  7edf92:	lea    -0x5a7602(%rip),%rdx        # 246997 <MVM_running_threads_context@@Base+0x20696f>
  7edf99:	jmp    7ea3a5 <MVM_interp_run@@Base+0x545>
  7edf9e:	mov    0x30(%rsp),%rax
  7edfa3:	movzwl 0x2(%r12),%ecx
  7edfa9:	mov    (%rax,%rcx,8),%rsi
  7edfad:	movzwl 0x4(%r12),%ecx
  7edfb3:	mov    (%rax,%rcx,8),%edx
  7edfb6:	mov    %r15,%rdi
  7edfb9:	vzeroupper
  7edfbc:	call   9d0210 <MVM_string_index_of_grapheme@plt>
  7edfc1:	jmp    7f0262 <MVM_interp_run@@Base+0x6402>
  7edfc6:	mov    0x30(%rsp),%rax
  7edfcb:	movzwl 0x2(%r12),%ecx
  7edfd1:	mov    (%rax,%rcx,8),%rsi
  7edfd5:	lea    -0x58787a(%rip),%rcx        # 266762 <MVM_running_threads_context@@Base+0x22673a>
  7edfdc:	mov    %r15,%rdi
  7edfdf:	xor    %edx,%edx
  7edfe1:	vzeroupper
  7edfe4:	call   921210 <MVM_string_equal_at_ignore_case@@Base+0x1d0>
  7edfe9:	jmp    7ef194 <MVM_interp_run@@Base+0x5334>
  7edfee:	mov    0x30(%rsp),%rax
  7edff3:	movzwl 0x2(%r12),%ecx
  7edff9:	mov    (%rax,%rcx,8),%rsi
  7edffd:	lea    -0x5874c4(%rip),%rcx        # 266b40 <MVM_running_threads_context@@Base+0x226b18>
  7ee004:	mov    %r15,%rdi
  7ee007:	mov    $0x1,%edx
  7ee00c:	vzeroupper
  7ee00f:	call   921210 <MVM_string_equal_at_ignore_case@@Base+0x1d0>
  7ee014:	jmp    7ef194 <MVM_interp_run@@Base+0x5334>
  7ee019:	mov    0x30(%rsp),%rax
  7ee01e:	movzwl 0x2(%r12),%ecx
  7ee024:	mov    (%rax,%rcx,8),%rsi
  7ee028:	lea    -0x58787f(%rip),%rcx        # 2667b0 <MVM_running_threads_context@@Base+0x226788>
  7ee02f:	mov    %r15,%rdi
  7ee032:	mov    $0x2,%edx
  7ee037:	vzeroupper
  7ee03a:	call   921210 <MVM_string_equal_at_ignore_case@@Base+0x1d0>
  7ee03f:	jmp    7ef194 <MVM_interp_run@@Base+0x5334>
  7ee044:	mov    0x30(%rsp),%rax
  7ee049:	movzwl 0x2(%r12),%ecx
  7ee04f:	mov    (%rax,%rcx,8),%rsi
  7ee053:	movzwl 0x4(%r12),%ecx
  7ee059:	mov    (%rax,%rcx,8),%rdx
  7ee05d:	mov    %r15,%rdi
  7ee060:	vzeroupper
  7ee063:	call   9d0220 <MVM_string_split@plt>
  7ee068:	jmp    7f0262 <MVM_interp_run@@Base+0x6402>
  7ee06d:	mov    0x30(%rsp),%rax
  7ee072:	movzwl 0x2(%r12),%ecx
  7ee078:	mov    (%rax,%rcx,8),%rsi
  7ee07c:	movzwl 0x4(%r12),%ecx
  7ee082:	mov    (%rax,%rcx,8),%rdx
  7ee086:	mov    %r15,%rdi
  7ee089:	vzeroupper
  7ee08c:	call   9d0230 <MVM_string_join@plt>
  7ee091:	jmp    7f0262 <MVM_interp_run@@Base+0x6402>
  7ee096:	mov    0x30(%rsp),%rax
  7ee09b:	movzwl 0x2(%r12),%ecx
  7ee0a1:	mov    (%rax,%rcx,8),%rsi
  7ee0a5:	mov    %r15,%rdi
  7ee0a8:	vzeroupper
  7ee0ab:	call   9d0240 <MVM_unicode_lookup_by_name@plt>
  7ee0b0:	cltq
  7ee0b2:	jmp    7ef194 <MVM_interp_run@@Base+0x5334>
  7ee0b7:	mov    0x30(%rsp),%rax
  7ee0bc:	movzwl (%r12),%ecx
  7ee0c1:	mov    (%rax,%rcx,8),%r14
  7ee0c5:	movzwl 0x2(%r12),%ecx
  7ee0cb:	mov    (%rax,%rcx,8),%r13
  7ee0cf:	mov    0x38(%rsp),%rsi
  7ee0d4:	mov    0x4(%r12),%eax
  7ee0d9:	mov    0x70(%rsi),%rcx
  7ee0dd:	mov    (%rcx,%rax,8),%rcx
  7ee0e1:	test   %rcx,%rcx
  7ee0e4:	jne    7ee0f6 <MVM_interp_run@@Base+0x4296>
  7ee0e6:	mov    %eax,%edx
  7ee0e8:	mov    %r15,%rdi
  7ee0eb:	vzeroupper
  7ee0ee:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7ee0f3:	mov    %rax,%rcx
  7ee0f6:	mov    %r15,%rdi
  7ee0f9:	mov    %r14,%rsi
  7ee0fc:	mov    %r13,%rdx
  7ee0ff:	vzeroupper
  7ee102:	call   9d0250 <MVM_string_char_at_in_string@plt>
  7ee107:	test   %rax,%rax
  7ee10a:	js     7ee125 <MVM_interp_run@@Base+0x42c5>
  7ee10c:	mov    0x28(%rsp),%rax
  7ee111:	add    $0xc,%rax
  7ee115:	mov    %rax,0x28(%rsp)
  7ee11a:	mov    0x40(%r15),%rax
  7ee11e:	test   %rax,%rax
  7ee121:	jne    7ee140 <MVM_interp_run@@Base+0x42e0>
  7ee123:	jmp    7ee14b <MVM_interp_run@@Base+0x42eb>
  7ee125:	mov    0x28(%rsp),%rax
  7ee12a:	mov    0x8(%rax),%eax
  7ee12d:	add    0x48(%rsp),%rax
  7ee132:	mov    %rax,0x28(%rsp)
  7ee137:	mov    0x40(%r15),%rax
  7ee13b:	test   %rax,%rax
  7ee13e:	je     7ee14b <MVM_interp_run@@Base+0x42eb>
  7ee140:	mov    %r15,%rdi
  7ee143:	vzeroupper
  7ee146:	call   7ab6b0 <MVMP6str_get_str@@Base+0xf00>
  7ee14b:	mov    0x28(%rsp),%rax
  7ee150:	lea    0x2(%rax),%r12
  7ee154:	movzwl (%rax),%eax
  7ee157:	mov    %r12,0x28(%rsp)
  7ee15c:	mov    %eax,%r13d
  7ee15f:	jmp    *0x0(%rbp,%r13,8)
  7ee164:	mov    0x30(%rsp),%rax
  7ee169:	movzwl (%r12),%ecx
  7ee16e:	mov    (%rax,%rcx,8),%r14
  7ee172:	movzwl 0x2(%r12),%ecx
  7ee178:	mov    (%rax,%rcx,8),%r13
  7ee17c:	mov    0x38(%rsp),%rsi
  7ee181:	mov    0x4(%r12),%eax
  7ee186:	mov    0x70(%rsi),%rcx
  7ee18a:	mov    (%rcx,%rax,8),%rcx
  7ee18e:	test   %rcx,%rcx
  7ee191:	jne    7ee1a3 <MVM_interp_run@@Base+0x4343>
  7ee193:	mov    %eax,%edx
  7ee195:	mov    %r15,%rdi
  7ee198:	vzeroupper
  7ee19b:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7ee1a0:	mov    %rax,%rcx
  7ee1a3:	mov    %r15,%rdi
  7ee1a6:	mov    %r14,%rsi
  7ee1a9:	mov    %r13,%rdx
  7ee1ac:	vzeroupper
  7ee1af:	call   9d0250 <MVM_string_char_at_in_string@plt>
  7ee1b4:	cmp    $0xffffffffffffffff,%rax
  7ee1b8:	jne    7ee125 <MVM_interp_run@@Base+0x42c5>
  7ee1be:	jmp    7ee10c <MVM_interp_run@@Base+0x42ac>
  7ee1c3:	mov    0x30(%rsp),%rax
  7ee1c8:	movzwl 0x2(%r12),%ecx
  7ee1ce:	mov    (%rax,%rcx,8),%rsi
  7ee1d2:	mov    %r15,%rdi
  7ee1d5:	vzeroupper
  7ee1d8:	call   9d0260 <MVM_unicode_name_to_property_code@plt>
  7ee1dd:	jmp    7ef194 <MVM_interp_run@@Base+0x5334>
  7ee1e2:	mov    0x30(%rsp),%rax
  7ee1e7:	movzwl 0x2(%r12),%ecx
  7ee1ed:	mov    (%rax,%rcx,8),%r14
  7ee1f1:	lea    -0x73(%r14),%rcx
  7ee1f5:	cmp    $0xffffffffffffff8e,%rcx
  7ee1f9:	jb     7ed345 <MVM_interp_run@@Base+0x34e5>
  7ee1ff:	movzwl 0x4(%r12),%ecx
  7ee205:	mov    (%rax,%rcx,8),%rsi
  7ee209:	mov    %rsp,%rax
  7ee20c:	movl   $0x0,(%rax)
  7ee212:	xor    %eax,%eax
  7ee214:	mov    %eax,%ecx
  7ee216:	lea    0xa0(%rsp),%rdx
  7ee21e:	mov    $0xffffffffffffffff,%r8
  7ee225:	mov    %r15,%rdi
  7ee228:	mov    %rcx,%r9
  7ee22b:	vzeroupper
  7ee22e:	call   9d2040 <MVM_string_ascii_encode_substr@plt>
  7ee233:	mov    %rax,%r12
  7ee236:	mov    0xa0(%rsp),%rcx
  7ee23e:	mov    %r15,%rdi
  7ee241:	mov    %r14,%rsi
  7ee244:	mov    %rax,%rdx
  7ee247:	call   92e960 <MVM_unicode_name_to_property_value_code@@Base+0x70>
  7ee24c:	mov    %eax,%ebp
  7ee24e:	mov    %r12,%rdi
  7ee251:	call   9ccf10 <mi_free@plt>
  7ee256:	movslq %ebp,%rcx
  7ee259:	lea    0x1e69b0(%rip),%rbp        # 9d4c10 <MVM_zig_repr_ops@@Base+0xc48>
  7ee260:	mov    0x30(%rsp),%rax
  7ee265:	mov    0x28(%rsp),%r12
  7ee26a:	movzwl (%r12),%edx
  7ee26f:	mov    %rcx,(%rax,%rdx,8)
  7ee273:	mov    0x28(%rsp),%rax
  7ee278:	lea    0x6(%rax),%rcx
  7ee27c:	add    $0x8,%rax
  7ee280:	mov    %rax,%r12
  7ee283:	movzwl (%rcx),%eax
  7ee286:	mov    %r12,0x28(%rsp)
  7ee28b:	mov    %eax,%r13d
  7ee28e:	jmp    *0x0(%rbp,%r13,8)
  7ee293:	mov    0x30(%rsp),%rax
  7ee298:	movzwl 0x2(%r12),%ecx
  7ee29e:	mov    (%rax,%rcx,8),%rsi
  7ee2a2:	movzwl 0x4(%r12),%ecx
  7ee2a8:	mov    (%rax,%rcx,8),%rdx
  7ee2ac:	movzwl 0x6(%r12),%ecx
  7ee2b2:	mov    (%rax,%rcx,8),%rcx
  7ee2b6:	movzwl 0x8(%r12),%edi
  7ee2bc:	mov    (%rax,%rdi,8),%r8
  7ee2c0:	jmp    7ee2ec <MVM_interp_run@@Base+0x448c>
  7ee2c2:	mov    0x30(%rsp),%rax
  7ee2c7:	movzwl 0x2(%r12),%ecx
  7ee2cd:	mov    (%rax,%rcx,8),%rsi
  7ee2d1:	movzwl 0x4(%r12),%ecx
  7ee2d7:	mov    (%rax,%rcx,8),%rdx
  7ee2db:	movzwl 0x6(%r12),%eax
  7ee2e1:	mov    %eax,%ecx
  7ee2e3:	movzwl 0x8(%r12),%eax
  7ee2e9:	mov    %eax,%r8d
  7ee2ec:	mov    %r15,%rdi
  7ee2ef:	vzeroupper
  7ee2f2:	call   9d0270 <MVM_string_offset_has_unicode_property_value@plt>
  7ee2f7:	jmp    7f8e75 <MVM_interp_run@@Base+0xf015>
  7ee2fc:	mov    0x30(%rsp),%rax
  7ee301:	movzwl 0x2(%r12),%ecx
  7ee307:	mov    (%rax,%rcx,8),%rcx
  7ee30b:	test   %rcx,%rcx
  7ee30e:	je     7ee346 <MVM_interp_run@@Base+0x44e6>
  7ee310:	testb  $0x1,0xc(%rcx)
  7ee314:	jne    7ea397 <MVM_interp_run@@Base+0x537>
  7ee31a:	mov    0x24(%rcx),%ecx
  7ee31d:	movzwl (%r12),%edx
  7ee322:	mov    %rcx,(%rax,%rdx,8)
  7ee326:	mov    0x28(%rsp),%rax
  7ee32b:	lea    0x4(%rax),%rcx
  7ee32f:	add    $0x6,%rax
  7ee333:	mov    %rax,%r12
  7ee336:	movzwl (%rcx),%eax
  7ee339:	mov    %r12,0x28(%rsp)
  7ee33e:	mov    %eax,%r13d
  7ee341:	jmp    *0x0(%rbp,%r13,8)
  7ee346:	lea    -0x5a2a3f(%rip),%rsi        # 24b90e <MVM_running_threads_context@@Base+0x20b8e6>
  7ee34d:	lea    -0x5a652b(%rip),%rdx        # 247e29 <MVM_running_threads_context@@Base+0x207e01>
  7ee354:	lea    -0x59814f(%rip),%rcx        # 25620c <MVM_running_threads_context@@Base+0x2161e4>
  7ee35b:	jmp    7ea3ac <MVM_interp_run@@Base+0x54c>
  7ee360:	mov    0x30(%rsp),%rax
  7ee365:	movzwl 0x2(%r12),%ecx
  7ee36b:	mov    (%rax,%rcx,8),%rsi
  7ee36f:	mov    %r15,%rdi
  7ee372:	vzeroupper
  7ee375:	call   9d0280 <MVM_string_chr@plt>
  7ee37a:	jmp    7ef194 <MVM_interp_run@@Base+0x5334>
  7ee37f:	mov    0x30(%rsp),%rax
  7ee384:	movzwl 0x2(%r12),%ecx
  7ee38a:	mov    (%rax,%rcx,8),%rsi
  7ee38e:	test   %rsi,%rsi
  7ee391:	je     7edf71 <MVM_interp_run@@Base+0x4111>
  7ee397:	testb  $0x1,0xc(%rsi)
  7ee39b:	jne    7edf8b <MVM_interp_run@@Base+0x412b>
  7ee3a1:	cmpl   $0x0,0x24(%rsi)
  7ee3a5:	je     7ee3f0 <MVM_interp_run@@Base+0x4590>
  7ee3a7:	xor    %eax,%eax
  7ee3a9:	mov    %eax,%edx
  7ee3ab:	mov    %r15,%rdi
  7ee3ae:	vzeroupper
  7ee3b1:	call   91c1f0 <MVM_string_substrings_equal_nocheck@@Base+0xb80>
  7ee3b6:	mov    %eax,%ecx
  7ee3b8:	test   %eax,%eax
  7ee3ba:	jns    7ee3e8 <MVM_interp_run@@Base+0x4588>
  7ee3bc:	mov    0x10(%r15),%rcx
  7ee3c0:	mov    0x5b0(%rcx),%rdx
  7ee3c7:	mov    %eax,%esi
  7ee3c9:	not    %esi
  7ee3cb:	mov    0x38(%rdx),%ecx
  7ee3ce:	cmp    %esi,%ecx
  7ee3d0:	jbe    7ee47c <MVM_interp_run@@Base+0x461c>
  7ee3d6:	mov    (%rdx),%rax
  7ee3d9:	mov    %esi,%esi
  7ee3db:	mov    %esi,%ecx
  7ee3dd:	lea    (%rcx,%rcx,8),%rcx
  7ee3e1:	mov    0x8(%rax,%rcx,8),%rax
  7ee3e6:	mov    (%rax),%ecx
  7ee3e8:	movslq %ecx,%rax
  7ee3eb:	jmp    7ef194 <MVM_interp_run@@Base+0x5334>
  7ee3f0:	mov    $0xffffffff,%ecx
  7ee3f5:	movslq %ecx,%rax
  7ee3f8:	jmp    7ef194 <MVM_interp_run@@Base+0x5334>
  7ee3fd:	mov    0x30(%rsp),%rax
  7ee402:	movzwl 0x2(%r12),%ecx
  7ee408:	mov    (%rax,%rcx,8),%rsi
  7ee40c:	test   %rsi,%rsi
  7ee40f:	je     7edf71 <MVM_interp_run@@Base+0x4111>
  7ee415:	testb  $0x1,0xc(%rsi)
  7ee419:	jne    7edf8b <MVM_interp_run@@Base+0x412b>
  7ee41f:	movzwl 0x4(%r12),%ecx
  7ee425:	mov    (%rax,%rcx,8),%rdx
  7ee429:	mov    $0xffffffff,%ecx
  7ee42e:	test   %rdx,%rdx
  7ee431:	js     7ee474 <MVM_interp_run@@Base+0x4614>
  7ee433:	mov    0x24(%rsi),%eax
  7ee436:	cmp    %rax,%rdx
  7ee439:	jae    7ee474 <MVM_interp_run@@Base+0x4614>
  7ee43b:	mov    %r15,%rdi
  7ee43e:	vzeroupper
  7ee441:	call   91c1f0 <MVM_string_substrings_equal_nocheck@@Base+0xb80>
  7ee446:	mov    %eax,%ecx
  7ee448:	test   %eax,%eax
  7ee44a:	jns    7ee474 <MVM_interp_run@@Base+0x4614>
  7ee44c:	mov    0x10(%r15),%rcx
  7ee450:	mov    0x5b0(%rcx),%rdx
  7ee457:	mov    %eax,%esi
  7ee459:	not    %esi
  7ee45b:	mov    0x38(%rdx),%ecx
  7ee45e:	cmp    %esi,%ecx
  7ee460:	jbe    7ee47c <MVM_interp_run@@Base+0x461c>
  7ee462:	mov    (%rdx),%rax
  7ee465:	mov    %esi,%esi
  7ee467:	mov    %esi,%ecx
  7ee469:	lea    (%rcx,%rcx,8),%rcx
  7ee46d:	mov    0x8(%rax,%rcx,8),%rax
  7ee472:	mov    (%rax),%ecx
  7ee474:	movslq %ecx,%rax
  7ee477:	jmp    7f0262 <MVM_interp_run@@Base+0x6402>
  7ee47c:	mov    %eax,%edx
  7ee47e:	neg    %edx
  7ee480:	lea    -0x429818(%rip),%rsi        # 3c4c6f <MVM_running_threads_context@@Base+0x384c47>
  7ee487:	xor    %eax,%eax
  7ee489:	mov    %r15,%rdi
  7ee48c:	call   9cd6b0 <MVM_oops@plt>
  7ee491:	mov    0x30(%rsp),%rax
  7ee496:	movzwl 0x2(%r12),%ecx
  7ee49c:	mov    (%rax,%rcx,8),%rsi
  7ee4a0:	movzwl 0x4(%r12),%ecx
  7ee4a6:	mov    (%rax,%rcx,8),%rdx
  7ee4aa:	movzwl 0x6(%r12),%ecx
  7ee4b0:	mov    (%rax,%rcx,8),%rcx
  7ee4b4:	mov    %r15,%rdi
  7ee4b7:	vzeroupper
  7ee4ba:	call   9d0290 <MVM_string_index_from_end@plt>
  7ee4bf:	jmp    7f0121 <MVM_interp_run@@Base+0x62c1>
  7ee4c4:	mov    0x30(%rsp),%rax
  7ee4c9:	movzwl 0x2(%r12),%ecx
  7ee4cf:	mov    (%rax,%rcx,8),%rsi
  7ee4d3:	mov    %r15,%rdi
  7ee4d6:	vzeroupper
  7ee4d9:	call   9d02a0 <MVM_string_escape@plt>
  7ee4de:	jmp    7ef194 <MVM_interp_run@@Base+0x5334>
  7ee4e3:	mov    0x30(%rsp),%rax
  7ee4e8:	movzwl 0x2(%r12),%ecx
  7ee4ee:	mov    (%rax,%rcx,8),%rsi
  7ee4f2:	mov    %r15,%rdi
  7ee4f5:	vzeroupper
  7ee4f8:	call   9d02b0 <MVM_string_flip@plt>
  7ee4fd:	jmp    7ef194 <MVM_interp_run@@Base+0x5334>
  7ee502:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ee510:	mov    0x30(%rsp),%rax
  7ee515:	movzwl (%r12),%ecx
  7ee51a:	mov    (%rax,%rcx,8),%rsi
  7ee51e:	movzwl 0x2(%r12),%ecx
  7ee524:	mov    (%rax,%rcx,8),%rdx
  7ee528:	mov    %r15,%rdi
  7ee52b:	vzeroupper
  7ee52e:	call   9d02c0 <MVM_io_set_buffer_size@plt>
  7ee533:	mov    0x28(%rsp),%rax
  7ee538:	lea    0x4(%rax),%rcx
  7ee53c:	add    $0x6,%rax
  7ee540:	mov    %rax,%r12
  7ee543:	movzwl (%rcx),%eax
  7ee546:	mov    %r12,0x28(%rsp)
  7ee54b:	mov    %eax,%r13d
  7ee54e:	jmp    *0x0(%rbp,%r13,8)
  7ee553:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ee560:	mov    0x30(%rsp),%rax
  7ee565:	movzwl 0x4(%r12),%ecx
  7ee56b:	mov    (%rax,%rcx,8),%rsi
  7ee56f:	test   %rsi,%rsi
  7ee572:	je     7ee61c <MVM_interp_run@@Base+0x47bc>
  7ee578:	testb  $0x1,0xc(%rsi)
  7ee57c:	jne    7ee636 <MVM_interp_run@@Base+0x47d6>
  7ee582:	movzwl 0x6(%r12),%ecx
  7ee588:	mov    (%rax,%rcx,8),%rdx
  7ee58c:	test   %rdx,%rdx
  7ee58f:	js     7ee5f1 <MVM_interp_run@@Base+0x4791>
  7ee591:	mov    0x24(%rsi),%ecx
  7ee594:	cmp    %rcx,%rdx
  7ee597:	jae    7ee5f1 <MVM_interp_run@@Base+0x4791>
  7ee599:	movzwl 0x2(%r12),%ecx
  7ee59f:	mov    (%rax,%rcx,8),%r14
  7ee5a3:	mov    %r15,%rdi
  7ee5a6:	vzeroupper
  7ee5a9:	call   91c1f0 <MVM_string_substrings_equal_nocheck@@Base+0xb80>
  7ee5ae:	mov    %r15,%rdi
  7ee5b1:	mov    %r14,%rsi
  7ee5b4:	mov    %eax,%edx
  7ee5b6:	call   9d17e0 <MVM_string_grapheme_is_cclass@plt>
  7ee5bb:	mov    %rax,%rcx
  7ee5be:	mov    0x30(%rsp),%rax
  7ee5c3:	mov    0x28(%rsp),%r12
  7ee5c8:	movzwl (%r12),%edx
  7ee5cd:	mov    %rcx,(%rax,%rdx,8)
  7ee5d1:	mov    0x28(%rsp),%rax
  7ee5d6:	lea    0x8(%rax),%rcx
  7ee5da:	add    $0xa,%rax
  7ee5de:	mov    %rax,%r12
  7ee5e1:	movzwl (%rcx),%eax
  7ee5e4:	mov    %r12,0x28(%rsp)
  7ee5e9:	mov    %eax,%r13d
  7ee5ec:	jmp    *0x0(%rbp,%r13,8)
  7ee5f1:	xor    %ecx,%ecx
  7ee5f3:	movzwl (%r12),%edx
  7ee5f8:	mov    %rcx,(%rax,%rdx,8)
  7ee5fc:	mov    0x28(%rsp),%rax
  7ee601:	lea    0x8(%rax),%rcx
  7ee605:	add    $0xa,%rax
  7ee609:	mov    %rax,%r12
  7ee60c:	movzwl (%rcx),%eax
  7ee60f:	mov    %r12,0x28(%rsp)
  7ee614:	mov    %eax,%r13d
  7ee617:	jmp    *0x0(%rbp,%r13,8)
  7ee61c:	lea    -0x5a2d15(%rip),%rsi        # 24b90e <MVM_running_threads_context@@Base+0x20b8e6>
  7ee623:	lea    -0x5a711f(%rip),%rdx        # 24750b <MVM_running_threads_context@@Base+0x2074e3>
  7ee62a:	lea    -0x598425(%rip),%rcx        # 25620c <MVM_running_threads_context@@Base+0x2161e4>
  7ee631:	jmp    7ea3ac <MVM_interp_run@@Base+0x54c>
  7ee636:	lea    -0x5a2d2f(%rip),%rsi        # 24b90e <MVM_running_threads_context@@Base+0x20b8e6>
  7ee63d:	lea    -0x5a7139(%rip),%rdx        # 24750b <MVM_running_threads_context@@Base+0x2074e3>
  7ee644:	jmp    7ea3a5 <MVM_interp_run@@Base+0x545>
  7ee649:	mov    0x30(%rsp),%rax
  7ee64e:	movzwl 0x2(%r12),%ecx
  7ee654:	mov    (%rax,%rcx,8),%rsi
  7ee658:	movzwl 0x4(%r12),%ecx
  7ee65e:	mov    (%rax,%rcx,8),%rdx
  7ee662:	movzwl 0x6(%r12),%ecx
  7ee668:	mov    (%rax,%rcx,8),%rcx
  7ee66c:	movzwl 0x8(%r12),%edi
  7ee672:	mov    (%rax,%rdi,8),%r8
  7ee676:	mov    %r15,%rdi
  7ee679:	vzeroupper
  7ee67c:	call   9d02d0 <MVM_string_find_cclass@plt>
  7ee681:	jmp    7f8e75 <MVM_interp_run@@Base+0xf015>
  7ee686:	mov    0x30(%rsp),%rax
  7ee68b:	movzwl 0x2(%r12),%ecx
  7ee691:	mov    (%rax,%rcx,8),%rsi
  7ee695:	movzwl 0x4(%r12),%ecx
  7ee69b:	mov    (%rax,%rcx,8),%rdx
  7ee69f:	movzwl 0x6(%r12),%ecx
  7ee6a5:	mov    (%rax,%rcx,8),%rcx
  7ee6a9:	movzwl 0x8(%r12),%edi
  7ee6af:	mov    (%rax,%rdi,8),%r8
  7ee6b3:	mov    %r15,%rdi
  7ee6b6:	vzeroupper
  7ee6b9:	call   9d02e0 <MVM_string_find_not_cclass@plt>
  7ee6be:	jmp    7f8e75 <MVM_interp_run@@Base+0xf015>
  7ee6c3:	mov    0x30(%rsp),%rax
  7ee6c8:	movzwl 0x2(%r12),%ecx
  7ee6ce:	mov    (%rax,%rcx,8),%rsi
  7ee6d2:	movzwl 0x4(%r12),%ecx
  7ee6d8:	mov    (%rax,%rcx,8),%rdx
  7ee6dc:	mov    %r15,%rdi
  7ee6df:	vzeroupper
  7ee6e2:	call   9d02f0 <MVM_nfa_from_statelist@plt>
  7ee6e7:	jmp    7f0262 <MVM_interp_run@@Base+0x6402>
  7ee6ec:	nopl   0x0(%rax)
  7ee6f0:	mov    0x30(%rsp),%rax
  7ee6f5:	movzwl 0x2(%r12),%ecx
  7ee6fb:	mov    (%rax,%rcx,8),%rsi
  7ee6ff:	movzwl 0x4(%r12),%ecx
  7ee705:	mov    (%rax,%rcx,8),%rdx
  7ee709:	movzwl 0x6(%r12),%ecx
  7ee70f:	mov    (%rax,%rcx,8),%rcx
  7ee713:	add    $0x18,%rsi
  7ee717:	lea    0x2e0(%rsp),%r8
  7ee71f:	mov    %r15,%rdi
  7ee722:	vzeroupper
  7ee725:	call   872010 <MVM_nfa_run_proto@@Base+0x120>
  7ee72a:	mov    %rax,%r12
  7ee72d:	mov    0x10(%r15),%rax
  7ee731:	mov    0x690(%rax),%rax
  7ee738:	mov    0x10(%rax),%rsi
  7ee73c:	mov    0x10(%rsi),%rax
  7ee740:	mov    %r15,%rdi
  7ee743:	call   *0x8(%rax)
  7ee746:	mov    %rax,0xa0(%rsp)
  7ee74e:	mov    0x10(%rax),%rcx
  7ee752:	mov    0x10(%rcx),%rdx
  7ee756:	mov    0x10(%rdx),%rdx
  7ee75a:	test   %rdx,%rdx
  7ee75d:	je     7ee7c0 <MVM_interp_run@@Base+0x4960>
  7ee75f:	mov    0x60(%r15),%esi
  7ee763:	cmp    $0xf,%rsi
  7ee767:	ja     7ee852 <MVM_interp_run@@Base+0x49f2>
  7ee76d:	mov    0x70(%r15),%r8
  7ee771:	lea    0xa0(%rsp),%r9
  7ee779:	mov    %r9,(%r8,%rsi,8)
  7ee77d:	inc    %esi
  7ee77f:	mov    %esi,0x60(%r15)
  7ee783:	mov    %rdx,%rdi
  7ee786:	mov    %rcx,%rsi
  7ee789:	mov    %rax,%rdx
  7ee78c:	mov    %rdi,%rax
  7ee78f:	lea    0x18(%rdx),%rcx
  7ee793:	mov    %r15,%rdi
  7ee796:	call   *%rax
  7ee798:	decl   0x60(%r15)
  7ee79c:	mov    0xa0(%rsp),%r13
  7ee7a4:	mov    0x2e0(%rsp),%rbx
  7ee7ac:	test   %rbx,%rbx
  7ee7af:	jg     7ee7d0 <MVM_interp_run@@Base+0x4970>
  7ee7b1:	jmp    7ee81c <MVM_interp_run@@Base+0x49bc>
  7ee7b3:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ee7c0:	mov    %rax,%r13
  7ee7c3:	mov    0x2e0(%rsp),%rbx
  7ee7cb:	test   %rbx,%rbx
  7ee7ce:	jle    7ee81c <MVM_interp_run@@Base+0x49bc>
  7ee7d0:	mov    %r12,%r15
  7ee7d3:	lea    0x18(%r13),%r14
  7ee7d7:	xor    %eax,%eax
  7ee7d9:	mov    %eax,%r12d
  7ee7dc:	nopl   0x0(%rax)
  7ee7e0:	testb  $0x1,0xc(%r13)
  7ee7e5:	jne    7ee87b <MVM_interp_run@@Base+0x4a1b>
  7ee7eb:	mov    (%r15,%r12,8),%r9
  7ee7ef:	mov    0x10(%r13),%rsi
  7ee7f3:	mov    0x10(%rsi),%rax
  7ee7f7:	mov    %rsp,%rcx
  7ee7fa:	movl   $0x4,(%rcx)
  7ee800:	mov    0x40(%rsp),%rdi
  7ee805:	mov    %r13,%rdx
  7ee808:	mov    %r14,%rcx
  7ee80b:	mov    %r12,%r8
  7ee80e:	call   *0x98(%rax)
  7ee814:	inc    %r12
  7ee817:	cmp    %r12,%rbx
  7ee81a:	jne    7ee7e0 <MVM_interp_run@@Base+0x4980>
  7ee81c:	mov    0x30(%rsp),%rax
  7ee821:	mov    0x28(%rsp),%rcx
  7ee826:	movzwl (%rcx),%ecx
  7ee829:	mov    %r13,(%rax,%rcx,8)
  7ee82d:	mov    0x28(%rsp),%rax
  7ee832:	lea    0x8(%rax),%rcx
  7ee836:	add    $0xa,%rax
  7ee83a:	mov    %rax,%r12
  7ee83d:	mov    0x40(%rsp),%r15
  7ee842:	movzwl (%rcx),%eax
  7ee845:	mov    %r12,0x28(%rsp)
  7ee84a:	mov    %eax,%r13d
  7ee84d:	jmp    *0x0(%rbp,%r13,8)
  7ee852:	lea    0xa0(%rsp),%rsi
  7ee85a:	mov    %r15,%rdi
  7ee85d:	call   7ab120 <MVMP6str_get_str@@Base+0x970>
  7ee862:	mov    0xa0(%rsp),%rdx
  7ee86a:	mov    0x10(%rdx),%rsi
  7ee86e:	mov    0x10(%rsi),%rax
  7ee872:	mov    0x10(%rax),%rdi
  7ee876:	jmp    7ee78c <MVM_interp_run@@Base+0x492c>
  7ee87b:	lea    -0x5943d4(%rip),%rsi        # 25a4ae <MVM_running_threads_context@@Base+0x21a486>
  7ee882:	mov    0x40(%rsp),%rdi
  7ee887:	mov    %r13,%rdx
  7ee88a:	call   9cfee0 <MVM_exception_throw_not_concrete@plt>
  7ee88f:	nop
  7ee890:	mov    0x30(%rsp),%rax
  7ee895:	movzwl (%r12),%ecx
  7ee89a:	mov    (%rax,%rcx,8),%rsi
  7ee89e:	movzwl 0x2(%r12),%ecx
  7ee8a4:	mov    (%rax,%rcx,8),%rdx
  7ee8a8:	movzwl 0x4(%r12),%ecx
  7ee8ae:	mov    (%rax,%rcx,8),%rcx
  7ee8b2:	movzwl 0x6(%r12),%edi
  7ee8b8:	mov    (%rax,%rdi,8),%r8
  7ee8bc:	movzwl 0x8(%r12),%edi
  7ee8c2:	mov    (%rax,%rdi,8),%r9
  7ee8c6:	movzwl 0xa(%r12),%edi
  7ee8cc:	mov    (%rax,%rdi,8),%rax
  7ee8d0:	mov    %rsp,%rdi
  7ee8d3:	mov    %rax,(%rdi)
  7ee8d6:	mov    %r15,%rdi
  7ee8d9:	vzeroupper
  7ee8dc:	call   9d0300 <MVM_nfa_run_alt@plt>
  7ee8e1:	mov    0x28(%rsp),%rax
  7ee8e6:	lea    0xc(%rax),%rcx
  7ee8ea:	add    $0xe,%rax
  7ee8ee:	mov    %rax,%r12
  7ee8f1:	movzwl (%rcx),%eax
  7ee8f4:	mov    %r12,0x28(%rsp)
  7ee8f9:	mov    %eax,%r13d
  7ee8fc:	jmp    *0x0(%rbp,%r13,8)
  7ee901:	mov    0x30(%rsp),%rax
  7ee906:	movzwl 0x2(%r12),%ecx
  7ee90c:	mov    (%rax,%rcx,8),%rsi
  7ee910:	movzwl 0x4(%r12),%ecx
  7ee916:	mov    (%rax,%rcx,8),%rdx
  7ee91a:	movzwl 0x6(%r12),%ecx
  7ee920:	mov    (%rax,%rcx,8),%rcx
  7ee924:	movzwl 0x8(%r12),%edi
  7ee92a:	mov    (%rax,%rdi,8),%r8
  7ee92e:	mov    %r15,%rdi
  7ee931:	vzeroupper
  7ee934:	call   9d0310 <MVM_radix@plt>
  7ee939:	jmp    7f8e75 <MVM_interp_run@@Base+0xf015>
  7ee93e:	mov    0x30(%rsp),%rax
  7ee943:	movzwl 0x2(%r12),%ecx
  7ee949:	mov    (%rax,%rcx,8),%rsi
  7ee94d:	movzwl 0x4(%r12),%ecx
  7ee953:	mov    (%rax,%rcx,8),%rdx
  7ee957:	movzwl 0x6(%r12),%ecx
  7ee95d:	mov    (%rax,%rcx,8),%rcx
  7ee961:	xor    %eax,%eax
  7ee963:	mov    %eax,%r8d
  7ee966:	mov    $0x1,%r9d
  7ee96c:	mov    %r15,%rdi
  7ee96f:	vzeroupper
  7ee972:	call   9d0d90 <MVM_string_encode_to_buf_config@plt>
  7ee977:	jmp    7f0121 <MVM_interp_run@@Base+0x62c1>
  7ee97c:	mov    0x30(%rsp),%rax
  7ee981:	movzwl 0x2(%r12),%ecx
  7ee987:	mov    (%rax,%rcx,8),%rsi
  7ee98b:	movzwl 0x4(%r12),%ecx
  7ee991:	mov    (%rax,%rcx,8),%rdx
  7ee995:	xor    %eax,%eax
  7ee997:	mov    %eax,%ecx
  7ee999:	mov    $0x1,%r8d
  7ee99f:	mov    %r15,%rdi
  7ee9a2:	vzeroupper
  7ee9a5:	call   9d0da0 <MVM_string_decode_from_buf_config@plt>
  7ee9aa:	jmp    7f0262 <MVM_interp_run@@Base+0x6402>
  7ee9af:	mov    0x30(%rsp),%rax
  7ee9b4:	movzwl 0x2(%r12),%ecx
  7ee9ba:	mov    (%rax,%rcx,8),%rcx
  7ee9be:	test   %rcx,%rcx
  7ee9c1:	je     7ee9ff <MVM_interp_run@@Base+0x4b9f>
  7ee9c3:	testb  $0x1,0xc(%rcx)
  7ee9c7:	jne    7ee9ff <MVM_interp_run@@Base+0x4b9f>
  7ee9c9:	xor    %edx,%edx
  7ee9cb:	cmpl   $0x0,0x24(%rcx)
  7ee9cf:	setne  %cl
  7ee9d2:	mov    %cl,%dl
  7ee9d4:	mov    %edx,%ecx
  7ee9d6:	movzwl (%r12),%edx
  7ee9db:	mov    %rcx,(%rax,%rdx,8)
  7ee9df:	mov    0x28(%rsp),%rax
  7ee9e4:	lea    0x4(%rax),%rcx
  7ee9e8:	add    $0x6,%rax
  7ee9ec:	mov    %rax,%r12
  7ee9ef:	movzwl (%rcx),%eax
  7ee9f2:	mov    %r12,0x28(%rsp)
  7ee9f7:	mov    %eax,%r13d
  7ee9fa:	jmp    *0x0(%rbp,%r13,8)
  7ee9ff:	xor    %ecx,%ecx
  7eea01:	movzwl (%r12),%edx
  7eea06:	mov    %rcx,(%rax,%rdx,8)
  7eea0a:	mov    0x28(%rsp),%rax
  7eea0f:	lea    0x4(%rax),%rcx
  7eea13:	add    $0x6,%rax
  7eea17:	mov    %rax,%r12
  7eea1a:	movzwl (%rcx),%eax
  7eea1d:	mov    %r12,0x28(%rsp)
  7eea22:	mov    %eax,%r13d
  7eea25:	jmp    *0x0(%rbp,%r13,8)
  7eea2a:	nopw   0x0(%rax,%rax,1)
  7eea30:	mov    0x30(%rsp),%rax
  7eea35:	movzwl 0x2(%r12),%ecx
  7eea3b:	mov    (%rax,%rcx,8),%rcx
  7eea3f:	mov    $0x1,%edx
  7eea44:	test   %rcx,%rcx
  7eea47:	je     7eea5a <MVM_interp_run@@Base+0x4bfa>
  7eea49:	testb  $0x1,0xc(%rcx)
  7eea4d:	jne    7eea5a <MVM_interp_run@@Base+0x4bfa>
  7eea4f:	xor    %edx,%edx
  7eea51:	cmpl   $0x0,0x24(%rcx)
  7eea55:	sete   %cl
  7eea58:	mov    %cl,%dl
  7eea5a:	movzwl (%r12),%ecx
  7eea5f:	mov    %rdx,(%rax,%rcx,8)
  7eea63:	mov    0x28(%rsp),%rax
  7eea68:	lea    0x4(%rax),%rcx
  7eea6c:	add    $0x6,%rax
  7eea70:	mov    %rax,%r12
  7eea73:	movzwl (%rcx),%eax
  7eea76:	mov    %r12,0x28(%rsp)
  7eea7b:	mov    %eax,%r13d
  7eea7e:	jmp    *0x0(%rbp,%r13,8)
  7eea83:	mov    0x10(%r15),%rax
  7eea87:	mov    0x708(%rax),%rax
  7eea8e:	jmp    7ec906 <MVM_interp_run@@Base+0x2aa6>
  7eea93:	mov    0x30(%rsp),%rax
  7eea98:	movzwl 0x2(%r12),%ecx
  7eea9e:	mov    (%rax,%rcx,8),%rcx
  7eeaa2:	test   %rcx,%rcx
  7eeaa5:	je     7eeae5 <MVM_interp_run@@Base+0x4c85>
  7eeaa7:	mov    0x10(%r15),%rdx
  7eeaab:	xor    %esi,%esi
  7eeaad:	cmp    0x708(%rdx),%rcx
  7eeab4:	sete   %cl
  7eeab7:	mov    %cl,%sil
  7eeaba:	mov    %esi,%ecx
  7eeabc:	movzwl (%r12),%edx
  7eeac1:	mov    %rcx,(%rax,%rdx,8)
  7eeac5:	mov    0x28(%rsp),%rax
  7eeaca:	lea    0x4(%rax),%rcx
  7eeace:	add    $0x6,%rax
  7eead2:	mov    %rax,%r12
  7eead5:	movzwl (%rcx),%eax
  7eead8:	mov    %r12,0x28(%rsp)
  7eeadd:	mov    %eax,%r13d
  7eeae0:	jmp    *0x0(%rbp,%r13,8)
  7eeae5:	mov    $0x1,%ecx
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
  7eeb18:	movzwl (%r12),%ecx
  7eeb1d:	mov    (%rax,%rcx,8),%rax
  7eeb21:	test   %rax,%rax
  7eeb24:	je     7eeb3d <MVM_interp_run@@Base+0x4cdd>
  7eeb26:	mov    0x10(%r15),%rcx
  7eeb2a:	cmp    0x708(%rcx),%rax
  7eeb31:	je     7eeb3d <MVM_interp_run@@Base+0x4cdd>
  7eeb33:	mov    0x2(%r12),%eax
  7eeb38:	jmp    7ee12d <MVM_interp_run@@Base+0x42cd>
  7eeb3d:	add    $0x6,%r12
  7eeb41:	mov    %r12,%rax
  7eeb44:	mov    %rax,0x28(%rsp)
  7eeb49:	mov    0x40(%r15),%rax
  7eeb4d:	test   %rax,%rax
  7eeb50:	jne    7ee140 <MVM_interp_run@@Base+0x42e0>
  7eeb56:	jmp    7ee14b <MVM_interp_run@@Base+0x42eb>
  7eeb5b:	nopl   0x0(%rax,%rax,1)
  7eeb60:	mov    0x30(%rsp),%rax
  7eeb65:	movzwl 0x2(%r12),%ecx
  7eeb6b:	mov    (%rax,%rcx,8),%rax
  7eeb6f:	mov    0x10(%rax),%rsi
  7eeb73:	mov    0x10(%rsi),%rax
  7eeb77:	mov    %r15,%rdi
  7eeb7a:	vzeroupper
  7eeb7d:	call   *0x8(%rax)
  7eeb80:	mov    0x30(%rsp),%rcx
  7eeb85:	mov    0x28(%rsp),%rdx
  7eeb8a:	movzwl (%rdx),%edx
  7eeb8d:	mov    %rax,(%rcx,%rdx,8)
  7eeb91:	mov    0x10(%rax),%rsi
  7eeb95:	mov    0x10(%rsi),%rcx
  7eeb99:	mov    0x10(%rcx),%r8
  7eeb9d:	test   %r8,%r8
  7eeba0:	je     7eebb2 <MVM_interp_run@@Base+0x4d52>
  7eeba2:	mov    %rax,%rdx
  7eeba5:	mov    %rax,%rcx
  7eeba8:	add    $0x18,%rcx
  7eebac:	mov    %r15,%rdi
  7eebaf:	call   *%r8
  7eebb2:	mov    0x28(%rsp),%rax
  7eebb7:	lea    0x4(%rax),%rcx
  7eebbb:	add    $0x6,%rax
  7eebbf:	mov    %rax,%r12
  7eebc2:	movzwl (%rcx),%eax
  7eebc5:	mov    %r12,0x28(%rsp)
  7eebca:	mov    %eax,%r13d
  7eebcd:	jmp    *0x0(%rbp,%r13,8)
  7eebd2:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7eebe0:	mov    0x30(%rsp),%rcx
  7eebe5:	movzwl 0x2(%r12),%eax
  7eebeb:	mov    (%rcx,%rax,8),%rax
  7eebef:	mov    %rax,0x288(%rsp)
  7eebf7:	testb  $0x1,0xc(%rax)
  7eebfb:	jne    7eeca9 <MVM_interp_run@@Base+0x4e49>
  7eec01:	mov    0x60(%r15),%ecx
  7eec05:	cmp    $0xf,%rcx
  7eec09:	ja     7eec89 <MVM_interp_run@@Base+0x4e29>
  7eec0b:	mov    0x70(%r15),%rsi
  7eec0f:	lea    0x288(%rsp),%rdi
  7eec17:	mov    %rdi,(%rsi,%rcx,8)
  7eec1b:	inc    %ecx
  7eec1d:	mov    %ecx,0x60(%r15)
  7eec21:	mov    0x10(%rax),%rsi
  7eec25:	mov    0x10(%rsi),%rax
  7eec29:	mov    %r15,%rdi
  7eec2c:	vzeroupper
  7eec2f:	call   *0x8(%rax)
  7eec32:	mov    0x30(%rsp),%rcx
  7eec37:	mov    0x28(%rsp),%rdx
  7eec3c:	movzwl (%rdx),%edx
  7eec3f:	mov    %rax,(%rcx,%rdx,8)
  7eec43:	mov    0x288(%rsp),%rdx
  7eec4b:	mov    0x10(%rdx),%rsi
  7eec4f:	mov    0x10(%rsi),%r9
  7eec53:	add    $0x18,%rdx
  7eec57:	lea    0x18(%rax),%r8
  7eec5b:	mov    %r15,%rdi
  7eec5e:	mov    %rax,%rcx
  7eec61:	call   *0x18(%r9)
  7eec65:	decl   0x60(%r15)
  7eec69:	mov    0x28(%rsp),%rax
  7eec6e:	lea    0x4(%rax),%rcx
  7eec72:	add    $0x6,%rax
  7eec76:	mov    %rax,%r12
  7eec79:	movzwl (%rcx),%eax
  7eec7c:	mov    %r12,0x28(%rsp)
  7eec81:	mov    %eax,%r13d
  7eec84:	jmp    *0x0(%rbp,%r13,8)
  7eec89:	lea    0x288(%rsp),%rsi
  7eec91:	mov    %r15,%rdi
  7eec94:	vzeroupper
  7eec97:	call   7ab120 <MVMP6str_get_str@@Base+0x970>
  7eec9c:	mov    0x288(%rsp),%rax
  7eeca4:	jmp    7eec21 <MVM_interp_run@@Base+0x4dc1>
  7eeca9:	movzwl (%r12),%edx
  7eecae:	jmp    7ef1a1 <MVM_interp_run@@Base+0x5341>
  7eecb3:	mov    0x30(%rsp),%rax
  7eecb8:	movzwl 0x2(%r12),%ecx
  7eecbe:	mov    (%rax,%rcx,8),%rcx
  7eecc2:	test   %rcx,%rcx
  7eecc5:	jne    7eecf2 <MVM_interp_run@@Base+0x4e92>
  7eecc7:	xor    %ecx,%ecx
  7eecc9:	movzwl (%r12),%edx
  7eecce:	mov    %rcx,(%rax,%rdx,8)
  7eecd2:	mov    0x28(%rsp),%rax
  7eecd7:	lea    0x4(%rax),%rcx
  7eecdb:	add    $0x6,%rax
  7eecdf:	mov    %rax,%r12
  7eece2:	movzwl (%rcx),%eax
  7eece5:	mov    %r12,0x28(%rsp)
  7eecea:	mov    %eax,%r13d
  7eeced:	jmp    *0x0(%rbp,%r13,8)
  7eecf2:	mov    0xc(%rcx),%ecx
  7eecf5:	not    %ecx
  7eecf7:	and    $0x1,%ecx
  7eecfa:	movzwl (%r12),%edx
  7eecff:	mov    %rcx,(%rax,%rdx,8)
  7eed03:	mov    0x28(%rsp),%rax
  7eed08:	lea    0x4(%rax),%rcx
  7eed0c:	add    $0x6,%rax
  7eed10:	mov    %rax,%r12
  7eed13:	movzwl (%rcx),%eax
  7eed16:	mov    %r12,0x28(%rsp)
  7eed1b:	mov    %eax,%r13d
  7eed1e:	jmp    *0x0(%rbp,%r13,8)
  7eed23:	mov    0x30(%rsp),%rax
  7eed28:	movzwl 0x2(%r12),%ecx
  7eed2e:	mov    (%rax,%rcx,8),%rsi
  7eed32:	mov    0x10(%rsi),%rcx
  7eed36:	mov    0x10(%rcx),%rcx
  7eed3a:	mov    0x158(%rcx),%rcx
  7eed41:	test   %rcx,%rcx
  7eed44:	je     7eee58 <MVM_interp_run@@Base+0x4ff8>
  7eed4a:	movzwl 0x4(%r12),%edx
  7eed50:	mov    (%rax,%rdx,8),%rdx
  7eed54:	mov    %r15,%rdi
  7eed57:	vzeroupper
  7eed5a:	call   *%rcx
  7eed5c:	mov    0x30(%rsp),%rax
  7eed61:	mov    0x28(%rsp),%rcx
  7eed66:	movzwl 0x2(%rcx),%edx
  7eed6a:	mov    (%rax,%rdx,8),%rdx
  7eed6e:	movzwl (%rcx),%ecx
  7eed71:	mov    %rdx,(%rax,%rcx,8)
  7eed75:	mov    0x30(%rsp),%rcx
  7eed7a:	mov    0x28(%rsp),%rax
  7eed7f:	movzwl (%rax),%edx
  7eed82:	mov    (%rcx,%rdx,8),%rsi
  7eed86:	cmpl   $0x0,(%rsi)
  7eed89:	je     7eeda2 <MVM_interp_run@@Base+0x4f42>
  7eed8b:	mov    0x10(%rsi),%rcx
  7eed8f:	testb  $0x40,0x26(%rcx)
  7eed93:	jne    7eeda2 <MVM_interp_run@@Base+0x4f42>
  7eed95:	mov    %r15,%rdi
  7eed98:	call   9d19d0 <MVM_sc_wb_hit_obj@plt>
  7eed9d:	mov    0x28(%rsp),%rax
  7eeda2:	add    $0x6,%rax
  7eeda6:	mov    %rax,0x28(%rsp)
  7eedab:	mov    0x10(%r15),%rax
  7eedaf:	cmpl   $0x0,0xadc(%rax)
  7eedb6:	je     7eedc0 <MVM_interp_run@@Base+0x4f60>
  7eedb8:	mov    %r15,%rdi
  7eedbb:	call   9d1eb0 <MVM_profiler_log_deopt_all@plt>
  7eedc0:	mov    0x298(%rsp),%rcx
  7eedc8:	nopl   0x0(%rax,%rax,1)
  7eedd0:	mov    (%rcx),%rax
  7eedd3:	test   %rax,%rax
  7eedd6:	je     7ee14b <MVM_interp_run@@Base+0x42eb>
  7eeddc:	mov    0x8(%rax),%ecx
  7eeddf:	mov    $0x3c,%edx
  7eede4:	bt     %ecx,%edx
  7eede7:	mov    %rax,%rcx
  7eedea:	jae    7eedd0 <MVM_interp_run@@Base+0x4f70>
  7eedec:	jmp    7eee53 <MVM_interp_run@@Base+0x4ff3>
  7eedee:	xchg   %ax,%ax
  7eedf0:	mov    (%rdx),%rax
  7eedf3:	test   %rax,%rax
  7eedf6:	je     7ee14b <MVM_interp_run@@Base+0x42eb>
  7eedfc:	movzbl 0x8(%rax),%ecx
  7eee00:	mov    $0x3c,%edx
  7eee05:	bt     %ecx,%edx
  7eee08:	mov    %rax,%rdx
  7eee0b:	jae    7eedf0 <MVM_interp_run@@Base+0x4f90>
  7eee0d:	mov    %ecx,%edx
  7eee0f:	add    $0xfffffffe,%edx
  7eee12:	cmp    $0x3,%edx
  7eee15:	ja     7fd6f9 <MVM_interp_run@@Base+0x13899>
  7eee1b:	lea    -0x40d62a(%rip),%rsi        # 3e17f8 <ltm_prime_tab@@Base+0x8d58>
  7eee22:	movslq (%rsi,%rdx,4),%rdi
  7eee26:	add    %rsi,%rdi
  7eee29:	mov    %rax,%rdx
  7eee2c:	jmp    *%rdi
  7eee2e:	mov    0x10(%rax),%rdx
  7eee32:	cmpq   $0x0,0x70(%rdx)
  7eee37:	mov    %rax,%rdx
  7eee3a:	jne    7eee4c <MVM_interp_run@@Base+0x4fec>
  7eee3c:	jmp    7eedf0 <MVM_interp_run@@Base+0x4f90>
  7eee3e:	lea    0x10(%rax),%rdx
  7eee42:	cmpq   $0x0,0x70(%rdx)
  7eee47:	mov    %rax,%rdx
  7eee4a:	je     7eedf0 <MVM_interp_run@@Base+0x4f90>
  7eee4c:	mov    %cl,0x9(%rax)
  7eee4f:	movb   $0x5,0x8(%rax)
  7eee53:	mov    %rax,%rdx
  7eee56:	jmp    7eedf0 <MVM_interp_run@@Base+0x4f90>
  7eee58:	lea    -0x58efb1(%rip),%rsi        # 25feae <MVM_running_threads_context@@Base+0x21fe86>
  7eee5f:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7eee64:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7eee70:	mov    0x30(%rsp),%rsi
  7eee75:	movzwl 0x2(%r12),%eax
  7eee7b:	mov    (%rsi,%rax,8),%rcx
  7eee7f:	movzwl (%r12),%eax
  7eee84:	lea    (%rsi,%rax,8),%rax
  7eee88:	test   %rcx,%rcx
  7eee8b:	je     7eefde <MVM_interp_run@@Base+0x517e>
  7eee91:	mov    0x10(%r15),%rdx
  7eee95:	cmp    0x708(%rdx),%rcx
  7eee9c:	je     7eefde <MVM_interp_run@@Base+0x517e>
  7eeea2:	mov    0x10(%rcx),%rcx
  7eeea6:	mov    0x28(%rcx),%rdx
  7eeeaa:	test   %rdx,%rdx
  7eeead:	je     7eef00 <MVM_interp_run@@Base+0x50a0>
  7eeeaf:	movzwl 0x4(%r12),%edi
  7eeeb5:	mov    (%rsi,%rdi,8),%rsi
  7eeeb9:	movzwl 0x24(%rcx),%edi
  7eeebd:	test   %rdi,%rdi
  7eeec0:	je     7eeee2 <MVM_interp_run@@Base+0x5082>
  7eeec2:	xor    %r8d,%r8d
  7eeec5:	data16 cs nopw 0x0(%rax,%rax,1)
  7eeed0:	cmp    %rsi,(%rdx,%r8,8)
  7eeed4:	je     7eefec <MVM_interp_run@@Base+0x518c>
  7eeeda:	inc    %r8
  7eeedd:	cmp    %r8,%rdi
  7eeee0:	jne    7eeed0 <MVM_interp_run@@Base+0x5070>
  7eeee2:	testb  $0x1,0x26(%rcx)
  7eeee6:	jne    7eef00 <MVM_interp_run@@Base+0x50a0>
  7eeee8:	mov    0x10(%rsi),%rcx
  7eeeec:	testb  $0x2,0x26(%rcx)
  7eeef0:	je     7eefde <MVM_interp_run@@Base+0x517e>
  7eeef6:	cs nopw 0x0(%rax,%rax,1)
  7eef00:	mov    0x1a8(%r15),%r8
  7eef07:	mov    0x30(%r8),%rdi
  7eef0b:	mov    0x20(%rdi),%rcx
  7eef0f:	mov    0xc8(%rcx),%rcx
  7eef16:	test   %rcx,%rcx
  7eef19:	je     7eefba <MVM_interp_run@@Base+0x515a>
  7eef1f:	mov    0x130(%rcx),%rcx
  7eef26:	test   %rcx,%rcx
  7eef29:	je     7eefba <MVM_interp_run@@Base+0x515a>
  7eef2f:	lea    0x2(%r12),%r9
  7eef34:	mov    0x48(%rsp),%r10
  7eef39:	mov    %r12,%rdx
  7eef3c:	sub    %r10,%rdx
  7eef3f:	add    $0xfffffffffffffffe,%rdx
  7eef43:	movzbl 0x34(%rdi),%esi
  7eef47:	sarx   %rsi,%rdx,%rdx
  7eef4c:	mov    0x28(%rdi),%r11
  7eef50:	mov    %edx,%edx
  7eef52:	lea    (%r11,%rdx,8),%rsi
  7eef56:	mov    (%r11,%rdx,8),%rdx
  7eef5a:	mov    %r12d,%r11d
  7eef5d:	sub    %r10d,%r11d
  7eef60:	add    $0xfffffffe,%r11d
  7eef64:	mov    %rax,0x80(%r8)
  7eef6b:	movb   $0x2,0x88(%r8)
  7eef73:	add    $0x6,%r12
  7eef77:	mov    %r12,0x28(%rsp)
  7eef7c:	mov    %r12,0x78(%r8)
  7eef80:	mov    0x18(%r8),%rax
  7eef84:	mov    %rsp,%r8
  7eef87:	mov    %r11d,0x10(%r8)
  7eef8b:	mov    %rdi,0x8(%r8)
  7eef8f:	mov    %rax,(%r8)
  7eef92:	lea    0x2d5c27(%rip),%r8        # ac4bc0 <s_mp_rand_source@@Base+0x4bb0>
  7eef99:	mov    %r15,%rdi
  7eef9c:	vzeroupper
  7eef9f:	call   *(%rdx)
  7eefa1:	mov    0x28(%rsp),%rax
  7eefa6:	lea    0x2(%rax),%r12
  7eefaa:	movzwl (%rax),%eax
  7eefad:	mov    %r12,0x28(%rsp)
  7eefb2:	mov    %eax,%r13d
  7eefb5:	jmp    *0x0(%rbp,%r13,8)
  7eefba:	movq   $0x0,(%rax)
  7eefc1:	mov    0x28(%rsp),%rax
  7eefc6:	add    $0x6,%rax
  7eefca:	lea    0x2(%rax),%r12
  7eefce:	movzwl (%rax),%eax
  7eefd1:	mov    %r12,0x28(%rsp)
  7eefd6:	mov    %eax,%r13d
  7eefd9:	jmp    *0x0(%rbp,%r13,8)
  7eefde:	xor    %ecx,%ecx
  7eefe0:	mov    %rcx,(%rax)
  7eefe3:	add    $0x6,%r12
  7eefe7:	jmp    7f611f <MVM_interp_run@@Base+0xc2bf>
  7eefec:	mov    $0x1,%ecx
  7eeff1:	jmp    7eefe0 <MVM_interp_run@@Base+0x5180>
  7eeff3:	mov    0x30(%rsp),%rax
  7eeff8:	movzwl 0x2(%r12),%ecx
  7eeffe:	mov    (%rax,%rcx,8),%rcx
  7ef002:	test   %rcx,%rcx
  7ef005:	je     7ee9ff <MVM_interp_run@@Base+0x4b9f>
  7ef00b:	mov    0x10(%rcx),%rsi
  7ef00f:	mov    0x10(%rsi),%rax
  7ef013:	mov    %r15,%rdi
  7ef016:	vzeroupper
  7ef019:	call   *0x150(%rax)
  7ef01f:	movzwl 0x6(%rax),%eax
  7ef023:	mov    %eax,%ecx
  7ef025:	mov    0x30(%rsp),%rax
  7ef02a:	mov    0x28(%rsp),%r12
  7ef02f:	movzwl (%r12),%edx
  7ef034:	mov    %rcx,(%rax,%rdx,8)
  7ef038:	mov    0x28(%rsp),%rax
  7ef03d:	lea    0x4(%rax),%rcx
  7ef041:	add    $0x6,%rax
  7ef045:	mov    %rax,%r12
  7ef048:	movzwl (%rcx),%eax
  7ef04b:	mov    %r12,0x28(%rsp)
  7ef050:	mov    %eax,%r13d
  7ef053:	jmp    *0x0(%rbp,%r13,8)
  7ef058:	mov    0x30(%rsp),%rax
  7ef05d:	movzwl 0x2(%r12),%ecx
  7ef063:	mov    (%rax,%rcx,8),%rax
  7ef067:	mov    0x10(%rax),%r12
  7ef06b:	mov    0x70(%r12),%rax
  7ef070:	test   %rax,%rax
  7ef073:	jne    7ef194 <MVM_interp_run@@Base+0x5334>
  7ef079:	mov    0x88(%r12),%rsi
  7ef081:	test   %rsi,%rsi
  7ef084:	je     7ef126 <MVM_interp_run@@Base+0x52c6>
  7ef08a:	mov    0x90(%r12),%eax
  7ef092:	mov    %eax,%edx
  7ef094:	mov    0x18(%rsi),%rcx
  7ef098:	cmp    %rdx,0x10(%rcx)
  7ef09c:	jle    7ef139 <MVM_interp_run@@Base+0x52d9>
  7ef0a2:	mov    0x20(%rcx),%rax
  7ef0a6:	mov    (%rax,%rdx,8),%rbx
  7ef0aa:	test   %rbx,%rbx
  7ef0ad:	je     7ef0c7 <MVM_interp_run@@Base+0x5267>
  7ef0af:	mov    0x90(%rcx),%rcx
  7ef0b6:	test   %rcx,%rcx
  7ef0b9:	je     7ef0d5 <MVM_interp_run@@Base+0x5275>
  7ef0bb:	mov    0xf0(%rcx),%rcx
  7ef0c2:	test   %rcx,%rcx
  7ef0c5:	je     7ef133 <MVM_interp_run@@Base+0x52d3>
  7ef0c7:	mov    %r15,%rdi
  7ef0ca:	vzeroupper
  7ef0cd:	call   9d19e0 <MVM_serialization_demand_object@plt>
  7ef0d2:	mov    %rax,%rbx
  7ef0d5:	movzbl 0xd(%r12),%eax
  7ef0db:	test   $0x2,%al
  7ef0dd:	sete   %cl
  7ef0e0:	test   %rbx,%rbx
  7ef0e3:	sete   %dl
  7ef0e6:	or     %cl,%dl
  7ef0e8:	jne    7ef119 <MVM_interp_run@@Base+0x52b9>
  7ef0ea:	movzbl 0xd(%rbx),%ecx
  7ef0ee:	test   $0x2,%cl
  7ef0f1:	jne    7ef10f <MVM_interp_run@@Base+0x52af>
  7ef0f3:	test   $0x4,%al
  7ef0f5:	jne    7ef109 <MVM_interp_run@@Base+0x52a9>
  7ef0f7:	mov    %r15,%rdi
  7ef0fa:	mov    %r12,%rsi
  7ef0fd:	vzeroupper
  7ef100:	call   7aaea0 <MVMP6str_get_str@@Base+0x6f0>
  7ef105:	movzbl 0xd(%rbx),%ecx
  7ef109:	or     $0x20,%cl
  7ef10c:	mov    %cl,0xd(%rbx)
  7ef10f:	mov    %rbx,0x70(%r12)
  7ef114:	mov    %rbx,%rax
  7ef117:	jmp    7ef194 <MVM_interp_run@@Base+0x5334>
  7ef119:	mov    %rbx,0x70(%r12)
  7ef11e:	mov    %rbx,%rax
  7ef121:	test   %rbx,%rbx
  7ef124:	jne    7ef194 <MVM_interp_run@@Base+0x5334>
  7ef126:	mov    0x10(%r15),%rax
  7ef12a:	mov    0x708(%rax),%rax
  7ef131:	jmp    7ef194 <MVM_interp_run@@Base+0x5334>
  7ef133:	mov    (%rax,%rdx,8),%rbx
  7ef137:	jmp    7ef0d5 <MVM_interp_run@@Base+0x5275>
  7ef139:	mov    0x8(%rcx),%rsi
  7ef13d:	mov    %r15,%rdi
  7ef140:	mov    %rdx,%r14
  7ef143:	vzeroupper
  7ef146:	call   9cd710 <MVM_string_utf8_encode_C_string@plt>
  7ef14b:	mov    %rax,0xa0(%rsp)
  7ef153:	movq   $0x0,0xa8(%rsp)
  7ef15f:	lea    -0x41f9fe(%rip),%rdx        # 3cf768 <MVM_running_threads_context@@Base+0x38f740>
  7ef166:	xor    %ecx,%ecx
  7ef168:	mov    %ecx,%r8d
  7ef16b:	lea    0xa0(%rsp),%rsi
  7ef173:	jmp    7f30eb <MVM_interp_run@@Base+0x928b>
  7ef178:	mov    0x1a8(%r15),%rsi
  7ef17f:	add    $0x40,%rsi
  7ef183:	movzwl 0x2(%r12),%edx
  7ef189:	mov    %r15,%rdi
  7ef18c:	vzeroupper
  7ef18f:	call   9cfb80 <MVM_args_get_required_pos_int@plt>
  7ef194:	mov    0x30(%rsp),%rcx
  7ef199:	mov    0x28(%rsp),%rdx
  7ef19e:	movzwl (%rdx),%edx
  7ef1a1:	mov    %rax,(%rcx,%rdx,8)
  7ef1a5:	mov    0x28(%rsp),%rax
  7ef1aa:	lea    0x4(%rax),%rcx
  7ef1ae:	add    $0x6,%rax
  7ef1b2:	mov    %rax,%r12
  7ef1b5:	movzwl (%rcx),%eax
  7ef1b8:	mov    %r12,0x28(%rsp)
  7ef1bd:	mov    %eax,%r13d
  7ef1c0:	jmp    *0x0(%rbp,%r13,8)
  7ef1c5:	mov    0x30(%rsp),%rax
  7ef1ca:	movzwl 0x2(%r12),%ecx
  7ef1d0:	mov    (%rax,%rcx,8),%rcx
  7ef1d4:	mov    0x10(%rcx),%rcx
  7ef1d8:	mov    0x60(%rcx),%rcx
  7ef1dc:	movzwl (%r12),%edx
  7ef1e1:	mov    %rcx,(%rax,%rdx,8)
  7ef1e5:	mov    0x28(%rsp),%rax
  7ef1ea:	lea    0x4(%rax),%rcx
  7ef1ee:	add    $0x6,%rax
  7ef1f2:	mov    %rax,%r12
  7ef1f5:	movzwl (%rcx),%eax
  7ef1f8:	mov    %r12,0x28(%rsp)
  7ef1fd:	mov    %eax,%r13d
  7ef200:	jmp    *0x0(%rbp,%r13,8)
  7ef205:	mov    0x30(%rsp),%rax
  7ef20a:	movzwl 0x2(%r12),%ecx
  7ef210:	mov    (%rax,%rcx,8),%rcx
  7ef214:	mov    0x10(%rcx),%rcx
  7ef218:	mov    0x68(%rcx),%rcx
  7ef21c:	test   %rcx,%rcx
  7ef21f:	jne    7ecbc0 <MVM_interp_run@@Base+0x2d60>
  7ef225:	mov    0x10(%r15),%rcx
  7ef229:	mov    0x708(%rcx),%rcx
  7ef230:	movzwl (%r12),%edx
  7ef235:	mov    %rcx,(%rax,%rdx,8)
  7ef239:	mov    0x28(%rsp),%rax
  7ef23e:	lea    0x4(%rax),%rcx
  7ef242:	add    $0x6,%rax
  7ef246:	mov    %rax,%r12
  7ef249:	movzwl (%rcx),%eax
  7ef24c:	mov    %r12,0x28(%rsp)
  7ef251:	mov    %eax,%r13d
  7ef254:	jmp    *0x0(%rbp,%r13,8)
  7ef259:	mov    0x30(%rsp),%rax
  7ef25e:	movzwl 0x2(%r12),%ecx
  7ef264:	mov    (%rax,%rcx,8),%rdx
  7ef268:	mov    0x10(%rdx),%r13
  7ef26c:	movzwl 0x4(%r12),%edx
  7ef272:	mov    (%rax,%rdx,8),%rbx
  7ef276:	test   %rbx,%rbx
  7ef279:	je     7ef2c1 <MVM_interp_run@@Base+0x5461>
  7ef27b:	movzbl 0xd(%r13),%edx
  7ef280:	mov    %edx,%esi
  7ef282:	and    $0x2,%sil
  7ef286:	je     7ef2c1 <MVM_interp_run@@Base+0x5461>
  7ef288:	movzbl 0xd(%rbx),%esi
  7ef28c:	test   $0x2,%sil
  7ef290:	jne    7ef2c1 <MVM_interp_run@@Base+0x5461>
  7ef292:	test   $0x4,%dl
  7ef295:	jne    7ef2b3 <MVM_interp_run@@Base+0x5453>
  7ef297:	mov    %r15,%rdi
  7ef29a:	mov    %r13,%rsi
  7ef29d:	vzeroupper
  7ef2a0:	call   7aaea0 <MVMP6str_get_str@@Base+0x6f0>
  7ef2a5:	movzbl 0xd(%rbx),%esi
  7ef2a9:	mov    0x30(%rsp),%rax
  7ef2ae:	mov    0x28(%rsp),%r12
  7ef2b3:	or     $0x20,%sil
  7ef2b7:	mov    %sil,0xd(%rbx)
  7ef2bb:	movzwl 0x2(%r12),%ecx
  7ef2c1:	mov    %rbx,0x68(%r13)
  7ef2c5:	mov    (%rax,%rcx,8),%rcx
  7ef2c9:	movzwl (%r12),%edx
  7ef2ce:	mov    %rcx,(%rax,%rdx,8)
  7ef2d2:	mov    0x28(%rsp),%rax
  7ef2d7:	lea    0x6(%rax),%rcx
  7ef2db:	add    $0x8,%rax
  7ef2df:	mov    %rax,%r12
  7ef2e2:	movzwl (%rcx),%eax
  7ef2e5:	mov    %r12,0x28(%rsp)
  7ef2ea:	mov    %eax,%r13d
  7ef2ed:	jmp    *0x0(%rbp,%r13,8)
  7ef2f2:	mov    0x30(%rsp),%rax
  7ef2f7:	movzwl 0x2(%r12),%ecx
  7ef2fd:	mov    (%rax,%rcx,8),%rcx
  7ef301:	mov    0x10(%rcx),%rcx
  7ef305:	mov    0x10(%rcx),%rcx
  7ef309:	mov    0x10(%r15),%rdx
  7ef30d:	mov    0x258(%rdx),%rdx
  7ef314:	mov    0x1c8(%rcx),%ecx
  7ef31a:	mov    (%rdx,%rcx,8),%rcx
  7ef31e:	movzwl (%r12),%edx
  7ef323:	mov    %rcx,(%rax,%rdx,8)
  7ef327:	mov    0x28(%rsp),%rax
  7ef32c:	lea    0x4(%rax),%rcx
  7ef330:	add    $0x6,%rax
  7ef334:	mov    %rax,%r12
  7ef337:	movzwl (%rcx),%eax
  7ef33a:	mov    %r12,0x28(%rsp)
  7ef33f:	mov    %eax,%r13d
  7ef342:	jmp    *0x0(%rbp,%r13,8)
  7ef347:	mov    0x30(%rsp),%rax
  7ef34c:	movzwl 0x2(%r12),%ecx
  7ef352:	mov    (%rax,%rcx,8),%rcx
  7ef356:	movzwl (%r12),%edx
  7ef35b:	mov    %rcx,(%rax,%rdx,8)
  7ef35f:	mov    0x28(%rsp),%rax
  7ef364:	lea    0x4(%rax),%rcx
  7ef368:	add    $0x6,%rax
  7ef36c:	mov    %rax,%r12
  7ef36f:	movzwl (%rcx),%eax
  7ef372:	mov    %r12,0x28(%rsp)
  7ef377:	mov    %eax,%r13d
  7ef37a:	jmp    *0x0(%rbp,%r13,8)
  7ef37f:	mov    0x30(%rsp),%rax
  7ef384:	movzwl 0x2(%r12),%ecx
  7ef38a:	mov    (%rax,%rcx,8),%rcx
  7ef38e:	movzwl 0x4(%r12),%edx
  7ef394:	xor    %esi,%esi
  7ef396:	cmp    (%rax,%rdx,8),%rcx
  7ef39a:	sete   %cl
  7ef39d:	mov    %cl,%sil
  7ef3a0:	mov    %esi,%ecx
  7ef3a2:	movzwl (%r12),%edx
  7ef3a7:	mov    %rcx,(%rax,%rdx,8)
  7ef3ab:	mov    0x28(%rsp),%rax
  7ef3b0:	lea    0x6(%rax),%rcx
  7ef3b4:	add    $0x8,%rax
  7ef3b8:	mov    %rax,%r12
  7ef3bb:	movzwl (%rcx),%eax
  7ef3be:	mov    %r12,0x28(%rsp)
  7ef3c3:	mov    %eax,%r13d
  7ef3c6:	jmp    *0x0(%rbp,%r13,8)
  7ef3cb:	mov    0x30(%rsp),%rcx
  7ef3d0:	movzwl (%r12),%eax
  7ef3d5:	mov    (%rcx,%rax,8),%r13
  7ef3d9:	testb  $0x1,0xc(%r13)
  7ef3de:	mov    0x10(%r13),%rsi
  7ef3e2:	jne    7ef4ac <MVM_interp_run@@Base+0x564c>
  7ef3e8:	mov    0x10(%rsi),%rax
  7ef3ec:	mov    0x28(%rax),%rbx
  7ef3f0:	movzwl 0x2(%r12),%eax
  7ef3f6:	mov    (%rcx,%rax,8),%r8
  7ef3fa:	mov    0x38(%rsp),%rax
  7ef3ff:	mov    0x4(%r12),%edx
  7ef404:	mov    0x70(%rax),%rdi
  7ef408:	mov    (%rdi,%rdx,8),%r9
  7ef40c:	test   %r9,%r9
  7ef40f:	jne    7ef43d <MVM_interp_run@@Base+0x55dd>
  7ef411:	mov    %r15,%rdi
  7ef414:	mov    %rsi,%r14
  7ef417:	mov    %rax,%rsi
  7ef41a:	mov    %r8,%r15
  7ef41d:	vzeroupper
  7ef420:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7ef425:	mov    %r15,%r8
  7ef428:	mov    0x40(%rsp),%r15
  7ef42d:	mov    %r14,%rsi
  7ef430:	mov    0x28(%rsp),%r12
  7ef435:	mov    0x30(%rsp),%rcx
  7ef43a:	mov    %rax,%r9
  7ef43d:	mov    %rcx,%rax
  7ef440:	lea    0x18(%r13),%rcx
  7ef444:	movswq 0xa(%r12),%rdx
  7ef44a:	movzwl 0x8(%r12),%edi
  7ef450:	mov    (%rax,%rdi,8),%rax
  7ef454:	mov    %rsp,%rdi
  7ef457:	mov    %rax,0x8(%rdi)
  7ef45b:	mov    %rdx,(%rdi)
  7ef45e:	movl   $0x4,0x10(%rdi)
  7ef465:	mov    %r15,%rdi
  7ef468:	mov    %r13,%rdx
  7ef46b:	vzeroupper
  7ef46e:	call   *%rbx
  7ef470:	cmpl   $0x0,0x0(%r13)
  7ef475:	je     7ef48c <MVM_interp_run@@Base+0x562c>
  7ef477:	mov    0x10(%r13),%rax
  7ef47b:	testb  $0x40,0x26(%rax)
  7ef47f:	jne    7ef48c <MVM_interp_run@@Base+0x562c>
  7ef481:	mov    %r15,%rdi
  7ef484:	mov    %r13,%rsi
  7ef487:	call   9d19d0 <MVM_sc_wb_hit_obj@plt>
  7ef48c:	mov    0x28(%rsp),%rax
  7ef491:	lea    0xc(%rax),%rcx
  7ef495:	add    $0xe,%rax
  7ef499:	mov    %rax,%r12
  7ef49c:	movzwl (%rcx),%eax
  7ef49f:	mov    %r12,0x28(%rsp)
  7ef4a4:	mov    %eax,%r13d
  7ef4a7:	jmp    *0x0(%rbp,%r13,8)
  7ef4ac:	mov    0x98(%rsi),%rax
  7ef4b3:	test   %rax,%rax
  7ef4b6:	lea    -0x419ccf(%rip),%rdx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7ef4bd:	cmovne %rax,%rdx
  7ef4c1:	lea    -0x463cb7(%rip),%rsi        # 38b811 <MVM_running_threads_context@@Base+0x34b7e9>
  7ef4c8:	xor    %eax,%eax
  7ef4ca:	mov    %r15,%rdi
  7ef4cd:	vzeroupper
  7ef4d0:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7ef4d5:	data16 cs nopw 0x0(%rax,%rax,1)
  7ef4e0:	mov    0x30(%rsp),%rcx
  7ef4e5:	movzwl (%r12),%eax
  7ef4ea:	mov    (%rcx,%rax,8),%r13
  7ef4ee:	testb  $0x1,0xc(%r13)
  7ef4f3:	mov    0x10(%r13),%rsi
  7ef4f7:	jne    7ef4ac <MVM_interp_run@@Base+0x564c>
  7ef4f9:	mov    0x10(%rsi),%rax
  7ef4fd:	mov    0x28(%rax),%rbx
  7ef501:	movzwl 0x2(%r12),%eax
  7ef507:	mov    (%rcx,%rax,8),%r8
  7ef50b:	mov    0x38(%rsp),%rax
  7ef510:	mov    0x4(%r12),%edx
  7ef515:	mov    0x70(%rax),%rdi
  7ef519:	mov    (%rdi,%rdx,8),%r9
  7ef51d:	test   %r9,%r9
  7ef520:	jne    7ef54e <MVM_interp_run@@Base+0x56ee>
  7ef522:	mov    %r15,%rdi
  7ef525:	mov    %rsi,%r14
  7ef528:	mov    %rax,%rsi
  7ef52b:	mov    %r8,%r15
  7ef52e:	vzeroupper
  7ef531:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7ef536:	mov    %r15,%r8
  7ef539:	mov    0x40(%rsp),%r15
  7ef53e:	mov    %r14,%rsi
  7ef541:	mov    0x28(%rsp),%r12
  7ef546:	mov    0x30(%rsp),%rcx
  7ef54b:	mov    %rax,%r9
  7ef54e:	mov    %rcx,%rax
  7ef551:	lea    0x18(%r13),%rcx
  7ef555:	movswq 0xa(%r12),%rdx
  7ef55b:	movzwl 0x8(%r12),%edi
  7ef561:	mov    (%rax,%rdi,8),%rax
  7ef565:	mov    %rsp,%rdi
  7ef568:	mov    %rax,0x8(%rdi)
  7ef56c:	mov    %rdx,(%rdi)
  7ef56f:	movl   $0x14,0x10(%rdi)
  7ef576:	mov    %r15,%rdi
  7ef579:	mov    %r13,%rdx
  7ef57c:	vzeroupper
  7ef57f:	call   *%rbx
  7ef581:	cmpl   $0x0,0x0(%r13)
  7ef586:	je     7ef59d <MVM_interp_run@@Base+0x573d>
  7ef588:	mov    0x10(%r13),%rax
  7ef58c:	testb  $0x40,0x26(%rax)
  7ef590:	jne    7ef59d <MVM_interp_run@@Base+0x573d>
  7ef592:	mov    %r15,%rdi
  7ef595:	mov    %r13,%rsi
  7ef598:	call   9d19d0 <MVM_sc_wb_hit_obj@plt>
  7ef59d:	mov    0x28(%rsp),%rax
  7ef5a2:	lea    0xc(%rax),%rcx
  7ef5a6:	add    $0xe,%rax
  7ef5aa:	mov    %rax,%r12
  7ef5ad:	movzwl (%rcx),%eax
  7ef5b0:	mov    %r12,0x28(%rsp)
  7ef5b5:	mov    %eax,%r13d
  7ef5b8:	jmp    *0x0(%rbp,%r13,8)
  7ef5bd:	mov    0x30(%rsp),%rcx
  7ef5c2:	movzwl (%r12),%eax
  7ef5c7:	mov    (%rcx,%rax,8),%r13
  7ef5cb:	testb  $0x1,0xc(%r13)
  7ef5d0:	mov    0x10(%r13),%rsi
  7ef5d4:	jne    7ef4ac <MVM_interp_run@@Base+0x564c>
  7ef5da:	mov    0x10(%rsi),%rax
  7ef5de:	mov    0x28(%rax),%rbx
  7ef5e2:	movzwl 0x2(%r12),%eax
  7ef5e8:	mov    (%rcx,%rax,8),%r8
  7ef5ec:	mov    0x38(%rsp),%rax
  7ef5f1:	mov    0x4(%r12),%edx
  7ef5f6:	mov    0x70(%rax),%rdi
  7ef5fa:	mov    (%rdi,%rdx,8),%r9
  7ef5fe:	test   %r9,%r9
  7ef601:	jne    7ef62f <MVM_interp_run@@Base+0x57cf>
  7ef603:	mov    %r15,%rdi
  7ef606:	mov    %rsi,%r14
  7ef609:	mov    %rax,%rsi
  7ef60c:	mov    %r8,%r15
  7ef60f:	vzeroupper
  7ef612:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7ef617:	mov    %r15,%r8
  7ef61a:	mov    0x40(%rsp),%r15
  7ef61f:	mov    %r14,%rsi
  7ef622:	mov    0x28(%rsp),%r12
  7ef627:	mov    0x30(%rsp),%rcx
  7ef62c:	mov    %rax,%r9
  7ef62f:	mov    %rcx,%rax
  7ef632:	lea    0x18(%r13),%rcx
  7ef636:	movswq 0xa(%r12),%rdx
  7ef63c:	movzwl 0x8(%r12),%edi
  7ef642:	mov    (%rax,%rdi,8),%rax
  7ef646:	mov    %rsp,%rdi
  7ef649:	mov    %rax,0x8(%rdi)
  7ef64d:	mov    %rdx,(%rdi)
  7ef650:	movl   $0x6,0x10(%rdi)
  7ef657:	jmp    7ef465 <MVM_interp_run@@Base+0x5605>
  7ef65c:	mov    0x30(%rsp),%rax
  7ef661:	movzwl (%r12),%ecx
  7ef666:	mov    (%rax,%rcx,8),%r13
  7ef66a:	testb  $0x1,0xc(%r13)
  7ef66f:	mov    0x10(%r13),%rbp
  7ef673:	jne    7ef7e2 <MVM_interp_run@@Base+0x5982>
  7ef679:	mov    0x10(%rbp),%rcx
  7ef67d:	mov    0x28(%rcx),%rbx
  7ef681:	movzwl 0x2(%r12),%ecx
  7ef687:	mov    (%rax,%rcx,8),%r14
  7ef68b:	mov    0x38(%rsp),%rsi
  7ef690:	mov    0x4(%r12),%ecx
  7ef695:	mov    0x70(%rsi),%rdx
  7ef699:	mov    (%rdx,%rcx,8),%r9
  7ef69d:	test   %r9,%r9
  7ef6a0:	jne    7ef6bc <MVM_interp_run@@Base+0x585c>
  7ef6a2:	mov    %ecx,%edx
  7ef6a4:	mov    %r15,%rdi
  7ef6a7:	vzeroupper
  7ef6aa:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7ef6af:	mov    %rax,%r9
  7ef6b2:	mov    0x28(%rsp),%r12
  7ef6b7:	mov    0x30(%rsp),%rax
  7ef6bc:	lea    0x18(%r13),%rcx
  7ef6c0:	movswq 0xa(%r12),%rdx
  7ef6c6:	movzwl 0x8(%r12),%esi
  7ef6cc:	mov    (%rax,%rsi,8),%rax
  7ef6d0:	mov    %rsp,%rsi
  7ef6d3:	mov    %rax,0x8(%rsi)
  7ef6d7:	mov    %rdx,(%rsi)
  7ef6da:	movl   $0x7,0x10(%rsi)
  7ef6e1:	mov    %r15,%rdi
  7ef6e4:	mov    %rbp,%rsi
  7ef6e7:	mov    %r13,%rdx
  7ef6ea:	mov    %r14,%r8
  7ef6ed:	vzeroupper
  7ef6f0:	call   *%rbx
  7ef6f2:	cmpl   $0x0,0x0(%r13)
  7ef6f7:	je     7ef735 <MVM_interp_run@@Base+0x58d5>
  7ef6f9:	mov    0x10(%r13),%rax
  7ef6fd:	testb  $0x40,0x26(%rax)
  7ef701:	jne    7ef735 <MVM_interp_run@@Base+0x58d5>
  7ef703:	mov    %r15,%rdi
  7ef706:	mov    %r13,%rsi
  7ef709:	call   9d19d0 <MVM_sc_wb_hit_obj@plt>
  7ef70e:	mov    0x28(%rsp),%rax
  7ef713:	lea    0xc(%rax),%rcx
  7ef717:	add    $0xe,%rax
  7ef71b:	mov    %rax,%r12
  7ef71e:	lea    0x1e54eb(%rip),%rbp        # 9d4c10 <MVM_zig_repr_ops@@Base+0xc48>
  7ef725:	movzwl (%rcx),%eax
  7ef728:	mov    %r12,0x28(%rsp)
  7ef72d:	mov    %eax,%r13d
  7ef730:	jmp    *0x0(%rbp,%r13,8)
  7ef735:	mov    0x28(%rsp),%rax
  7ef73a:	lea    0xc(%rax),%rcx
  7ef73e:	add    $0xe,%rax
  7ef742:	mov    %rax,%r12
  7ef745:	lea    0x1e54c4(%rip),%rbp        # 9d4c10 <MVM_zig_repr_ops@@Base+0xc48>
  7ef74c:	movzwl (%rcx),%eax
  7ef74f:	mov    %r12,0x28(%rsp)
  7ef754:	mov    %eax,%r13d
  7ef757:	jmp    *0x0(%rbp,%r13,8)
  7ef75c:	mov    0x30(%rsp),%rax
  7ef761:	movzwl (%r12),%ecx
  7ef766:	mov    (%rax,%rcx,8),%r13
  7ef76a:	testb  $0x1,0xc(%r13)
  7ef76f:	mov    0x10(%r13),%rbp
  7ef773:	jne    7ef7e2 <MVM_interp_run@@Base+0x5982>
  7ef775:	mov    0x10(%rbp),%rcx
  7ef779:	mov    0x28(%rcx),%rbx
  7ef77d:	movzwl 0x2(%r12),%ecx
  7ef783:	mov    (%rax,%rcx,8),%r14
  7ef787:	mov    0x38(%rsp),%rsi
  7ef78c:	mov    0x4(%r12),%ecx
  7ef791:	mov    0x70(%rsi),%rdx
  7ef795:	mov    (%rdx,%rcx,8),%r9
  7ef799:	test   %r9,%r9
  7ef79c:	jne    7ef7b8 <MVM_interp_run@@Base+0x5958>
  7ef79e:	mov    %ecx,%edx
  7ef7a0:	mov    %r15,%rdi
  7ef7a3:	vzeroupper
  7ef7a6:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7ef7ab:	mov    %rax,%r9
  7ef7ae:	mov    0x28(%rsp),%r12
  7ef7b3:	mov    0x30(%rsp),%rax
  7ef7b8:	lea    0x18(%r13),%rcx
  7ef7bc:	movswq 0xa(%r12),%rdx
  7ef7c2:	movzwl 0x8(%r12),%esi
  7ef7c8:	mov    (%rax,%rsi,8),%rax
  7ef7cc:	mov    %rsp,%rsi
  7ef7cf:	mov    %rax,0x8(%rsi)
  7ef7d3:	mov    %rdx,(%rsi)
  7ef7d6:	movl   $0x8,0x10(%rsi)
  7ef7dd:	jmp    7ef6e1 <MVM_interp_run@@Base+0x5881>
  7ef7e2:	mov    0x98(%rbp),%rax
  7ef7e9:	jmp    7ef4b3 <MVM_interp_run@@Base+0x5653>
  7ef7ee:	mov    0x30(%rsp),%rax
  7ef7f3:	movzwl (%r12),%ecx
  7ef7f8:	mov    (%rax,%rcx,8),%r14
  7ef7fc:	testb  $0x1,0xc(%r14)
  7ef801:	mov    0x10(%r14),%rsi
  7ef805:	jne    7ef4ac <MVM_interp_run@@Base+0x564c>
  7ef80b:	mov    0x10(%rsi),%r10
  7ef80f:	lea    0x18(%r14),%rcx
  7ef813:	movzwl 0x2(%r12),%edx
  7ef819:	mov    (%rax,%rdx,8),%r8
  7ef81d:	movzwl 0x4(%r12),%edx
  7ef823:	mov    (%rax,%rdx,8),%r9
  7ef827:	movzwl 0x6(%r12),%edx
  7ef82d:	mov    (%rax,%rdx,8),%rax
  7ef831:	mov    %rsp,%rdx
  7ef834:	mov    %rax,0x8(%rdx)
  7ef838:	movl   $0x4,0x10(%rdx)
  7ef83f:	movq   $0xffffffffffffffff,(%rdx)
  7ef846:	mov    %r15,%rdi
  7ef849:	mov    %r14,%rdx
  7ef84c:	vzeroupper
  7ef84f:	call   *0x28(%r10)
  7ef853:	cmpl   $0x0,(%r14)
  7ef857:	je     7ef86e <MVM_interp_run@@Base+0x5a0e>
  7ef859:	mov    0x10(%r14),%rax
  7ef85d:	testb  $0x40,0x26(%rax)
  7ef861:	jne    7ef86e <MVM_interp_run@@Base+0x5a0e>
  7ef863:	mov    %r15,%rdi
  7ef866:	mov    %r14,%rsi
  7ef869:	call   9d19d0 <MVM_sc_wb_hit_obj@plt>
  7ef86e:	mov    0x28(%rsp),%rax
  7ef873:	lea    0x8(%rax),%rcx
  7ef877:	add    $0xa,%rax
  7ef87b:	mov    %rax,%r12
  7ef87e:	movzwl (%rcx),%eax
  7ef881:	mov    %r12,0x28(%rsp)
  7ef886:	mov    %eax,%r13d
  7ef889:	jmp    *0x0(%rbp,%r13,8)
  7ef88e:	xchg   %ax,%ax
  7ef890:	mov    0x30(%rsp),%rax
  7ef895:	movzwl (%r12),%ecx
  7ef89a:	mov    (%rax,%rcx,8),%r14
  7ef89e:	testb  $0x1,0xc(%r14)
  7ef8a3:	mov    0x10(%r14),%rsi
  7ef8a7:	jne    7ef4ac <MVM_interp_run@@Base+0x564c>
  7ef8ad:	mov    0x10(%rsi),%r10
  7ef8b1:	lea    0x18(%r14),%rcx
  7ef8b5:	movzwl 0x2(%r12),%edx
  7ef8bb:	mov    (%rax,%rdx,8),%r8
  7ef8bf:	movzwl 0x4(%r12),%edx
  7ef8c5:	mov    (%rax,%rdx,8),%r9
  7ef8c9:	movzwl 0x6(%r12),%edx
  7ef8cf:	mov    (%rax,%rdx,8),%rax
  7ef8d3:	mov    %rsp,%rdx
  7ef8d6:	mov    %rax,0x8(%rdx)
  7ef8da:	movl   $0x14,0x10(%rdx)
  7ef8e1:	movq   $0xffffffffffffffff,(%rdx)
  7ef8e8:	mov    %r15,%rdi
  7ef8eb:	mov    %r14,%rdx
  7ef8ee:	vzeroupper
  7ef8f1:	call   *0x28(%r10)
  7ef8f5:	cmpl   $0x0,(%r14)
  7ef8f9:	je     7ef910 <MVM_interp_run@@Base+0x5ab0>
  7ef8fb:	mov    0x10(%r14),%rax
  7ef8ff:	testb  $0x40,0x26(%rax)
  7ef903:	jne    7ef910 <MVM_interp_run@@Base+0x5ab0>
  7ef905:	mov    %r15,%rdi
  7ef908:	mov    %r14,%rsi
  7ef90b:	call   9d19d0 <MVM_sc_wb_hit_obj@plt>
  7ef910:	mov    0x28(%rsp),%rax
  7ef915:	lea    0x8(%rax),%rcx
  7ef919:	add    $0xa,%rax
  7ef91d:	mov    %rax,%r12
  7ef920:	movzwl (%rcx),%eax
  7ef923:	mov    %r12,0x28(%rsp)
  7ef928:	mov    %eax,%r13d
  7ef92b:	jmp    *0x0(%rbp,%r13,8)
  7ef930:	mov    0x30(%rsp),%rax
  7ef935:	movzwl (%r12),%ecx
  7ef93a:	mov    (%rax,%rcx,8),%r14
  7ef93e:	testb  $0x1,0xc(%r14)
  7ef943:	mov    0x10(%r14),%rsi
  7ef947:	jne    7ef4ac <MVM_interp_run@@Base+0x564c>
  7ef94d:	mov    0x10(%rsi),%r10
  7ef951:	lea    0x18(%r14),%rcx
  7ef955:	movzwl 0x2(%r12),%edx
  7ef95b:	mov    (%rax,%rdx,8),%r8
  7ef95f:	movzwl 0x4(%r12),%edx
  7ef965:	mov    (%rax,%rdx,8),%r9
  7ef969:	movzwl 0x6(%r12),%edx
  7ef96f:	mov    (%rax,%rdx,8),%rax
  7ef973:	mov    %rsp,%rdx
  7ef976:	mov    %rax,0x8(%rdx)
  7ef97a:	movl   $0x6,0x10(%rdx)
  7ef981:	jmp    7ef83f <MVM_interp_run@@Base+0x59df>
  7ef986:	mov    0x30(%rsp),%rax
  7ef98b:	movzwl (%r12),%ecx
  7ef990:	mov    (%rax,%rcx,8),%r14
  7ef994:	testb  $0x1,0xc(%r14)
  7ef999:	mov    0x10(%r14),%rsi
  7ef99d:	jne    7ef4ac <MVM_interp_run@@Base+0x564c>
  7ef9a3:	mov    0x10(%rsi),%r10
  7ef9a7:	lea    0x18(%r14),%rcx
  7ef9ab:	movzwl 0x2(%r12),%edx
  7ef9b1:	mov    (%rax,%rdx,8),%r8
  7ef9b5:	movzwl 0x4(%r12),%edx
  7ef9bb:	mov    (%rax,%rdx,8),%r9
  7ef9bf:	movzwl 0x6(%r12),%edx
  7ef9c5:	mov    (%rax,%rdx,8),%rax
  7ef9c9:	mov    %rsp,%rdx
  7ef9cc:	mov    %rax,0x8(%rdx)
  7ef9d0:	movl   $0x7,0x10(%rdx)
  7ef9d7:	jmp    7ef83f <MVM_interp_run@@Base+0x59df>
  7ef9dc:	mov    0x30(%rsp),%rax
  7ef9e1:	movzwl (%r12),%ecx
  7ef9e6:	mov    (%rax,%rcx,8),%r14
  7ef9ea:	testb  $0x1,0xc(%r14)
  7ef9ef:	mov    0x10(%r14),%rsi
  7ef9f3:	jne    7ef4ac <MVM_interp_run@@Base+0x564c>
  7ef9f9:	mov    0x10(%rsi),%r10
  7ef9fd:	lea    0x18(%r14),%rcx
  7efa01:	movzwl 0x2(%r12),%edx
  7efa07:	mov    (%rax,%rdx,8),%r8
  7efa0b:	movzwl 0x4(%r12),%edx
  7efa11:	mov    (%rax,%rdx,8),%r9
  7efa15:	movzwl 0x6(%r12),%edx
  7efa1b:	mov    (%rax,%rdx,8),%rax
  7efa1f:	mov    %rsp,%rdx
  7efa22:	mov    %rax,0x8(%rdx)
  7efa26:	movl   $0x8,0x10(%rdx)
  7efa2d:	jmp    7ef83f <MVM_interp_run@@Base+0x59df>
  7efa32:	mov    0x30(%rsp),%rax
  7efa37:	movzwl 0x2(%r12),%ecx
  7efa3d:	mov    (%rax,%rcx,8),%r13
  7efa41:	testb  $0x1,0xc(%r13)
  7efa46:	mov    0x10(%r13),%rbp
  7efa4a:	jne    7efaef <MVM_interp_run@@Base+0x5c8f>
  7efa50:	mov    0x10(%rbp),%rcx
  7efa54:	mov    0x20(%rcx),%rbx
  7efa58:	movzwl 0x4(%r12),%ecx
  7efa5e:	mov    (%rax,%rcx,8),%r14
  7efa62:	mov    0x38(%rsp),%rsi
  7efa67:	mov    0x6(%r12),%ecx
  7efa6c:	mov    0x70(%rsi),%rdx
  7efa70:	mov    (%rdx,%rcx,8),%r9
  7efa74:	test   %r9,%r9
  7efa77:	jne    7efa93 <MVM_interp_run@@Base+0x5c33>
  7efa79:	mov    %ecx,%edx
  7efa7b:	mov    %r15,%rdi
  7efa7e:	vzeroupper
  7efa81:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7efa86:	mov    %rax,%r9
  7efa89:	mov    0x28(%rsp),%r12
  7efa8e:	mov    0x30(%rsp),%rax
  7efa93:	lea    0x18(%r13),%rcx
  7efa97:	movswq 0xa(%r12),%rdx
  7efa9d:	movzwl (%r12),%esi
  7efaa2:	lea    (%rax,%rsi,8),%rax
  7efaa6:	mov    %rsp,%rsi
  7efaa9:	mov    %rax,0x8(%rsi)
  7efaad:	mov    %rdx,(%rsi)
  7efab0:	movl   $0x4,0x10(%rsi)
  7efab7:	mov    %r15,%rdi
  7efaba:	mov    %rbp,%rsi
  7efabd:	mov    %r13,%rdx
  7efac0:	mov    %r14,%r8
  7efac3:	vzeroupper
  7efac6:	call   *%rbx
  7efac8:	mov    0x28(%rsp),%rax
  7efacd:	lea    0xc(%rax),%rcx
  7efad1:	add    $0xe,%rax
  7efad5:	mov    %rax,%r12
  7efad8:	lea    0x1e5131(%rip),%rbp        # 9d4c10 <MVM_zig_repr_ops@@Base+0xc48>
  7efadf:	movzwl (%rcx),%eax
  7efae2:	mov    %r12,0x28(%rsp)
  7efae7:	mov    %eax,%r13d
  7efaea:	jmp    *0x0(%rbp,%r13,8)
  7efaef:	mov    0x98(%rbp),%rax
  7efaf6:	test   %rax,%rax
  7efaf9:	lea    -0x41a312(%rip),%rdx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7efb00:	cmovne %rax,%rdx
  7efb04:	lea    -0x464342(%rip),%rsi        # 38b7c9 <MVM_running_threads_context@@Base+0x34b7a1>
  7efb0b:	jmp    7ef4c8 <MVM_interp_run@@Base+0x5668>
  7efb10:	mov    0x30(%rsp),%rax
  7efb15:	movzwl 0x2(%r12),%ecx
  7efb1b:	mov    (%rax,%rcx,8),%r13
  7efb1f:	testb  $0x1,0xc(%r13)
  7efb24:	mov    0x10(%r13),%rbp
  7efb28:	jne    7efaef <MVM_interp_run@@Base+0x5c8f>
  7efb2a:	mov    0x10(%rbp),%rcx
  7efb2e:	mov    0x20(%rcx),%rbx
  7efb32:	movzwl 0x4(%r12),%ecx
  7efb38:	mov    (%rax,%rcx,8),%r14
  7efb3c:	mov    0x38(%rsp),%rsi
  7efb41:	mov    0x6(%r12),%ecx
  7efb46:	mov    0x70(%rsi),%rdx
  7efb4a:	mov    (%rdx,%rcx,8),%r9
  7efb4e:	test   %r9,%r9
  7efb51:	jne    7efb6d <MVM_interp_run@@Base+0x5d0d>
  7efb53:	mov    %ecx,%edx
  7efb55:	mov    %r15,%rdi
  7efb58:	vzeroupper
  7efb5b:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7efb60:	mov    %rax,%r9
  7efb63:	mov    0x28(%rsp),%r12
  7efb68:	mov    0x30(%rsp),%rax
  7efb6d:	lea    0x18(%r13),%rcx
  7efb71:	movswq 0xa(%r12),%rdx
  7efb77:	movzwl (%r12),%esi
  7efb7c:	lea    (%rax,%rsi,8),%rax
  7efb80:	mov    %rsp,%rsi
  7efb83:	mov    %rax,0x8(%rsi)
  7efb87:	mov    %rdx,(%rsi)
  7efb8a:	movl   $0x14,0x10(%rsi)
  7efb91:	mov    %r15,%rdi
  7efb94:	mov    %rbp,%rsi
  7efb97:	mov    %r13,%rdx
  7efb9a:	mov    %r14,%r8
  7efb9d:	vzeroupper
  7efba0:	call   *%rbx
  7efba2:	mov    0x28(%rsp),%rax
  7efba7:	lea    0xc(%rax),%rcx
  7efbab:	add    $0xe,%rax
  7efbaf:	mov    %rax,%r12
  7efbb2:	lea    0x1e5057(%rip),%rbp        # 9d4c10 <MVM_zig_repr_ops@@Base+0xc48>
  7efbb9:	movzwl (%rcx),%eax
  7efbbc:	mov    %r12,0x28(%rsp)
  7efbc1:	mov    %eax,%r13d
  7efbc4:	jmp    *0x0(%rbp,%r13,8)
  7efbc9:	nopl   0x0(%rax)
  7efbd0:	mov    0x30(%rsp),%rcx
  7efbd5:	movzwl 0x2(%r12),%eax
  7efbdb:	mov    (%rcx,%rax,8),%rdx
  7efbdf:	testb  $0x1,0xc(%rdx)
  7efbe3:	mov    0x10(%rdx),%rsi
  7efbe7:	jne    7efc9c <MVM_interp_run@@Base+0x5e3c>
  7efbed:	mov    0x10(%rsi),%rax
  7efbf1:	mov    0x20(%rax),%rbx
  7efbf5:	movzwl 0x4(%r12),%eax
  7efbfb:	mov    (%rcx,%rax,8),%r8
  7efbff:	mov    0x38(%rsp),%rax
  7efc04:	mov    0x6(%r12),%edi
  7efc09:	mov    0x70(%rax),%r9
  7efc0d:	mov    (%r9,%rdi,8),%r9
  7efc11:	test   %r9,%r9
  7efc14:	jne    7efc4c <MVM_interp_run@@Base+0x5dec>
  7efc16:	mov    %edi,%ecx
  7efc18:	mov    %r15,%rdi
  7efc1b:	mov    %rsi,%r14
  7efc1e:	mov    %rax,%rsi
  7efc21:	mov    %rdx,%r15
  7efc24:	mov    %ecx,%edx
  7efc26:	mov    %r8,%r12
  7efc29:	vzeroupper
  7efc2c:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7efc31:	mov    %r12,%r8
  7efc34:	mov    %r14,%rsi
  7efc37:	mov    %r15,%rdx
  7efc3a:	mov    0x40(%rsp),%r15
  7efc3f:	mov    0x28(%rsp),%r12
  7efc44:	mov    0x30(%rsp),%rcx
  7efc49:	mov    %rax,%r9
  7efc4c:	mov    %rcx,%rax
  7efc4f:	lea    0x18(%rdx),%rcx
  7efc53:	movswq 0xa(%r12),%rdi
  7efc59:	movzwl (%r12),%r10d
  7efc5e:	lea    (%rax,%r10,8),%rax
  7efc62:	mov    %rsp,%r10
  7efc65:	mov    %rax,0x8(%r10)
  7efc69:	mov    %rdi,(%r10)
  7efc6c:	movl   $0x6,0x10(%r10)
  7efc74:	mov    %r15,%rdi
  7efc77:	vzeroupper
  7efc7a:	call   *%rbx
  7efc7c:	mov    0x28(%rsp),%rax
  7efc81:	lea    0xc(%rax),%rcx
  7efc85:	add    $0xe,%rax
  7efc89:	mov    %rax,%r12
  7efc8c:	movzwl (%rcx),%eax
  7efc8f:	mov    %r12,0x28(%rsp)
  7efc94:	mov    %eax,%r13d
  7efc97:	jmp    *0x0(%rbp,%r13,8)
  7efc9c:	mov    0x98(%rsi),%rax
  7efca3:	jmp    7efaf6 <MVM_interp_run@@Base+0x5c96>
  7efca8:	mov    0x30(%rsp),%rax
  7efcad:	movzwl 0x2(%r12),%ecx
  7efcb3:	mov    (%rax,%rcx,8),%r13
  7efcb7:	testb  $0x1,0xc(%r13)
  7efcbc:	mov    0x10(%r13),%rbp
  7efcc0:	jne    7efaef <MVM_interp_run@@Base+0x5c8f>
  7efcc6:	mov    0x10(%rbp),%rcx
  7efcca:	mov    0x20(%rcx),%rbx
  7efcce:	movzwl 0x4(%r12),%ecx
  7efcd4:	mov    (%rax,%rcx,8),%r14
  7efcd8:	mov    0x38(%rsp),%rsi
  7efcdd:	mov    0x6(%r12),%ecx
  7efce2:	mov    0x70(%rsi),%rdx
  7efce6:	mov    (%rdx,%rcx,8),%r9
  7efcea:	test   %r9,%r9
  7efced:	jne    7efd09 <MVM_interp_run@@Base+0x5ea9>
  7efcef:	mov    %ecx,%edx
  7efcf1:	mov    %r15,%rdi
  7efcf4:	vzeroupper
  7efcf7:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7efcfc:	mov    %rax,%r9
  7efcff:	mov    0x28(%rsp),%r12
  7efd04:	mov    0x30(%rsp),%rax
  7efd09:	lea    0x18(%r13),%rcx
  7efd0d:	movswq 0xa(%r12),%rdx
  7efd13:	movzwl (%r12),%esi
  7efd18:	lea    (%rax,%rsi,8),%rax
  7efd1c:	mov    %rsp,%rsi
  7efd1f:	mov    %rax,0x8(%rsi)
  7efd23:	mov    %rdx,(%rsi)
  7efd26:	movl   $0x7,0x10(%rsi)
  7efd2d:	jmp    7efab7 <MVM_interp_run@@Base+0x5c57>
  7efd32:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7efd40:	mov    0x30(%rsp),%rcx
  7efd45:	movzwl 0x2(%r12),%eax
  7efd4b:	mov    (%rcx,%rax,8),%rdx
  7efd4f:	testb  $0x1,0xc(%rdx)
  7efd53:	mov    0x10(%rdx),%rsi
  7efd57:	jne    7efc9c <MVM_interp_run@@Base+0x5e3c>
  7efd5d:	mov    0x10(%rsi),%rax
  7efd61:	mov    0x20(%rax),%rbx
  7efd65:	movzwl 0x4(%r12),%eax
  7efd6b:	mov    (%rcx,%rax,8),%r8
  7efd6f:	mov    0x38(%rsp),%rax
  7efd74:	mov    0x6(%r12),%edi
  7efd79:	mov    0x70(%rax),%r9
  7efd7d:	mov    (%r9,%rdi,8),%r9
  7efd81:	test   %r9,%r9
  7efd84:	jne    7efdbc <MVM_interp_run@@Base+0x5f5c>
  7efd86:	mov    %edi,%ecx
  7efd88:	mov    %r15,%rdi
  7efd8b:	mov    %rsi,%r14
  7efd8e:	mov    %rax,%rsi
  7efd91:	mov    %rdx,%r15
  7efd94:	mov    %ecx,%edx
  7efd96:	mov    %r8,%r12
  7efd99:	vzeroupper
  7efd9c:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7efda1:	mov    %r12,%r8
  7efda4:	mov    %r14,%rsi
  7efda7:	mov    %r15,%rdx
  7efdaa:	mov    0x40(%rsp),%r15
  7efdaf:	mov    0x28(%rsp),%r12
  7efdb4:	mov    0x30(%rsp),%rcx
  7efdb9:	mov    %rax,%r9
  7efdbc:	mov    %rcx,%rax
  7efdbf:	lea    0x18(%rdx),%rcx
  7efdc3:	movswq 0xa(%r12),%rdi
  7efdc9:	movzwl (%r12),%r10d
  7efdce:	lea    (%rax,%r10,8),%rax
  7efdd2:	mov    %rsp,%r10
  7efdd5:	mov    %rax,0x8(%r10)
  7efdd9:	mov    %rdi,(%r10)
  7efddc:	movl   $0x8,0x10(%r10)
  7efde4:	mov    %r15,%rdi
  7efde7:	vzeroupper
  7efdea:	call   *%rbx
  7efdec:	mov    0x1a8(%r15),%rax
  7efdf3:	cmpq   $0x0,0x70(%rax)
  7efdf8:	jne    7ef48c <MVM_interp_run@@Base+0x562c>
  7efdfe:	cmpl   $0x0,0x94(%rax)
  7efe05:	je     7ef48c <MVM_interp_run@@Base+0x562c>
  7efe0b:	cmpq   $0x0,0x1f0(%r15)
  7efe13:	je     7ef48c <MVM_interp_run@@Base+0x562c>
  7efe19:	mov    0x30(%rsp),%rax
  7efe1e:	mov    0x28(%rsp),%rcx
  7efe23:	movzwl (%rcx),%ecx
  7efe26:	mov    (%rax,%rcx,8),%rsi
  7efe2a:	mov    %r15,%rdi
  7efe2d:	call   9d0030 <MVM_spesh_log_type@plt>
  7efe32:	mov    0x28(%rsp),%rax
  7efe37:	lea    0xc(%rax),%rcx
  7efe3b:	add    $0xe,%rax
  7efe3f:	mov    %rax,%r12
  7efe42:	movzwl (%rcx),%eax
  7efe45:	mov    %r12,0x28(%rsp)
  7efe4a:	mov    %eax,%r13d
  7efe4d:	jmp    *0x0(%rbp,%r13,8)
  7efe52:	mov    0x30(%rsp),%rax
  7efe57:	movzwl 0x2(%r12),%ecx
  7efe5d:	mov    (%rax,%rcx,8),%rdx
  7efe61:	testb  $0x1,0xc(%rdx)
  7efe65:	mov    0x10(%rdx),%rsi
  7efe69:	jne    7efc9c <MVM_interp_run@@Base+0x5e3c>
  7efe6f:	mov    0x10(%rsi),%r10
  7efe73:	lea    0x18(%rdx),%rcx
  7efe77:	movzwl 0x4(%r12),%edi
  7efe7d:	mov    (%rax,%rdi,8),%r8
  7efe81:	movzwl 0x6(%r12),%edi
  7efe87:	mov    (%rax,%rdi,8),%r9
  7efe8b:	movzwl (%r12),%edi
  7efe90:	lea    (%rax,%rdi,8),%rax
  7efe94:	mov    %rsp,%rdi
  7efe97:	mov    %rax,0x8(%rdi)
  7efe9b:	movl   $0x4,0x10(%rdi)
  7efea2:	movq   $0xffffffffffffffff,(%rdi)
  7efea9:	mov    %r15,%rdi
  7efeac:	vzeroupper
  7efeaf:	call   *0x20(%r10)
  7efeb3:	mov    0x28(%rsp),%rax
  7efeb8:	lea    0x8(%rax),%rcx
  7efebc:	add    $0xa,%rax
  7efec0:	mov    %rax,%r12
  7efec3:	movzwl (%rcx),%eax
  7efec6:	mov    %r12,0x28(%rsp)
  7efecb:	mov    %eax,%r13d
  7efece:	jmp    *0x0(%rbp,%r13,8)
  7efed3:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7efee0:	mov    0x30(%rsp),%rax
  7efee5:	movzwl 0x2(%r12),%ecx
  7efeeb:	mov    (%rax,%rcx,8),%rdx
  7efeef:	testb  $0x1,0xc(%rdx)
  7efef3:	mov    0x10(%rdx),%rsi
  7efef7:	jne    7efc9c <MVM_interp_run@@Base+0x5e3c>
  7efefd:	mov    0x10(%rsi),%r10
  7eff01:	lea    0x18(%rdx),%rcx
  7eff05:	movzwl 0x4(%r12),%edi
  7eff0b:	mov    (%rax,%rdi,8),%r8
  7eff0f:	movzwl 0x6(%r12),%edi
  7eff15:	mov    (%rax,%rdi,8),%r9
  7eff19:	movzwl (%r12),%edi
  7eff1e:	lea    (%rax,%rdi,8),%rax
  7eff22:	mov    %rsp,%rdi
  7eff25:	mov    %rax,0x8(%rdi)
  7eff29:	movl   $0x14,0x10(%rdi)
  7eff30:	movq   $0xffffffffffffffff,(%rdi)
  7eff37:	mov    %r15,%rdi
  7eff3a:	vzeroupper
  7eff3d:	call   *0x20(%r10)
  7eff41:	mov    0x28(%rsp),%rax
  7eff46:	lea    0x8(%rax),%rcx
  7eff4a:	add    $0xa,%rax
  7eff4e:	mov    %rax,%r12
  7eff51:	movzwl (%rcx),%eax
  7eff54:	mov    %r12,0x28(%rsp)
  7eff59:	mov    %eax,%r13d
  7eff5c:	jmp    *0x0(%rbp,%r13,8)
  7eff61:	mov    0x30(%rsp),%rax
  7eff66:	movzwl 0x2(%r12),%ecx
  7eff6c:	mov    (%rax,%rcx,8),%rdx
  7eff70:	testb  $0x1,0xc(%rdx)
  7eff74:	mov    0x10(%rdx),%rsi
  7eff78:	jne    7efc9c <MVM_interp_run@@Base+0x5e3c>
  7eff7e:	mov    0x10(%rsi),%r10
  7eff82:	lea    0x18(%rdx),%rcx
  7eff86:	movzwl 0x4(%r12),%edi
  7eff8c:	mov    (%rax,%rdi,8),%r8
  7eff90:	movzwl 0x6(%r12),%edi
  7eff96:	mov    (%rax,%rdi,8),%r9
  7eff9a:	movzwl (%r12),%edi
  7eff9f:	lea    (%rax,%rdi,8),%rax
  7effa3:	mov    %rsp,%rdi
  7effa6:	mov    %rax,0x8(%rdi)
  7effaa:	movl   $0x6,0x10(%rdi)
  7effb1:	jmp    7efea2 <MVM_interp_run@@Base+0x6042>
  7effb6:	mov    0x30(%rsp),%rax
  7effbb:	movzwl 0x2(%r12),%ecx
  7effc1:	mov    (%rax,%rcx,8),%rdx
  7effc5:	testb  $0x1,0xc(%rdx)
  7effc9:	mov    0x10(%rdx),%rsi
  7effcd:	jne    7efc9c <MVM_interp_run@@Base+0x5e3c>
  7effd3:	mov    0x10(%rsi),%r10
  7effd7:	lea    0x18(%rdx),%rcx
  7effdb:	movzwl 0x4(%r12),%edi
  7effe1:	mov    (%rax,%rdi,8),%r8
  7effe5:	movzwl 0x6(%r12),%edi
  7effeb:	mov    (%rax,%rdi,8),%r9
  7effef:	movzwl (%r12),%edi
  7efff4:	lea    (%rax,%rdi,8),%rax
  7efff8:	mov    %rsp,%rdi
  7efffb:	mov    %rax,0x8(%rdi)
  7effff:	movl   $0x7,0x10(%rdi)
  7f0006:	jmp    7efea2 <MVM_interp_run@@Base+0x6042>
  7f000b:	nopl   0x0(%rax,%rax,1)
  7f0010:	mov    0x30(%rsp),%rax
  7f0015:	movzwl 0x2(%r12),%ecx
  7f001b:	mov    (%rax,%rcx,8),%rdx
  7f001f:	testb  $0x1,0xc(%rdx)
  7f0023:	mov    0x10(%rdx),%rsi
  7f0027:	jne    7efc9c <MVM_interp_run@@Base+0x5e3c>
  7f002d:	mov    0x10(%rsi),%r10
  7f0031:	lea    0x18(%rdx),%rcx
  7f0035:	movzwl 0x4(%r12),%edi
  7f003b:	mov    (%rax,%rdi,8),%r8
  7f003f:	movzwl 0x6(%r12),%edi
  7f0045:	mov    (%rax,%rdi,8),%r9
  7f0049:	movzwl (%r12),%edi
  7f004e:	lea    (%rax,%rdi,8),%rax
  7f0052:	mov    %rsp,%rdi
  7f0055:	mov    %rax,0x8(%rdi)
  7f0059:	movl   $0x8,0x10(%rdi)
  7f0060:	movq   $0xffffffffffffffff,(%rdi)
  7f0067:	mov    %r15,%rdi
  7f006a:	vzeroupper
  7f006d:	call   *0x20(%r10)
  7f0071:	mov    0x1a8(%r15),%rax
  7f0078:	cmpq   $0x0,0x70(%rax)
  7f007d:	jne    7ef86e <MVM_interp_run@@Base+0x5a0e>
  7f0083:	cmpl   $0x0,0x94(%rax)
  7f008a:	je     7ef86e <MVM_interp_run@@Base+0x5a0e>
  7f0090:	cmpq   $0x0,0x1f0(%r15)
  7f0098:	je     7ef86e <MVM_interp_run@@Base+0x5a0e>
  7f009e:	mov    0x30(%rsp),%rax
  7f00a3:	mov    0x28(%rsp),%rcx
  7f00a8:	movzwl (%rcx),%ecx
  7f00ab:	mov    (%rax,%rcx,8),%rsi
  7f00af:	mov    %r15,%rdi
  7f00b2:	call   9d0030 <MVM_spesh_log_type@plt>
  7f00b7:	mov    0x28(%rsp),%rax
  7f00bc:	lea    0x8(%rax),%rcx
  7f00c0:	add    $0xa,%rax
  7f00c4:	mov    %rax,%r12
  7f00c7:	movzwl (%rcx),%eax
  7f00ca:	mov    %r12,0x28(%rsp)
  7f00cf:	mov    %eax,%r13d
  7f00d2:	jmp    *0x0(%rbp,%r13,8)
  7f00d7:	mov    0x30(%rsp),%rax
  7f00dc:	movzwl 0x2(%r12),%ecx
  7f00e2:	mov    (%rax,%rcx,8),%rdx
  7f00e6:	testb  $0x1,0xc(%rdx)
  7f00ea:	mov    0x10(%rdx),%rsi
  7f00ee:	jne    7efc9c <MVM_interp_run@@Base+0x5e3c>
  7f00f4:	mov    0x10(%rsi),%r10
  7f00f8:	add    $0x18,%rdx
  7f00fc:	movzwl 0x4(%r12),%ecx
  7f0102:	mov    (%rax,%rcx,8),%rcx
  7f0106:	movzwl 0x6(%r12),%edi
  7f010c:	mov    (%rax,%rdi,8),%r8
  7f0110:	mov    $0xffffffffffffffff,%r9
  7f0117:	mov    %r15,%rdi
  7f011a:	vzeroupper
  7f011d:	call   *0x38(%r10)
  7f0121:	mov    0x30(%rsp),%rcx
  7f0126:	mov    0x28(%rsp),%rdx
  7f012b:	movzwl (%rdx),%edx
  7f012e:	mov    %rax,(%rcx,%rdx,8)
  7f0132:	mov    0x28(%rsp),%rax
  7f0137:	lea    0x8(%rax),%rcx
  7f013b:	add    $0xa,%rax
  7f013f:	mov    %rax,%r12
  7f0142:	movzwl (%rcx),%eax
  7f0145:	mov    %r12,0x28(%rsp)
  7f014a:	mov    %eax,%r13d
  7f014d:	jmp    *0x0(%rbp,%r13,8)
  7f0152:	mov    0x30(%rsp),%rax
  7f0157:	movzwl 0x4(%r12),%ecx
  7f015d:	mov    (%rax,%rcx,8),%r14
  7f0161:	movzwl 0x2(%r12),%ecx
  7f0167:	mov    (%rax,%rcx,8),%r12
  7f016b:	mov    %r15,%rdi
  7f016e:	mov    %r14,%rsi
  7f0171:	mov    %r12,%rdx
  7f0174:	vzeroupper
  7f0177:	call   9ccdc0 <MVM_intcache_get@plt>
  7f017c:	test   %rax,%rax
  7f017f:	jne    7f0262 <MVM_interp_run@@Base+0x6402>
  7f0185:	mov    0x10(%r14),%rsi
  7f0189:	mov    0x10(%rsi),%rax
  7f018d:	mov    %r15,%rdi
  7f0190:	call   *0x8(%rax)
  7f0193:	mov    %rax,0xa0(%rsp)
  7f019b:	mov    0x10(%rax),%rcx
  7f019f:	mov    0x10(%rcx),%rsi
  7f01a3:	mov    0x10(%rsi),%rdx
  7f01a7:	test   %rdx,%rdx
  7f01aa:	je     7f01f7 <MVM_interp_run@@Base+0x6397>
  7f01ac:	mov    0x60(%r15),%esi
  7f01b0:	cmp    $0xf,%rsi
  7f01b4:	ja     7f0218 <MVM_interp_run@@Base+0x63b8>
  7f01b6:	mov    0x70(%r15),%r8
  7f01ba:	lea    0xa0(%rsp),%r9
  7f01c2:	mov    %r9,(%r8,%rsi,8)
  7f01c6:	inc    %esi
  7f01c8:	mov    %esi,0x60(%r15)
  7f01cc:	mov    %rdx,%rdi
  7f01cf:	mov    %rcx,%rsi
  7f01d2:	mov    %rax,%rdx
  7f01d5:	mov    %rdi,%rax
  7f01d8:	lea    0x18(%rdx),%rcx
  7f01dc:	mov    %r15,%rdi
  7f01df:	call   *%rax
  7f01e1:	decl   0x60(%r15)
  7f01e5:	mov    0xa0(%rsp),%r14
  7f01ed:	mov    0x10(%r14),%rsi
  7f01f1:	mov    0x10(%rsi),%rdx
  7f01f5:	jmp    7f0200 <MVM_interp_run@@Base+0x63a0>
  7f01f7:	mov    %rsi,%rdx
  7f01fa:	mov    %rcx,%rsi
  7f01fd:	mov    %rax,%r14
  7f0200:	mov    %rdx,%rax
  7f0203:	lea    0x18(%r14),%rcx
  7f0207:	mov    %r15,%rdi
  7f020a:	mov    %r14,%rdx
  7f020d:	mov    %r12,%r8
  7f0210:	call   *0x48(%rax)
  7f0213:	mov    %r14,%rax
  7f0216:	jmp    7f0262 <MVM_interp_run@@Base+0x6402>
  7f0218:	lea    0xa0(%rsp),%rsi
  7f0220:	mov    %r15,%rdi
  7f0223:	call   7ab120 <MVMP6str_get_str@@Base+0x970>
  7f0228:	mov    0xa0(%rsp),%rdx
  7f0230:	mov    0x10(%rdx),%rsi
  7f0234:	mov    0x10(%rsi),%rax
  7f0238:	mov    0x10(%rax),%rdi
  7f023c:	jmp    7f01d5 <MVM_interp_run@@Base+0x6375>
  7f023e:	mov    0x30(%rsp),%rax
  7f0243:	movzwl 0x2(%r12),%ecx
  7f0249:	mov    (%rax,%rcx,8),%rsi
  7f024d:	movzwl 0x4(%r12),%ecx
  7f0253:	mov    (%rax,%rcx,8),%rdx
  7f0257:	mov    %r15,%rdi
  7f025a:	vzeroupper
  7f025d:	call   9cfb30 <MVM_string_equal@plt>
  7f0262:	mov    0x30(%rsp),%rcx
  7f0267:	mov    0x28(%rsp),%rdx
  7f026c:	movzwl (%rdx),%edx
  7f026f:	mov    %rax,(%rcx,%rdx,8)
  7f0273:	mov    0x28(%rsp),%rax
  7f0278:	lea    0x6(%rax),%rcx
  7f027c:	add    $0x8,%rax
  7f0280:	mov    %rax,%r12
  7f0283:	movzwl (%rcx),%eax
  7f0286:	mov    %r12,0x28(%rsp)
  7f028b:	mov    %eax,%r13d
  7f028e:	jmp    *0x0(%rbp,%r13,8)
  7f0293:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f02a0:	mov    0x30(%rsp),%rax
  7f02a5:	movzwl 0x4(%r12),%ecx
  7f02ab:	mov    (%rax,%rcx,8),%rcx
  7f02af:	movzwl 0x2(%r12),%edx
  7f02b5:	vmovsd (%rax,%rdx,8),%xmm0
  7f02ba:	vmovsd %xmm0,0x390(%rsp)
  7f02c3:	mov    0x10(%rcx),%rsi
  7f02c7:	mov    0x10(%rsi),%rax
  7f02cb:	mov    %r15,%rdi
  7f02ce:	vzeroupper
  7f02d1:	call   *0x8(%rax)
  7f02d4:	mov    %rax,0xa0(%rsp)
  7f02dc:	mov    0x10(%rax),%rcx
  7f02e0:	mov    0x10(%rcx),%rsi
  7f02e4:	mov    0x10(%rsi),%rdx
  7f02e8:	test   %rdx,%rdx
  7f02eb:	je     7f0340 <MVM_interp_run@@Base+0x64e0>
  7f02ed:	mov    0x60(%r15),%esi
  7f02f1:	cmp    $0xf,%rsi
  7f02f5:	ja     7f0393 <MVM_interp_run@@Base+0x6533>
  7f02fb:	mov    0x70(%r15),%r8
  7f02ff:	lea    0xa0(%rsp),%r9
  7f0307:	mov    %r9,(%r8,%rsi,8)
  7f030b:	inc    %esi
  7f030d:	mov    %esi,0x60(%r15)
  7f0311:	mov    %rdx,%rdi
  7f0314:	mov    %rcx,%rsi
  7f0317:	mov    %rax,%rdx
  7f031a:	mov    %rdi,%rax
  7f031d:	lea    0x18(%rdx),%rcx
  7f0321:	mov    %r15,%rdi
  7f0324:	call   *%rax
  7f0326:	decl   0x60(%r15)
  7f032a:	mov    0xa0(%rsp),%r14
  7f0332:	mov    0x10(%r14),%rsi
  7f0336:	mov    0x10(%rsi),%rdx
  7f033a:	jmp    7f0349 <MVM_interp_run@@Base+0x64e9>
  7f033c:	nopl   0x0(%rax)
  7f0340:	mov    %rsi,%rdx
  7f0343:	mov    %rcx,%rsi
  7f0346:	mov    %rax,%r14
  7f0349:	mov    %rdx,%rax
  7f034c:	lea    0x18(%r14),%rcx
  7f0350:	mov    %r15,%rdi
  7f0353:	mov    %r14,%rdx
  7f0356:	vmovsd 0x390(%rsp),%xmm0
  7f035f:	call   *0x58(%rax)
  7f0362:	mov    0x30(%rsp),%rax
  7f0367:	mov    0x28(%rsp),%rcx
  7f036c:	movzwl (%rcx),%ecx
  7f036f:	mov    %r14,(%rax,%rcx,8)
  7f0373:	mov    0x28(%rsp),%rax
  7f0378:	lea    0x6(%rax),%rcx
  7f037c:	add    $0x8,%rax
  7f0380:	mov    %rax,%r12
  7f0383:	movzwl (%rcx),%eax
  7f0386:	mov    %r12,0x28(%rsp)
  7f038b:	mov    %eax,%r13d
  7f038e:	jmp    *0x0(%rbp,%r13,8)
  7f0393:	lea    0xa0(%rsp),%rsi
  7f039b:	mov    %r15,%rdi
  7f039e:	call   7ab120 <MVMP6str_get_str@@Base+0x970>
  7f03a3:	mov    0xa0(%rsp),%rdx
  7f03ab:	mov    0x10(%rdx),%rsi
  7f03af:	mov    0x10(%rsi),%rax
  7f03b3:	mov    0x10(%rax),%rdi
  7f03b7:	jmp    7f031a <MVM_interp_run@@Base+0x64ba>
  7f03bc:	mov    0x30(%rsp),%rax
  7f03c1:	movzwl 0x4(%r12),%ecx
  7f03c7:	mov    (%rax,%rcx,8),%rsi
  7f03cb:	movzwl 0x2(%r12),%ecx
  7f03d1:	mov    (%rax,%rcx,8),%rdx
  7f03d5:	mov    %r15,%rdi
  7f03d8:	vzeroupper
  7f03db:	call   9cfe10 <MVM_repr_box_str@plt>
  7f03e0:	jmp    7f0262 <MVM_interp_run@@Base+0x6402>
  7f03e5:	mov    0x30(%rsp),%rax
  7f03ea:	movzwl 0x2(%r12),%ecx
  7f03f0:	mov    (%rax,%rcx,8),%rdx
  7f03f4:	testb  $0x1,0xc(%rdx)
  7f03f8:	mov    0x10(%rdx),%rsi
  7f03fc:	jne    7f0414 <MVM_interp_run@@Base+0x65b4>
  7f03fe:	mov    0x10(%rsi),%rax
  7f0402:	lea    0x18(%rdx),%rcx
  7f0406:	mov    %r15,%rdi
  7f0409:	vzeroupper
  7f040c:	call   *0x50(%rax)
  7f040f:	jmp    7ef194 <MVM_interp_run@@Base+0x5334>
  7f0414:	mov    0x98(%rsi),%rax
  7f041b:	test   %rax,%rax
  7f041e:	lea    -0x41ac37(%rip),%rdx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7f0425:	cmovne %rax,%rdx
  7f0429:	lea    -0x42c5bd(%rip),%rsi        # 3c3e73 <MVM_running_threads_context@@Base+0x383e4b>
  7f0430:	jmp    7ef4c8 <MVM_interp_run@@Base+0x5668>
  7f0435:	mov    0x30(%rsp),%rax
  7f043a:	movzwl 0x2(%r12),%ecx
  7f0440:	mov    (%rax,%rcx,8),%rdx
  7f0444:	testb  $0x1,0xc(%rdx)
  7f0448:	mov    0x10(%rdx),%rsi
  7f044c:	jne    7f0491 <MVM_interp_run@@Base+0x6631>
  7f044e:	mov    0x10(%rsi),%rax
  7f0452:	lea    0x18(%rdx),%rcx
  7f0456:	mov    %r15,%rdi
  7f0459:	vzeroupper
  7f045c:	call   *0x60(%rax)
  7f045f:	mov    0x30(%rsp),%rax
  7f0464:	mov    0x28(%rsp),%rcx
  7f0469:	movzwl (%rcx),%ecx
  7f046c:	vmovsd %xmm0,(%rax,%rcx,8)
  7f0471:	mov    0x28(%rsp),%rax
  7f0476:	lea    0x4(%rax),%rcx
  7f047a:	add    $0x6,%rax
  7f047e:	mov    %rax,%r12
  7f0481:	movzwl (%rcx),%eax
  7f0484:	mov    %r12,0x28(%rsp)
  7f0489:	mov    %eax,%r13d
  7f048c:	jmp    *0x0(%rbp,%r13,8)
  7f0491:	mov    0x98(%rsi),%rax
  7f0498:	test   %rax,%rax
  7f049b:	lea    -0x41acb4(%rip),%rdx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7f04a2:	cmovne %rax,%rdx
  7f04a6:	lea    -0x42c38d(%rip),%rsi        # 3c4120 <MVM_running_threads_context@@Base+0x3840f8>
  7f04ad:	jmp    7ef4c8 <MVM_interp_run@@Base+0x5668>
  7f04b2:	mov    0x30(%rsp),%rax
  7f04b7:	movzwl 0x2(%r12),%ecx
  7f04bd:	mov    (%rax,%rcx,8),%rdx
  7f04c1:	testb  $0x1,0xc(%rdx)
  7f04c5:	mov    0x10(%rdx),%rsi
  7f04c9:	jne    7f04e1 <MVM_interp_run@@Base+0x6681>
  7f04cb:	mov    0x10(%rsi),%rax
  7f04cf:	lea    0x18(%rdx),%rcx
  7f04d3:	mov    %r15,%rdi
  7f04d6:	vzeroupper
  7f04d9:	call   *0x70(%rax)
  7f04dc:	jmp    7ef194 <MVM_interp_run@@Base+0x5334>
  7f04e1:	mov    0x98(%rsi),%rax
  7f04e8:	test   %rax,%rax
  7f04eb:	lea    -0x41ad04(%rip),%rdx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7f04f2:	cmovne %rax,%rdx
  7f04f6:	lea    -0x42c55c(%rip),%rsi        # 3c3fa1 <MVM_running_threads_context@@Base+0x383f79>
  7f04fd:	jmp    7ef4c8 <MVM_interp_run@@Base+0x5668>
  7f0502:	mov    0x30(%rsp),%rax
  7f0507:	movzwl 0x2(%r12),%ecx
  7f050d:	mov    (%rax,%rcx,8),%rdx
  7f0511:	testb  $0x1,0xc(%rdx)
  7f0515:	jne    7fceca <MVM_interp_run@@Base+0x1306a>
  7f051b:	mov    0x10(%rdx),%rsi
  7f051f:	mov    0x10(%rsi),%r10
  7f0523:	lea    0x18(%rdx),%rcx
  7f0527:	movzwl 0x4(%r12),%edi
  7f052d:	mov    (%rax,%rdi,8),%r8
  7f0531:	movzwl (%r12),%edi
  7f0536:	lea    (%rax,%rdi,8),%r9
  7f053a:	mov    %rsp,%rax
  7f053d:	movl   $0x4,(%rax)
  7f0543:	mov    %r15,%rdi
  7f0546:	vzeroupper
  7f0549:	call   *0x90(%r10)
  7f0550:	mov    0x28(%rsp),%rax
  7f0555:	lea    0x6(%rax),%rcx
  7f0559:	add    $0x8,%rax
  7f055d:	mov    %rax,%r12
  7f0560:	movzwl (%rcx),%eax
  7f0563:	mov    %r12,0x28(%rsp)
  7f0568:	mov    %eax,%r13d
  7f056b:	jmp    *0x0(%rbp,%r13,8)
  7f0570:	mov    0x30(%rsp),%rax
  7f0575:	movzwl 0x2(%r12),%ecx
  7f057b:	mov    (%rax,%rcx,8),%rdx
  7f057f:	testb  $0x1,0xc(%rdx)
  7f0583:	jne    7fceca <MVM_interp_run@@Base+0x1306a>
  7f0589:	mov    0x10(%rdx),%rsi
  7f058d:	mov    0x10(%rsi),%r10
  7f0591:	lea    0x18(%rdx),%rcx
  7f0595:	movzwl 0x4(%r12),%edi
  7f059b:	mov    (%rax,%rdi,8),%r8
  7f059f:	movzwl (%r12),%edi
  7f05a4:	lea    (%rax,%rdi,8),%r9
  7f05a8:	mov    %rsp,%rax
  7f05ab:	movl   $0x6,(%rax)
  7f05b1:	mov    %r15,%rdi
  7f05b4:	vzeroupper
  7f05b7:	call   *0x90(%r10)
  7f05be:	mov    0x28(%rsp),%rax
  7f05c3:	lea    0x6(%rax),%rcx
  7f05c7:	add    $0x8,%rax
  7f05cb:	mov    %rax,%r12
  7f05ce:	movzwl (%rcx),%eax
  7f05d1:	mov    %r12,0x28(%rsp)
  7f05d6:	mov    %eax,%r13d
  7f05d9:	jmp    *0x0(%rbp,%r13,8)
  7f05de:	mov    0x30(%rsp),%rax
  7f05e3:	movzwl 0x2(%r12),%ecx
  7f05e9:	mov    (%rax,%rcx,8),%rdx
  7f05ed:	testb  $0x1,0xc(%rdx)
  7f05f1:	jne    7fceca <MVM_interp_run@@Base+0x1306a>
  7f05f7:	mov    0x10(%rdx),%rsi
  7f05fb:	mov    0x10(%rsi),%r10
  7f05ff:	lea    0x18(%rdx),%rcx
  7f0603:	movzwl 0x4(%r12),%edi
  7f0609:	mov    (%rax,%rdi,8),%r8
  7f060d:	movzwl (%r12),%edi
  7f0612:	lea    (%rax,%rdi,8),%r9
  7f0616:	mov    %rsp,%rax
  7f0619:	movl   $0x7,(%rax)
  7f061f:	mov    %r15,%rdi
  7f0622:	vzeroupper
  7f0625:	call   *0x90(%r10)
  7f062c:	mov    0x28(%rsp),%rax
  7f0631:	lea    0x6(%rax),%rcx
  7f0635:	add    $0x8,%rax
  7f0639:	mov    %rax,%r12
  7f063c:	movzwl (%rcx),%eax
  7f063f:	mov    %r12,0x28(%rsp)
  7f0644:	mov    %eax,%r13d
  7f0647:	jmp    *0x0(%rbp,%r13,8)
  7f064c:	mov    0x30(%rsp),%rax
  7f0651:	movzwl 0x2(%r12),%ecx
  7f0657:	mov    (%rax,%rcx,8),%rdx
  7f065b:	testb  $0x1,0xc(%rdx)
  7f065f:	jne    7f06b6 <MVM_interp_run@@Base+0x6856>
  7f0661:	mov    0x10(%rdx),%rsi
  7f0665:	mov    0x10(%rsi),%r10
  7f0669:	lea    0x18(%rdx),%rcx
  7f066d:	movzwl 0x4(%r12),%edi
  7f0673:	mov    (%rax,%rdi,8),%r8
  7f0677:	movzwl (%r12),%edi
  7f067c:	lea    (%rax,%rdi,8),%r9
  7f0680:	mov    %rsp,%rax
  7f0683:	movl   $0x8,(%rax)
  7f0689:	mov    %r15,%rdi
  7f068c:	vzeroupper
  7f068f:	call   *0x90(%r10)
  7f0696:	mov    0x28(%rsp),%rax
  7f069b:	lea    0x6(%rax),%rcx
  7f069f:	add    $0x8,%rax
  7f06a3:	mov    %rax,%r12
  7f06a6:	movzwl (%rcx),%eax
  7f06a9:	mov    %r12,0x28(%rsp)
  7f06ae:	mov    %eax,%r13d
  7f06b1:	jmp    *0x0(%rbp,%r13,8)
  7f06b6:	mov    0x10(%r15),%rcx
  7f06ba:	mov    0x708(%rcx),%rcx
  7f06c1:	movzwl (%r12),%edx
  7f06c6:	mov    %rcx,(%rax,%rdx,8)
  7f06ca:	mov    0x28(%rsp),%rax
  7f06cf:	lea    0x6(%rax),%rcx
  7f06d3:	add    $0x8,%rax
  7f06d7:	mov    %rax,%r12
  7f06da:	movzwl (%rcx),%eax
  7f06dd:	mov    %r12,0x28(%rsp)
  7f06e2:	mov    %eax,%r13d
  7f06e5:	jmp    *0x0(%rbp,%r13,8)
  7f06ea:	mov    0x30(%rsp),%rax
  7f06ef:	movzwl (%r12),%ecx
  7f06f4:	mov    (%rax,%rcx,8),%r14
  7f06f8:	testb  $0x1,0xc(%r14)
  7f06fd:	jne    7fce39 <MVM_interp_run@@Base+0x12fd9>
  7f0703:	mov    0x10(%r14),%rsi
  7f0707:	mov    0x10(%rsi),%r10
  7f070b:	lea    0x18(%r14),%rcx
  7f070f:	movzwl 0x2(%r12),%edx
  7f0715:	mov    (%rax,%rdx,8),%r8
  7f0719:	movzwl 0x4(%r12),%edx
  7f071f:	mov    (%rax,%rdx,8),%r9
  7f0723:	mov    %rsp,%rax
  7f0726:	movl   $0x4,(%rax)
  7f072c:	mov    %r15,%rdi
  7f072f:	mov    %r14,%rdx
  7f0732:	vzeroupper
  7f0735:	call   *0x98(%r10)
  7f073c:	cmpl   $0x0,(%r14)
  7f0740:	je     7f06ca <MVM_interp_run@@Base+0x686a>
  7f0742:	mov    0x10(%r14),%rax
  7f0746:	testb  $0x40,0x26(%rax)
  7f074a:	jne    7f06ca <MVM_interp_run@@Base+0x686a>
  7f0750:	mov    %r15,%rdi
  7f0753:	mov    %r14,%rsi
  7f0756:	call   9d19d0 <MVM_sc_wb_hit_obj@plt>
  7f075b:	mov    0x28(%rsp),%rax
  7f0760:	lea    0x6(%rax),%rcx
  7f0764:	add    $0x8,%rax
  7f0768:	mov    %rax,%r12
  7f076b:	movzwl (%rcx),%eax
  7f076e:	mov    %r12,0x28(%rsp)
  7f0773:	mov    %eax,%r13d
  7f0776:	jmp    *0x0(%rbp,%r13,8)
  7f077b:	mov    0x30(%rsp),%rax
  7f0780:	movzwl (%r12),%ecx
  7f0785:	mov    (%rax,%rcx,8),%r14
  7f0789:	testb  $0x1,0xc(%r14)
  7f078e:	jne    7fce39 <MVM_interp_run@@Base+0x12fd9>
  7f0794:	mov    0x10(%r14),%rsi
  7f0798:	mov    0x10(%rsi),%r10
  7f079c:	lea    0x18(%r14),%rcx
  7f07a0:	movzwl 0x2(%r12),%edx
  7f07a6:	mov    (%rax,%rdx,8),%r8
  7f07aa:	movzwl 0x4(%r12),%edx
  7f07b0:	mov    (%rax,%rdx,8),%r9
  7f07b4:	mov    %rsp,%rax
  7f07b7:	movl   $0x6,(%rax)
  7f07bd:	jmp    7f072c <MVM_interp_run@@Base+0x68cc>
  7f07c2:	mov    0x30(%rsp),%rax
  7f07c7:	movzwl (%r12),%ecx
  7f07cc:	mov    (%rax,%rcx,8),%r14
  7f07d0:	testb  $0x1,0xc(%r14)
  7f07d5:	jne    7fce39 <MVM_interp_run@@Base+0x12fd9>
  7f07db:	mov    0x10(%r14),%rsi
  7f07df:	mov    0x10(%rsi),%r10
  7f07e3:	lea    0x18(%r14),%rcx
  7f07e7:	movzwl 0x2(%r12),%edx
  7f07ed:	mov    (%rax,%rdx,8),%r8
  7f07f1:	movzwl 0x4(%r12),%edx
  7f07f7:	mov    (%rax,%rdx,8),%r9
  7f07fb:	mov    %rsp,%rax
  7f07fe:	movl   $0x7,(%rax)
  7f0804:	mov    %r15,%rdi
  7f0807:	mov    %r14,%rdx
  7f080a:	vzeroupper
  7f080d:	call   *0x98(%r10)
  7f0814:	cmpl   $0x0,(%r14)
  7f0818:	je     7f082f <MVM_interp_run@@Base+0x69cf>
  7f081a:	mov    0x10(%r14),%rax
  7f081e:	testb  $0x40,0x26(%rax)
  7f0822:	jne    7f082f <MVM_interp_run@@Base+0x69cf>
  7f0824:	mov    %r15,%rdi
  7f0827:	mov    %r14,%rsi
  7f082a:	call   9d19d0 <MVM_sc_wb_hit_obj@plt>
  7f082f:	mov    0x28(%rsp),%rax
  7f0834:	lea    0x6(%rax),%rcx
  7f0838:	add    $0x8,%rax
  7f083c:	mov    %rax,%r12
  7f083f:	movzwl (%rcx),%eax
  7f0842:	mov    %r12,0x28(%rsp)
  7f0847:	mov    %eax,%r13d
  7f084a:	jmp    *0x0(%rbp,%r13,8)
  7f084f:	mov    0x30(%rsp),%rax
  7f0854:	movzwl (%r12),%ecx
  7f0859:	mov    (%rax,%rcx,8),%r14
  7f085d:	testb  $0x1,0xc(%r14)
  7f0862:	jne    7fce39 <MVM_interp_run@@Base+0x12fd9>
  7f0868:	mov    0x10(%r14),%rsi
  7f086c:	mov    0x10(%rsi),%r10
  7f0870:	lea    0x18(%r14),%rcx
  7f0874:	movzwl 0x2(%r12),%edx
  7f087a:	mov    (%rax,%rdx,8),%r8
  7f087e:	movzwl 0x4(%r12),%edx
  7f0884:	mov    (%rax,%rdx,8),%r9
  7f0888:	mov    %rsp,%rax
  7f088b:	movl   $0x8,(%rax)
  7f0891:	jmp    7f0804 <MVM_interp_run@@Base+0x69a4>
  7f0896:	mov    0x30(%rsp),%rax
  7f089b:	movzwl (%r12),%ecx
  7f08a0:	mov    (%rax,%rcx,8),%rdx
  7f08a4:	testb  $0x1,0xc(%rdx)
  7f08a8:	jne    7fceca <MVM_interp_run@@Base+0x1306a>
  7f08ae:	mov    0x10(%rdx),%rsi
  7f08b2:	mov    0x10(%rsi),%r10
  7f08b6:	lea    0x18(%rdx),%rcx
  7f08ba:	movzwl 0x2(%r12),%edi
  7f08c0:	mov    (%rax,%rdi,8),%r8
  7f08c4:	mov    %r15,%rdi
  7f08c7:	mov    $0x4,%r9d
  7f08cd:	vzeroupper
  7f08d0:	call   *0xa8(%r10)
  7f08d7:	mov    0x30(%rsp),%rcx
  7f08dc:	mov    0x28(%rsp),%rax
  7f08e1:	movzwl (%rax),%edx
  7f08e4:	mov    (%rcx,%rdx,8),%rsi
  7f08e8:	cmpl   $0x0,(%rsi)
  7f08eb:	je     7f091f <MVM_interp_run@@Base+0x6abf>
  7f08ed:	mov    0x10(%rsi),%rcx
  7f08f1:	testb  $0x40,0x26(%rcx)
  7f08f5:	jne    7f091f <MVM_interp_run@@Base+0x6abf>
  7f08f7:	mov    %r15,%rdi
  7f08fa:	call   9d19d0 <MVM_sc_wb_hit_obj@plt>
  7f08ff:	mov    0x28(%rsp),%rax
  7f0904:	lea    0x4(%rax),%rcx
  7f0908:	add    $0x6,%rax
  7f090c:	mov    %rax,%r12
  7f090f:	movzwl (%rcx),%eax
  7f0912:	mov    %r12,0x28(%rsp)
  7f0917:	mov    %eax,%r13d
  7f091a:	jmp    *0x0(%rbp,%r13,8)
  7f091f:	lea    0x4(%rax),%rcx
  7f0923:	add    $0x6,%rax
  7f0927:	mov    %rax,%r12
  7f092a:	movzwl (%rcx),%eax
  7f092d:	mov    %r12,0x28(%rsp)
  7f0932:	mov    %eax,%r13d
  7f0935:	jmp    *0x0(%rbp,%r13,8)
  7f093a:	mov    0x30(%rsp),%rax
  7f093f:	movzwl (%r12),%ecx
  7f0944:	mov    (%rax,%rcx,8),%rdx
  7f0948:	testb  $0x1,0xc(%rdx)
  7f094c:	jne    7fceca <MVM_interp_run@@Base+0x1306a>
  7f0952:	mov    0x10(%rdx),%rsi
  7f0956:	mov    0x10(%rsi),%r10
  7f095a:	lea    0x18(%rdx),%rcx
  7f095e:	movzwl 0x2(%r12),%edi
  7f0964:	mov    (%rax,%rdi,8),%r8
  7f0968:	mov    %r15,%rdi
  7f096b:	mov    $0x6,%r9d
  7f0971:	jmp    7f08cd <MVM_interp_run@@Base+0x6a6d>
  7f0976:	mov    0x30(%rsp),%rax
  7f097b:	movzwl (%r12),%ecx
  7f0980:	mov    (%rax,%rcx,8),%rdx
  7f0984:	testb  $0x1,0xc(%rdx)
  7f0988:	jne    7fceca <MVM_interp_run@@Base+0x1306a>
  7f098e:	mov    0x10(%rdx),%rsi
  7f0992:	mov    0x10(%rsi),%r10
  7f0996:	lea    0x18(%rdx),%rcx
  7f099a:	movzwl 0x2(%r12),%edi
  7f09a0:	mov    (%rax,%rdi,8),%r8
  7f09a4:	mov    %r15,%rdi
  7f09a7:	mov    $0x7,%r9d
  7f09ad:	jmp    7f08cd <MVM_interp_run@@Base+0x6a6d>
  7f09b2:	mov    0x30(%rsp),%rax
  7f09b7:	movzwl (%r12),%ecx
  7f09bc:	mov    (%rax,%rcx,8),%rdx
  7f09c0:	testb  $0x1,0xc(%rdx)
  7f09c4:	jne    7fceca <MVM_interp_run@@Base+0x1306a>
  7f09ca:	mov    0x10(%rdx),%rsi
  7f09ce:	mov    0x10(%rsi),%r10
  7f09d2:	lea    0x18(%rdx),%rcx
  7f09d6:	movzwl 0x2(%r12),%edi
  7f09dc:	mov    (%rax,%rdi,8),%r8
  7f09e0:	mov    %r15,%rdi
  7f09e3:	mov    $0x8,%r9d
  7f09e9:	jmp    7f08cd <MVM_interp_run@@Base+0x6a6d>
  7f09ee:	xchg   %ax,%ax
  7f09f0:	mov    0x30(%rsp),%rax
  7f09f5:	movzwl 0x2(%r12),%ecx
  7f09fb:	mov    (%rax,%rcx,8),%rdx
  7f09ff:	testb  $0x1,0xc(%rdx)
  7f0a03:	jne    7fceca <MVM_interp_run@@Base+0x1306a>
  7f0a09:	mov    0x10(%rdx),%rsi
  7f0a0d:	mov    0x10(%rsi),%r10
  7f0a11:	lea    0x18(%rdx),%rcx
  7f0a15:	movzwl (%r12),%edi
  7f0a1a:	lea    (%rax,%rdi,8),%r8
  7f0a1e:	mov    %r15,%rdi
  7f0a21:	mov    $0x4,%r9d
  7f0a27:	vzeroupper
  7f0a2a:	call   *0xb0(%r10)
  7f0a31:	mov    0x28(%rsp),%rax
  7f0a36:	lea    0x4(%rax),%rcx
  7f0a3a:	add    $0x6,%rax
  7f0a3e:	mov    %rax,%r12
  7f0a41:	movzwl (%rcx),%eax
  7f0a44:	mov    %r12,0x28(%rsp)
  7f0a49:	mov    %eax,%r13d
  7f0a4c:	jmp    *0x0(%rbp,%r13,8)
  7f0a51:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f0a60:	mov    0x30(%rsp),%rax
  7f0a65:	movzwl 0x2(%r12),%ecx
  7f0a6b:	mov    (%rax,%rcx,8),%rdx
  7f0a6f:	testb  $0x1,0xc(%rdx)
  7f0a73:	jne    7fceca <MVM_interp_run@@Base+0x1306a>
  7f0a79:	mov    0x10(%rdx),%rsi
  7f0a7d:	mov    0x10(%rsi),%r10
  7f0a81:	lea    0x18(%rdx),%rcx
  7f0a85:	movzwl (%r12),%edi
  7f0a8a:	lea    (%rax,%rdi,8),%r8
  7f0a8e:	mov    %r15,%rdi
  7f0a91:	mov    $0x6,%r9d
  7f0a97:	vzeroupper
  7f0a9a:	call   *0xb0(%r10)
  7f0aa1:	mov    0x28(%rsp),%rax
  7f0aa6:	lea    0x4(%rax),%rcx
  7f0aaa:	add    $0x6,%rax
  7f0aae:	mov    %rax,%r12
  7f0ab1:	movzwl (%rcx),%eax
  7f0ab4:	mov    %r12,0x28(%rsp)
  7f0ab9:	mov    %eax,%r13d
  7f0abc:	jmp    *0x0(%rbp,%r13,8)
  7f0ac1:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f0ad0:	mov    0x30(%rsp),%rax
  7f0ad5:	movzwl 0x2(%r12),%ecx
  7f0adb:	mov    (%rax,%rcx,8),%rdx
  7f0adf:	testb  $0x1,0xc(%rdx)
  7f0ae3:	jne    7fceca <MVM_interp_run@@Base+0x1306a>
  7f0ae9:	mov    0x10(%rdx),%rsi
  7f0aed:	mov    0x10(%rsi),%r10
  7f0af1:	lea    0x18(%rdx),%rcx
  7f0af5:	movzwl (%r12),%edi
  7f0afa:	lea    (%rax,%rdi,8),%r8
  7f0afe:	mov    %r15,%rdi
  7f0b01:	mov    $0x7,%r9d
  7f0b07:	vzeroupper
  7f0b0a:	call   *0xb0(%r10)
  7f0b11:	mov    0x28(%rsp),%rax
  7f0b16:	lea    0x4(%rax),%rcx
  7f0b1a:	add    $0x6,%rax
  7f0b1e:	mov    %rax,%r12
  7f0b21:	movzwl (%rcx),%eax
  7f0b24:	mov    %r12,0x28(%rsp)
  7f0b29:	mov    %eax,%r13d
  7f0b2c:	jmp    *0x0(%rbp,%r13,8)
  7f0b31:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f0b40:	mov    0x30(%rsp),%rax
  7f0b45:	movzwl 0x2(%r12),%ecx
  7f0b4b:	mov    (%rax,%rcx,8),%rdx
  7f0b4f:	testb  $0x1,0xc(%rdx)
  7f0b53:	jne    7fceca <MVM_interp_run@@Base+0x1306a>
  7f0b59:	mov    0x10(%rdx),%rsi
  7f0b5d:	mov    0x10(%rsi),%r10
  7f0b61:	lea    0x18(%rdx),%rcx
  7f0b65:	movzwl (%r12),%edi
  7f0b6a:	lea    (%rax,%rdi,8),%r8
  7f0b6e:	mov    %r15,%rdi
  7f0b71:	mov    $0x8,%r9d
  7f0b77:	vzeroupper
  7f0b7a:	call   *0xb0(%r10)
  7f0b81:	mov    0x28(%rsp),%rax
  7f0b86:	lea    0x4(%rax),%rcx
  7f0b8a:	add    $0x6,%rax
  7f0b8e:	mov    %rax,%r12
  7f0b91:	movzwl (%rcx),%eax
  7f0b94:	mov    %r12,0x28(%rsp)
  7f0b99:	mov    %eax,%r13d
  7f0b9c:	jmp    *0x0(%rbp,%r13,8)
  7f0ba1:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f0bb0:	mov    0x30(%rsp),%rax
  7f0bb5:	movzwl 0x2(%r12),%ecx
  7f0bbb:	mov    (%rax,%rcx,8),%rdx
  7f0bbf:	testb  $0x1,0xc(%rdx)
  7f0bc3:	jne    7fceca <MVM_interp_run@@Base+0x1306a>
  7f0bc9:	mov    0x10(%rdx),%rsi
  7f0bcd:	mov    0x10(%rsi),%r10
  7f0bd1:	lea    0x18(%rdx),%rcx
  7f0bd5:	movzwl (%r12),%edi
  7f0bda:	lea    (%rax,%rdi,8),%r8
  7f0bde:	mov    %r15,%rdi
  7f0be1:	mov    $0x4,%r9d
  7f0be7:	vzeroupper
  7f0bea:	call   *0xc0(%r10)
  7f0bf1:	mov    0x28(%rsp),%rax
  7f0bf6:	lea    0x4(%rax),%rcx
  7f0bfa:	add    $0x6,%rax
  7f0bfe:	mov    %rax,%r12
  7f0c01:	movzwl (%rcx),%eax
  7f0c04:	mov    %r12,0x28(%rsp)
  7f0c09:	mov    %eax,%r13d
  7f0c0c:	jmp    *0x0(%rbp,%r13,8)
  7f0c11:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f0c20:	mov    0x30(%rsp),%rax
  7f0c25:	movzwl 0x2(%r12),%ecx
  7f0c2b:	mov    (%rax,%rcx,8),%rdx
  7f0c2f:	testb  $0x1,0xc(%rdx)
  7f0c33:	jne    7fceca <MVM_interp_run@@Base+0x1306a>
  7f0c39:	mov    0x10(%rdx),%rsi
  7f0c3d:	mov    0x10(%rsi),%r10
  7f0c41:	lea    0x18(%rdx),%rcx
  7f0c45:	movzwl (%r12),%edi
  7f0c4a:	lea    (%rax,%rdi,8),%r8
  7f0c4e:	mov    %r15,%rdi
  7f0c51:	mov    $0x6,%r9d
  7f0c57:	vzeroupper
  7f0c5a:	call   *0xc0(%r10)
  7f0c61:	mov    0x28(%rsp),%rax
  7f0c66:	lea    0x4(%rax),%rcx
  7f0c6a:	add    $0x6,%rax
  7f0c6e:	mov    %rax,%r12
  7f0c71:	movzwl (%rcx),%eax
  7f0c74:	mov    %r12,0x28(%rsp)
  7f0c79:	mov    %eax,%r13d
  7f0c7c:	jmp    *0x0(%rbp,%r13,8)
  7f0c81:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f0c90:	mov    0x30(%rsp),%rax
  7f0c95:	movzwl 0x2(%r12),%ecx
  7f0c9b:	mov    (%rax,%rcx,8),%rdx
  7f0c9f:	testb  $0x1,0xc(%rdx)
  7f0ca3:	jne    7fceca <MVM_interp_run@@Base+0x1306a>
  7f0ca9:	mov    0x10(%rdx),%rsi
  7f0cad:	mov    0x10(%rsi),%r10
  7f0cb1:	lea    0x18(%rdx),%rcx
  7f0cb5:	movzwl (%r12),%edi
  7f0cba:	lea    (%rax,%rdi,8),%r8
  7f0cbe:	mov    %r15,%rdi
  7f0cc1:	mov    $0x7,%r9d
  7f0cc7:	vzeroupper
  7f0cca:	call   *0xc0(%r10)
  7f0cd1:	mov    0x28(%rsp),%rax
  7f0cd6:	lea    0x4(%rax),%rcx
  7f0cda:	add    $0x6,%rax
  7f0cde:	mov    %rax,%r12
  7f0ce1:	movzwl (%rcx),%eax
  7f0ce4:	mov    %r12,0x28(%rsp)
  7f0ce9:	mov    %eax,%r13d
  7f0cec:	jmp    *0x0(%rbp,%r13,8)
  7f0cf1:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f0d00:	mov    0x30(%rsp),%rax
  7f0d05:	movzwl 0x2(%r12),%ecx
  7f0d0b:	mov    (%rax,%rcx,8),%rdx
  7f0d0f:	testb  $0x1,0xc(%rdx)
  7f0d13:	jne    7fceca <MVM_interp_run@@Base+0x1306a>
  7f0d19:	mov    0x10(%rdx),%rsi
  7f0d1d:	mov    0x10(%rsi),%r10
  7f0d21:	lea    0x18(%rdx),%rcx
  7f0d25:	movzwl (%r12),%edi
  7f0d2a:	lea    (%rax,%rdi,8),%r8
  7f0d2e:	mov    %r15,%rdi
  7f0d31:	mov    $0x8,%r9d
  7f0d37:	vzeroupper
  7f0d3a:	call   *0xc0(%r10)
  7f0d41:	mov    0x28(%rsp),%rax
  7f0d46:	lea    0x4(%rax),%rcx
  7f0d4a:	add    $0x6,%rax
  7f0d4e:	mov    %rax,%r12
  7f0d51:	movzwl (%rcx),%eax
  7f0d54:	mov    %r12,0x28(%rsp)
  7f0d59:	mov    %eax,%r13d
  7f0d5c:	jmp    *0x0(%rbp,%r13,8)
  7f0d61:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f0d70:	mov    0x30(%rsp),%rax
  7f0d75:	movzwl (%r12),%ecx
  7f0d7a:	mov    (%rax,%rcx,8),%rdx
  7f0d7e:	testb  $0x1,0xc(%rdx)
  7f0d82:	jne    7fceca <MVM_interp_run@@Base+0x1306a>
  7f0d88:	mov    0x10(%rdx),%rsi
  7f0d8c:	mov    0x10(%rsi),%r10
  7f0d90:	lea    0x18(%rdx),%rcx
  7f0d94:	movzwl 0x2(%r12),%edi
  7f0d9a:	mov    (%rax,%rdi,8),%r8
  7f0d9e:	mov    %r15,%rdi
  7f0da1:	mov    $0x4,%r9d
  7f0da7:	vzeroupper
  7f0daa:	call   *0xb8(%r10)
  7f0db1:	mov    0x28(%rsp),%rax
  7f0db6:	lea    0x4(%rax),%rcx
  7f0dba:	add    $0x6,%rax
  7f0dbe:	mov    %rax,%r12
  7f0dc1:	movzwl (%rcx),%eax
  7f0dc4:	mov    %r12,0x28(%rsp)
  7f0dc9:	mov    %eax,%r13d
  7f0dcc:	jmp    *0x0(%rbp,%r13,8)
  7f0dd1:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f0de0:	mov    0x30(%rsp),%rax
  7f0de5:	movzwl (%r12),%ecx
  7f0dea:	mov    (%rax,%rcx,8),%rdx
  7f0dee:	testb  $0x1,0xc(%rdx)
  7f0df2:	jne    7fceca <MVM_interp_run@@Base+0x1306a>
  7f0df8:	mov    0x10(%rdx),%rsi
  7f0dfc:	mov    0x10(%rsi),%r10
  7f0e00:	lea    0x18(%rdx),%rcx
  7f0e04:	movzwl 0x2(%r12),%edi
  7f0e0a:	mov    (%rax,%rdi,8),%r8
  7f0e0e:	mov    %r15,%rdi
  7f0e11:	mov    $0x6,%r9d
  7f0e17:	vzeroupper
  7f0e1a:	call   *0xb8(%r10)
  7f0e21:	mov    0x28(%rsp),%rax
  7f0e26:	lea    0x4(%rax),%rcx
  7f0e2a:	add    $0x6,%rax
  7f0e2e:	mov    %rax,%r12
  7f0e31:	movzwl (%rcx),%eax
  7f0e34:	mov    %r12,0x28(%rsp)
  7f0e39:	mov    %eax,%r13d
  7f0e3c:	jmp    *0x0(%rbp,%r13,8)
  7f0e41:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f0e50:	mov    0x30(%rsp),%rax
  7f0e55:	movzwl (%r12),%ecx
  7f0e5a:	mov    (%rax,%rcx,8),%rdx
  7f0e5e:	testb  $0x1,0xc(%rdx)
  7f0e62:	jne    7fceca <MVM_interp_run@@Base+0x1306a>
  7f0e68:	mov    0x10(%rdx),%rsi
  7f0e6c:	mov    0x10(%rsi),%r10
  7f0e70:	lea    0x18(%rdx),%rcx
  7f0e74:	movzwl 0x2(%r12),%edi
  7f0e7a:	mov    (%rax,%rdi,8),%r8
  7f0e7e:	mov    %r15,%rdi
  7f0e81:	mov    $0x7,%r9d
  7f0e87:	vzeroupper
  7f0e8a:	call   *0xb8(%r10)
  7f0e91:	mov    0x28(%rsp),%rax
  7f0e96:	lea    0x4(%rax),%rcx
  7f0e9a:	add    $0x6,%rax
  7f0e9e:	mov    %rax,%r12
  7f0ea1:	movzwl (%rcx),%eax
  7f0ea4:	mov    %r12,0x28(%rsp)
  7f0ea9:	mov    %eax,%r13d
  7f0eac:	jmp    *0x0(%rbp,%r13,8)
  7f0eb1:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f0ec0:	mov    0x30(%rsp),%rax
  7f0ec5:	movzwl (%r12),%ecx
  7f0eca:	mov    (%rax,%rcx,8),%rdx
  7f0ece:	testb  $0x1,0xc(%rdx)
  7f0ed2:	jne    7fceca <MVM_interp_run@@Base+0x1306a>
  7f0ed8:	mov    0x10(%rdx),%rsi
  7f0edc:	mov    0x10(%rsi),%r10
  7f0ee0:	lea    0x18(%rdx),%rcx
  7f0ee4:	movzwl 0x2(%r12),%edi
  7f0eea:	mov    (%rax,%rdi,8),%r8
  7f0eee:	mov    %r15,%rdi
  7f0ef1:	mov    $0x8,%r9d
  7f0ef7:	vzeroupper
  7f0efa:	call   *0xb8(%r10)
  7f0f01:	mov    0x28(%rsp),%rax
  7f0f06:	lea    0x4(%rax),%rcx
  7f0f0a:	add    $0x6,%rax
  7f0f0e:	mov    %rax,%r12
  7f0f11:	movzwl (%rcx),%eax
  7f0f14:	mov    %r12,0x28(%rsp)
  7f0f19:	mov    %eax,%r13d
  7f0f1c:	jmp    *0x0(%rbp,%r13,8)
  7f0f21:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f0f30:	mov    0x30(%rsp),%rax
  7f0f35:	movzwl (%r12),%ecx
  7f0f3a:	mov    (%rax,%rcx,8),%rdx
  7f0f3e:	testb  $0x1,0xc(%rdx)
  7f0f42:	jne    7fceca <MVM_interp_run@@Base+0x1306a>
  7f0f48:	mov    0x10(%rdx),%rsi
  7f0f4c:	mov    0x10(%rsi),%r10
  7f0f50:	lea    0x18(%rdx),%rcx
  7f0f54:	movzwl 0x2(%r12),%edi
  7f0f5a:	mov    (%rax,%rdi,8),%r8
  7f0f5e:	movzwl 0x4(%r12),%edi
  7f0f64:	mov    (%rax,%rdi,8),%r9
  7f0f68:	movzwl 0x6(%r12),%edi
  7f0f6e:	mov    (%rax,%rdi,8),%rax
  7f0f72:	mov    %rsp,%rdi
  7f0f75:	mov    %rax,(%rdi)
  7f0f78:	mov    %r15,%rdi
  7f0f7b:	vzeroupper
  7f0f7e:	call   *0xd0(%r10)
  7f0f85:	mov    0x28(%rsp),%rax
  7f0f8a:	lea    0x8(%rax),%rcx
  7f0f8e:	add    $0xa,%rax
  7f0f92:	mov    %rax,%r12
  7f0f95:	movzwl (%rcx),%eax
  7f0f98:	mov    %r12,0x28(%rsp)
  7f0f9d:	mov    %eax,%r13d
  7f0fa0:	jmp    *0x0(%rbp,%r13,8)
  7f0fa5:	data16 cs nopw 0x0(%rax,%rax,1)
  7f0fb0:	mov    0x30(%rsp),%rax
  7f0fb5:	movzwl (%r12),%ecx
  7f0fba:	mov    (%rax,%rcx,8),%rdx
  7f0fbe:	testb  $0x1,0xc(%rdx)
  7f0fc2:	jne    7fceca <MVM_interp_run@@Base+0x1306a>
  7f0fc8:	mov    0x10(%rdx),%rsi
  7f0fcc:	mov    0x10(%rsi),%r9
  7f0fd0:	lea    0x18(%rdx),%rcx
  7f0fd4:	movzwl 0x2(%r12),%edi
  7f0fda:	mov    (%rax,%rdi,8),%r8
  7f0fde:	mov    %r15,%rdi
  7f0fe1:	vzeroupper
  7f0fe4:	call   *0xa0(%r9)
  7f0feb:	mov    0x28(%rsp),%rax
  7f0ff0:	lea    0x4(%rax),%rcx
  7f0ff4:	add    $0x6,%rax
  7f0ff8:	mov    %rax,%r12
  7f0ffb:	movzwl (%rcx),%eax
  7f0ffe:	mov    %r12,0x28(%rsp)
  7f1003:	mov    %eax,%r13d
  7f1006:	jmp    *0x0(%rbp,%r13,8)
  7f100b:	mov    0x30(%rsp),%rax
  7f1010:	movzwl 0x2(%r12),%ecx
  7f1016:	mov    (%rax,%rcx,8),%rsi
  7f101a:	testb  $0x1,0xc(%rsi)
  7f101e:	jne    7f103a <MVM_interp_run@@Base+0x71da>
  7f1020:	movzwl 0x4(%r12),%ecx
  7f1026:	mov    (%rax,%rcx,8),%rdx
  7f102a:	mov    %r15,%rdi
  7f102d:	vzeroupper
  7f1030:	call   9d0340 <MVM_repr_exists_pos@plt>
  7f1035:	jmp    7f3139 <MVM_interp_run@@Base+0x92d9>
  7f103a:	mov    %r13d,%eax
  7f103d:	shl    $0x5,%eax
  7f1040:	lea    0x1e7c69(%rip),%rcx        # 9d8cb0 <MVM_zig_repr_ops@@Base+0x4ce8>
  7f1047:	mov    %rsi,%rdx
  7f104a:	mov    0x8(%rax,%rcx,1),%rsi
  7f104f:	mov    %r15,%rdi
  7f1052:	vzeroupper
  7f1055:	call   9cfee0 <MVM_exception_throw_not_concrete@plt>
  7f105a:	mov    0x30(%rsp),%rax
  7f105f:	movzwl 0x2(%r12),%ecx
  7f1065:	mov    (%rax,%rcx,8),%rdx
  7f1069:	testb  $0x1,0xc(%rdx)
  7f106d:	jne    7fceca <MVM_interp_run@@Base+0x1306a>
  7f1073:	mov    0x10(%rdx),%rsi
  7f1077:	mov    0x10(%rsi),%r10
  7f107b:	lea    0x18(%rdx),%rcx
  7f107f:	movzwl 0x4(%r12),%edi
  7f1085:	mov    (%rax,%rdi,8),%r8
  7f1089:	movzwl (%r12),%edi
  7f108e:	lea    (%rax,%rdi,8),%r9
  7f1092:	mov    %rsp,%rax
  7f1095:	movl   $0x4,(%rax)
  7f109b:	mov    %r15,%rdi
  7f109e:	vzeroupper
  7f10a1:	call   *0x120(%r10)
  7f10a8:	mov    0x28(%rsp),%rax
  7f10ad:	lea    0x6(%rax),%rcx
  7f10b1:	add    $0x8,%rax
  7f10b5:	mov    %rax,%r12
  7f10b8:	movzwl (%rcx),%eax
  7f10bb:	mov    %r12,0x28(%rsp)
  7f10c0:	mov    %eax,%r13d
  7f10c3:	jmp    *0x0(%rbp,%r13,8)
  7f10c8:	mov    0x30(%rsp),%rax
  7f10cd:	movzwl 0x2(%r12),%ecx
  7f10d3:	mov    (%rax,%rcx,8),%rdx
  7f10d7:	testb  $0x1,0xc(%rdx)
  7f10db:	jne    7fceca <MVM_interp_run@@Base+0x1306a>
  7f10e1:	mov    0x10(%rdx),%rsi
  7f10e5:	mov    0x10(%rsi),%r10
  7f10e9:	lea    0x18(%rdx),%rcx
  7f10ed:	movzwl 0x4(%r12),%edi
  7f10f3:	mov    (%rax,%rdi,8),%r8
  7f10f7:	movzwl (%r12),%edi
  7f10fc:	lea    (%rax,%rdi,8),%r9
  7f1100:	mov    %rsp,%rax
  7f1103:	movl   $0x6,(%rax)
  7f1109:	mov    %r15,%rdi
  7f110c:	vzeroupper
  7f110f:	call   *0x120(%r10)
  7f1116:	mov    0x28(%rsp),%rax
  7f111b:	lea    0x6(%rax),%rcx
  7f111f:	add    $0x8,%rax
  7f1123:	mov    %rax,%r12
  7f1126:	movzwl (%rcx),%eax
  7f1129:	mov    %r12,0x28(%rsp)
  7f112e:	mov    %eax,%r13d
  7f1131:	jmp    *0x0(%rbp,%r13,8)
  7f1136:	mov    0x30(%rsp),%rax
  7f113b:	movzwl 0x2(%r12),%ecx
  7f1141:	mov    (%rax,%rcx,8),%rdx
  7f1145:	testb  $0x1,0xc(%rdx)
  7f1149:	jne    7fceca <MVM_interp_run@@Base+0x1306a>
  7f114f:	mov    0x10(%rdx),%rsi
  7f1153:	mov    0x10(%rsi),%r10
  7f1157:	lea    0x18(%rdx),%rcx
  7f115b:	movzwl 0x4(%r12),%edi
  7f1161:	mov    (%rax,%rdi,8),%r8
  7f1165:	movzwl (%r12),%edi
  7f116a:	lea    (%rax,%rdi,8),%r9
  7f116e:	mov    %rsp,%rax
  7f1171:	movl   $0x7,(%rax)
  7f1177:	mov    %r15,%rdi
  7f117a:	vzeroupper
  7f117d:	call   *0x120(%r10)
  7f1184:	mov    0x28(%rsp),%rax
  7f1189:	lea    0x6(%rax),%rcx
  7f118d:	add    $0x8,%rax
  7f1191:	mov    %rax,%r12
  7f1194:	movzwl (%rcx),%eax
  7f1197:	mov    %r12,0x28(%rsp)
  7f119c:	mov    %eax,%r13d
  7f119f:	jmp    *0x0(%rbp,%r13,8)
  7f11a4:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f11b0:	mov    0x30(%rsp),%rax
  7f11b5:	movzwl 0x2(%r12),%ecx
  7f11bb:	mov    (%rax,%rcx,8),%rdx
  7f11bf:	testb  $0x1,0xc(%rdx)
  7f11c3:	je     7f11f9 <MVM_interp_run@@Base+0x7399>
  7f11c5:	mov    0x10(%r15),%rcx
  7f11c9:	mov    0x708(%rcx),%rcx
  7f11d0:	movzwl (%r12),%edx
  7f11d5:	mov    %rcx,(%rax,%rdx,8)
  7f11d9:	mov    0x28(%rsp),%rax
  7f11de:	lea    0x6(%rax),%rcx
  7f11e2:	add    $0x8,%rax
  7f11e6:	mov    %rax,%r12
  7f11e9:	movzwl (%rcx),%eax
  7f11ec:	mov    %r12,0x28(%rsp)
  7f11f1:	mov    %eax,%r13d
  7f11f4:	jmp    *0x0(%rbp,%r13,8)
  7f11f9:	mov    0x10(%rdx),%rsi
  7f11fd:	mov    0x10(%rsi),%r10
  7f1201:	lea    0x18(%rdx),%rcx
  7f1205:	movzwl 0x4(%r12),%edi
  7f120b:	mov    (%rax,%rdi,8),%r8
  7f120f:	movzwl (%r12),%edi
  7f1214:	lea    (%rax,%rdi,8),%r9
  7f1218:	mov    %rsp,%rax
  7f121b:	movl   $0x8,(%rax)
  7f1221:	mov    %r15,%rdi
  7f1224:	vzeroupper
  7f1227:	call   *0x120(%r10)
  7f122e:	mov    0x28(%rsp),%rax
  7f1233:	lea    0x6(%rax),%rcx
  7f1237:	add    $0x8,%rax
  7f123b:	mov    %rax,%r12
  7f123e:	movzwl (%rcx),%eax
  7f1241:	mov    %r12,0x28(%rsp)
  7f1246:	mov    %eax,%r13d
  7f1249:	jmp    *0x0(%rbp,%r13,8)
  7f124e:	mov    0x30(%rsp),%rax
  7f1253:	movzwl (%r12),%ecx
  7f1258:	mov    (%rax,%rcx,8),%rdx
  7f125c:	testb  $0x1,0xc(%rdx)
  7f1260:	jne    7fceca <MVM_interp_run@@Base+0x1306a>
  7f1266:	mov    0x10(%rdx),%rsi
  7f126a:	mov    0x10(%rsi),%r10
  7f126e:	lea    0x18(%rdx),%rcx
  7f1272:	movzwl 0x2(%r12),%edi
  7f1278:	mov    (%rax,%rdi,8),%r8
  7f127c:	movzwl 0x4(%r12),%edi
  7f1282:	mov    (%rax,%rdi,8),%r9
  7f1286:	mov    %rsp,%rax
  7f1289:	movl   $0x4,(%rax)
  7f128f:	mov    %r15,%rdi
  7f1292:	vzeroupper
  7f1295:	call   *0x128(%r10)
  7f129c:	mov    0x30(%rsp),%rcx
  7f12a1:	mov    0x28(%rsp),%rax
  7f12a6:	movzwl (%rax),%edx
  7f12a9:	mov    (%rcx,%rdx,8),%rsi
  7f12ad:	cmpl   $0x0,(%rsi)
  7f12b0:	je     7f12e4 <MVM_interp_run@@Base+0x7484>
  7f12b2:	mov    0x10(%rsi),%rcx
  7f12b6:	testb  $0x40,0x26(%rcx)
  7f12ba:	jne    7f12e4 <MVM_interp_run@@Base+0x7484>
  7f12bc:	mov    %r15,%rdi
  7f12bf:	call   9d19d0 <MVM_sc_wb_hit_obj@plt>
  7f12c4:	mov    0x28(%rsp),%rax
  7f12c9:	lea    0x6(%rax),%rcx
  7f12cd:	add    $0x8,%rax
  7f12d1:	mov    %rax,%r12
  7f12d4:	movzwl (%rcx),%eax
  7f12d7:	mov    %r12,0x28(%rsp)
  7f12dc:	mov    %eax,%r13d
  7f12df:	jmp    *0x0(%rbp,%r13,8)
  7f12e4:	lea    0x6(%rax),%rcx
  7f12e8:	add    $0x8,%rax
  7f12ec:	mov    %rax,%r12
  7f12ef:	movzwl (%rcx),%eax
  7f12f2:	mov    %r12,0x28(%rsp)
  7f12f7:	mov    %eax,%r13d
  7f12fa:	jmp    *0x0(%rbp,%r13,8)
  7f12ff:	mov    0x30(%rsp),%rax
  7f1304:	movzwl (%r12),%ecx
  7f1309:	mov    (%rax,%rcx,8),%rdx
  7f130d:	testb  $0x1,0xc(%rdx)
  7f1311:	jne    7fceca <MVM_interp_run@@Base+0x1306a>
  7f1317:	mov    0x10(%rdx),%rsi
  7f131b:	mov    0x10(%rsi),%r10
  7f131f:	lea    0x18(%rdx),%rcx
  7f1323:	movzwl 0x2(%r12),%edi
  7f1329:	mov    (%rax,%rdi,8),%r8
  7f132d:	movzwl 0x4(%r12),%edi
  7f1333:	mov    (%rax,%rdi,8),%r9
  7f1337:	mov    %rsp,%rax
  7f133a:	movl   $0x6,(%rax)
  7f1340:	jmp    7f128f <MVM_interp_run@@Base+0x742f>
  7f1345:	mov    0x30(%rsp),%rax
  7f134a:	movzwl (%r12),%ecx
  7f134f:	mov    (%rax,%rcx,8),%rdx
  7f1353:	testb  $0x1,0xc(%rdx)
  7f1357:	jne    7fceca <MVM_interp_run@@Base+0x1306a>
  7f135d:	mov    0x10(%rdx),%rsi
  7f1361:	mov    0x10(%rsi),%r10
  7f1365:	lea    0x18(%rdx),%rcx
  7f1369:	movzwl 0x2(%r12),%edi
  7f136f:	mov    (%rax,%rdi,8),%r8
  7f1373:	movzwl 0x4(%r12),%edi
  7f1379:	mov    (%rax,%rdi,8),%r9
  7f137d:	mov    %rsp,%rax
  7f1380:	movl   $0x7,(%rax)
  7f1386:	jmp    7f128f <MVM_interp_run@@Base+0x742f>
  7f138b:	mov    0x30(%rsp),%rax
  7f1390:	movzwl (%r12),%ecx
  7f1395:	mov    (%rax,%rcx,8),%rdx
  7f1399:	testb  $0x1,0xc(%rdx)
  7f139d:	jne    7fceca <MVM_interp_run@@Base+0x1306a>
  7f13a3:	mov    0x10(%rdx),%rsi
  7f13a7:	mov    0x10(%rsi),%r10
  7f13ab:	lea    0x18(%rdx),%rcx
  7f13af:	movzwl 0x2(%r12),%edi
  7f13b5:	mov    (%rax,%rdi,8),%r8
  7f13b9:	movzwl 0x4(%r12),%edi
  7f13bf:	mov    (%rax,%rdi,8),%r9
  7f13c3:	mov    %rsp,%rax
  7f13c6:	movl   $0x8,(%rax)
  7f13cc:	jmp    7f128f <MVM_interp_run@@Base+0x742f>
  7f13d1:	mov    0x30(%rsp),%rax
  7f13d6:	movzwl 0x2(%r12),%ecx
  7f13dc:	mov    (%rax,%rcx,8),%rdx
  7f13e0:	testb  $0x1,0xc(%rdx)
  7f13e4:	jne    7fceca <MVM_interp_run@@Base+0x1306a>
  7f13ea:	mov    0x10(%rdx),%rsi
  7f13ee:	mov    0x10(%rsi),%r9
  7f13f2:	lea    0x18(%rdx),%rcx
  7f13f6:	movzwl 0x4(%r12),%edi
  7f13fc:	mov    (%rax,%rdi,8),%r8
  7f1400:	mov    %r15,%rdi
  7f1403:	vzeroupper
  7f1406:	call   *0x130(%r9)
  7f140d:	jmp    7f3139 <MVM_interp_run@@Base+0x92d9>
  7f1412:	mov    0x30(%rsp),%rax
  7f1417:	movzwl (%r12),%ecx
  7f141c:	mov    (%rax,%rcx,8),%r14
  7f1420:	testb  $0x1,0xc(%r14)
  7f1425:	jne    7fce39 <MVM_interp_run@@Base+0x12fd9>
  7f142b:	mov    0x10(%r14),%rsi
  7f142f:	mov    0x10(%rsi),%r9
  7f1433:	lea    0x18(%r14),%rcx
  7f1437:	movzwl 0x2(%r12),%edx
  7f143d:	mov    (%rax,%rdx,8),%r8
  7f1441:	mov    %r15,%rdi
  7f1444:	mov    %r14,%rdx
  7f1447:	vzeroupper
  7f144a:	call   *0x138(%r9)
  7f1451:	cmpl   $0x0,(%r14)
  7f1455:	je     7f146c <MVM_interp_run@@Base+0x760c>
  7f1457:	mov    0x10(%r14),%rax
  7f145b:	testb  $0x40,0x26(%rax)
  7f145f:	jne    7f146c <MVM_interp_run@@Base+0x760c>
  7f1461:	mov    %r15,%rdi
  7f1464:	mov    %r14,%rsi
  7f1467:	call   9d19d0 <MVM_sc_wb_hit_obj@plt>
  7f146c:	mov    0x28(%rsp),%rax
  7f1471:	lea    0x4(%rax),%rcx
  7f1475:	add    $0x6,%rax
  7f1479:	mov    %rax,%r12
  7f147c:	movzwl (%rcx),%eax
  7f147f:	mov    %r12,0x28(%rsp)
  7f1484:	mov    %eax,%r13d
  7f1487:	jmp    *0x0(%rbp,%r13,8)
  7f148c:	mov    0x30(%rsp),%rax
  7f1491:	movzwl 0x2(%r12),%ecx
  7f1497:	mov    (%rax,%rcx,8),%rdx
  7f149b:	testb  $0x1,0xc(%rdx)
  7f149f:	jne    7fceca <MVM_interp_run@@Base+0x1306a>
  7f14a5:	mov    0x10(%rdx),%rsi
  7f14a9:	mov    0x10(%rsi),%rax
  7f14ad:	lea    0x18(%rdx),%rcx
  7f14b1:	mov    %r15,%rdi
  7f14b4:	vzeroupper
  7f14b7:	call   *0x148(%rax)
  7f14bd:	jmp    7f3e92 <MVM_interp_run@@Base+0xa032>
  7f14c2:	mov    0x10(%r15),%rax
  7f14c6:	mov    0x600(%rax),%rax
  7f14cd:	jmp    7ec906 <MVM_interp_run@@Base+0x2aa6>
  7f14d2:	mov    0x10(%r15),%rax
  7f14d6:	mov    0x608(%rax),%rax
  7f14dd:	jmp    7ec906 <MVM_interp_run@@Base+0x2aa6>
  7f14e2:	mov    0x30(%rsp),%rax
  7f14e7:	movzwl 0x2(%r12),%ecx
  7f14ed:	mov    (%rax,%rcx,8),%rcx
  7f14f1:	mov    0x10(%rcx),%rsi
  7f14f5:	mov    0x10(%rsi),%rcx
  7f14f9:	movzwl 0x4(%r12),%edx
  7f14ff:	mov    (%rax,%rdx,8),%rdx
  7f1503:	mov    %r15,%rdi
  7f1506:	vzeroupper
  7f1509:	call   *0x1b0(%rcx)
  7f150f:	mov    0x30(%rsp),%rax
  7f1514:	mov    0x28(%rsp),%rcx
  7f1519:	movzwl 0x2(%rcx),%edx
  7f151d:	mov    (%rax,%rdx,8),%rdx
  7f1521:	movzwl (%rcx),%ecx
  7f1524:	mov    %rdx,(%rax,%rcx,8)
  7f1528:	mov    0x28(%rsp),%rax
  7f152d:	lea    0x6(%rax),%rcx
  7f1531:	add    $0x8,%rax
  7f1535:	mov    %rax,%r12
  7f1538:	movzwl (%rcx),%eax
  7f153b:	mov    %r12,0x28(%rsp)
  7f1540:	mov    %eax,%r13d
  7f1543:	jmp    *0x0(%rbp,%r13,8)
  7f1548:	lea    -0x59c3bf(%rip),%rsi        # 255190 <MVM_running_threads_context@@Base+0x215168>
  7f154f:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f1554:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f1560:	mov    0x30(%rsp),%rax
  7f1565:	movzwl (%r12),%ecx
  7f156a:	mov    (%rax,%rcx,8),%rcx
  7f156e:	movzwl 0x2(%r12),%edx
  7f1574:	mov    (%rax,%rdx,8),%rbp
  7f1578:	mov    0x10(%rcx),%r12
  7f157c:	mov    0x10(%rbp),%rsi
  7f1580:	mov    0x10(%rsi),%rax
  7f1584:	lea    0x18(%rbp),%rcx
  7f1588:	mov    %r15,%rdi
  7f158b:	mov    %rbp,%rdx
  7f158e:	vzeroupper
  7f1591:	call   *0x148(%rax)
  7f1597:	mov    %rax,%r13
  7f159a:	lea    0x0(,%rax,8),%r14
  7f15a2:	mov    0x70(%rsp),%rcx
  7f15a7:	mov    (%rcx),%rdi
  7f15aa:	cmp    $0x400,%r14
  7f15b1:	ja     7f16a7 <MVM_interp_run@@Base+0x7847>
  7f15b7:	mov    (%rdi,%rax,8),%rax
  7f15bb:	mov    0x10(%rax),%rcx
  7f15bf:	mov    0x28(%rax),%rdx
  7f15c3:	test   %rcx,%rcx
  7f15c6:	je     7f16a7 <MVM_interp_run@@Base+0x7847>
  7f15cc:	add    $0x10001,%rdx
  7f15d3:	mov    (%rcx),%rsi
  7f15d6:	mov    %rsi,0x10(%rax)
  7f15da:	mov    %rdx,0x28(%rax)
  7f15de:	mov    %rcx,%rbx
  7f15e1:	test   %r13,%r13
  7f15e4:	jle    7f1650 <MVM_interp_run@@Base+0x77f0>
  7f15e6:	xor    %eax,%eax
  7f15e8:	mov    %eax,%r14d
  7f15eb:	jmp    7f1608 <MVM_interp_run@@Base+0x77a8>
  7f15ed:	nopl   (%rax)
  7f15f0:	or     $0x20,%cl
  7f15f3:	mov    %cl,0xd(%r15)
  7f15f7:	mov    %r15,(%rbx,%r14,8)
  7f15fb:	inc    %r14
  7f15fe:	cmp    %r14,%r13
  7f1601:	mov    0x40(%rsp),%r15
  7f1606:	je     7f1650 <MVM_interp_run@@Base+0x77f0>
  7f1608:	mov    %r15,%rdi
  7f160b:	mov    %rbp,%rsi
  7f160e:	mov    %r14,%rdx
  7f1611:	call   9cfdb0 <MVM_repr_at_pos_o@plt>
  7f1616:	test   %rax,%rax
  7f1619:	mov    %rax,%r15
  7f161c:	je     7f15f7 <MVM_interp_run@@Base+0x7797>
  7f161e:	movzbl 0xd(%r12),%eax
  7f1624:	mov    %eax,%ecx
  7f1626:	and    $0x2,%cl
  7f1629:	je     7f15f7 <MVM_interp_run@@Base+0x7797>
  7f162b:	movzbl 0xd(%r15),%ecx
  7f1630:	test   $0x2,%cl
  7f1633:	jne    7f15f7 <MVM_interp_run@@Base+0x7797>
  7f1635:	test   $0x4,%al
  7f1637:	jne    7f15f0 <MVM_interp_run@@Base+0x7790>
  7f1639:	mov    0x40(%rsp),%rdi
  7f163e:	mov    %r12,%rsi
  7f1641:	call   7aaea0 <MVMP6str_get_str@@Base+0x6f0>
  7f1646:	movzbl 0xd(%r15),%ecx
  7f164b:	jmp    7f15f0 <MVM_interp_run@@Base+0x7790>
  7f164d:	nopl   (%rax)
  7f1650:	mov    0x28(%r12),%rdi
  7f1655:	test   %rdi,%rdi
  7f1658:	je     7f165f <MVM_interp_run@@Base+0x77ff>
  7f165a:	call   9ccf10 <mi_free@plt>
  7f165f:	mov    %rbx,0x28(%r12)
  7f1664:	mov    %r13w,0x24(%r12)
  7f166a:	cmpl   $0x0,(%r12)
  7f166f:	lea    0x1e359a(%rip),%rbp        # 9d4c10 <MVM_zig_repr_ops@@Base+0xc48>
  7f1676:	je     7f146c <MVM_interp_run@@Base+0x760c>
  7f167c:	mov    %r15,%rdi
  7f167f:	mov    %r12,%rsi
  7f1682:	call   9cd180 <MVM_sc_wb_hit_st@plt>
  7f1687:	mov    0x28(%rsp),%rax
  7f168c:	lea    0x4(%rax),%rcx
  7f1690:	add    $0x6,%rax
  7f1694:	mov    %rax,%r12
  7f1697:	movzwl (%rcx),%eax
  7f169a:	mov    %r12,0x28(%rsp)
  7f169f:	mov    %eax,%r13d
  7f16a2:	jmp    *0x0(%rbp,%r13,8)
  7f16a7:	xor    %eax,%eax
  7f16a9:	mov    %eax,%ecx
  7f16ab:	mov    %r14,%rsi
  7f16ae:	mov    %rcx,%rdx
  7f16b1:	call   9d2be0 <_mi_malloc_generic@plt>
  7f16b6:	test   %rax,%rax
  7f16b9:	mov    %rax,%rbx
  7f16bc:	jne    7f15e1 <MVM_interp_run@@Base+0x7781>
  7f16c2:	mov    %r14,%rdi
  7f16c5:	call   9ccf40 <MVM_malloc_after_null@plt>
  7f16ca:	mov    %rax,%rbx
  7f16cd:	jmp    7f15e1 <MVM_interp_run@@Base+0x7781>
  7f16d2:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f16e0:	mov    0x30(%rsp),%rax
  7f16e5:	movzwl (%r12),%ecx
  7f16ea:	mov    (%rax,%rcx,8),%rcx
  7f16ee:	mov    0x10(%rcx),%rsi
  7f16f2:	movzwl 0x2(%r12),%ecx
  7f16f8:	movzwl 0x26(%rsi),%edx
  7f16fc:	and    $0xfffffffc,%edx
  7f16ff:	or     (%rax,%rcx,8),%dx
  7f1703:	mov    %dx,0x26(%rsi)
  7f1707:	cmpl   $0x0,(%rsi)
  7f170a:	je     7f171c <MVM_interp_run@@Base+0x78bc>
  7f170c:	mov    %r15,%rdi
  7f170f:	vzeroupper
  7f1712:	call   9cd180 <MVM_sc_wb_hit_st@plt>
  7f1717:	mov    0x28(%rsp),%r12
  7f171c:	lea    0x4(%r12),%rax
  7f1721:	add    $0x6,%r12
  7f1725:	movzwl (%rax),%eax
  7f1728:	mov    %r12,0x28(%rsp)
  7f172d:	mov    %eax,%r13d
  7f1730:	jmp    *0x0(%rbp,%r13,8)
  7f1735:	data16 cs nopw 0x0(%rax,%rax,1)
  7f1740:	mov    0x30(%rsp),%rax
  7f1745:	movzwl (%r12),%ecx
  7f174a:	mov    (%rax,%rcx,8),%rax
  7f174e:	mov    0x10(%rax),%r12
  7f1752:	mov    0x70(%rsp),%rax
  7f1757:	mov    (%rax),%rdi
  7f175a:	mov    0x10(%rdi),%rax
  7f175e:	mov    0x10(%rax),%rcx
  7f1762:	mov    0x28(%rax),%rdx
  7f1766:	test   %rcx,%rcx
  7f1769:	je     7f181c <MVM_interp_run@@Base+0x79bc>
  7f176f:	add    $0x10001,%rdx
  7f1776:	mov    (%rcx),%rsi
  7f1779:	mov    %rsi,0x10(%rax)
  7f177d:	mov    %rdx,0x28(%rax)
  7f1781:	mov    %rcx,%rbx
  7f1784:	mov    0x48(%r12),%rdi
  7f1789:	mov    0x30(%rsp),%rax
  7f178e:	mov    0x28(%rsp),%rcx
  7f1793:	movzwl 0x2(%rcx),%edx
  7f1797:	mov    (%rax,%rdx,8),%edx
  7f179a:	mov    %edx,0x8(%rbx)
  7f179d:	movzwl 0x4(%rcx),%ecx
  7f17a1:	mov    (%rax,%rcx,8),%r14
  7f17a5:	test   %r14,%r14
  7f17a8:	je     7f17ec <MVM_interp_run@@Base+0x798c>
  7f17aa:	movzbl 0xd(%r12),%eax
  7f17b0:	mov    %eax,%ecx
  7f17b2:	and    $0x2,%cl
  7f17b5:	je     7f17ec <MVM_interp_run@@Base+0x798c>
  7f17b7:	movzbl 0xd(%r14),%ecx
  7f17bc:	test   $0x2,%cl
  7f17bf:	jne    7f17ec <MVM_interp_run@@Base+0x798c>
  7f17c1:	test   $0x4,%al
  7f17c3:	jne    7f17e5 <MVM_interp_run@@Base+0x7985>
  7f17c5:	mov    %rdi,%r15
  7f17c8:	mov    0x40(%rsp),%rdi
  7f17cd:	mov    %r12,%rsi
  7f17d0:	vzeroupper
  7f17d3:	call   7aaea0 <MVMP6str_get_str@@Base+0x6f0>
  7f17d8:	mov    %r15,%rdi
  7f17db:	mov    0x40(%rsp),%r15
  7f17e0:	movzbl 0xd(%r14),%ecx
  7f17e5:	or     $0x20,%cl
  7f17e8:	mov    %cl,0xd(%r14)
  7f17ec:	mov    %r14,(%rbx)
  7f17ef:	mov    %rbx,0x48(%r12)
  7f17f4:	vzeroupper
  7f17f7:	call   9ccf10 <mi_free@plt>
  7f17fc:	mov    0x28(%rsp),%rax
  7f1801:	lea    0x6(%rax),%rcx
  7f1805:	add    $0x8,%rax
  7f1809:	mov    %rax,%r12
  7f180c:	movzwl (%rcx),%eax
  7f180f:	mov    %r12,0x28(%rsp)
  7f1814:	mov    %eax,%r13d
  7f1817:	jmp    *0x0(%rbp,%r13,8)
  7f181c:	xor    %eax,%eax
  7f181e:	mov    %eax,%ecx
  7f1820:	mov    $0x10,%esi
  7f1825:	mov    %rcx,%rdx
  7f1828:	vzeroupper
  7f182b:	call   9d2be0 <_mi_malloc_generic@plt>
  7f1830:	test   %rax,%rax
  7f1833:	mov    %rax,%rbx
  7f1836:	jne    7f1784 <MVM_interp_run@@Base+0x7924>
  7f183c:	mov    $0x10,%edi
  7f1841:	call   9ccf40 <MVM_malloc_after_null@plt>
  7f1846:	mov    %rax,%rbx
  7f1849:	jmp    7f1784 <MVM_interp_run@@Base+0x7924>
  7f184e:	lea    -0x59c5fa(%rip),%rsi        # 25525b <MVM_running_threads_context@@Base+0x215233>
  7f1855:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f185a:	mov    0x10(%r15),%rax
  7f185e:	mov    0x640(%rax),%rax
  7f1865:	jmp    7ec906 <MVM_interp_run@@Base+0x2aa6>
  7f186a:	mov    0x10(%r15),%rax
  7f186e:	mov    0x648(%rax),%rax
  7f1875:	jmp    7ec906 <MVM_interp_run@@Base+0x2aa6>
  7f187a:	mov    0x10(%r15),%rax
  7f187e:	mov    0x650(%rax),%rax
  7f1885:	jmp    7ec906 <MVM_interp_run@@Base+0x2aa6>
  7f188a:	mov    0x10(%r15),%rax
  7f188e:	mov    0x658(%rax),%rax
  7f1895:	jmp    7ec906 <MVM_interp_run@@Base+0x2aa6>
  7f189a:	mov    0x10(%r15),%rax
  7f189e:	mov    0x690(%rax),%rax
  7f18a5:	jmp    7ec906 <MVM_interp_run@@Base+0x2aa6>
  7f18aa:	mov    0x10(%r15),%rax
  7f18ae:	mov    0x698(%rax),%rax
  7f18b5:	jmp    7ec906 <MVM_interp_run@@Base+0x2aa6>
  7f18ba:	mov    0x10(%r15),%rax
  7f18be:	mov    0x6a0(%rax),%rax
  7f18c5:	jmp    7ec906 <MVM_interp_run@@Base+0x2aa6>
  7f18ca:	mov    0x10(%r15),%rax
  7f18ce:	mov    0x660(%rax),%rax
  7f18d5:	jmp    7ec906 <MVM_interp_run@@Base+0x2aa6>
  7f18da:	mov    0x30(%rsp),%rax
  7f18df:	movzwl 0x2(%r12),%ecx
  7f18e5:	mov    (%rax,%rcx,8),%rcx
  7f18e9:	test   %rcx,%rcx
  7f18ec:	je     7f2bf9 <MVM_interp_run@@Base+0x8d99>
  7f18f2:	mov    0x10(%rcx),%rcx
  7f18f6:	mov    0x10(%rcx),%rcx
  7f18fa:	xor    %edx,%edx
  7f18fc:	cmpl   $0x8,0x1c8(%rcx)
  7f1903:	sete   %cl
  7f1906:	mov    %cl,%dl
  7f1908:	mov    %edx,%ecx
  7f190a:	movzwl (%r12),%edx
  7f190f:	mov    %rcx,(%rax,%rdx,8)
  7f1913:	mov    0x28(%rsp),%rax
  7f1918:	lea    0x4(%rax),%rcx
  7f191c:	add    $0x6,%rax
  7f1920:	mov    %rax,%r12
  7f1923:	movzwl (%rcx),%eax
  7f1926:	mov    %r12,0x28(%rsp)
  7f192b:	mov    %eax,%r13d
  7f192e:	jmp    *0x0(%rbp,%r13,8)
  7f1933:	mov    0x30(%rsp),%rax
  7f1938:	movzwl 0x2(%r12),%ecx
  7f193e:	mov    (%rax,%rcx,8),%rcx
  7f1942:	test   %rcx,%rcx
  7f1945:	je     7f2bf9 <MVM_interp_run@@Base+0x8d99>
  7f194b:	mov    0x10(%rcx),%rcx
  7f194f:	mov    0x10(%rcx),%rcx
  7f1953:	xor    %edx,%edx
  7f1955:	cmpl   $0x9,0x1c8(%rcx)
  7f195c:	jmp    7f1903 <MVM_interp_run@@Base+0x7aa3>
  7f195e:	mov    0x30(%rsp),%rax
  7f1963:	movzwl 0x2(%r12),%ecx
  7f1969:	mov    (%rax,%rcx,8),%rcx
  7f196d:	test   %rcx,%rcx
  7f1970:	je     7f2bf9 <MVM_interp_run@@Base+0x8d99>
  7f1976:	mov    0x10(%rcx),%rcx
  7f197a:	mov    0x10(%rcx),%rcx
  7f197e:	xor    %edx,%edx
  7f1980:	cmpl   $0xd,0x1c8(%rcx)
  7f1987:	jmp    7f1903 <MVM_interp_run@@Base+0x7aa3>
  7f198c:	mov    0x30(%rsp),%rax
  7f1991:	movzwl 0x2(%r12),%ecx
  7f1997:	mov    (%rax,%rcx,8),%rcx
  7f199b:	test   %rcx,%rcx
  7f199e:	je     7f2bf9 <MVM_interp_run@@Base+0x8d99>
  7f19a4:	mov    0x10(%rcx),%rcx
  7f19a8:	mov    0x10(%rcx),%rcx
  7f19ac:	xor    %edx,%edx
  7f19ae:	cmpl   $0x1,0x1c8(%rcx)
  7f19b5:	jmp    7f1903 <MVM_interp_run@@Base+0x7aa3>
  7f19ba:	mov    0x30(%rsp),%rax
  7f19bf:	movzwl 0x2(%r12),%ecx
  7f19c5:	mov    (%rax,%rcx,8),%rcx
  7f19c9:	test   %rcx,%rcx
  7f19cc:	je     7f2bf9 <MVM_interp_run@@Base+0x8d99>
  7f19d2:	mov    0x10(%rcx),%rcx
  7f19d6:	mov    0x10(%rcx),%rcx
  7f19da:	xor    %edx,%edx
  7f19dc:	cmpl   $0x2,0x1c8(%rcx)
  7f19e3:	jmp    7f1903 <MVM_interp_run@@Base+0x7aa3>
  7f19e8:	nopl   0x0(%rax,%rax,1)
  7f19f0:	mov    0x30(%rsp),%rax
  7f19f5:	movzwl (%r12),%ecx
  7f19fa:	mov    (%rax,%rcx,8),%rsi
  7f19fe:	movzwl 0x2(%r12),%ecx
  7f1a04:	mov    (%rax,%rcx,8),%rdx
  7f1a08:	mov    %r15,%rdi
  7f1a0b:	vzeroupper
  7f1a0e:	call   9d0350 <MVM_hll_set_config@plt>
  7f1a13:	mov    0x28(%rsp),%rax
  7f1a18:	lea    0x4(%rax),%rcx
  7f1a1c:	add    $0x6,%rax
  7f1a20:	mov    %rax,%r12
  7f1a23:	movzwl (%rcx),%eax
  7f1a26:	mov    %r12,0x28(%rsp)
  7f1a2b:	mov    %eax,%r13d
  7f1a2e:	jmp    *0x0(%rbp,%r13,8)
  7f1a33:	mov    0x38(%rsp),%rax
  7f1a38:	mov    0xc8(%rax),%rax
  7f1a3f:	mov    0x8(%rax),%rax
  7f1a43:	jmp    7ec906 <MVM_interp_run@@Base+0x2aa6>
  7f1a48:	mov    0x38(%rsp),%rax
  7f1a4d:	mov    0xc8(%rax),%rax
  7f1a54:	mov    0x18(%rax),%rax
  7f1a58:	jmp    7ec906 <MVM_interp_run@@Base+0x2aa6>
  7f1a5d:	mov    0x38(%rsp),%rax
  7f1a62:	mov    0xc8(%rax),%rax
  7f1a69:	mov    0x20(%rax),%rax
  7f1a6d:	jmp    7ec906 <MVM_interp_run@@Base+0x2aa6>
  7f1a72:	mov    0x38(%rsp),%rax
  7f1a77:	mov    0xc8(%rax),%rax
  7f1a7e:	mov    0x28(%rax),%rax
  7f1a82:	jmp    7ec906 <MVM_interp_run@@Base+0x2aa6>
  7f1a87:	mov    0x38(%rsp),%rax
  7f1a8c:	mov    0xc8(%rax),%rax
  7f1a93:	mov    0x30(%rax),%rax
  7f1a97:	jmp    7ec906 <MVM_interp_run@@Base+0x2aa6>
  7f1a9c:	nopl   0x0(%rax)
  7f1aa0:	mov    0x10(%r15),%rdi
  7f1aa4:	mov    0x9e8(%rdi),%r14
  7f1aab:	add    $0x9f0,%rdi
  7f1ab2:	vzeroupper
  7f1ab5:	call   9ccfc0 <uv_mutex_lock@plt>
  7f1aba:	mov    0x30(%rsp),%rax
  7f1abf:	mov    0x28(%rsp),%rcx
  7f1ac4:	testb  $0x1,0xc(%r14)
  7f1ac9:	jne    7f1b83 <MVM_interp_run@@Base+0x7d23>
  7f1acf:	movzwl 0x2(%rcx),%ecx
  7f1ad3:	mov    (%rax,%rcx,8),%r8
  7f1ad7:	mov    0x10(%r14),%rsi
  7f1adb:	mov    0x10(%rsi),%rax
  7f1adf:	cmpl   $0x2,0x1c8(%rax)
  7f1ae6:	jne    7f1b10 <MVM_interp_run@@Base+0x7cb0>
  7f1ae8:	add    $0x18,%r14
  7f1aec:	mov    %r15,%rdi
  7f1aef:	mov    %r14,%rsi
  7f1af2:	mov    %r8,%rdx
  7f1af5:	call   7d9630 <MVM_str_hash_fetch@@Base>
  7f1afa:	test   %rax,%rax
  7f1afd:	je     7f1b36 <MVM_interp_run@@Base+0x7cd6>
  7f1aff:	mov    %rax,%r12
  7f1b02:	add    $0x8,%r12
  7f1b06:	jmp    7f1b40 <MVM_interp_run@@Base+0x7ce0>
  7f1b08:	nopl   0x0(%rax,%rax,1)
  7f1b10:	lea    0x18(%r14),%rcx
  7f1b14:	mov    %rsp,%rdx
  7f1b17:	movl   $0x8,(%rdx)
  7f1b1d:	lea    0xa0(%rsp),%r12
  7f1b25:	mov    %r15,%rdi
  7f1b28:	mov    %r14,%rdx
  7f1b2b:	mov    %r12,%r9
  7f1b2e:	call   *0x120(%rax)
  7f1b34:	jmp    7f1b40 <MVM_interp_run@@Base+0x7ce0>
  7f1b36:	mov    $0x708,%r12d
  7f1b3c:	add    0x10(%r15),%r12
  7f1b40:	mov    (%r12),%rdx
  7f1b44:	mov    0x30(%rsp),%rax
  7f1b49:	mov    0x28(%rsp),%rcx
  7f1b4e:	movzwl (%rcx),%ecx
  7f1b51:	mov    %rdx,(%rax,%rcx,8)
  7f1b55:	mov    $0x9f0,%edi
  7f1b5a:	add    0x10(%r15),%rdi
  7f1b5e:	call   9ccfd0 <uv_mutex_unlock@plt>
  7f1b63:	mov    0x28(%rsp),%rax
  7f1b68:	lea    0x4(%rax),%rcx
  7f1b6c:	add    $0x6,%rax
  7f1b70:	mov    %rax,%r12
  7f1b73:	movzwl (%rcx),%eax
  7f1b76:	mov    %r12,0x28(%rsp)
  7f1b7b:	mov    %eax,%r13d
  7f1b7e:	jmp    *0x0(%rbp,%r13,8)
  7f1b83:	mov    0x10(%r15),%rdx
  7f1b87:	mov    0x708(%rdx),%rdx
  7f1b8e:	jmp    7f1b4e <MVM_interp_run@@Base+0x7cee>
  7f1b90:	mov    0x10(%r15),%rdi
  7f1b94:	mov    0x9e8(%rdi),%r14
  7f1b9b:	add    $0x9f0,%rdi
  7f1ba2:	vzeroupper
  7f1ba5:	call   9ccfc0 <uv_mutex_lock@plt>
  7f1baa:	mov    0x10(%r14),%rsi
  7f1bae:	mov    0x10(%rsi),%rax
  7f1bb2:	lea    0x18(%r14),%rcx
  7f1bb6:	mov    0x30(%rsp),%rdx
  7f1bbb:	mov    0x28(%rsp),%rdi
  7f1bc0:	movzwl 0x2(%rdi),%r8d
  7f1bc5:	mov    (%rdx,%r8,8),%r8
  7f1bc9:	movzwl 0x4(%rdi),%edi
  7f1bcd:	mov    (%rdx,%rdi,8),%r9
  7f1bd1:	mov    %rsp,%rdx
  7f1bd4:	movl   $0x8,(%rdx)
  7f1bda:	mov    %r15,%rdi
  7f1bdd:	mov    %r14,%rdx
  7f1be0:	call   *0x128(%rax)
  7f1be6:	mov    $0x9f0,%edi
  7f1beb:	add    0x10(%r15),%rdi
  7f1bef:	call   9ccfd0 <uv_mutex_unlock@plt>
  7f1bf4:	mov    0x30(%rsp),%rax
  7f1bf9:	mov    0x28(%rsp),%rcx
  7f1bfe:	movzwl 0x4(%rcx),%edx
  7f1c02:	jmp    7f151d <MVM_interp_run@@Base+0x76bd>
  7f1c07:	mov    0x1a8(%r15),%rax
  7f1c0e:	mov    0x30(%rax),%rax
  7f1c12:	mov    0x20(%rax),%rax
  7f1c16:	mov    0xd0(%rax),%rsi
  7f1c1d:	mov    0x30(%rsp),%rax
  7f1c22:	movzwl 0x2(%r12),%ecx
  7f1c28:	mov    (%rax,%rcx,8),%rdx
  7f1c2c:	mov    %r15,%rdi
  7f1c2f:	vzeroupper
  7f1c32:	call   9d0360 <MVM_hll_sym_get@plt>
  7f1c37:	jmp    7f3e92 <MVM_interp_run@@Base+0xa032>
  7f1c3c:	mov    0x10(%r15),%rdi
  7f1c40:	mov    0x1a8(%r15),%rax
  7f1c47:	mov    0x9b8(%rdi),%r12
  7f1c4e:	mov    0x30(%rax),%rax
  7f1c52:	mov    0x20(%rax),%rax
  7f1c56:	mov    0xd0(%rax),%r14
  7f1c5d:	add    $0x9c0,%rdi
  7f1c64:	vzeroupper
  7f1c67:	call   9ccfc0 <uv_mutex_lock@plt>
  7f1c6c:	testb  $0x1,0xc(%r12)
  7f1c72:	jne    7f1e93 <MVM_interp_run@@Base+0x8033>
  7f1c78:	mov    0x10(%r12),%rsi
  7f1c7d:	mov    0x10(%rsi),%rax
  7f1c81:	cmpl   $0x2,0x1c8(%rax)
  7f1c88:	jne    7f1cb7 <MVM_interp_run@@Base+0x7e57>
  7f1c8a:	add    $0x18,%r12
  7f1c8e:	mov    %r15,%rdi
  7f1c91:	mov    %r12,%rsi
  7f1c94:	mov    %r14,%rdx
  7f1c97:	call   7d9630 <MVM_str_hash_fetch@@Base>
  7f1c9c:	test   %rax,%rax
  7f1c9f:	je     7f1cee <MVM_interp_run@@Base+0x7e8e>
  7f1ca1:	mov    %rax,%r13
  7f1ca4:	add    $0x8,%r13
  7f1ca8:	mov    0x0(%r13),%rcx
  7f1cac:	mov    0x10(%r15),%rax
  7f1cb0:	test   %rcx,%rcx
  7f1cb3:	jne    7f1d05 <MVM_interp_run@@Base+0x7ea5>
  7f1cb5:	jmp    7f1d15 <MVM_interp_run@@Base+0x7eb5>
  7f1cb7:	lea    0x18(%r12),%rcx
  7f1cbc:	mov    %rsp,%rdx
  7f1cbf:	movl   $0x8,(%rdx)
  7f1cc5:	lea    0xa0(%rsp),%r13
  7f1ccd:	mov    %r15,%rdi
  7f1cd0:	mov    %r12,%rdx
  7f1cd3:	mov    %r14,%r8
  7f1cd6:	mov    %r13,%r9
  7f1cd9:	call   *0x120(%rax)
  7f1cdf:	mov    0x0(%r13),%rcx
  7f1ce3:	mov    0x10(%r15),%rax
  7f1ce7:	test   %rcx,%rcx
  7f1cea:	jne    7f1d05 <MVM_interp_run@@Base+0x7ea5>
  7f1cec:	jmp    7f1d15 <MVM_interp_run@@Base+0x7eb5>
  7f1cee:	mov    $0x708,%r13d
  7f1cf4:	add    0x10(%r15),%r13
  7f1cf8:	mov    0x0(%r13),%rcx
  7f1cfc:	mov    0x10(%r15),%rax
  7f1d00:	test   %rcx,%rcx
  7f1d03:	je     7f1d15 <MVM_interp_run@@Base+0x7eb5>
  7f1d05:	mov    %rcx,%rdx
  7f1d08:	cmp    0x708(%rax),%rcx
  7f1d0f:	jne    7f1e13 <MVM_interp_run@@Base+0x7fb3>
  7f1d15:	mov    0x660(%rax),%rax
  7f1d1c:	mov    0x10(%rax),%rsi
  7f1d20:	mov    0x10(%rsi),%rax
  7f1d24:	mov    %r15,%rdi
  7f1d27:	call   *0x8(%rax)
  7f1d2a:	mov    %rax,0xa0(%rsp)
  7f1d32:	mov    0x10(%rax),%rcx
  7f1d36:	mov    0x10(%rcx),%rdx
  7f1d3a:	mov    0x10(%rdx),%rdx
  7f1d3e:	test   %rdx,%rdx
  7f1d41:	je     7f1d9e <MVM_interp_run@@Base+0x7f3e>
  7f1d43:	mov    0x60(%r15),%esi
  7f1d47:	cmp    $0xf,%rsi
  7f1d4b:	ja     7f1eac <MVM_interp_run@@Base+0x804c>
  7f1d51:	mov    0x70(%r15),%r8
  7f1d55:	lea    0xa0(%rsp),%r9
  7f1d5d:	mov    %r9,(%r8,%rsi,8)
  7f1d61:	inc    %esi
  7f1d63:	mov    %esi,0x60(%r15)
  7f1d67:	mov    %rdx,%rdi
  7f1d6a:	mov    %rcx,%rsi
  7f1d6d:	mov    %rax,%rdx
  7f1d70:	mov    %rdi,%rax
  7f1d73:	lea    0x18(%rdx),%rcx
  7f1d77:	mov    %r15,%rdi
  7f1d7a:	call   *%rax
  7f1d7c:	decl   0x60(%r15)
  7f1d80:	mov    0xa0(%rsp),%r14
  7f1d88:	mov    0x10(%r15),%rax
  7f1d8c:	mov    0x9b8(%rax),%rdx
  7f1d93:	testb  $0x1,0xc(%rdx)
  7f1d97:	je     7f1db6 <MVM_interp_run@@Base+0x7f56>
  7f1d99:	jmp    7f1ed5 <MVM_interp_run@@Base+0x8075>
  7f1d9e:	mov    %rax,%r14
  7f1da1:	mov    0x10(%r15),%rax
  7f1da5:	mov    0x9b8(%rax),%rdx
  7f1dac:	testb  $0x1,0xc(%rdx)
  7f1db0:	jne    7f1ed5 <MVM_interp_run@@Base+0x8075>
  7f1db6:	mov    0x1a8(%r15),%rax
  7f1dbd:	mov    0x30(%rax),%rax
  7f1dc1:	mov    0x20(%rax),%rax
  7f1dc5:	mov    0xd0(%rax),%r8
  7f1dcc:	mov    0x10(%rdx),%rsi
  7f1dd0:	mov    0x10(%rsi),%rax
  7f1dd4:	cmpl   $0x2,0x1c8(%rax)
  7f1ddb:	jne    7f1df7 <MVM_interp_run@@Base+0x7f97>
  7f1ddd:	lea    0x18(%rdx),%rcx
  7f1de1:	mov    %rsp,%rax
  7f1de4:	movl   $0x8,(%rax)
  7f1dea:	mov    %r15,%rdi
  7f1ded:	mov    %r14,%r9
  7f1df0:	call   9d16c0 <MVMHash_bind_key@plt>
  7f1df5:	jmp    7f1e10 <MVM_interp_run@@Base+0x7fb0>
  7f1df7:	lea    0x18(%rdx),%rcx
  7f1dfb:	mov    %rsp,%rdi
  7f1dfe:	movl   $0x8,(%rdi)
  7f1e04:	mov    %r15,%rdi
  7f1e07:	mov    %r14,%r9
  7f1e0a:	call   *0x128(%rax)
  7f1e10:	mov    %r14,%rdx
  7f1e13:	testb  $0x1,0xc(%rdx)
  7f1e17:	jne    7f1ed5 <MVM_interp_run@@Base+0x8075>
  7f1e1d:	mov    0x30(%rsp),%rax
  7f1e22:	mov    0x28(%rsp),%rcx
  7f1e27:	movzwl 0x2(%rcx),%esi
  7f1e2b:	mov    (%rax,%rsi,8),%r8
  7f1e2f:	movzwl 0x4(%rcx),%ecx
  7f1e33:	mov    (%rax,%rcx,8),%r9
  7f1e37:	mov    0x10(%rdx),%rsi
  7f1e3b:	mov    0x10(%rsi),%rax
  7f1e3f:	cmpl   $0x2,0x1c8(%rax)
  7f1e46:	jne    7f1e5f <MVM_interp_run@@Base+0x7fff>
  7f1e48:	lea    0x18(%rdx),%rcx
  7f1e4c:	mov    %rsp,%rax
  7f1e4f:	movl   $0x8,(%rax)
  7f1e55:	mov    %r15,%rdi
  7f1e58:	call   9d16c0 <MVMHash_bind_key@plt>
  7f1e5d:	jmp    7f1e75 <MVM_interp_run@@Base+0x8015>
  7f1e5f:	lea    0x18(%rdx),%rcx
  7f1e63:	mov    %rsp,%rdi
  7f1e66:	movl   $0x8,(%rdi)
  7f1e6c:	mov    %r15,%rdi
  7f1e6f:	call   *0x128(%rax)
  7f1e75:	mov    0x30(%rsp),%rax
  7f1e7a:	mov    0x28(%rsp),%rcx
  7f1e7f:	movzwl 0x4(%rcx),%edx
  7f1e83:	mov    (%rax,%rdx,8),%rdx
  7f1e87:	movzwl (%rcx),%ecx
  7f1e8a:	mov    %rdx,(%rax,%rcx,8)
  7f1e8e:	jmp    7f2136 <MVM_interp_run@@Base+0x82d6>
  7f1e93:	mov    0x10(%r15),%rax
  7f1e97:	mov    0x708(%rax),%rcx
  7f1e9e:	test   %rcx,%rcx
  7f1ea1:	jne    7f1d05 <MVM_interp_run@@Base+0x7ea5>
  7f1ea7:	jmp    7f1d15 <MVM_interp_run@@Base+0x7eb5>
  7f1eac:	lea    0xa0(%rsp),%rsi
  7f1eb4:	mov    %r15,%rdi
  7f1eb7:	call   7ab120 <MVMP6str_get_str@@Base+0x970>
  7f1ebc:	mov    0xa0(%rsp),%rdx
  7f1ec4:	mov    0x10(%rdx),%rsi
  7f1ec8:	mov    0x10(%rsi),%rax
  7f1ecc:	mov    0x10(%rax),%rdi
  7f1ed0:	jmp    7f1d70 <MVM_interp_run@@Base+0x7f10>
  7f1ed5:	lea    -0x5a084b(%rip),%rsi        # 251691 <MVM_running_threads_context@@Base+0x211669>
  7f1edc:	mov    %r15,%rdi
  7f1edf:	call   9cfee0 <MVM_exception_throw_not_concrete@plt>
  7f1ee4:	mov    0x30(%rsp),%rax
  7f1ee9:	movzwl 0x2(%r12),%ecx
  7f1eef:	mov    (%rax,%rcx,8),%rsi
  7f1ef3:	movzwl 0x4(%r12),%ecx
  7f1ef9:	mov    (%rax,%rcx,8),%rdx
  7f1efd:	mov    %r15,%rdi
  7f1f00:	vzeroupper
  7f1f03:	call   9d0360 <MVM_hll_sym_get@plt>
  7f1f08:	jmp    7f3139 <MVM_interp_run@@Base+0x92d9>
  7f1f0d:	mov    0x10(%r15),%rdi
  7f1f11:	mov    0x9b8(%rdi),%r13
  7f1f18:	mov    0x30(%rsp),%rax
  7f1f1d:	movzwl (%r12),%ecx
  7f1f22:	mov    (%rax,%rcx,8),%r14
  7f1f26:	add    $0x9c0,%rdi
  7f1f2d:	vzeroupper
  7f1f30:	call   9ccfc0 <uv_mutex_lock@plt>
  7f1f35:	testb  $0x1,0xc(%r13)
  7f1f3a:	jne    7f2164 <MVM_interp_run@@Base+0x8304>
  7f1f40:	mov    0x10(%r13),%rsi
  7f1f44:	mov    0x10(%rsi),%rax
  7f1f48:	cmpl   $0x2,0x1c8(%rax)
  7f1f4f:	jne    7f1f7e <MVM_interp_run@@Base+0x811e>
  7f1f51:	add    $0x18,%r13
  7f1f55:	mov    %r15,%rdi
  7f1f58:	mov    %r13,%rsi
  7f1f5b:	mov    %r14,%rdx
  7f1f5e:	call   7d9630 <MVM_str_hash_fetch@@Base>
  7f1f63:	test   %rax,%rax
  7f1f66:	je     7f1fb4 <MVM_interp_run@@Base+0x8154>
  7f1f68:	mov    %rax,%r12
  7f1f6b:	add    $0x8,%r12
  7f1f6f:	mov    (%r12),%rcx
  7f1f73:	mov    0x10(%r15),%rax
  7f1f77:	test   %rcx,%rcx
  7f1f7a:	jne    7f1fcb <MVM_interp_run@@Base+0x816b>
  7f1f7c:	jmp    7f1fdb <MVM_interp_run@@Base+0x817b>
  7f1f7e:	lea    0x18(%r13),%rcx
  7f1f82:	mov    %rsp,%rdx
  7f1f85:	movl   $0x8,(%rdx)
  7f1f8b:	lea    0xa0(%rsp),%r12
  7f1f93:	mov    %r15,%rdi
  7f1f96:	mov    %r13,%rdx
  7f1f99:	mov    %r14,%r8
  7f1f9c:	mov    %r12,%r9
  7f1f9f:	call   *0x120(%rax)
  7f1fa5:	mov    (%r12),%rcx
  7f1fa9:	mov    0x10(%r15),%rax
  7f1fad:	test   %rcx,%rcx
  7f1fb0:	jne    7f1fcb <MVM_interp_run@@Base+0x816b>
  7f1fb2:	jmp    7f1fdb <MVM_interp_run@@Base+0x817b>
  7f1fb4:	mov    $0x708,%r12d
  7f1fba:	add    0x10(%r15),%r12
  7f1fbe:	mov    (%r12),%rcx
  7f1fc2:	mov    0x10(%r15),%rax
  7f1fc6:	test   %rcx,%rcx
  7f1fc9:	je     7f1fdb <MVM_interp_run@@Base+0x817b>
  7f1fcb:	mov    %rcx,%rdx
  7f1fce:	cmp    0x708(%rax),%rcx
  7f1fd5:	jne    7f20d4 <MVM_interp_run@@Base+0x8274>
  7f1fdb:	mov    0x660(%rax),%rax
  7f1fe2:	mov    0x10(%rax),%rsi
  7f1fe6:	mov    0x10(%rsi),%rax
  7f1fea:	mov    %r15,%rdi
  7f1fed:	call   *0x8(%rax)
  7f1ff0:	mov    %rax,0xa0(%rsp)
  7f1ff8:	mov    0x10(%rax),%rcx
  7f1ffc:	mov    0x10(%rcx),%rdx
  7f2000:	mov    0x10(%rdx),%rdx
  7f2004:	test   %rdx,%rdx
  7f2007:	je     7f2064 <MVM_interp_run@@Base+0x8204>
  7f2009:	mov    0x60(%r15),%esi
  7f200d:	cmp    $0xf,%rsi
  7f2011:	ja     7f217d <MVM_interp_run@@Base+0x831d>
  7f2017:	mov    0x70(%r15),%r8
  7f201b:	lea    0xa0(%rsp),%r9
  7f2023:	mov    %r9,(%r8,%rsi,8)
  7f2027:	inc    %esi
  7f2029:	mov    %esi,0x60(%r15)
  7f202d:	mov    %rdx,%rdi
  7f2030:	mov    %rcx,%rsi
  7f2033:	mov    %rax,%rdx
  7f2036:	mov    %rdi,%rax
  7f2039:	lea    0x18(%rdx),%rcx
  7f203d:	mov    %r15,%rdi
  7f2040:	call   *%rax
  7f2042:	decl   0x60(%r15)
  7f2046:	mov    0xa0(%rsp),%r14
  7f204e:	mov    0x10(%r15),%rax
  7f2052:	mov    0x9b8(%rax),%rdx
  7f2059:	testb  $0x1,0xc(%rdx)
  7f205d:	je     7f207c <MVM_interp_run@@Base+0x821c>
  7f205f:	jmp    7f1ed5 <MVM_interp_run@@Base+0x8075>
  7f2064:	mov    %rax,%r14
  7f2067:	mov    0x10(%r15),%rax
  7f206b:	mov    0x9b8(%rax),%rdx
  7f2072:	testb  $0x1,0xc(%rdx)
  7f2076:	jne    7f1ed5 <MVM_interp_run@@Base+0x8075>
  7f207c:	mov    0x30(%rsp),%rax
  7f2081:	mov    0x28(%rsp),%rcx
  7f2086:	movzwl (%rcx),%ecx
  7f2089:	mov    (%rax,%rcx,8),%r8
  7f208d:	mov    0x10(%rdx),%rsi
  7f2091:	mov    0x10(%rsi),%rax
  7f2095:	cmpl   $0x2,0x1c8(%rax)
  7f209c:	jne    7f20b8 <MVM_interp_run@@Base+0x8258>
  7f209e:	lea    0x18(%rdx),%rcx
  7f20a2:	mov    %rsp,%rax
  7f20a5:	movl   $0x8,(%rax)
  7f20ab:	mov    %r15,%rdi
  7f20ae:	mov    %r14,%r9
  7f20b1:	call   9d16c0 <MVMHash_bind_key@plt>
  7f20b6:	jmp    7f20d1 <MVM_interp_run@@Base+0x8271>
  7f20b8:	lea    0x18(%rdx),%rcx
  7f20bc:	mov    %rsp,%rdi
  7f20bf:	movl   $0x8,(%rdi)
  7f20c5:	mov    %r15,%rdi
  7f20c8:	mov    %r14,%r9
  7f20cb:	call   *0x128(%rax)
  7f20d1:	mov    %r14,%rdx
  7f20d4:	testb  $0x1,0xc(%rdx)
  7f20d8:	jne    7f1ed5 <MVM_interp_run@@Base+0x8075>
  7f20de:	mov    0x30(%rsp),%rax
  7f20e3:	mov    0x28(%rsp),%rcx
  7f20e8:	movzwl 0x2(%rcx),%esi
  7f20ec:	mov    (%rax,%rsi,8),%r8
  7f20f0:	movzwl 0x4(%rcx),%ecx
  7f20f4:	mov    (%rax,%rcx,8),%r9
  7f20f8:	mov    0x10(%rdx),%rsi
  7f20fc:	mov    0x10(%rsi),%rax
  7f2100:	cmpl   $0x2,0x1c8(%rax)
  7f2107:	jne    7f2120 <MVM_interp_run@@Base+0x82c0>
  7f2109:	lea    0x18(%rdx),%rcx
  7f210d:	mov    %rsp,%rax
  7f2110:	movl   $0x8,(%rax)
  7f2116:	mov    %r15,%rdi
  7f2119:	call   9d16c0 <MVMHash_bind_key@plt>
  7f211e:	jmp    7f2136 <MVM_interp_run@@Base+0x82d6>
  7f2120:	lea    0x18(%rdx),%rcx
  7f2124:	mov    %rsp,%rdi
  7f2127:	movl   $0x8,(%rdi)
  7f212d:	mov    %r15,%rdi
  7f2130:	call   *0x128(%rax)
  7f2136:	mov    $0x9c0,%edi
  7f213b:	add    0x10(%r15),%rdi
  7f213f:	call   9ccfd0 <uv_mutex_unlock@plt>
  7f2144:	mov    0x28(%rsp),%rax
  7f2149:	lea    0x6(%rax),%rcx
  7f214d:	add    $0x8,%rax
  7f2151:	mov    %rax,%r12
  7f2154:	movzwl (%rcx),%eax
  7f2157:	mov    %r12,0x28(%rsp)
  7f215c:	mov    %eax,%r13d
  7f215f:	jmp    *0x0(%rbp,%r13,8)
  7f2164:	mov    0x10(%r15),%rax
  7f2168:	mov    0x708(%rax),%rcx
  7f216f:	test   %rcx,%rcx
  7f2172:	jne    7f1fcb <MVM_interp_run@@Base+0x816b>
  7f2178:	jmp    7f1fdb <MVM_interp_run@@Base+0x817b>
  7f217d:	lea    0xa0(%rsp),%rsi
  7f2185:	mov    %r15,%rdi
  7f2188:	call   7ab120 <MVMP6str_get_str@@Base+0x970>
  7f218d:	mov    0xa0(%rsp),%rdx
  7f2195:	mov    0x10(%rdx),%rsi
  7f2199:	mov    0x10(%rsi),%rax
  7f219d:	mov    0x10(%rax),%rdi
  7f21a1:	jmp    7f2036 <MVM_interp_run@@Base+0x81d6>
  7f21a6:	cs nopw 0x0(%rax,%rax,1)
  7f21b0:	mov    0x30(%rsp),%rax
  7f21b5:	movzwl 0x2(%r12),%ecx
  7f21bb:	mov    (%rax,%rcx,8),%rsi
  7f21bf:	mov    %r15,%rdi
  7f21c2:	vzeroupper
  7f21c5:	call   9d0370 <MVM_hll_get_config_for@plt>
  7f21ca:	mov    0x30(%rsp),%rcx
  7f21cf:	mov    0x28(%rsp),%rdx
  7f21d4:	movzwl (%rdx),%esi
  7f21d7:	mov    (%rcx,%rsi,8),%rcx
  7f21db:	mov    0x10(%rcx),%rcx
  7f21df:	mov    %rax,0x50(%rcx)
  7f21e3:	lea    0x4(%rdx),%rax
  7f21e7:	add    $0x6,%rdx
  7f21eb:	mov    %rdx,%r12
  7f21ee:	movzwl (%rax),%eax
  7f21f1:	mov    %rdx,0x28(%rsp)
  7f21f6:	mov    %eax,%r13d
  7f21f9:	jmp    *0x0(%rbp,%r13,8)
  7f21fe:	xchg   %ax,%ax
  7f2200:	mov    0x30(%rsp),%rax
  7f2205:	movzwl 0x2(%r12),%ecx
  7f220b:	mov    (%rax,%rcx,8),%rcx
  7f220f:	movzwl (%r12),%edx
  7f2214:	mov    (%rax,%rdx,8),%rax
  7f2218:	mov    0x10(%rax),%rax
  7f221c:	mov    %rcx,0x58(%rax)
  7f2220:	lea    0x4(%r12),%rax
  7f2225:	add    $0x6,%r12
  7f2229:	movzwl (%rax),%eax
  7f222c:	mov    %r12,0x28(%rsp)
  7f2231:	mov    %eax,%r13d
  7f2234:	jmp    *0x0(%rbp,%r13,8)
  7f2239:	lea    -0x59d130(%rip),%rsi        # 255110 <MVM_running_threads_context@@Base+0x2150e8>
  7f2240:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f2245:	data16 cs nopw 0x0(%rax,%rax,1)
  7f2250:	mov    $0x990,%edi
  7f2255:	add    0x10(%r15),%rdi
  7f2259:	vzeroupper
  7f225c:	call   9ccfc0 <uv_mutex_lock@plt>
  7f2261:	mov    0x10(%r15),%rdi
  7f2265:	incq   0x988(%rdi)
  7f226c:	add    $0x990,%rdi
  7f2273:	call   9ccfd0 <uv_mutex_unlock@plt>
  7f2278:	mov    0x28(%rsp),%rax
  7f227d:	lea    0x2(%rax),%r12
  7f2281:	movzwl (%rax),%eax
  7f2284:	mov    %r12,0x28(%rsp)
  7f2289:	mov    %eax,%r13d
  7f228c:	jmp    *0x0(%rbp,%r13,8)
  7f2291:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f22a0:	mov    $0x990,%edi
  7f22a5:	add    0x10(%r15),%rdi
  7f22a9:	vzeroupper
  7f22ac:	call   9ccfc0 <uv_mutex_lock@plt>
  7f22b1:	mov    0x10(%r15),%rdi
  7f22b5:	decq   0x988(%rdi)
  7f22bc:	add    $0x990,%rdi
  7f22c3:	call   9ccfd0 <uv_mutex_unlock@plt>
  7f22c8:	mov    0x28(%rsp),%rax
  7f22cd:	lea    0x2(%rax),%r12
  7f22d1:	movzwl (%rax),%eax
  7f22d4:	mov    %r12,0x28(%rsp)
  7f22d9:	mov    %eax,%r13d
  7f22dc:	jmp    *0x0(%rbp,%r13,8)
  7f22e1:	mov    0x30(%rsp),%rax
  7f22e6:	movzwl 0x2(%r12),%ecx
  7f22ec:	mov    (%rax,%rcx,8),%rsi
  7f22f0:	mov    %r15,%rdi
  7f22f3:	vzeroupper
  7f22f6:	call   9d0380 <MVM_iter@plt>
  7f22fb:	jmp    7f3e92 <MVM_interp_run@@Base+0xa032>
  7f2300:	mov    0x30(%rsp),%rbx
  7f2305:	movzwl 0x2(%r12),%eax
  7f230b:	mov    (%rbx,%rax,8),%rdx
  7f230f:	testb  $0x1,0xc(%rdx)
  7f2313:	jne    7fceca <MVM_interp_run@@Base+0x1306a>
  7f2319:	mov    0x10(%rdx),%rax
  7f231d:	mov    0x10(%rax),%rcx
  7f2321:	cmpl   $0xf,0x1c8(%rcx)
  7f2328:	jne    7f2465 <MVM_interp_run@@Base+0x8605>
  7f232e:	cmpl   $0x4,0x18(%rdx)
  7f2332:	jne    7f2465 <MVM_interp_run@@Base+0x8605>
  7f2338:	mov    0x28(%rdx),%eax
  7f233b:	mov    %eax,%r14d
  7f233e:	test   %r14,%r14
  7f2341:	je     7f24bb <MVM_interp_run@@Base+0x865b>
  7f2347:	mov    0x20(%rdx),%rax
  7f234b:	mov    0x18(%rax),%r13
  7f234f:	test   %r13,%r13
  7f2352:	je     7f24b5 <MVM_interp_run@@Base+0x8655>
  7f2358:	cmpb   $0x0,0x3(%r13)
  7f235d:	jne    7f248d <MVM_interp_run@@Base+0x862d>
  7f2363:	movzbl 0x0(%r13),%ecx
  7f2368:	mov    $0x1,%eax
  7f236d:	test   %cl,%cl
  7f236f:	js     7f2388 <MVM_interp_run@@Base+0x8528>
  7f2371:	movzbl 0x1(%r13),%edx
  7f2376:	test   %dl,%dl
  7f2378:	je     7f23f0 <MVM_interp_run@@Base+0x8590>
  7f237a:	movzbl %dl,%esi
  7f237d:	mov    %r13,%rdi
  7f2380:	vzeroupper
  7f2383:	call   7d6300 <MVM_str_hash_at_start@@Base+0x80>
  7f2388:	cmp    %eax,%r14d
  7f238b:	je     7f24bb <MVM_interp_run@@Base+0x865b>
  7f2391:	test   %r13,%r13
  7f2394:	je     7f24c7 <MVM_interp_run@@Base+0x8667>
  7f239a:	cmpb   $0x0,0x3(%r13)
  7f239f:	jne    7f24a1 <MVM_interp_run@@Base+0x8641>
  7f23a5:	movzbl 0x0(%r13),%eax
  7f23aa:	test   %al,%al
  7f23ac:	js     7f24c7 <MVM_interp_run@@Base+0x8667>
  7f23b2:	movzbl 0x1(%r13),%ecx
  7f23b7:	test   %cl,%cl
  7f23b9:	je     7f23d0 <MVM_interp_run@@Base+0x8570>
  7f23bb:	mov    %r14d,%edx
  7f23be:	movzbl %cl,%esi
  7f23c1:	mov    %r13,%rdi
  7f23c4:	vzeroupper
  7f23c7:	call   7b10b0 <MVM_ptr_hash_fetch_and_delete@@Base+0x2f20>
  7f23cc:	jmp    7f2430 <MVM_interp_run@@Base+0x85d0>
  7f23ce:	xchg   %ax,%ax
  7f23d0:	test   %al,%al
  7f23d2:	je     7f2417 <MVM_interp_run@@Base+0x85b7>
  7f23d4:	movzbl 0x2(%r13),%eax
  7f23d9:	imul   %rax,%r14
  7f23dd:	sub    %r14,%r13
  7f23e0:	mov    %r13,%rax
  7f23e3:	jmp    7f2430 <MVM_interp_run@@Base+0x85d0>
  7f23e5:	data16 cs nopw 0x0(%rax,%rax,1)
  7f23f0:	mov    0x4(%r13),%edx
  7f23f4:	test   %cl,%cl
  7f23f6:	je     7f245c <MVM_interp_run@@Base+0x85fc>
  7f23f8:	test   %edx,%edx
  7f23fa:	je     7f2388 <MVM_interp_run@@Base+0x8528>
  7f23fc:	movzbl 0x14(%r13),%eax
  7f2401:	movzbl 0x16(%r13),%ecx
  7f2406:	mov    $0x1,%edx
  7f240b:	shlx   %eax,%edx,%eax
  7f2410:	add    %ecx,%eax
  7f2412:	jmp    7f2388 <MVM_interp_run@@Base+0x8528>
  7f2417:	mov    %r14d,%eax
  7f241a:	dec    %eax
  7f241c:	mov    0xc(%r13),%ecx
  7f2420:	add    %r13,%rcx
  7f2423:	movzbl 0x2(%r13),%edx
  7f2428:	imul   %rdx,%rax
  7f242c:	add    %rcx,%rax
  7f242f:	nop
  7f2430:	mov    (%rax),%rax
  7f2433:	movzwl (%r12),%ecx
  7f2438:	mov    %rax,(%rbx,%rcx,8)
  7f243c:	mov    0x28(%rsp),%rax
  7f2441:	lea    0x4(%rax),%rcx
  7f2445:	add    $0x6,%rax
  7f2449:	mov    %rax,%r12
  7f244c:	movzwl (%rcx),%eax
  7f244f:	mov    %r12,0x28(%rsp)
  7f2454:	mov    %eax,%r13d
  7f2457:	jmp    *0x0(%rbp,%r13,8)
  7f245c:	inc    %edx
  7f245e:	mov    %edx,%eax
  7f2460:	jmp    7f2388 <MVM_interp_run@@Base+0x8528>
  7f2465:	mov    0x1c0(%rcx),%rdx
  7f246c:	mov    0x98(%rax),%rax
  7f2473:	test   %rax,%rax
  7f2476:	lea    -0x41cc8f(%rip),%rcx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7f247d:	cmovne %rax,%rcx
  7f2481:	lea    -0x4241a8(%rip),%rsi        # 3ce2e0 <MVM_running_threads_context@@Base+0x38e2b8>
  7f2488:	jmp    7ea3ac <MVM_interp_run@@Base+0x54c>
  7f248d:	lea    -0x5a34bc(%rip),%rsi        # 24efd8 <MVM_running_threads_context@@Base+0x20efb0>
  7f2494:	xor    %eax,%eax
  7f2496:	mov    %r15,%rdi
  7f2499:	vzeroupper
  7f249c:	call   9cd6b0 <MVM_oops@plt>
  7f24a1:	lea    -0x5a33a3(%rip),%rsi        # 24f105 <MVM_running_threads_context@@Base+0x20f0dd>
  7f24a8:	xor    %eax,%eax
  7f24aa:	mov    %r15,%rdi
  7f24ad:	vzeroupper
  7f24b0:	call   9cd6b0 <MVM_oops@plt>
  7f24b5:	cmp    $0x1,%r14d
  7f24b9:	jne    7f24c7 <MVM_interp_run@@Base+0x8667>
  7f24bb:	lea    -0x58f57d(%rip),%rsi        # 262f45 <MVM_running_threads_context@@Base+0x222f1d>
  7f24c2:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f24c7:	lea    -0x58f4f7(%rip),%rsi        # 262fd7 <MVM_running_threads_context@@Base+0x222faf>
  7f24ce:	xor    %eax,%eax
  7f24d0:	mov    %r15,%rdi
  7f24d3:	vzeroupper
  7f24d6:	call   9cd6b0 <MVM_oops@plt>
  7f24db:	mov    0x30(%rsp),%rax
  7f24e0:	movzwl 0x2(%r12),%ecx
  7f24e6:	mov    (%rax,%rcx,8),%rdx
  7f24ea:	testb  $0x1,0xc(%rdx)
  7f24ee:	jne    7fceca <MVM_interp_run@@Base+0x1306a>
  7f24f4:	mov    %r15,%rdi
  7f24f7:	mov    %rdx,%rsi
  7f24fa:	vzeroupper
  7f24fd:	call   9d0390 <MVM_iterval@plt>
  7f2502:	jmp    7f3e92 <MVM_interp_run@@Base+0xa032>
  7f2507:	mov    0x30(%rsp),%rax
  7f250c:	movzwl 0x2(%r12),%ecx
  7f2512:	mov    (%rax,%rcx,8),%rcx
  7f2516:	mov    0x10(%rcx),%rdx
  7f251a:	mov    0x10(%rdx),%rdx
  7f251e:	cmpl   $0x6,0x1c8(%rdx)
  7f2525:	jne    7f2536 <MVM_interp_run@@Base+0x86d6>
  7f2527:	testb  $0x1,0xc(%rcx)
  7f252b:	jne    7f2536 <MVM_interp_run@@Base+0x86d6>
  7f252d:	mov    0x30(%rcx),%rcx
  7f2531:	jmp    7f190a <MVM_interp_run@@Base+0x7aaa>
  7f2536:	lea    -0x5ac00d(%rip),%rsi        # 246530 <MVM_running_threads_context@@Base+0x206508>
  7f253d:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f2542:	mov    0x30(%rsp),%rax
  7f2547:	movzwl 0x2(%r12),%ecx
  7f254d:	mov    (%rax,%rcx,8),%rcx
  7f2551:	mov    0x10(%rcx),%rdx
  7f2555:	mov    0x10(%rdx),%rdx
  7f2559:	cmpl   $0x6,0x1c8(%rdx)
  7f2560:	je     7eecf2 <MVM_interp_run@@Base+0x4e92>
  7f2566:	xor    %ecx,%ecx
  7f2568:	movzwl (%r12),%edx
  7f256d:	mov    %rcx,(%rax,%rdx,8)
  7f2571:	mov    0x28(%rsp),%rax
  7f2576:	lea    0x4(%rax),%rcx
  7f257a:	add    $0x6,%rax
  7f257e:	mov    %rax,%r12
  7f2581:	movzwl (%rcx),%eax
  7f2584:	mov    %r12,0x28(%rsp)
  7f2589:	mov    %eax,%r13d
  7f258c:	jmp    *0x0(%rbp,%r13,8)
  7f2591:	mov    0x30(%rsp),%rax
  7f2596:	movzwl 0x2(%r12),%ecx
  7f259c:	mov    (%rax,%rcx,8),%rsi
  7f25a0:	mov    %r15,%rdi
  7f25a3:	vzeroupper
  7f25a6:	call   9d03a0 <MVM_frame_get_code_object@plt>
  7f25ab:	jmp    7f3e92 <MVM_interp_run@@Base+0xa032>
  7f25b0:	mov    0x30(%rsp),%rax
  7f25b5:	movzwl (%r12),%ecx
  7f25ba:	mov    (%rax,%rcx,8),%r13
  7f25be:	mov    0x10(%r13),%rcx
  7f25c2:	mov    0x10(%rcx),%rcx
  7f25c6:	cmpl   $0x6,0x1c8(%rcx)
  7f25cd:	jne    7f2631 <MVM_interp_run@@Base+0x87d1>
  7f25cf:	movzwl 0x2(%r12),%ecx
  7f25d5:	mov    (%rax,%rcx,8),%rbx
  7f25d9:	test   %rbx,%rbx
  7f25dc:	je     7f2614 <MVM_interp_run@@Base+0x87b4>
  7f25de:	movzbl 0xd(%r13),%eax
  7f25e3:	mov    %eax,%ecx
  7f25e5:	and    $0x2,%cl
  7f25e8:	je     7f2614 <MVM_interp_run@@Base+0x87b4>
  7f25ea:	movzbl 0xd(%rbx),%ecx
  7f25ee:	test   $0x2,%cl
  7f25f1:	jne    7f2614 <MVM_interp_run@@Base+0x87b4>
  7f25f3:	test   $0x4,%al
  7f25f5:	jne    7f260e <MVM_interp_run@@Base+0x87ae>
  7f25f7:	mov    %r15,%rdi
  7f25fa:	mov    %r13,%rsi
  7f25fd:	vzeroupper
  7f2600:	call   7aaea0 <MVMP6str_get_str@@Base+0x6f0>
  7f2605:	movzbl 0xd(%rbx),%ecx
  7f2609:	mov    0x28(%rsp),%r12
  7f260e:	or     $0x20,%cl
  7f2611:	mov    %cl,0xd(%rbx)
  7f2614:	mov    %rbx,0x28(%r13)
  7f2618:	lea    0x4(%r12),%rax
  7f261d:	add    $0x6,%r12
  7f2621:	movzwl (%rax),%eax
  7f2624:	mov    %r12,0x28(%rsp)
  7f2629:	mov    %eax,%r13d
  7f262c:	jmp    *0x0(%rbp,%r13,8)
  7f2631:	lea    -0x595332(%rip),%rsi        # 25d306 <MVM_running_threads_context@@Base+0x21d2de>
  7f2638:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f263d:	nopl   (%rax)
  7f2640:	mov    0x30(%rsp),%rax
  7f2645:	movzwl (%r12),%ecx
  7f264a:	mov    (%rax,%rcx,8),%r13
  7f264e:	mov    0x10(%r13),%rcx
  7f2652:	mov    0x10(%rcx),%rcx
  7f2656:	cmpl   $0x6,0x1c8(%rcx)
  7f265d:	jne    7f26c1 <MVM_interp_run@@Base+0x8861>
  7f265f:	movzwl 0x2(%r12),%ecx
  7f2665:	mov    (%rax,%rcx,8),%rbx
  7f2669:	test   %rbx,%rbx
  7f266c:	je     7f26a4 <MVM_interp_run@@Base+0x8844>
  7f266e:	movzbl 0xd(%r13),%eax
  7f2673:	mov    %eax,%ecx
  7f2675:	and    $0x2,%cl
  7f2678:	je     7f26a4 <MVM_interp_run@@Base+0x8844>
  7f267a:	movzbl 0xd(%rbx),%ecx
  7f267e:	test   $0x2,%cl
  7f2681:	jne    7f26a4 <MVM_interp_run@@Base+0x8844>
  7f2683:	test   $0x4,%al
  7f2685:	jne    7f269e <MVM_interp_run@@Base+0x883e>
  7f2687:	mov    %r15,%rdi
  7f268a:	mov    %r13,%rsi
  7f268d:	vzeroupper
  7f2690:	call   7aaea0 <MVMP6str_get_str@@Base+0x6f0>
  7f2695:	movzbl 0xd(%rbx),%ecx
  7f2699:	mov    0x28(%rsp),%r12
  7f269e:	or     $0x20,%cl
  7f26a1:	mov    %cl,0xd(%rbx)
  7f26a4:	mov    %rbx,0x30(%r13)
  7f26a8:	lea    0x4(%r12),%rax
  7f26ad:	add    $0x6,%r12
  7f26b1:	movzwl (%rax),%eax
  7f26b4:	mov    %r12,0x28(%rsp)
  7f26b9:	mov    %eax,%r13d
  7f26bc:	jmp    *0x0(%rbp,%r13,8)
  7f26c1:	lea    -0x59538a(%rip),%rsi        # 25d33e <MVM_running_threads_context@@Base+0x21d316>
  7f26c8:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f26cd:	nopl   (%rax)
  7f26d0:	mov    0x30(%rsp),%rax
  7f26d5:	movzwl (%r12),%ecx
  7f26da:	mov    (%rax,%rcx,8),%r13
  7f26de:	mov    0x10(%r13),%rcx
  7f26e2:	mov    0x10(%rcx),%rcx
  7f26e6:	cmpl   $0x6,0x1c8(%rcx)
  7f26ed:	jne    7f2803 <MVM_interp_run@@Base+0x89a3>
  7f26f3:	testb  $0x1,0xc(%r13)
  7f26f8:	jne    7f2803 <MVM_interp_run@@Base+0x89a3>
  7f26fe:	movzwl 0x2(%r12),%ecx
  7f2704:	mov    (%rax,%rcx,8),%rsi
  7f2708:	mov    0x10(%rsi),%rax
  7f270c:	mov    0x10(%rax),%rax
  7f2710:	cmpl   $0x10,0x1c8(%rax)
  7f2717:	jne    7f27f7 <MVM_interp_run@@Base+0x8997>
  7f271d:	testb  $0x1,0xc(%rsi)
  7f2721:	jne    7f27f7 <MVM_interp_run@@Base+0x8997>
  7f2727:	mov    %r15,%rdi
  7f272a:	vzeroupper
  7f272d:	call   9d03b0 <MVM_context_get_frame_or_outer@plt>
  7f2732:	test   %rax,%rax
  7f2735:	je     7f280f <MVM_interp_run@@Base+0x89af>
  7f273b:	mov    %rax,%rbx
  7f273e:	mov    0x18(%r13),%r14
  7f2742:	mov    0x20(%r13),%r15
  7f2746:	mov    0x30(%rax),%r12
  7f274a:	test   %r12,%r12
  7f274d:	je     7f2793 <MVM_interp_run@@Base+0x8933>
  7f274f:	movzbl 0xd(%r14),%ecx
  7f2754:	mov    %ecx,%edx
  7f2756:	and    $0x2,%dl
  7f2759:	je     7f2793 <MVM_interp_run@@Base+0x8933>
  7f275b:	movzbl 0xd(%r12),%edx
  7f2761:	test   $0x2,%dl
  7f2764:	jne    7f2793 <MVM_interp_run@@Base+0x8933>
  7f2766:	test   $0x4,%cl
  7f2769:	jne    7f278b <MVM_interp_run@@Base+0x892b>
  7f276b:	mov    0x40(%rsp),%rdi
  7f2770:	mov    %r14,%rsi
  7f2773:	mov    %rax,%rbp
  7f2776:	call   7aaea0 <MVMP6str_get_str@@Base+0x6f0>
  7f277b:	mov    %rbp,%rax
  7f277e:	lea    0x1e248b(%rip),%rbp        # 9d4c10 <MVM_zig_repr_ops@@Base+0xc48>
  7f2785:	movzbl 0xd(%r12),%edx
  7f278b:	or     $0x20,%dl
  7f278e:	mov    %dl,0xd(%r12)
  7f2793:	mov    %r12,0xc0(%r14)
  7f279a:	cmp    %rax,%r15
  7f279d:	mov    0x40(%rsp),%r15
  7f27a2:	je     7f146c <MVM_interp_run@@Base+0x760c>
  7f27a8:	movzbl 0xd(%r13),%eax
  7f27ad:	test   $0x2,%al
  7f27af:	je     7f27d3 <MVM_interp_run@@Base+0x8973>
  7f27b1:	movzbl 0xd(%rbx),%ecx
  7f27b5:	test   $0x2,%cl
  7f27b8:	jne    7f27d3 <MVM_interp_run@@Base+0x8973>
  7f27ba:	test   $0x4,%al
  7f27bc:	jne    7f27cd <MVM_interp_run@@Base+0x896d>
  7f27be:	mov    %r15,%rdi
  7f27c1:	mov    %r13,%rsi
  7f27c4:	call   7aaea0 <MVMP6str_get_str@@Base+0x6f0>
  7f27c9:	movzbl 0xd(%rbx),%ecx
  7f27cd:	or     $0x20,%cl
  7f27d0:	mov    %cl,0xd(%rbx)
  7f27d3:	mov    %rbx,0x20(%r13)
  7f27d7:	mov    0x28(%rsp),%rax
  7f27dc:	lea    0x4(%rax),%rcx
  7f27e0:	add    $0x6,%rax
  7f27e4:	mov    %rax,%r12
  7f27e7:	movzwl (%rcx),%eax
  7f27ea:	mov    %r12,0x28(%rsp)
  7f27ef:	mov    %eax,%r13d
  7f27f2:	jmp    *0x0(%rbp,%r13,8)
  7f27f7:	lea    -0x5b02a3(%rip),%rsi        # 24255b <MVM_running_threads_context@@Base+0x202533>
  7f27fe:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f2803:	lea    -0x595541(%rip),%rsi        # 25d2c9 <MVM_running_threads_context@@Base+0x21d2a1>
  7f280a:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f280f:	lea    -0x5b1b06(%rip),%rsi        # 240d10 <MVM_running_threads_context@@Base+0x200ce8>
  7f2816:	xor    %eax,%eax
  7f2818:	mov    0x40(%rsp),%rdi
  7f281d:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7f2822:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f2830:	lea    0x8(%r12),%rax
  7f2835:	add    $0xa,%r12
  7f2839:	movzwl (%rax),%eax
  7f283c:	mov    %r12,0x28(%rsp)
  7f2841:	mov    %eax,%r13d
  7f2844:	jmp    *0x0(%rbp,%r13,8)
  7f2849:	lea    -0x59d67f(%rip),%rsi        # 2551d1 <MVM_running_threads_context@@Base+0x2151a9>
  7f2850:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f2855:	data16 cs nopw 0x0(%rax,%rax,1)
  7f2860:	mov    0x30(%rsp),%rax
  7f2865:	movzwl 0x2(%r12),%ecx
  7f286b:	mov    (%rax,%rcx,8),%rsi
  7f286f:	mov    0x10(%rsi),%rax
  7f2873:	mov    0x10(%rax),%rax
  7f2877:	cmpl   $0x6,0x1c8(%rax)
  7f287e:	jne    7f2993 <MVM_interp_run@@Base+0x8b33>
  7f2884:	mov    %r15,%rdi
  7f2887:	vzeroupper
  7f288a:	call   9d03c0 <MVM_repr_clone@plt>
  7f288f:	mov    0x30(%rsp),%rcx
  7f2894:	mov    0x28(%rsp),%rdx
  7f2899:	movzwl (%rdx),%edx
  7f289c:	mov    %rax,(%rcx,%rdx,8)
  7f28a0:	mov    %rax,0x88(%rsp)
  7f28a8:	mov    0x60(%r15),%ecx
  7f28ac:	cmp    $0xf,%rcx
  7f28b0:	ja     7f28da <MVM_interp_run@@Base+0x8a7a>
  7f28b2:	lea    0x88(%rsp),%rdx
  7f28ba:	mov    0x70(%r15),%rdi
  7f28be:	mov    %rdx,(%rdi,%rcx,8)
  7f28c2:	inc    %ecx
  7f28c4:	mov    %ecx,0x60(%r15)
  7f28c8:	mov    0x18(%rax),%rdx
  7f28cc:	cmpb   $0x0,0xac(%rdx)
  7f28d3:	je     7f2900 <MVM_interp_run@@Base+0x8aa0>
  7f28d5:	mov    %rdx,%rsi
  7f28d8:	jmp    7f291a <MVM_interp_run@@Base+0x8aba>
  7f28da:	lea    0x88(%rsp),%rsi
  7f28e2:	mov    %r15,%rdi
  7f28e5:	call   7ab120 <MVMP6str_get_str@@Base+0x970>
  7f28ea:	mov    0x88(%rsp),%rax
  7f28f2:	mov    0x18(%rax),%rdx
  7f28f6:	cmpb   $0x0,0xac(%rdx)
  7f28fd:	jne    7f28d5 <MVM_interp_run@@Base+0x8a75>
  7f28ff:	nop
  7f2900:	mov    0x20(%rdx),%rsi
  7f2904:	mov    %r15,%rdi
  7f2907:	xor    %ecx,%ecx
  7f2909:	call   9d0070 <MVM_bytecode_finish_frame@plt>
  7f290e:	mov    0x88(%rsp),%rax
  7f2916:	mov    0x18(%rax),%rsi
  7f291a:	mov    %r15,%rdi
  7f291d:	call   9d03c0 <MVM_repr_clone@plt>
  7f2922:	mov    0x88(%rsp),%rsi
  7f292a:	test   %rax,%rax
  7f292d:	mov    %rax,%rbx
  7f2930:	je     7f2964 <MVM_interp_run@@Base+0x8b04>
  7f2932:	movzbl 0xd(%rsi),%eax
  7f2936:	mov    %eax,%ecx
  7f2938:	and    $0x2,%cl
  7f293b:	je     7f2964 <MVM_interp_run@@Base+0x8b04>
  7f293d:	movzbl 0xd(%rbx),%ecx
  7f2941:	test   $0x2,%cl
  7f2944:	jne    7f2964 <MVM_interp_run@@Base+0x8b04>
  7f2946:	test   $0x4,%al
  7f2948:	jne    7f295e <MVM_interp_run@@Base+0x8afe>
  7f294a:	mov    %r15,%rdi
  7f294d:	call   7aaea0 <MVMP6str_get_str@@Base+0x6f0>
  7f2952:	movzbl 0xd(%rbx),%ecx
  7f2956:	mov    0x88(%rsp),%rsi
  7f295e:	or     $0x20,%cl
  7f2961:	mov    %cl,0xd(%rbx)
  7f2964:	mov    %rbx,0x18(%rsi)
  7f2968:	mov    %rsi,0xc8(%rbx)
  7f296f:	decl   0x60(%r15)
  7f2973:	mov    0x28(%rsp),%rax
  7f2978:	lea    0x4(%rax),%rcx
  7f297c:	add    $0x6,%rax
  7f2980:	mov    %rax,%r12
  7f2983:	movzwl (%rcx),%eax
  7f2986:	mov    %r12,0x28(%rsp)
  7f298b:	mov    %eax,%r13d
  7f298e:	jmp    *0x0(%rbp,%r13,8)
  7f2993:	lea    -0x59588e(%rip),%rsi        # 25d10c <MVM_running_threads_context@@Base+0x21d0e4>
  7f299a:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f299f:	nop
  7f29a0:	mov    0x30(%rsp),%rax
  7f29a5:	movzwl (%r12),%ecx
  7f29aa:	mov    (%rax,%rcx,8),%rdx
  7f29ae:	testb  $0x1,0xc(%rdx)
  7f29b2:	jne    7fceca <MVM_interp_run@@Base+0x1306a>
  7f29b8:	mov    0x10(%rdx),%rax
  7f29bc:	mov    0x10(%rax),%rax
  7f29c0:	cmpl   $0x6,0x1c8(%rax)
  7f29c7:	jne    7f29e8 <MVM_interp_run@@Base+0x8b88>
  7f29c9:	movw   $0x1,0x40(%rdx)
  7f29cf:	lea    0x2(%r12),%rax
  7f29d4:	add    $0x4,%r12
  7f29d8:	movzwl (%rax),%eax
  7f29db:	mov    %r12,0x28(%rsp)
  7f29e0:	mov    %eax,%r13d
  7f29e3:	jmp    *0x0(%rbp,%r13,8)
  7f29e8:	lea    -0x5958c3(%rip),%rsi        # 25d12c <MVM_running_threads_context@@Base+0x21d104>
  7f29ef:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f29f4:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f2a00:	mov    0x30(%rsp),%rax
  7f2a05:	movzwl (%r12),%ecx
  7f2a0a:	mov    (%rax,%rcx,8),%rdx
  7f2a0e:	testb  $0x1,0xc(%rdx)
  7f2a12:	jne    7fceca <MVM_interp_run@@Base+0x1306a>
  7f2a18:	mov    0x10(%rdx),%rax
  7f2a1c:	mov    0x10(%rax),%rax
  7f2a20:	cmpl   $0x6,0x1c8(%rax)
  7f2a27:	jne    7f2a48 <MVM_interp_run@@Base+0x8be8>
  7f2a29:	movw   $0x1,0x42(%rdx)
  7f2a2f:	lea    0x2(%r12),%rax
  7f2a34:	add    $0x4,%r12
  7f2a38:	movzwl (%rax),%eax
  7f2a3b:	mov    %r12,0x28(%rsp)
  7f2a40:	mov    %eax,%r13d
  7f2a43:	jmp    *0x0(%rbp,%r13,8)
  7f2a48:	lea    -0x595901(%rip),%rsi        # 25d14e <MVM_running_threads_context@@Base+0x21d126>
  7f2a4f:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f2a54:	mov    0x30(%rsp),%rax
  7f2a59:	movzwl 0x2(%r12),%ecx
  7f2a5f:	mov    (%rax,%rcx,8),%rdx
  7f2a63:	testb  $0x1,0xc(%rdx)
  7f2a67:	jne    7fceca <MVM_interp_run@@Base+0x1306a>
  7f2a6d:	mov    0x10(%rdx),%rcx
  7f2a71:	mov    0x10(%rcx),%rcx
  7f2a75:	cmpl   $0x6,0x1c8(%rcx)
  7f2a7c:	jne    7f2a8e <MVM_interp_run@@Base+0x8c2e>
  7f2a7e:	mov    0x18(%rdx),%rcx
  7f2a82:	mov    0xc8(%rcx),%rcx
  7f2a89:	jmp    7f190a <MVM_interp_run@@Base+0x7aaa>
  7f2a8e:	lea    -0x5959d7(%rip),%rsi        # 25d0be <MVM_running_threads_context@@Base+0x21d096>
  7f2a95:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f2a9a:	mov    0x30(%rsp),%rax
  7f2a9f:	movzwl 0x2(%r12),%ecx
  7f2aa5:	mov    (%rax,%rcx,8),%rdx
  7f2aa9:	testb  $0x1,0xc(%rdx)
  7f2aad:	jne    7fceca <MVM_interp_run@@Base+0x1306a>
  7f2ab3:	mov    0x10(%rdx),%rcx
  7f2ab7:	mov    0x10(%rcx),%rcx
  7f2abb:	cmpl   $0x6,0x1c8(%rcx)
  7f2ac2:	jne    7f2ad4 <MVM_interp_run@@Base+0x8c74>
  7f2ac4:	mov    0x18(%rdx),%rcx
  7f2ac8:	mov    0xb0(%rcx),%rcx
  7f2acf:	jmp    7f190a <MVM_interp_run@@Base+0x7aaa>
  7f2ad4:	lea    -0x5959f5(%rip),%rsi        # 25d0e6 <MVM_running_threads_context@@Base+0x21d0be>
  7f2adb:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f2ae0:	mov    0x30(%rsp),%rax
  7f2ae5:	movzwl (%r12),%ecx
  7f2aea:	mov    (%rax,%rcx,8),%rsi
  7f2aee:	movzwl 0x2(%r12),%ecx
  7f2af4:	mov    (%rax,%rcx,8),%rdx
  7f2af8:	mov    0x10(%rsi),%rax
  7f2afc:	mov    0x38(%rax),%rax
  7f2b00:	add    $0x4,%r12
  7f2b04:	mov    %r12,0x28(%rsp)
  7f2b09:	testb  $0x1,0xc(%rsi)
  7f2b0d:	jne    7f2b96 <MVM_interp_run@@Base+0x8d36>
  7f2b13:	test   %rax,%rax
  7f2b16:	je     7f2bb9 <MVM_interp_run@@Base+0x8d59>
  7f2b1c:	mov    %r15,%rdi
  7f2b1f:	vzeroupper
  7f2b22:	call   *0x30(%rax)
  7f2b25:	mov    0x28(%rsp),%rax
  7f2b2a:	lea    0x2(%rax),%r12
  7f2b2e:	movzwl (%rax),%eax
  7f2b31:	mov    %r12,0x28(%rsp)
  7f2b36:	mov    %eax,%r13d
  7f2b39:	jmp    *0x0(%rbp,%r13,8)
  7f2b3e:	xchg   %ax,%ax
  7f2b40:	mov    0x30(%rsp),%rax
  7f2b45:	movzwl (%r12),%ecx
  7f2b4a:	mov    (%rax,%rcx,8),%rsi
  7f2b4e:	movzwl 0x2(%r12),%ecx
  7f2b54:	mov    (%rax,%rcx,8),%rdx
  7f2b58:	mov    0x10(%rsi),%rax
  7f2b5c:	mov    0x38(%rax),%rax
  7f2b60:	add    $0x4,%r12
  7f2b64:	mov    %r12,0x28(%rsp)
  7f2b69:	testb  $0x1,0xc(%rsi)
  7f2b6d:	jne    7f2b96 <MVM_interp_run@@Base+0x8d36>
  7f2b6f:	test   %rax,%rax
  7f2b72:	je     7f2bb9 <MVM_interp_run@@Base+0x8d59>
  7f2b74:	mov    %r15,%rdi
  7f2b77:	vzeroupper
  7f2b7a:	call   *0x58(%rax)
  7f2b7d:	mov    0x28(%rsp),%rax
  7f2b82:	lea    0x2(%rax),%r12
  7f2b86:	movzwl (%rax),%eax
  7f2b89:	mov    %r12,0x28(%rsp)
  7f2b8e:	mov    %eax,%r13d
  7f2b91:	jmp    *0x0(%rbp,%r13,8)
  7f2b96:	mov    %r13d,%eax
  7f2b99:	shl    $0x5,%eax
  7f2b9c:	lea    0x1e610d(%rip),%rcx        # 9d8cb0 <MVM_zig_repr_ops@@Base+0x4ce8>
  7f2ba3:	mov    0x8(%rax,%rcx,1),%rax
  7f2ba8:	mov    %r15,%rdi
  7f2bab:	mov    %rsi,%rdx
  7f2bae:	mov    %rax,%rsi
  7f2bb1:	vzeroupper
  7f2bb4:	call   9cfee0 <MVM_exception_throw_not_concrete@plt>
  7f2bb9:	lea    -0x594bef(%rip),%rsi        # 25dfd1 <MVM_running_threads_context@@Base+0x21dfa9>
  7f2bc0:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f2bc5:	mov    0x30(%rsp),%rax
  7f2bca:	movzwl 0x2(%r12),%ecx
  7f2bd0:	mov    (%rax,%rcx,8),%rcx
  7f2bd4:	test   %rcx,%rcx
  7f2bd7:	je     7f2bf9 <MVM_interp_run@@Base+0x8d99>
  7f2bd9:	mov    0x10(%r15),%rdx
  7f2bdd:	cmp    0x708(%rdx),%rcx
  7f2be4:	je     7f2bf9 <MVM_interp_run@@Base+0x8d99>
  7f2be6:	mov    0x10(%rcx),%rcx
  7f2bea:	xor    %edx,%edx
  7f2bec:	cmpq   $0x0,0x38(%rcx)
  7f2bf1:	setne  %cl
  7f2bf4:	jmp    7f1906 <MVM_interp_run@@Base+0x7aa6>
  7f2bf9:	xor    %ecx,%ecx
  7f2bfb:	jmp    7f190a <MVM_interp_run@@Base+0x7aaa>
  7f2c00:	mov    0x30(%rsp),%rax
  7f2c05:	movzwl 0x2(%r12),%ecx
  7f2c0b:	mov    (%rax,%rcx,8),%rsi
  7f2c0f:	movzwl (%r12),%ecx
  7f2c14:	lea    (%rax,%rcx,8),%r14
  7f2c18:	lea    0x4(%r12),%rbx
  7f2c1d:	mov    %rbx,0x28(%rsp)
  7f2c22:	testb  $0x1,0xc(%rsi)
  7f2c26:	jne    7f2c60 <MVM_interp_run@@Base+0x8e00>
  7f2c28:	mov    0x10(%rsi),%rax
  7f2c2c:	mov    0x38(%rax),%rax
  7f2c30:	test   %rax,%rax
  7f2c33:	je     7f2c60 <MVM_interp_run@@Base+0x8e00>
  7f2c35:	mov    %r15,%rdi
  7f2c38:	mov    %r14,%rdx
  7f2c3b:	vzeroupper
  7f2c3e:	call   *0x8(%rax)
  7f2c41:	mov    0x1a8(%r15),%rax
  7f2c48:	cmpq   $0x0,0x70(%rax)
  7f2c4d:	jne    7f2d50 <MVM_interp_run@@Base+0x8ef0>
  7f2c53:	jmp    7f2c75 <MVM_interp_run@@Base+0x8e15>
  7f2c55:	data16 cs nopw 0x0(%rax,%rax,1)
  7f2c60:	mov    %rsi,(%r14)
  7f2c63:	mov    0x1a8(%r15),%rax
  7f2c6a:	cmpq   $0x0,0x70(%rax)
  7f2c6f:	jne    7f2d50 <MVM_interp_run@@Base+0x8ef0>
  7f2c75:	mov    0x94(%rax),%eax
  7f2c7b:	test   %eax,%eax
  7f2c7d:	je     7f2d50 <MVM_interp_run@@Base+0x8ef0>
  7f2c83:	mov    0x1f0(%r15),%rsi
  7f2c8a:	test   %rsi,%rsi
  7f2c8d:	je     7f2d50 <MVM_interp_run@@Base+0x8ef0>
  7f2c93:	mov    0x2d0(%rsp),%rcx
  7f2c9b:	mov    (%rcx),%rcx
  7f2c9e:	cmp    (%rcx),%rbx
  7f2ca1:	jne    7f2d50 <MVM_interp_run@@Base+0x8ef0>
  7f2ca7:	mov    (%r14),%rbx
  7f2caa:	mov    0x20(%rsi),%r15
  7f2cae:	mov    0x28(%rsi),%ecx
  7f2cb1:	lea    (%rcx,%rcx,2),%r13
  7f2cb5:	movl   $0x3,(%r15,%r13,8)
  7f2cbd:	mov    %eax,0x4(%r15,%r13,8)
  7f2cc2:	mov    0x10(%rbx),%rax
  7f2cc6:	mov    0x60(%rax),%rbp
  7f2cca:	test   %rbp,%rbp
  7f2ccd:	je     7f2d04 <MVM_interp_run@@Base+0x8ea4>
  7f2ccf:	movzbl 0xd(%rsi),%eax
  7f2cd3:	mov    %eax,%ecx
  7f2cd5:	and    $0x2,%cl
  7f2cd8:	je     7f2d04 <MVM_interp_run@@Base+0x8ea4>
  7f2cda:	movzbl 0xd(%rbp),%ecx
  7f2cde:	test   $0x2,%cl
  7f2ce1:	jne    7f2d04 <MVM_interp_run@@Base+0x8ea4>
  7f2ce3:	test   $0x4,%al
  7f2ce5:	jne    7f2cfe <MVM_interp_run@@Base+0x8e9e>
  7f2ce7:	mov    0x40(%rsp),%rdi
  7f2cec:	mov    %rsi,%r14
  7f2cef:	vzeroupper
  7f2cf2:	call   7aaea0 <MVMP6str_get_str@@Base+0x6f0>
  7f2cf7:	mov    %r14,%rsi
  7f2cfa:	movzbl 0xd(%rbp),%ecx
  7f2cfe:	or     $0x20,%cl
  7f2d01:	mov    %cl,0xd(%rbp)
  7f2d04:	lea    (%r15,%r13,8),%rax
  7f2d08:	mov    %rbp,0x8(%rax)
  7f2d0c:	mov    0xc(%rbx),%ecx
  7f2d0f:	not    %ecx
  7f2d11:	and    $0x1,%ecx
  7f2d14:	mov    %ecx,0x10(%rax)
  7f2d17:	mov    0x40(%rsp),%r15
  7f2d1c:	mov    0xc8(%r15),%rcx
  7f2d23:	mov    %r12d,%edx
  7f2d26:	sub    (%rcx),%edx
  7f2d28:	add    $0xfffffffe,%edx
  7f2d2b:	mov    %edx,0x14(%rax)
  7f2d2e:	mov    0x28(%rsi),%eax
  7f2d31:	inc    %eax
  7f2d33:	mov    %eax,0x28(%rsi)
  7f2d36:	cmp    0x2c(%rsi),%eax
  7f2d39:	lea    0x1e1ed0(%rip),%rbp        # 9d4c10 <MVM_zig_repr_ops@@Base+0xc48>
  7f2d40:	jne    7f2d50 <MVM_interp_run@@Base+0x8ef0>
  7f2d42:	mov    %r15,%rdi
  7f2d45:	vzeroupper
  7f2d48:	call   8e9cf0 <MVM_spesh_log_new_compunit@@Base+0x1a0>
  7f2d4d:	nopl   (%rax)
  7f2d50:	mov    0x28(%rsp),%rax
  7f2d55:	lea    0x2(%rax),%r12
  7f2d59:	movzwl (%rax),%eax
  7f2d5c:	mov    %r12,0x28(%rsp)
  7f2d61:	mov    %eax,%r13d
  7f2d64:	jmp    *0x0(%rbp,%r13,8)
  7f2d69:	nopl   0x0(%rax)
  7f2d70:	mov    0x30(%rsp),%rax
  7f2d75:	movzwl (%r12),%ecx
  7f2d7a:	mov    (%rax,%rcx,8),%rcx
  7f2d7e:	mov    0x10(%rcx),%r14
  7f2d82:	movzwl 0x2(%r12),%ecx
  7f2d88:	mov    (%rax,%rcx,8),%r12
  7f2d8c:	mov    %r15,%rdi
  7f2d8f:	mov    %r12,%rsi
  7f2d92:	vzeroupper
  7f2d95:	call   9d03d0 <MVM_6model_get_container_config@plt>
  7f2d9a:	test   %rax,%rax
  7f2d9d:	je     7f2df9 <MVM_interp_run@@Base+0x8f99>
  7f2d9f:	cmpq   $0x0,0x38(%r14)
  7f2da4:	jne    7f2ded <MVM_interp_run@@Base+0x8f8d>
  7f2da6:	mov    %rax,%rbx
  7f2da9:	mov    %r15,%rdi
  7f2dac:	mov    %r14,%rsi
  7f2daf:	call   *0x8(%rax)
  7f2db2:	mov    0x30(%rsp),%rax
  7f2db7:	mov    0x28(%rsp),%rcx
  7f2dbc:	movzwl 0x4(%rcx),%ecx
  7f2dc0:	mov    (%rax,%rcx,8),%rdx
  7f2dc4:	mov    %r15,%rdi
  7f2dc7:	mov    %r14,%rsi
  7f2dca:	call   *0x10(%rbx)
  7f2dcd:	mov    0x28(%rsp),%rax
  7f2dd2:	lea    0x6(%rax),%rcx
  7f2dd6:	add    $0x8,%rax
  7f2dda:	mov    %rax,%r12
  7f2ddd:	movzwl (%rcx),%eax
  7f2de0:	mov    %r12,0x28(%rsp)
  7f2de5:	mov    %eax,%r13d
  7f2de8:	jmp    *0x0(%rbp,%r13,8)
  7f2ded:	lea    -0x59fa07(%rip),%rsi        # 2533ed <MVM_running_threads_context@@Base+0x2133c5>
  7f2df4:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f2df9:	mov    %r15,%rdi
  7f2dfc:	mov    %r12,%rsi
  7f2dff:	call   9cd710 <MVM_string_utf8_encode_C_string@plt>
  7f2e04:	mov    %rax,%rcx
  7f2e07:	mov    %rax,0x5a0(%rsp)
  7f2e0f:	movq   $0x0,0x5a8(%rsp)
  7f2e1b:	lea    -0x5a6b4e(%rip),%rdx        # 24c2d4 <MVM_running_threads_context@@Base+0x20c2ac>
  7f2e22:	xor    %eax,%eax
  7f2e24:	lea    0x5a0(%rsp),%rsi
  7f2e2c:	mov    %r15,%rdi
  7f2e2f:	call   9cd720 <MVM_exception_throw_adhoc_free@plt>
  7f2e34:	mov    0x30(%rsp),%rax
  7f2e39:	movzwl 0x2(%r12),%ecx
  7f2e3f:	mov    (%rax,%rcx,8),%rsi
  7f2e43:	mov    %rsp,%rax
  7f2e46:	movl   $0x0,(%rax)
  7f2e4c:	xor    %eax,%eax
  7f2e4e:	mov    %eax,%ecx
  7f2e50:	lea    0x3d8(%rsp),%rdx
  7f2e58:	mov    $0xffffffffffffffff,%r8
  7f2e5f:	mov    %r15,%rdi
  7f2e62:	mov    %rcx,%r9
  7f2e65:	vzeroupper
  7f2e68:	call   9d20d0 <MVM_string_utf8_encode_substr@plt>
  7f2e6d:	mov    %rax,%r14
  7f2e70:	lea    0xa0(%rsp),%r12
  7f2e78:	mov    %r12,%rdi
  7f2e7b:	call   9cf930 <SHA1Init@plt>
  7f2e80:	mov    0x3d8(%rsp),%rdx
  7f2e88:	mov    %r12,%rdi
  7f2e8b:	mov    %r14,%rsi
  7f2e8e:	call   9cf940 <SHA1Update@plt>
  7f2e93:	lea    0x2e0(%rsp),%r13
  7f2e9b:	mov    %r12,%rdi
  7f2e9e:	mov    %r13,%rsi
  7f2ea1:	call   9cf960 <SHA1Final@plt>
  7f2ea6:	mov    %r14,%rdi
  7f2ea9:	call   9ccf10 <mi_free@plt>
  7f2eae:	mov    0x10(%r15),%rax
  7f2eb2:	mov    0x610(%rax),%rsi
  7f2eb9:	mov    $0x28,%ecx
  7f2ebe:	mov    %r15,%rdi
  7f2ec1:	mov    %r13,%rdx
  7f2ec4:	call   9d1410 <MVM_string_ascii_decode@plt>
  7f2ec9:	jmp    7f3e92 <MVM_interp_run@@Base+0xa032>
  7f2ece:	mov    0x30(%rsp),%rax
  7f2ed3:	movzwl 0x2(%r12),%ecx
  7f2ed9:	mov    (%rax,%rcx,8),%rsi
  7f2edd:	mov    %r15,%rdi
  7f2ee0:	vzeroupper
  7f2ee3:	call   9d03e0 <MVM_sc_create@plt>
  7f2ee8:	jmp    7f3e92 <MVM_interp_run@@Base+0xa032>
  7f2eed:	nopl   (%rax)
  7f2ef0:	mov    0x30(%rsp),%rax
  7f2ef5:	movzwl (%r12),%ecx
  7f2efa:	mov    (%rax,%rcx,8),%rsi
  7f2efe:	movzwl 0x2(%r12),%ecx
  7f2f04:	mov    (%rax,%rcx,8),%rdx
  7f2f08:	movzwl 0x4(%r12),%ecx
  7f2f0e:	mov    (%rax,%rcx,8),%rcx
  7f2f12:	mov    %r15,%rdi
  7f2f15:	vzeroupper
  7f2f18:	call   9d03f0 <MVM_sc_set_object_op@plt>
  7f2f1d:	mov    0x28(%rsp),%rax
  7f2f22:	lea    0x6(%rax),%rcx
  7f2f26:	add    $0x8,%rax
  7f2f2a:	mov    %rax,%r12
  7f2f2d:	movzwl (%rcx),%eax
  7f2f30:	mov    %r12,0x28(%rsp)
  7f2f35:	mov    %eax,%r13d
  7f2f38:	jmp    *0x0(%rbp,%r13,8)
  7f2f3d:	nopl   (%rax)
  7f2f40:	mov    0x30(%rsp),%rax
  7f2f45:	movzwl (%r12),%ecx
  7f2f4a:	mov    (%rax,%rcx,8),%rbx
  7f2f4e:	mov    0x10(%rbx),%rcx
  7f2f52:	mov    0x10(%rcx),%rcx
  7f2f56:	cmpl   $0x11,0x1c8(%rcx)
  7f2f5d:	jne    7f300e <MVM_interp_run@@Base+0x91ae>
  7f2f63:	movzwl 0x2(%r12),%ecx
  7f2f69:	mov    (%rax,%rcx,8),%r14
  7f2f6d:	movzwl 0x4(%r12),%ecx
  7f2f73:	mov    (%rax,%rcx,8),%r12
  7f2f77:	mov    0x18(%rbx),%rax
  7f2f7b:	mov    0x88(%rax),%eax
  7f2f81:	mov    %eax,(%r12)
  7f2f85:	movl   $0xffffffff,0x4(%r12)
  7f2f8e:	mov    0x18(%rbx),%rax
  7f2f92:	mov    0x40(%rax),%rdx
  7f2f96:	testb  $0x1,0xc(%rdx)
  7f2f9a:	jne    7f2ffc <MVM_interp_run@@Base+0x919c>
  7f2f9c:	mov    0x10(%rdx),%rsi
  7f2fa0:	mov    0x10(%rsi),%rax
  7f2fa4:	lea    0x18(%rdx),%rcx
  7f2fa8:	mov    %rsp,%rdi
  7f2fab:	movl   $0x8,(%rdi)
  7f2fb1:	mov    %r15,%rdi
  7f2fb4:	mov    %r14,%r8
  7f2fb7:	mov    %r12,%r9
  7f2fba:	vzeroupper
  7f2fbd:	call   *0x98(%rax)
  7f2fc3:	mov    (%r12),%eax
  7f2fc7:	mov    0x18(%rbx),%rcx
  7f2fcb:	cmp    0x88(%rcx),%eax
  7f2fd1:	jne    7f082f <MVM_interp_run@@Base+0x69cf>
  7f2fd7:	mov    %r14d,0x4(%r12)
  7f2fdc:	mov    0x28(%rsp),%rax
  7f2fe1:	lea    0x6(%rax),%rcx
  7f2fe5:	add    $0x8,%rax
  7f2fe9:	mov    %rax,%r12
  7f2fec:	movzwl (%rcx),%eax
  7f2fef:	mov    %r12,0x28(%rsp)
  7f2ff4:	mov    %eax,%r13d
  7f2ff7:	jmp    *0x0(%rbp,%r13,8)
  7f2ffc:	lea    -0x5a1905(%rip),%rsi        # 2516fe <MVM_running_threads_context@@Base+0x2116d6>
  7f3003:	mov    %r15,%rdi
  7f3006:	vzeroupper
  7f3009:	call   9cfee0 <MVM_exception_throw_not_concrete@plt>
  7f300e:	lea    -0x590fb2(%rip),%rsi        # 262063 <MVM_running_threads_context@@Base+0x22203b>
  7f3015:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f301a:	mov    0x30(%rsp),%rax
  7f301f:	movzwl 0x2(%r12),%ecx
  7f3025:	mov    (%rax,%rcx,8),%rsi
  7f3029:	mov    0x10(%rsi),%rcx
  7f302d:	mov    0x10(%rcx),%rcx
  7f3031:	cmpl   $0x11,0x1c8(%rcx)
  7f3038:	jne    7f30a5 <MVM_interp_run@@Base+0x9245>
  7f303a:	movzwl 0x4(%r12),%ecx
  7f3040:	mov    (%rax,%rcx,8),%rdx
  7f3044:	mov    0x18(%rsi),%rax
  7f3048:	cmp    0x10(%rax),%rdx
  7f304c:	setl   %cl
  7f304f:	test   %rdx,%rdx
  7f3052:	js     7f309d <MVM_interp_run@@Base+0x923d>
  7f3054:	test   %cl,%cl
  7f3056:	je     7f30b1 <MVM_interp_run@@Base+0x9251>
  7f3058:	mov    0x20(%rax),%rcx
  7f305c:	mov    (%rcx,%rdx,8),%rdi
  7f3060:	test   %rdi,%rdi
  7f3063:	je     7f3084 <MVM_interp_run@@Base+0x9224>
  7f3065:	mov    0x90(%rax),%r8
  7f306c:	mov    %rdi,%rax
  7f306f:	test   %r8,%r8
  7f3072:	je     7f3139 <MVM_interp_run@@Base+0x92d9>
  7f3078:	mov    0xf0(%r8),%rax
  7f307f:	test   %rax,%rax
  7f3082:	je     7f3094 <MVM_interp_run@@Base+0x9234>
  7f3084:	mov    %r15,%rdi
  7f3087:	vzeroupper
  7f308a:	call   9d19e0 <MVM_serialization_demand_object@plt>
  7f308f:	jmp    7f3139 <MVM_interp_run@@Base+0x92d9>
  7f3094:	mov    (%rcx,%rdx,8),%rax
  7f3098:	jmp    7f3139 <MVM_interp_run@@Base+0x92d9>
  7f309d:	xor    %ecx,%ecx
  7f309f:	test   %cl,%cl
  7f30a1:	jne    7f3058 <MVM_interp_run@@Base+0x91f8>
  7f30a3:	jmp    7f30b1 <MVM_interp_run@@Base+0x9251>
  7f30a5:	lea    -0x599b81(%rip),%rsi        # 25952b <MVM_running_threads_context@@Base+0x219503>
  7f30ac:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f30b1:	mov    0x8(%rax),%rsi
  7f30b5:	mov    %r15,%rdi
  7f30b8:	mov    %rdx,%r14
  7f30bb:	vzeroupper
  7f30be:	call   9cd710 <MVM_string_utf8_encode_C_string@plt>
  7f30c3:	mov    %rax,0xa0(%rsp)
  7f30cb:	movq   $0x0,0xa8(%rsp)
  7f30d7:	lea    -0x423976(%rip),%rdx        # 3cf768 <MVM_running_threads_context@@Base+0x38f740>
  7f30de:	xor    %ecx,%ecx
  7f30e0:	mov    %ecx,%r8d
  7f30e3:	lea    0xa0(%rsp),%rsi
  7f30eb:	mov    %r15,%rdi
  7f30ee:	mov    %rax,%rcx
  7f30f1:	mov    %r8d,%eax
  7f30f4:	mov    %r14,%r8
  7f30f7:	call   9cd720 <MVM_exception_throw_adhoc_free@plt>
  7f30fc:	mov    0x30(%rsp),%rax
  7f3101:	movzwl 0x2(%r12),%ecx
  7f3107:	mov    (%rax,%rcx,8),%r14
  7f310b:	movzwl 0x4(%r12),%ecx
  7f3111:	mov    (%rax,%rcx,8),%rsi
  7f3115:	mov    %r15,%rdi
  7f3118:	vzeroupper
  7f311b:	call   9d1680 <MVM_repr_name_to_id@plt>
  7f3120:	mov    0x10(%r15),%rcx
  7f3124:	mov    0x250(%rcx),%rcx
  7f312b:	mov    %eax,%eax
  7f312d:	mov    (%rcx,%rax,8),%rax
  7f3131:	mov    %r15,%rdi
  7f3134:	mov    %r14,%rsi
  7f3137:	call   *(%rax)
  7f3139:	mov    0x30(%rsp),%rcx
  7f313e:	mov    0x28(%rsp),%rdx
  7f3143:	movzwl (%rdx),%edx
  7f3146:	mov    %rax,(%rcx,%rdx,8)
  7f314a:	mov    0x28(%rsp),%rax
  7f314f:	lea    0x6(%rax),%rcx
  7f3153:	add    $0x8,%rax
  7f3157:	mov    %rax,%r12
  7f315a:	movzwl (%rcx),%eax
  7f315d:	mov    %r12,0x28(%rsp)
  7f3162:	mov    %eax,%r13d
  7f3165:	jmp    *0x0(%rbp,%r13,8)
  7f316a:	mov    0x30(%rsp),%rax
  7f316f:	movzwl 0x2(%r12),%ecx
  7f3175:	mov    (%rax,%rcx,8),%rcx
  7f3179:	mov    0x10(%rcx),%rdx
  7f317d:	mov    0x10(%rdx),%rdx
  7f3181:	cmpl   $0x11,0x1c8(%rdx)
  7f3188:	jne    7f3196 <MVM_interp_run@@Base+0x9336>
  7f318a:	mov    0x18(%rcx),%rcx
  7f318e:	mov    (%rcx),%rcx
  7f3191:	jmp    7f190a <MVM_interp_run@@Base+0x7aaa>
  7f3196:	lea    -0x592592(%rip),%rsi        # 260c0b <MVM_running_threads_context@@Base+0x220be3>
  7f319d:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f31a2:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f31b0:	mov    0x30(%rsp),%rax
  7f31b5:	movzwl 0x2(%r12),%ecx
  7f31bb:	mov    (%rax,%rcx,8),%rdx
  7f31bf:	mov    0x10(%rdx),%rcx
  7f31c3:	mov    0x10(%rcx),%rcx
  7f31c7:	cmpl   $0x11,0x1c8(%rcx)
  7f31ce:	jne    7f32b5 <MVM_interp_run@@Base+0x9455>
  7f31d4:	movzwl 0x4(%r12),%ecx
  7f31da:	mov    (%rax,%rcx,8),%rcx
  7f31de:	mov    0x4(%rcx),%esi
  7f31e1:	mov    $0xffffffff,%edi
  7f31e6:	cmp    %rdi,%rsi
  7f31e9:	je     7f320d <MVM_interp_run@@Base+0x93ad>
  7f31eb:	mov    (%rcx),%edi
  7f31ed:	test   %rdi,%rdi
  7f31f0:	je     7f3270 <MVM_interp_run@@Base+0x9410>
  7f31f2:	mov    0x10(%r15),%r8
  7f31f6:	mov    0x2a0(%r8),%r8
  7f31fd:	mov    (%r8,%rdi,8),%rdi
  7f3201:	mov    0x80(%rdi),%rdi
  7f3208:	cmp    %rdx,%rdi
  7f320b:	je     7f3280 <MVM_interp_run@@Base+0x9420>
  7f320d:	mov    0x18(%rdx),%rsi
  7f3211:	mov    0x10(%rsi),%rdx
  7f3215:	test   %rdx,%rdx
  7f3218:	jle    7f32a9 <MVM_interp_run@@Base+0x9449>
  7f321e:	mov    0x20(%rsi),%rsi
  7f3222:	xor    %edi,%edi
  7f3224:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f3230:	cmp    %rcx,(%rsi,%rdi,8)
  7f3234:	je     7f3240 <MVM_interp_run@@Base+0x93e0>
  7f3236:	inc    %rdi
  7f3239:	cmp    %rdi,%rdx
  7f323c:	jne    7f3230 <MVM_interp_run@@Base+0x93d0>
  7f323e:	jmp    7f32a9 <MVM_interp_run@@Base+0x9449>
  7f3240:	mov    %rdi,%rsi
  7f3243:	movzwl (%r12),%ecx
  7f3248:	mov    %rsi,(%rax,%rcx,8)
  7f324c:	mov    0x28(%rsp),%rax
  7f3251:	lea    0x6(%rax),%rcx
  7f3255:	add    $0x8,%rax
  7f3259:	mov    %rax,%r12
  7f325c:	movzwl (%rcx),%eax
  7f325f:	mov    %r12,0x28(%rsp)
  7f3264:	mov    %eax,%r13d
  7f3267:	jmp    *0x0(%rbp,%r13,8)
  7f326c:	nopl   0x0(%rax)
  7f3270:	xor    %edi,%edi
  7f3272:	cmp    %rdx,%rdi
  7f3275:	jne    7f320d <MVM_interp_run@@Base+0x93ad>
  7f3277:	nopw   0x0(%rax,%rax,1)
  7f3280:	movzwl (%r12),%ecx
  7f3285:	mov    %rsi,(%rax,%rcx,8)
  7f3289:	mov    0x28(%rsp),%rax
  7f328e:	lea    0x6(%rax),%rcx
  7f3292:	add    $0x8,%rax
  7f3296:	mov    %rax,%r12
  7f3299:	movzwl (%rcx),%eax
  7f329c:	mov    %r12,0x28(%rsp)
  7f32a1:	mov    %eax,%r13d
  7f32a4:	jmp    *0x0(%rbp,%r13,8)
  7f32a9:	lea    -0x5b0ec8(%rip),%rsi        # 2423e8 <MVM_running_threads_context@@Base+0x2023c0>
  7f32b0:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f32b5:	lea    -0x5b21e9(%rip),%rsi        # 2410d3 <MVM_running_threads_context@@Base+0x2010ab>
  7f32bc:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f32c1:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f32d0:	mov    0x30(%rsp),%rax
  7f32d5:	movzwl (%r12),%ecx
  7f32da:	mov    (%rax,%rcx,8),%r13
  7f32de:	mov    0x10(%r13),%rcx
  7f32e2:	mov    0x10(%rcx),%rcx
  7f32e6:	cmpl   $0x11,0x1c8(%rcx)
  7f32ed:	jne    7f3355 <MVM_interp_run@@Base+0x94f5>
  7f32ef:	movzwl 0x2(%r12),%ecx
  7f32f5:	mov    (%rax,%rcx,8),%rbx
  7f32f9:	test   %rbx,%rbx
  7f32fc:	je     7f3334 <MVM_interp_run@@Base+0x94d4>
  7f32fe:	movzbl 0xd(%r13),%eax
  7f3303:	mov    %eax,%ecx
  7f3305:	and    $0x2,%cl
  7f3308:	je     7f3334 <MVM_interp_run@@Base+0x94d4>
  7f330a:	movzbl 0xd(%rbx),%ecx
  7f330e:	test   $0x2,%cl
  7f3311:	jne    7f3334 <MVM_interp_run@@Base+0x94d4>
  7f3313:	test   $0x4,%al
  7f3315:	jne    7f332e <MVM_interp_run@@Base+0x94ce>
  7f3317:	mov    %r15,%rdi
  7f331a:	mov    %r13,%rsi
  7f331d:	vzeroupper
  7f3320:	call   7aaea0 <MVMP6str_get_str@@Base+0x6f0>
  7f3325:	movzbl 0xd(%rbx),%ecx
  7f3329:	mov    0x28(%rsp),%r12
  7f332e:	or     $0x20,%cl
  7f3331:	mov    %cl,0xd(%rbx)
  7f3334:	mov    0x18(%r13),%rax
  7f3338:	mov    %rbx,0x8(%rax)
  7f333c:	lea    0x4(%r12),%rax
  7f3341:	add    $0x6,%r12
  7f3345:	movzwl (%rax),%eax
  7f3348:	mov    %r12,0x28(%rsp)
  7f334d:	mov    %eax,%r13d
  7f3350:	jmp    *0x0(%rbp,%r13,8)
  7f3355:	lea    -0x58cac8(%rip),%rsi        # 266894 <MVM_running_threads_context@@Base+0x22686c>
  7f335c:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f3361:	mov    0x30(%rsp),%rax
  7f3366:	movzwl 0x2(%r12),%ecx
  7f336c:	mov    (%rax,%rcx,8),%rcx
  7f3370:	mov    0x10(%rcx),%rdx
  7f3374:	mov    0x10(%rdx),%rdx
  7f3378:	cmpl   $0x11,0x1c8(%rdx)
  7f337f:	jne    7f338e <MVM_interp_run@@Base+0x952e>
  7f3381:	mov    0x18(%rcx),%rcx
  7f3385:	mov    0x10(%rcx),%rcx
  7f3389:	jmp    7f190a <MVM_interp_run@@Base+0x7aaa>
  7f338e:	lea    -0x5b00b3(%rip),%rsi        # 2432e2 <MVM_running_threads_context@@Base+0x2032ba>
  7f3395:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f339a:	nopw   0x0(%rax,%rax,1)
  7f33a0:	mov    0x30(%rsp),%rax
  7f33a5:	movzwl 0x2(%r12),%ecx
  7f33ab:	mov    (%rax,%rcx,8),%rcx
  7f33af:	mov    0x10(%rcx),%rdx
  7f33b3:	mov    0x10(%rdx),%rdx
  7f33b7:	cmpl   $0x11,0x1c8(%rdx)
  7f33be:	jne    7f33fc <MVM_interp_run@@Base+0x959c>
  7f33c0:	movzwl (%r12),%edx
  7f33c5:	mov    (%rax,%rdx,8),%rax
  7f33c9:	mov    0x18(%rcx),%rcx
  7f33cd:	mov    0x88(%rcx),%ecx
  7f33d3:	mov    %ecx,(%rax)
  7f33d5:	movl   $0xffffffff,0x4(%rax)
  7f33dc:	mov    0x28(%rsp),%rax
  7f33e1:	lea    0x4(%rax),%rcx
  7f33e5:	add    $0x6,%rax
  7f33e9:	mov    %rax,%r12
  7f33ec:	movzwl (%rcx),%eax
  7f33ef:	mov    %r12,0x28(%rsp)
  7f33f4:	mov    %eax,%r13d
  7f33f7:	jmp    *0x0(%rbp,%r13,8)
  7f33fc:	lea    -0x58cbf7(%rip),%rsi        # 26680c <MVM_running_threads_context@@Base+0x2267e4>
  7f3403:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f3408:	nopl   0x0(%rax,%rax,1)
  7f3410:	mov    0x30(%rsp),%rax
  7f3415:	movzwl 0x2(%r12),%ecx
  7f341b:	mov    (%rax,%rcx,8),%rcx
  7f341f:	mov    (%rcx),%ecx
  7f3421:	mov    %ecx,%edx
  7f3423:	mov    0x10(%r15),%rcx
  7f3427:	test   %rdx,%rdx
  7f342a:	je     7f3470 <MVM_interp_run@@Base+0x9610>
  7f342c:	mov    0x2a0(%rcx),%rsi
  7f3433:	mov    (%rsi,%rdx,8),%rdx
  7f3437:	mov    0x80(%rdx),%rdx
  7f343e:	test   %rdx,%rdx
  7f3441:	je     7f3470 <MVM_interp_run@@Base+0x9610>
  7f3443:	movzwl (%r12),%ecx
  7f3448:	mov    %rdx,(%rax,%rcx,8)
  7f344c:	mov    0x28(%rsp),%rax
  7f3451:	lea    0x4(%rax),%rcx
  7f3455:	add    $0x6,%rax
  7f3459:	mov    %rax,%r12
  7f345c:	movzwl (%rcx),%eax
  7f345f:	mov    %r12,0x28(%rsp)
  7f3464:	mov    %eax,%r13d
  7f3467:	jmp    *0x0(%rbp,%r13,8)
  7f346c:	nopl   0x0(%rax)
  7f3470:	mov    0x708(%rcx),%rdx
  7f3477:	movzwl (%r12),%ecx
  7f347c:	mov    %rdx,(%rax,%rcx,8)
  7f3480:	mov    0x28(%rsp),%rax
  7f3485:	lea    0x4(%rax),%rcx
  7f3489:	add    $0x6,%rax
  7f348d:	mov    %rax,%r12
  7f3490:	movzwl (%rcx),%eax
  7f3493:	mov    %r12,0x28(%rsp)
  7f3498:	mov    %eax,%r13d
  7f349b:	jmp    *0x0(%rbp,%r13,8)
  7f34a0:	mov    0x30(%rsp),%rax
  7f34a5:	movzwl 0x2(%r12),%ecx
  7f34ab:	mov    (%rax,%rcx,8),%rsi
  7f34af:	mov    0x10(%rsi),%rcx
  7f34b3:	mov    0x10(%rcx),%rcx
  7f34b7:	cmpl   $0x11,0x1c8(%rcx)
  7f34be:	jne    7f34de <MVM_interp_run@@Base+0x967e>
  7f34c0:	movzwl 0x4(%r12),%ecx
  7f34c6:	mov    (%rax,%rcx,8),%rdx
  7f34ca:	xor    %eax,%eax
  7f34cc:	mov    %eax,%ecx
  7f34ce:	mov    %r15,%rdi
  7f34d1:	vzeroupper
  7f34d4:	call   9d0400 <MVM_serialization_serialize@plt>
  7f34d9:	jmp    7f3139 <MVM_interp_run@@Base+0x92d9>
  7f34de:	lea    -0x595aab(%rip),%rsi        # 25da3a <MVM_running_threads_context@@Base+0x21da12>
  7f34e5:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f34ea:	nopw   0x0(%rax,%rax,1)
  7f34f0:	mov    0x30(%rsp),%rax
  7f34f5:	movzwl 0x2(%r12),%ecx
  7f34fb:	mov    (%rax,%rcx,8),%rsi
  7f34ff:	mov    0x10(%rsi),%rcx
  7f3503:	mov    0x10(%rcx),%rcx
  7f3507:	cmpl   $0x11,0x1c8(%rcx)
  7f350e:	jne    7f3562 <MVM_interp_run@@Base+0x9702>
  7f3510:	movzwl 0x8(%r12),%ecx
  7f3516:	mov    (%rax,%rcx,8),%r8
  7f351a:	movzwl 0x6(%r12),%ecx
  7f3520:	mov    (%rax,%rcx,8),%rcx
  7f3524:	movzwl 0x4(%r12),%edx
  7f352a:	mov    (%rax,%rdx,8),%rdx
  7f352e:	movzwl (%r12),%edi
  7f3533:	mov    (%rax,%rdi,8),%r9
  7f3537:	mov    %r15,%rdi
  7f353a:	vzeroupper
  7f353d:	call   9d0410 <MVM_serialization_deserialize@plt>
  7f3542:	mov    0x28(%rsp),%rax
  7f3547:	lea    0xa(%rax),%rcx
  7f354b:	add    $0xc,%rax
  7f354f:	mov    %rax,%r12
  7f3552:	movzwl (%rcx),%eax
  7f3555:	mov    %r12,0x28(%rsp)
  7f355a:	mov    %eax,%r13d
  7f355d:	jmp    *0x0(%rbp,%r13,8)
  7f3562:	lea    -0x595b5c(%rip),%rsi        # 25da0d <MVM_running_threads_context@@Base+0x21d9e5>
  7f3569:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f356e:	xchg   %ax,%ax
  7f3570:	movswq 0x2(%r12),%r14
  7f3576:	movzwl 0x4(%r12),%ebx
  7f357c:	mov    0x38(%rsp),%r12
  7f3581:	mov    0xa8(%r12),%rax
  7f3589:	mov    (%rax,%r14,8),%rsi
  7f358d:	test   %rsi,%rsi
  7f3590:	jne    7f360c <MVM_interp_run@@Base+0x97ac>
  7f3592:	mov    0xb8(%r12),%rcx
  7f359a:	mov    (%rcx,%r14,8),%r15
  7f359e:	test   %r15,%r15
  7f35a1:	je     7f37da <MVM_interp_run@@Base+0x997a>
  7f35a7:	mov    0x80(%r15),%r13
  7f35ae:	test   %r13,%r13
  7f35b1:	je     7f37c4 <MVM_interp_run@@Base+0x9964>
  7f35b7:	movzbl 0xd(%r12),%ecx
  7f35bd:	test   $0x2,%cl
  7f35c0:	je     7f35f5 <MVM_interp_run@@Base+0x9795>
  7f35c2:	movzbl 0xd(%r13),%edx
  7f35c7:	test   $0x2,%dl
  7f35ca:	jne    7f35f5 <MVM_interp_run@@Base+0x9795>
  7f35cc:	test   $0x4,%cl
  7f35cf:	jne    7f35e6 <MVM_interp_run@@Base+0x9786>
  7f35d1:	mov    0x40(%rsp),%rdi
  7f35d6:	mov    %r12,%rsi
  7f35d9:	vzeroupper
  7f35dc:	call   7aaea0 <MVMP6str_get_str@@Base+0x6f0>
  7f35e1:	movzbl 0xd(%r13),%edx
  7f35e6:	or     $0x20,%dl
  7f35e9:	mov    %dl,0xd(%r13)
  7f35ed:	mov    0xa8(%r12),%rax
  7f35f5:	mov    %r13,(%rax,%r14,8)
  7f35f9:	movl   $0x1,0x8c(%r15)
  7f3604:	mov    %r13,%rsi
  7f3607:	mov    0x40(%rsp),%r15
  7f360c:	mov    %ebx,%edx
  7f360e:	mov    0x18(%rsi),%rcx
  7f3612:	cmp    %rdx,0x10(%rcx)
  7f3616:	jle    7f3685 <MVM_interp_run@@Base+0x9825>
  7f3618:	mov    0x20(%rcx),%rax
  7f361c:	mov    (%rax,%rdx,8),%rdi
  7f3620:	test   %rdi,%rdi
  7f3623:	je     7f3640 <MVM_interp_run@@Base+0x97e0>
  7f3625:	mov    0x90(%rcx),%r8
  7f362c:	mov    %rdi,%rcx
  7f362f:	test   %r8,%r8
  7f3632:	je     7f364e <MVM_interp_run@@Base+0x97ee>
  7f3634:	mov    0xf0(%r8),%rcx
  7f363b:	test   %rcx,%rcx
  7f363e:	je     7f367f <MVM_interp_run@@Base+0x981f>
  7f3640:	mov    %r15,%rdi
  7f3643:	vzeroupper
  7f3646:	call   9d19e0 <MVM_serialization_demand_object@plt>
  7f364b:	mov    %rax,%rcx
  7f364e:	mov    0x30(%rsp),%rax
  7f3653:	mov    0x28(%rsp),%rdx
  7f3658:	movzwl (%rdx),%edx
  7f365b:	mov    %rcx,(%rax,%rdx,8)
  7f365f:	mov    0x28(%rsp),%rax
  7f3664:	lea    0x6(%rax),%rcx
  7f3668:	add    $0x8,%rax
  7f366c:	mov    %rax,%r12
  7f366f:	movzwl (%rcx),%eax
  7f3672:	mov    %r12,0x28(%rsp)
  7f3677:	mov    %eax,%r13d
  7f367a:	jmp    *0x0(%rbp,%r13,8)
  7f367f:	mov    (%rax,%rdx,8),%rcx
  7f3683:	jmp    7f364e <MVM_interp_run@@Base+0x97ee>
  7f3685:	mov    0x8(%rcx),%rsi
  7f3689:	jmp    7f30b5 <MVM_interp_run@@Base+0x9255>
  7f368e:	xchg   %ax,%ax
  7f3690:	movswq 0x2(%r12),%rbx
  7f3696:	mov    0x4(%r12),%rdx
  7f369b:	mov    0x38(%rsp),%r12
  7f36a0:	mov    0xa8(%r12),%rax
  7f36a8:	mov    (%rax,%rbx,8),%rsi
  7f36ac:	test   %rsi,%rsi
  7f36af:	jne    7f3737 <MVM_interp_run@@Base+0x98d7>
  7f36b5:	mov    0xb8(%r12),%rcx
  7f36bd:	mov    (%rcx,%rbx,8),%r14
  7f36c1:	test   %r14,%r14
  7f36c4:	je     7f37da <MVM_interp_run@@Base+0x997a>
  7f36ca:	mov    0x80(%r14),%r15
  7f36d1:	test   %r15,%r15
  7f36d4:	je     7f37c4 <MVM_interp_run@@Base+0x9964>
  7f36da:	movzbl 0xd(%r12),%ecx
  7f36e0:	test   $0x2,%cl
  7f36e3:	je     7f3720 <MVM_interp_run@@Base+0x98c0>
  7f36e5:	movzbl 0xd(%r15),%esi
  7f36ea:	test   $0x2,%sil
  7f36ee:	jne    7f3720 <MVM_interp_run@@Base+0x98c0>
  7f36f0:	test   $0x4,%cl
  7f36f3:	jne    7f3710 <MVM_interp_run@@Base+0x98b0>
  7f36f5:	mov    0x40(%rsp),%rdi
  7f36fa:	mov    %r12,%rsi
  7f36fd:	mov    %rdx,%r13
  7f3700:	vzeroupper
  7f3703:	call   7aaea0 <MVMP6str_get_str@@Base+0x6f0>
  7f3708:	mov    %r13,%rdx
  7f370b:	movzbl 0xd(%r15),%esi
  7f3710:	or     $0x20,%sil
  7f3714:	mov    %sil,0xd(%r15)
  7f3718:	mov    0xa8(%r12),%rax
  7f3720:	mov    %r15,(%rax,%rbx,8)
  7f3724:	movl   $0x1,0x8c(%r14)
  7f372f:	mov    %r15,%rsi
  7f3732:	mov    0x40(%rsp),%r15
  7f3737:	mov    0x18(%rsi),%rax
  7f373b:	cmp    0x10(%rax),%rdx
  7f373f:	setl   %cl
  7f3742:	test   %rdx,%rdx
  7f3745:	js     7f37b9 <MVM_interp_run@@Base+0x9959>
  7f3747:	test   %cl,%cl
  7f3749:	je     7f30b1 <MVM_interp_run@@Base+0x9251>
  7f374f:	mov    0x20(%rax),%rcx
  7f3753:	mov    (%rcx,%rdx,8),%rdi
  7f3757:	test   %rdi,%rdi
  7f375a:	je     7f3777 <MVM_interp_run@@Base+0x9917>
  7f375c:	mov    0x90(%rax),%r8
  7f3763:	mov    %rdi,%rax
  7f3766:	test   %r8,%r8
  7f3769:	je     7f3782 <MVM_interp_run@@Base+0x9922>
  7f376b:	mov    0xf0(%r8),%rax
  7f3772:	test   %rax,%rax
  7f3775:	je     7f37b3 <MVM_interp_run@@Base+0x9953>
  7f3777:	mov    %r15,%rdi
  7f377a:	vzeroupper
  7f377d:	call   9d19e0 <MVM_serialization_demand_object@plt>
  7f3782:	mov    0x30(%rsp),%rcx
  7f3787:	mov    0x28(%rsp),%rdx
  7f378c:	movzwl (%rdx),%edx
  7f378f:	mov    %rax,(%rcx,%rdx,8)
  7f3793:	mov    0x28(%rsp),%rax
  7f3798:	lea    0xc(%rax),%rcx
  7f379c:	add    $0xe,%rax
  7f37a0:	mov    %rax,%r12
  7f37a3:	movzwl (%rcx),%eax
  7f37a6:	mov    %r12,0x28(%rsp)
  7f37ab:	mov    %eax,%r13d
  7f37ae:	jmp    *0x0(%rbp,%r13,8)
  7f37b3:	mov    (%rcx,%rdx,8),%rax
  7f37b7:	jmp    7f3782 <MVM_interp_run@@Base+0x9922>
  7f37b9:	xor    %ecx,%ecx
  7f37bb:	test   %cl,%cl
  7f37bd:	jne    7f374f <MVM_interp_run@@Base+0x98ef>
  7f37bf:	jmp    7f30b1 <MVM_interp_run@@Base+0x9251>
  7f37c4:	lea    -0x58eb7f(%rip),%rsi        # 264c4c <MVM_running_threads_context@@Base+0x224c24>
  7f37cb:	xor    %eax,%eax
  7f37cd:	mov    0x40(%rsp),%rdi
  7f37d2:	vzeroupper
  7f37d5:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7f37da:	lea    -0x5a57d8(%rip),%rsi        # 24e009 <MVM_running_threads_context@@Base+0x20dfe1>
  7f37e1:	xor    %eax,%eax
  7f37e3:	mov    0x40(%rsp),%rdi
  7f37e8:	vzeroupper
  7f37eb:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7f37f0:	mov    0x248(%r15),%eax
  7f37f7:	inc    %eax
  7f37f9:	mov    %eax,0x248(%r15)
  7f3800:	cltq
  7f3802:	jmp    7ec906 <MVM_interp_run@@Base+0x2aa6>
  7f3807:	mov    0x248(%r15),%eax
  7f380e:	dec    %eax
  7f3810:	jmp    7f37f9 <MVM_interp_run@@Base+0x9999>
  7f3812:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f3820:	mov    0x30(%rsp),%rax
  7f3825:	movzwl (%r12),%ecx
  7f382a:	mov    (%rax,%rcx,8),%rax
  7f382e:	mov    %rax,0x2a0(%rsp)
  7f3836:	mov    0x10(%rax),%rcx
  7f383a:	mov    0x10(%rcx),%rcx
  7f383e:	cmpl   $0x11,0x1c8(%rcx)
  7f3845:	jne    7f39c3 <MVM_interp_run@@Base+0x9b63>
  7f384b:	mov    0x250(%r15),%rcx
  7f3852:	test   %rcx,%rcx
  7f3855:	je     7f386e <MVM_interp_run@@Base+0x9a0e>
  7f3857:	mov    0x10(%r15),%rsi
  7f385b:	mov    %rax,%r8
  7f385e:	mov    %rcx,%rdx
  7f3861:	cmp    0x708(%rsi),%rcx
  7f3868:	jne    7f392c <MVM_interp_run@@Base+0x9acc>
  7f386e:	mov    0x60(%r15),%eax
  7f3872:	cmp    $0xf,%rax
  7f3876:	ja     7f3970 <MVM_interp_run@@Base+0x9b10>
  7f387c:	lea    0x2a0(%rsp),%rcx
  7f3884:	mov    0x70(%r15),%rsi
  7f3888:	mov    %rcx,(%rsi,%rax,8)
  7f388c:	inc    %eax
  7f388e:	mov    %eax,0x60(%r15)
  7f3892:	mov    0x10(%r15),%rax
  7f3896:	mov    0x658(%rax),%rax
  7f389d:	mov    0x10(%rax),%rsi
  7f38a1:	mov    0x10(%rsi),%rax
  7f38a5:	mov    %r15,%rdi
  7f38a8:	vzeroupper
  7f38ab:	call   *0x8(%rax)
  7f38ae:	mov    %rax,0xa0(%rsp)
  7f38b6:	mov    0x10(%rax),%rcx
  7f38ba:	mov    0x10(%rcx),%rdx
  7f38be:	mov    0x10(%rdx),%rdx
  7f38c2:	mov    0x60(%r15),%esi
  7f38c6:	test   %rdx,%rdx
  7f38c9:	je     7f3914 <MVM_interp_run@@Base+0x9ab4>
  7f38cb:	cmp    $0xf,%esi
  7f38ce:	ja     7f3988 <MVM_interp_run@@Base+0x9b28>
  7f38d4:	mov    %esi,%edi
  7f38d6:	mov    0x70(%r15),%r8
  7f38da:	lea    0xa0(%rsp),%r9
  7f38e2:	mov    %r9,(%r8,%rdi,8)
  7f38e6:	inc    %esi
  7f38e8:	mov    %esi,0x60(%r15)
  7f38ec:	mov    %rdx,%rdi
  7f38ef:	mov    %rcx,%rsi
  7f38f2:	mov    %rax,%rdx
  7f38f5:	mov    %rdi,%rax
  7f38f8:	lea    0x18(%rdx),%rcx
  7f38fc:	mov    %r15,%rdi
  7f38ff:	call   *%rax
  7f3901:	mov    0x60(%r15),%eax
  7f3905:	dec    %eax
  7f3907:	mov    0xa0(%rsp),%rcx
  7f390f:	mov    %eax,%esi
  7f3911:	mov    %rcx,%rax
  7f3914:	mov    %rax,0x250(%r15)
  7f391b:	dec    %esi
  7f391d:	mov    %esi,0x60(%r15)
  7f3921:	mov    0x2a0(%rsp),%r8
  7f3929:	mov    %rax,%rdx
  7f392c:	testb  $0x1,0xc(%rdx)
  7f3930:	jne    7f39b1 <MVM_interp_run@@Base+0x9b51>
  7f3932:	mov    0x10(%rdx),%rsi
  7f3936:	mov    0x10(%rsi),%rax
  7f393a:	lea    0x18(%rdx),%rcx
  7f393e:	mov    %r15,%rdi
  7f3941:	mov    $0x8,%r9d
  7f3947:	vzeroupper
  7f394a:	call   *0xb8(%rax)
  7f3950:	mov    0x28(%rsp),%rax
  7f3955:	lea    0x2(%rax),%rcx
  7f3959:	add    $0x4,%rax
  7f395d:	mov    %rax,%r12
  7f3960:	movzwl (%rcx),%eax
  7f3963:	mov    %r12,0x28(%rsp)
  7f3968:	mov    %eax,%r13d
  7f396b:	jmp    *0x0(%rbp,%r13,8)
  7f3970:	lea    0x2a0(%rsp),%rsi
  7f3978:	mov    %r15,%rdi
  7f397b:	vzeroupper
  7f397e:	call   7ab120 <MVMP6str_get_str@@Base+0x970>
  7f3983:	jmp    7f3892 <MVM_interp_run@@Base+0x9a32>
  7f3988:	lea    0xa0(%rsp),%rsi
  7f3990:	mov    %r15,%rdi
  7f3993:	call   7ab120 <MVMP6str_get_str@@Base+0x970>
  7f3998:	mov    0xa0(%rsp),%rdx
  7f39a0:	mov    0x10(%rdx),%rsi
  7f39a4:	mov    0x10(%rsi),%rax
  7f39a8:	mov    0x10(%rax),%rdi
  7f39ac:	jmp    7f38f5 <MVM_interp_run@@Base+0x9a95>
  7f39b1:	lea    -0x5a22f8(%rip),%rsi        # 2516c0 <MVM_running_threads_context@@Base+0x211698>
  7f39b8:	mov    %r15,%rdi
  7f39bb:	vzeroupper
  7f39be:	call   9cfee0 <MVM_exception_throw_not_concrete@plt>
  7f39c3:	lea    -0x58d1ea(%rip),%rsi        # 2667e0 <MVM_running_threads_context@@Base+0x2267b8>
  7f39ca:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f39cf:	mov    0x250(%r15),%rdx
  7f39d6:	test   %rdx,%rdx
  7f39d9:	je     7f3a71 <MVM_interp_run@@Base+0x9c11>
  7f39df:	mov    0x10(%r15),%rax
  7f39e3:	cmp    0x708(%rax),%rdx
  7f39ea:	je     7f3a71 <MVM_interp_run@@Base+0x9c11>
  7f39f0:	testb  $0x1,0xc(%rdx)
  7f39f4:	jne    7f3a50 <MVM_interp_run@@Base+0x9bf0>
  7f39f6:	mov    0x10(%rdx),%rsi
  7f39fa:	mov    0x10(%rsi),%rax
  7f39fe:	lea    0x18(%rdx),%rcx
  7f3a02:	mov    %r15,%rdi
  7f3a05:	vzeroupper
  7f3a08:	call   *0x148(%rax)
  7f3a0e:	test   %rax,%rax
  7f3a11:	je     7f3a71 <MVM_interp_run@@Base+0x9c11>
  7f3a13:	mov    0x250(%r15),%rdx
  7f3a1a:	testb  $0x1,0xc(%rdx)
  7f3a1e:	jne    7f3a62 <MVM_interp_run@@Base+0x9c02>
  7f3a20:	mov    0x10(%rdx),%rsi
  7f3a24:	mov    0x10(%rsi),%rax
  7f3a28:	lea    0x18(%rdx),%rcx
  7f3a2c:	lea    0xa0(%rsp),%r8
  7f3a34:	mov    %r15,%rdi
  7f3a37:	mov    $0x8,%r9d
  7f3a3d:	call   *0xc0(%rax)
  7f3a43:	mov    0xa0(%rsp),%rax
  7f3a4b:	jmp    7ec773 <MVM_interp_run@@Base+0x2913>
  7f3a50:	lea    -0x5ab21e(%rip),%rsi        # 248839 <MVM_running_threads_context@@Base+0x208811>
  7f3a57:	mov    %r15,%rdi
  7f3a5a:	vzeroupper
  7f3a5d:	call   9cfee0 <MVM_exception_throw_not_concrete@plt>
  7f3a62:	lea    -0x5a23a7(%rip),%rsi        # 2516c2 <MVM_running_threads_context@@Base+0x21169a>
  7f3a69:	mov    %r15,%rdi
  7f3a6c:	call   9cfee0 <MVM_exception_throw_not_concrete@plt>
  7f3a71:	lea    -0x49ad01(%rip),%rsi        # 358d77 <MVM_running_threads_context@@Base+0x318d4f>
  7f3a78:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f3a7d:	mov    0x30(%rsp),%rax
  7f3a82:	movzwl 0x2(%r12),%ecx
  7f3a88:	mov    (%rax,%rcx,8),%rcx
  7f3a8c:	mov    0x10(%rcx),%rdx
  7f3a90:	mov    0x10(%rdx),%rdx
  7f3a94:	cmpl   $0x11,0x1c8(%rdx)
  7f3a9b:	jne    7f3aaa <MVM_interp_run@@Base+0x9c4a>
  7f3a9d:	mov    0x18(%rcx),%rcx
  7f3aa1:	mov    0x8(%rcx),%rcx
  7f3aa5:	jmp    7f190a <MVM_interp_run@@Base+0x7aaa>
  7f3aaa:	lea    -0x58d1f2(%rip),%rsi        # 2668bf <MVM_running_threads_context@@Base+0x226897>
  7f3ab1:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f3ab6:	cs nopw 0x0(%rax,%rax,1)
  7f3ac0:	mov    0x30(%rsp),%rax
  7f3ac5:	movzwl 0x2(%r12),%ecx
  7f3acb:	mov    (%rax,%rcx,8),%rsi
  7f3acf:	movzwl (%r12),%ecx
  7f3ad4:	mov    %rsi,(%rax,%rcx,8)
  7f3ad8:	mov    0x28(%rsp),%rax
  7f3add:	add    $0x4,%rax
  7f3ae1:	mov    %rax,0x28(%rsp)
  7f3ae6:	mov    0x1a8(%r15),%rcx
  7f3aed:	mov    %rax,0x78(%rcx)
  7f3af1:	mov    %r15,%rdi
  7f3af4:	vzeroupper
  7f3af7:	call   9d0420 <MVM_load_bytecode@plt>
  7f3afc:	mov    0x28(%rsp),%rax
  7f3b01:	lea    0x2(%rax),%r12
  7f3b05:	movzwl (%rax),%eax
  7f3b08:	mov    %r12,0x28(%rsp)
  7f3b0d:	mov    %eax,%r13d
  7f3b10:	jmp    *0x0(%rbp,%r13,8)
  7f3b15:	mov    0x30(%rsp),%rax
  7f3b1a:	movzwl 0x2(%r12),%ecx
  7f3b20:	mov    (%rax,%rcx,8),%r14
  7f3b24:	movzwl 0x4(%r12),%ecx
  7f3b2a:	mov    (%rax,%rcx,8),%rsi
  7f3b2e:	mov    %r15,%rdi
  7f3b31:	vzeroupper
  7f3b34:	call   9d1680 <MVM_repr_name_to_id@plt>
  7f3b39:	mov    0x10(%r15),%rcx
  7f3b3d:	mov    0x250(%rcx),%rcx
  7f3b44:	mov    %eax,%eax
  7f3b46:	mov    (%rcx,%rax,8),%rax
  7f3b4a:	mov    %r15,%rdi
  7f3b4d:	mov    %r14,%rsi
  7f3b50:	call   *(%rax)
  7f3b52:	mov    0x10(%rax),%rcx
  7f3b56:	movb   $0x1,0xa1(%rcx)
  7f3b5d:	jmp    7f3139 <MVM_interp_run@@Base+0x92d9>
  7f3b62:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f3b70:	mov    0x30(%rsp),%rax
  7f3b75:	movzwl (%r12),%ecx
  7f3b7a:	mov    (%rax,%rcx,8),%rsi
  7f3b7e:	movzwl 0x2(%r12),%ecx
  7f3b84:	mov    (%rax,%rcx,8),%rdx
  7f3b88:	movzwl 0x4(%r12),%ecx
  7f3b8e:	mov    (%rax,%rcx,8),%rcx
  7f3b92:	mov    %r15,%rdi
  7f3b95:	vzeroupper
  7f3b98:	call   9d0430 <MVM_confprog_install@plt>
  7f3b9d:	mov    0x28(%rsp),%rax
  7f3ba2:	lea    0x6(%rax),%rcx
  7f3ba6:	add    $0x8,%rax
  7f3baa:	mov    %rax,%r12
  7f3bad:	movzwl (%rcx),%eax
  7f3bb0:	mov    %r12,0x28(%rsp)
  7f3bb5:	mov    %eax,%r13d
  7f3bb8:	jmp    *0x0(%rbp,%r13,8)
  7f3bbd:	mov    0x30(%rsp),%rax
  7f3bc2:	movzwl 0x2(%r12),%ecx
  7f3bc8:	mov    (%rax,%rcx,8),%rcx
  7f3bcc:	mov    0x10(%rcx),%rcx
  7f3bd0:	mov    0x10(%rcx),%rcx
  7f3bd4:	xor    %edx,%edx
  7f3bd6:	cmpl   $0x17,0x1c8(%rcx)
  7f3bdd:	jmp    7f1903 <MVM_interp_run@@Base+0x7aa3>
  7f3be2:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f3bf0:	mov    0x30(%rsp),%rax
  7f3bf5:	movzwl 0x2(%r12),%ecx
  7f3bfb:	mov    (%rax,%rcx,8),%rdx
  7f3bff:	testb  $0x1,0xc(%rdx)
  7f3c03:	jne    7fceca <MVM_interp_run@@Base+0x1306a>
  7f3c09:	mov    0x10(%rdx),%rcx
  7f3c0d:	mov    0x10(%rcx),%rcx
  7f3c11:	cmpl   $0x17,0x1c8(%rcx)
  7f3c18:	jne    7f3c90 <MVM_interp_run@@Base+0x9e30>
  7f3c1a:	mov    0x38(%rdx),%rcx
  7f3c1e:	test   %rcx,%rcx
  7f3c21:	je     7f3c60 <MVM_interp_run@@Base+0x9e00>
  7f3c23:	mov    0x30(%rdx),%esi
  7f3c26:	mov    0x28(%rdx),%rdx
  7f3c2a:	test   %rsi,%rsi
  7f3c2d:	je     7f3c64 <MVM_interp_run@@Base+0x9e04>
  7f3c2f:	xor    %edi,%edi
  7f3c31:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f3c40:	mov    (%rdx,%rdi,8),%r8
  7f3c44:	cmp    %rcx,0x18(%r8)
  7f3c48:	je     7f3c67 <MVM_interp_run@@Base+0x9e07>
  7f3c4a:	inc    %rdi
  7f3c4d:	cmp    %rdi,%rsi
  7f3c50:	jne    7f3c40 <MVM_interp_run@@Base+0x9de0>
  7f3c52:	jmp    7f3c64 <MVM_interp_run@@Base+0x9e04>
  7f3c54:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f3c60:	mov    0x28(%rdx),%rdx
  7f3c64:	mov    (%rdx),%r8
  7f3c67:	movzwl (%r12),%ecx
  7f3c6c:	mov    %r8,(%rax,%rcx,8)
  7f3c70:	mov    0x28(%rsp),%rax
  7f3c75:	lea    0x4(%rax),%rcx
  7f3c79:	add    $0x6,%rax
  7f3c7d:	mov    %rax,%r12
  7f3c80:	movzwl (%rcx),%eax
  7f3c83:	mov    %r12,0x28(%rsp)
  7f3c88:	mov    %eax,%r13d
  7f3c8b:	jmp    *0x0(%rbp,%r13,8)
  7f3c90:	lea    -0x5aed3f(%rip),%rsi        # 244f58 <MVM_running_threads_context@@Base+0x204f30>
  7f3c97:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f3c9c:	nopl   0x0(%rax)
  7f3ca0:	mov    0x1a8(%r15),%rax
  7f3ca7:	mov    0x30(%rax),%rax
  7f3cab:	mov    0x20(%rax),%rax
  7f3caf:	mov    0xc8(%rax),%rax
  7f3cb6:	mov    0x28(%rax),%rax
  7f3cba:	mov    0x10(%rax),%rsi
  7f3cbe:	mov    0x10(%rsi),%rax
  7f3cc2:	mov    %r15,%rdi
  7f3cc5:	vzeroupper
  7f3cc8:	call   *0x8(%rax)
  7f3ccb:	mov    %rax,0xa0(%rsp)
  7f3cd3:	mov    0x10(%rax),%rcx
  7f3cd7:	mov    0x10(%rcx),%rdx
  7f3cdb:	mov    0x10(%rdx),%rdx
  7f3cdf:	test   %rdx,%rdx
  7f3ce2:	je     7f3d30 <MVM_interp_run@@Base+0x9ed0>
  7f3ce4:	mov    0x60(%r15),%esi
  7f3ce8:	cmp    $0xf,%rsi
  7f3cec:	ja     7f3dee <MVM_interp_run@@Base+0x9f8e>
  7f3cf2:	mov    0x70(%r15),%r8
  7f3cf6:	lea    0xa0(%rsp),%r9
  7f3cfe:	mov    %r9,(%r8,%rsi,8)
  7f3d02:	inc    %esi
  7f3d04:	mov    %esi,0x60(%r15)
  7f3d08:	mov    %rdx,%rdi
  7f3d0b:	mov    %rcx,%rsi
  7f3d0e:	mov    %rax,%rdx
  7f3d11:	mov    %rdi,%rax
  7f3d14:	lea    0x18(%rdx),%rcx
  7f3d18:	mov    %r15,%rdi
  7f3d1b:	call   *%rax
  7f3d1d:	decl   0x60(%r15)
  7f3d21:	mov    0xa0(%rsp),%r12
  7f3d29:	jmp    7f3d33 <MVM_interp_run@@Base+0x9ed3>
  7f3d2b:	nopl   0x0(%rax,%rax,1)
  7f3d30:	mov    %rax,%r12
  7f3d33:	mov    0x30(%rsp),%rax
  7f3d38:	mov    0x28(%rsp),%rcx
  7f3d3d:	movzwl 0x2(%rcx),%edx
  7f3d41:	mov    (%rax,%rdx,8),%rdx
  7f3d45:	testb  $0x1,0xc(%rdx)
  7f3d49:	jne    7fceca <MVM_interp_run@@Base+0x1306a>
  7f3d4f:	mov    0x10(%rdx),%rsi
  7f3d53:	mov    0x10(%rsi),%rsi
  7f3d57:	cmpl   $0x17,0x1c8(%rsi)
  7f3d5e:	jne    7f3e2b <MVM_interp_run@@Base+0x9fcb>
  7f3d64:	mov    0x30(%rdx),%esi
  7f3d67:	mov    %esi,%ebx
  7f3d69:	test   %rbx,%rbx
  7f3d6c:	je     7f3dc7 <MVM_interp_run@@Base+0x9f67>
  7f3d6e:	mov    0x28(%rdx),%r15
  7f3d72:	lea    0x18(%r12),%r14
  7f3d77:	xor    %eax,%eax
  7f3d79:	mov    %eax,%r13d
  7f3d7c:	nopl   0x0(%rax)
  7f3d80:	testb  $0x1,0xc(%r12)
  7f3d86:	jne    7f3e17 <MVM_interp_run@@Base+0x9fb7>
  7f3d8c:	mov    (%r15,%r13,8),%r8
  7f3d90:	mov    0x10(%r12),%rsi
  7f3d95:	mov    0x10(%rsi),%rax
  7f3d99:	mov    0x40(%rsp),%rdi
  7f3d9e:	mov    %r12,%rdx
  7f3da1:	mov    %r14,%rcx
  7f3da4:	mov    $0x8,%r9d
  7f3daa:	call   *0xa8(%rax)
  7f3db0:	inc    %r13
  7f3db3:	cmp    %r13,%rbx
  7f3db6:	jne    7f3d80 <MVM_interp_run@@Base+0x9f20>
  7f3db8:	mov    0x30(%rsp),%rax
  7f3dbd:	mov    0x28(%rsp),%rcx
  7f3dc2:	mov    0x40(%rsp),%r15
  7f3dc7:	movzwl (%rcx),%ecx
  7f3dca:	mov    %r12,(%rax,%rcx,8)
  7f3dce:	mov    0x28(%rsp),%rax
  7f3dd3:	lea    0x4(%rax),%rcx
  7f3dd7:	add    $0x6,%rax
  7f3ddb:	mov    %rax,%r12
  7f3dde:	movzwl (%rcx),%eax
  7f3de1:	mov    %r12,0x28(%rsp)
  7f3de6:	mov    %eax,%r13d
  7f3de9:	jmp    *0x0(%rbp,%r13,8)
  7f3dee:	lea    0xa0(%rsp),%rsi
  7f3df6:	mov    %r15,%rdi
  7f3df9:	call   7ab120 <MVMP6str_get_str@@Base+0x970>
  7f3dfe:	mov    0xa0(%rsp),%rdx
  7f3e06:	mov    0x10(%rdx),%rsi
  7f3e0a:	mov    0x10(%rsi),%rax
  7f3e0e:	mov    0x10(%rax),%rdi
  7f3e12:	jmp    7f3d11 <MVM_interp_run@@Base+0x9eb1>
  7f3e17:	lea    -0x5a2675(%rip),%rsi        # 2517a9 <MVM_running_threads_context@@Base+0x211781>
  7f3e1e:	mov    0x40(%rsp),%rdi
  7f3e23:	mov    %r12,%rdx
  7f3e26:	call   9cfee0 <MVM_exception_throw_not_concrete@plt>
  7f3e2b:	lea    -0x5aef00(%rip),%rsi        # 244f32 <MVM_running_threads_context@@Base+0x204f0a>
  7f3e32:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f3e37:	mov    0x1a8(%r15),%rsi
  7f3e3e:	mov    %r15,%rdi
  7f3e41:	vzeroupper
  7f3e44:	call   9d0440 <MVM_context_from_frame@plt>
  7f3e49:	jmp    7ec773 <MVM_interp_run@@Base+0x2913>
  7f3e4e:	mov    0x30(%rsp),%rax
  7f3e53:	movzwl 0x2(%r12),%ecx
  7f3e59:	mov    (%rax,%rcx,8),%rsi
  7f3e5d:	testb  $0x1,0xc(%rsi)
  7f3e61:	jne    7f3e7e <MVM_interp_run@@Base+0xa01e>
  7f3e63:	mov    0x10(%rsi),%rax
  7f3e67:	mov    0x10(%rax),%rax
  7f3e6b:	cmpl   $0x10,0x1c8(%rax)
  7f3e72:	jne    7f3e7e <MVM_interp_run@@Base+0xa01e>
  7f3e74:	mov    %r15,%rdi
  7f3e77:	mov    $0x1,%edx
  7f3e7c:	jmp    7f3e8a <MVM_interp_run@@Base+0xa02a>
  7f3e7e:	lea    -0x5b18bf(%rip),%rsi        # 2425c6 <MVM_running_threads_context@@Base+0x20259e>
  7f3e85:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f3e8a:	vzeroupper
  7f3e8d:	call   9d0450 <MVM_context_apply_traversal@plt>
  7f3e92:	mov    0x30(%rsp),%rcx
  7f3e97:	mov    0x28(%rsp),%rdx
  7f3e9c:	movzwl (%rdx),%edx
  7f3e9f:	mov    %rax,(%rcx,%rdx,8)
  7f3ea3:	mov    0x28(%rsp),%rax
  7f3ea8:	lea    0x4(%rax),%rcx
  7f3eac:	add    $0x6,%rax
  7f3eb0:	mov    %rax,%r12
  7f3eb3:	movzwl (%rcx),%eax
  7f3eb6:	mov    %r12,0x28(%rsp)
  7f3ebb:	mov    %eax,%r13d
  7f3ebe:	jmp    *0x0(%rbp,%r13,8)
  7f3ec3:	mov    0x30(%rsp),%rax
  7f3ec8:	movzwl 0x2(%r12),%ecx
  7f3ece:	mov    (%rax,%rcx,8),%rsi
  7f3ed2:	testb  $0x1,0xc(%rsi)
  7f3ed6:	jne    7f3ef3 <MVM_interp_run@@Base+0xa093>
  7f3ed8:	mov    0x10(%rsi),%rax
  7f3edc:	mov    0x10(%rax),%rax
  7f3ee0:	cmpl   $0x10,0x1c8(%rax)
  7f3ee7:	jne    7f3ef3 <MVM_interp_run@@Base+0xa093>
  7f3ee9:	mov    %r15,%rdi
  7f3eec:	mov    $0x2,%edx
  7f3ef1:	jmp    7f3e8a <MVM_interp_run@@Base+0xa02a>
  7f3ef3:	lea    -0x5b1917(%rip),%rsi        # 2425e3 <MVM_running_threads_context@@Base+0x2025bb>
  7f3efa:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f3eff:	mov    0x30(%rsp),%rax
  7f3f04:	movzwl 0x2(%r12),%ecx
  7f3f0a:	mov    (%rax,%rcx,8),%rcx
  7f3f0e:	testb  $0x1,0xc(%rcx)
  7f3f12:	jne    7f3f29 <MVM_interp_run@@Base+0xa0c9>
  7f3f14:	mov    0x10(%rcx),%rdx
  7f3f18:	mov    0x10(%rdx),%rdx
  7f3f1c:	cmpl   $0x10,0x1c8(%rdx)
  7f3f23:	je     7f190a <MVM_interp_run@@Base+0x7aaa>
  7f3f29:	lea    -0x5b192f(%rip),%rsi        # 242601 <MVM_running_threads_context@@Base+0x2025d9>
  7f3f30:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f3f35:	mov    0x1a8(%r15),%rax
  7f3f3c:	mov    0x38(%rax),%rax
  7f3f40:	jmp    7ec906 <MVM_interp_run@@Base+0x2aa6>
  7f3f45:	mov    %r15,%rdi
  7f3f48:	vzeroupper
  7f3f4b:	call   9d0460 <MVM_frame_caller_code@plt>
  7f3f50:	jmp    7ec773 <MVM_interp_run@@Base+0x2913>
  7f3f55:	mov    0x30(%rsp),%rax
  7f3f5a:	movzwl 0x6(%r12),%ecx
  7f3f60:	mov    (%rax,%rcx,8),%rsi
  7f3f64:	movzwl 0x2(%r12),%ecx
  7f3f6a:	mov    (%rax,%rcx,8),%rdx
  7f3f6e:	movzwl 0x4(%r12),%ecx
  7f3f74:	mov    (%rax,%rcx,8),%rcx
  7f3f78:	mov    %r15,%rdi
  7f3f7b:	vzeroupper
  7f3f7e:	call   9d0470 <MVM_bigint_add@plt>
  7f3f83:	mov    0x30(%rsp),%rcx
  7f3f88:	mov    0x28(%rsp),%rdx
  7f3f8d:	movzwl (%rdx),%edx
  7f3f90:	mov    %rax,(%rcx,%rdx,8)
  7f3f94:	mov    0x28(%rsp),%rax
  7f3f99:	lea    0x8(%rax),%rcx
  7f3f9d:	add    $0xa,%rax
  7f3fa1:	mov    %rax,%r12
  7f3fa4:	movzwl (%rcx),%eax
  7f3fa7:	mov    %r12,0x28(%rsp)
  7f3fac:	mov    %eax,%r13d
  7f3faf:	jmp    *0x0(%rbp,%r13,8)
  7f3fb4:	mov    0x30(%rsp),%rax
  7f3fb9:	movzwl 0x6(%r12),%ecx
  7f3fbf:	mov    (%rax,%rcx,8),%rsi
  7f3fc3:	movzwl 0x2(%r12),%ecx
  7f3fc9:	mov    (%rax,%rcx,8),%rdx
  7f3fcd:	movzwl 0x4(%r12),%ecx
  7f3fd3:	mov    (%rax,%rcx,8),%rcx
  7f3fd7:	mov    %r15,%rdi
  7f3fda:	vzeroupper
  7f3fdd:	call   9d0480 <MVM_bigint_sub@plt>
  7f3fe2:	jmp    7f3f83 <MVM_interp_run@@Base+0xa123>
  7f3fe4:	mov    0x30(%rsp),%rax
  7f3fe9:	movzwl 0x6(%r12),%ecx
  7f3fef:	mov    (%rax,%rcx,8),%rsi
  7f3ff3:	movzwl 0x2(%r12),%ecx
  7f3ff9:	mov    (%rax,%rcx,8),%rdx
  7f3ffd:	movzwl 0x4(%r12),%ecx
  7f4003:	mov    (%rax,%rcx,8),%rcx
  7f4007:	mov    %r15,%rdi
  7f400a:	vzeroupper
  7f400d:	call   9d0490 <MVM_bigint_mul@plt>
  7f4012:	jmp    7f3f83 <MVM_interp_run@@Base+0xa123>
  7f4017:	mov    0x30(%rsp),%rax
  7f401c:	movzwl 0x6(%r12),%ecx
  7f4022:	mov    (%rax,%rcx,8),%rsi
  7f4026:	movzwl 0x2(%r12),%ecx
  7f402c:	mov    (%rax,%rcx,8),%rdx
  7f4030:	movzwl 0x4(%r12),%ecx
  7f4036:	mov    (%rax,%rcx,8),%rcx
  7f403a:	mov    %r15,%rdi
  7f403d:	vzeroupper
  7f4040:	call   9d04a0 <MVM_bigint_div@plt>
  7f4045:	jmp    7f3f83 <MVM_interp_run@@Base+0xa123>
  7f404a:	mov    0x30(%rsp),%rax
  7f404f:	movzwl 0x6(%r12),%ecx
  7f4055:	mov    (%rax,%rcx,8),%rsi
  7f4059:	movzwl 0x2(%r12),%ecx
  7f405f:	mov    (%rax,%rcx,8),%rdx
  7f4063:	movzwl 0x4(%r12),%ecx
  7f4069:	mov    (%rax,%rcx,8),%rcx
  7f406d:	mov    %r15,%rdi
  7f4070:	vzeroupper
  7f4073:	call   9d04b0 <MVM_bigint_mod@plt>
  7f4078:	jmp    7f3f83 <MVM_interp_run@@Base+0xa123>
  7f407d:	mov    0x30(%rsp),%rax
  7f4082:	movzwl 0x4(%r12),%ecx
  7f4088:	mov    (%rax,%rcx,8),%rsi
  7f408c:	movzwl 0x2(%r12),%ecx
  7f4092:	mov    (%rax,%rcx,8),%rdx
  7f4096:	mov    %r15,%rdi
  7f4099:	vzeroupper
  7f409c:	call   9d04c0 <MVM_bigint_neg@plt>
  7f40a1:	jmp    7f3139 <MVM_interp_run@@Base+0x92d9>
  7f40a6:	mov    0x30(%rsp),%rax
  7f40ab:	movzwl 0x4(%r12),%ecx
  7f40b1:	mov    (%rax,%rcx,8),%rsi
  7f40b5:	movzwl 0x2(%r12),%ecx
  7f40bb:	mov    (%rax,%rcx,8),%rdx
  7f40bf:	mov    %r15,%rdi
  7f40c2:	vzeroupper
  7f40c5:	call   9d04d0 <MVM_bigint_abs@plt>
  7f40ca:	jmp    7f3139 <MVM_interp_run@@Base+0x92d9>
  7f40cf:	mov    0x30(%rsp),%rax
  7f40d4:	movzwl 0x2(%r12),%ecx
  7f40da:	mov    (%rax,%rcx,8),%rsi
  7f40de:	movzwl 0x4(%r12),%ecx
  7f40e4:	mov    (%rax,%rcx,8),%rdx
  7f40e8:	mov    %r15,%rdi
  7f40eb:	vzeroupper
  7f40ee:	call   9d04e0 <MVM_bigint_cmp@plt>
  7f40f3:	jmp    7f3139 <MVM_interp_run@@Base+0x92d9>
  7f40f8:	mov    0x30(%rsp),%rax
  7f40fd:	movzwl 0x2(%r12),%ecx
  7f4103:	mov    (%rax,%rcx,8),%rsi
  7f4107:	movzwl 0x4(%r12),%ecx
  7f410d:	mov    (%rax,%rcx,8),%rdx
  7f4111:	mov    %r15,%rdi
  7f4114:	vzeroupper
  7f4117:	call   9d04e0 <MVM_bigint_cmp@plt>
  7f411c:	xor    %ecx,%ecx
  7f411e:	test   %rax,%rax
  7f4121:	sete   %al
  7f4124:	mov    %al,%cl
  7f4126:	mov    %ecx,%eax
  7f4128:	jmp    7f3139 <MVM_interp_run@@Base+0x92d9>
  7f412d:	mov    0x30(%rsp),%rax
  7f4132:	movzwl 0x2(%r12),%ecx
  7f4138:	mov    (%rax,%rcx,8),%rsi
  7f413c:	movzwl 0x4(%r12),%ecx
  7f4142:	mov    (%rax,%rcx,8),%rdx
  7f4146:	mov    %r15,%rdi
  7f4149:	vzeroupper
  7f414c:	call   9d04e0 <MVM_bigint_cmp@plt>
  7f4151:	xor    %ecx,%ecx
  7f4153:	test   %rax,%rax
  7f4156:	setne  %al
  7f4159:	jmp    7f4124 <MVM_interp_run@@Base+0xa2c4>
  7f415b:	mov    0x30(%rsp),%rax
  7f4160:	movzwl 0x2(%r12),%ecx
  7f4166:	mov    (%rax,%rcx,8),%rsi
  7f416a:	movzwl 0x4(%r12),%ecx
  7f4170:	mov    (%rax,%rcx,8),%rdx
  7f4174:	mov    %r15,%rdi
  7f4177:	vzeroupper
  7f417a:	call   9d04e0 <MVM_bigint_cmp@plt>
  7f417f:	xor    %ecx,%ecx
  7f4181:	cmp    $0xffffffffffffffff,%rax
  7f4185:	jmp    7f4121 <MVM_interp_run@@Base+0xa2c1>
  7f4187:	mov    0x30(%rsp),%rax
  7f418c:	movzwl 0x2(%r12),%ecx
  7f4192:	mov    (%rax,%rcx,8),%rsi
  7f4196:	movzwl 0x4(%r12),%ecx
  7f419c:	mov    (%rax,%rcx,8),%rdx
  7f41a0:	mov    %r15,%rdi
  7f41a3:	vzeroupper
  7f41a6:	call   9d04e0 <MVM_bigint_cmp@plt>
  7f41ab:	xor    %ecx,%ecx
  7f41ad:	cmp    $0x1,%rax
  7f41b1:	setne  %al
  7f41b4:	jmp    7f4124 <MVM_interp_run@@Base+0xa2c4>
  7f41b9:	mov    0x30(%rsp),%rax
  7f41be:	movzwl 0x2(%r12),%ecx
  7f41c4:	mov    (%rax,%rcx,8),%rsi
  7f41c8:	movzwl 0x4(%r12),%ecx
  7f41ce:	mov    (%rax,%rcx,8),%rdx
  7f41d2:	mov    %r15,%rdi
  7f41d5:	vzeroupper
  7f41d8:	call   9d04e0 <MVM_bigint_cmp@plt>
  7f41dd:	xor    %ecx,%ecx
  7f41df:	cmp    $0x1,%rax
  7f41e3:	jmp    7f4121 <MVM_interp_run@@Base+0xa2c1>
  7f41e8:	mov    0x30(%rsp),%rax
  7f41ed:	movzwl 0x2(%r12),%ecx
  7f41f3:	mov    (%rax,%rcx,8),%rsi
  7f41f7:	movzwl 0x4(%r12),%ecx
  7f41fd:	mov    (%rax,%rcx,8),%rdx
  7f4201:	mov    %r15,%rdi
  7f4204:	vzeroupper
  7f4207:	call   9d04e0 <MVM_bigint_cmp@plt>
  7f420c:	xor    %ecx,%ecx
  7f420e:	cmp    $0xffffffffffffffff,%rax
  7f4212:	setne  %al
  7f4215:	jmp    7f4124 <MVM_interp_run@@Base+0xa2c4>
  7f421a:	mov    0x30(%rsp),%rax
  7f421f:	movzwl 0x6(%r12),%ecx
  7f4225:	mov    (%rax,%rcx,8),%rsi
  7f4229:	movzwl 0x2(%r12),%ecx
  7f422f:	mov    (%rax,%rcx,8),%rdx
  7f4233:	movzwl 0x4(%r12),%ecx
  7f4239:	mov    (%rax,%rcx,8),%rcx
  7f423d:	mov    %r15,%rdi
  7f4240:	vzeroupper
  7f4243:	call   9d04f0 <MVM_bigint_or@plt>
  7f4248:	jmp    7f3f83 <MVM_interp_run@@Base+0xa123>
  7f424d:	mov    0x30(%rsp),%rax
  7f4252:	movzwl 0x6(%r12),%ecx
  7f4258:	mov    (%rax,%rcx,8),%rsi
  7f425c:	movzwl 0x2(%r12),%ecx
  7f4262:	mov    (%rax,%rcx,8),%rdx
  7f4266:	movzwl 0x4(%r12),%ecx
  7f426c:	mov    (%rax,%rcx,8),%rcx
  7f4270:	mov    %r15,%rdi
  7f4273:	vzeroupper
  7f4276:	call   9d0500 <MVM_bigint_xor@plt>
  7f427b:	jmp    7f3f83 <MVM_interp_run@@Base+0xa123>
  7f4280:	mov    0x30(%rsp),%rax
  7f4285:	movzwl 0x6(%r12),%ecx
  7f428b:	mov    (%rax,%rcx,8),%rsi
  7f428f:	movzwl 0x2(%r12),%ecx
  7f4295:	mov    (%rax,%rcx,8),%rdx
  7f4299:	movzwl 0x4(%r12),%ecx
  7f429f:	mov    (%rax,%rcx,8),%rcx
  7f42a3:	mov    %r15,%rdi
  7f42a6:	vzeroupper
  7f42a9:	call   9d0510 <MVM_bigint_and@plt>
  7f42ae:	jmp    7f3f83 <MVM_interp_run@@Base+0xa123>
  7f42b3:	mov    0x30(%rsp),%rax
  7f42b8:	movzwl 0x4(%r12),%ecx
  7f42be:	mov    (%rax,%rcx,8),%rsi
  7f42c2:	movzwl 0x2(%r12),%ecx
  7f42c8:	mov    (%rax,%rcx,8),%rdx
  7f42cc:	mov    %r15,%rdi
  7f42cf:	vzeroupper
  7f42d2:	call   9d0520 <MVM_bigint_not@plt>
  7f42d7:	jmp    7f3139 <MVM_interp_run@@Base+0x92d9>
  7f42dc:	mov    0x30(%rsp),%rax
  7f42e1:	movzwl 0x6(%r12),%ecx
  7f42e7:	mov    (%rax,%rcx,8),%rsi
  7f42eb:	movzwl 0x2(%r12),%ecx
  7f42f1:	mov    (%rax,%rcx,8),%rdx
  7f42f5:	movzwl 0x4(%r12),%ecx
  7f42fb:	mov    (%rax,%rcx,8),%rcx
  7f42ff:	mov    %r15,%rdi
  7f4302:	vzeroupper
  7f4305:	call   9d0530 <MVM_bigint_shl@plt>
  7f430a:	jmp    7f3f83 <MVM_interp_run@@Base+0xa123>
  7f430f:	mov    0x30(%rsp),%rax
  7f4314:	movzwl 0x6(%r12),%ecx
  7f431a:	mov    (%rax,%rcx,8),%rsi
  7f431e:	movzwl 0x2(%r12),%ecx
  7f4324:	mov    (%rax,%rcx,8),%rdx
  7f4328:	movzwl 0x4(%r12),%ecx
  7f432e:	mov    (%rax,%rcx,8),%rcx
  7f4332:	mov    %r15,%rdi
  7f4335:	vzeroupper
  7f4338:	call   9d0540 <MVM_bigint_shr@plt>
  7f433d:	jmp    7f3f83 <MVM_interp_run@@Base+0xa123>
  7f4342:	mov    0x30(%rsp),%rax
  7f4347:	movzwl 0x2(%r12),%ecx
  7f434d:	mov    (%rax,%rcx,8),%rsi
  7f4351:	movzwl 0x4(%r12),%ecx
  7f4357:	mov    (%rax,%rcx,8),%rdx
  7f435b:	movzwl 0x6(%r12),%ecx
  7f4361:	mov    (%rax,%rcx,8),%rcx
  7f4365:	movzwl 0x8(%r12),%edi
  7f436b:	mov    (%rax,%rdi,8),%r8
  7f436f:	mov    %r15,%rdi
  7f4372:	vzeroupper
  7f4375:	call   9d0550 <MVM_bigint_pow@plt>
  7f437a:	jmp    7f8e75 <MVM_interp_run@@Base+0xf015>
  7f437f:	mov    0x30(%rsp),%rax
  7f4384:	movzwl 0x6(%r12),%ecx
  7f438a:	mov    (%rax,%rcx,8),%rsi
  7f438e:	movzwl 0x2(%r12),%ecx
  7f4394:	mov    (%rax,%rcx,8),%rdx
  7f4398:	movzwl 0x4(%r12),%ecx
  7f439e:	mov    (%rax,%rcx,8),%rcx
  7f43a2:	mov    %r15,%rdi
  7f43a5:	vzeroupper
  7f43a8:	call   9d0560 <MVM_bigint_gcd@plt>
  7f43ad:	jmp    7f3f83 <MVM_interp_run@@Base+0xa123>
  7f43b2:	mov    0x30(%rsp),%rax
  7f43b7:	movzwl 0x6(%r12),%ecx
  7f43bd:	mov    (%rax,%rcx,8),%rsi
  7f43c1:	movzwl 0x2(%r12),%ecx
  7f43c7:	mov    (%rax,%rcx,8),%rdx
  7f43cb:	movzwl 0x4(%r12),%ecx
  7f43d1:	mov    (%rax,%rcx,8),%rcx
  7f43d5:	mov    %r15,%rdi
  7f43d8:	vzeroupper
  7f43db:	call   9d0570 <MVM_bigint_lcm@plt>
  7f43e0:	jmp    7f3f83 <MVM_interp_run@@Base+0xa123>
  7f43e5:	mov    0x30(%rsp),%rax
  7f43ea:	movzwl 0x8(%r12),%ecx
  7f43f0:	mov    (%rax,%rcx,8),%rsi
  7f43f4:	movzwl 0x2(%r12),%ecx
  7f43fa:	mov    (%rax,%rcx,8),%rdx
  7f43fe:	movzwl 0x4(%r12),%ecx
  7f4404:	mov    (%rax,%rcx,8),%rcx
  7f4408:	movzwl 0x6(%r12),%edi
  7f440e:	mov    (%rax,%rdi,8),%r8
  7f4412:	mov    %r15,%rdi
  7f4415:	vzeroupper
  7f4418:	call   9d0580 <MVM_bigint_expmod@plt>
  7f441d:	jmp    7f8e75 <MVM_interp_run@@Base+0xf015>
  7f4422:	mov    0x30(%rsp),%rax
  7f4427:	movzwl 0x2(%r12),%ecx
  7f442d:	mov    (%rax,%rcx,8),%rsi
  7f4431:	mov    %r15,%rdi
  7f4434:	vzeroupper
  7f4437:	call   9d0590 <MVM_bigint_is_prime@plt>
  7f443c:	jmp    7f3e92 <MVM_interp_run@@Base+0xa032>
  7f4441:	mov    0x30(%rsp),%rax
  7f4446:	movzwl 0x4(%r12),%ecx
  7f444c:	mov    (%rax,%rcx,8),%rsi
  7f4450:	movzwl 0x2(%r12),%ecx
  7f4456:	mov    (%rax,%rcx,8),%rdx
  7f445a:	mov    %r15,%rdi
  7f445d:	vzeroupper
  7f4460:	call   9d05a0 <MVM_bigint_rand@plt>
  7f4465:	jmp    7f3139 <MVM_interp_run@@Base+0x92d9>
  7f446a:	nopw   0x0(%rax,%rax,1)
  7f4470:	mov    0x30(%rsp),%rax
  7f4475:	movzwl 0x2(%r12),%ecx
  7f447b:	mov    (%rax,%rcx,8),%rdx
  7f447f:	testb  $0x1,0xc(%rdx)
  7f4483:	jne    7f4626 <MVM_interp_run@@Base+0xa7c6>
  7f4489:	mov    0x10(%rdx),%rsi
  7f448d:	mov    0x10(%rsi),%rax
  7f4491:	lea    0x18(%rdx),%rcx
  7f4495:	mov    %r15,%rdi
  7f4498:	mov    $0x13,%r8d
  7f449e:	vzeroupper
  7f44a1:	call   *0x88(%rax)
  7f44a7:	cmpl   $0xffffffff,(%rax)
  7f44aa:	je     7f44c0 <MVM_interp_run@@Base+0xa660>
  7f44ac:	mov    (%rax),%rdi
  7f44af:	call   9cf120 <mp_get_double@plt>
  7f44b4:	jmp    7f44ca <MVM_interp_run@@Base+0xa66a>
  7f44b6:	cs nopw 0x0(%rax,%rax,1)
  7f44c0:	vxorps %xmm15,%xmm15,%xmm15
  7f44c5:	vcvtsi2sdl 0x4(%rax),%xmm15,%xmm0
  7f44ca:	mov    0x30(%rsp),%rax
  7f44cf:	mov    0x28(%rsp),%rcx
  7f44d4:	movzwl (%rcx),%ecx
  7f44d7:	vmovsd %xmm0,(%rax,%rcx,8)
  7f44dc:	mov    0x28(%rsp),%rax
  7f44e1:	lea    0x4(%rax),%rcx
  7f44e5:	add    $0x6,%rax
  7f44e9:	mov    %rax,%r12
  7f44ec:	movzwl (%rcx),%eax
  7f44ef:	mov    %r12,0x28(%rsp)
  7f44f4:	mov    %eax,%r13d
  7f44f7:	jmp    *0x0(%rbp,%r13,8)
  7f44fc:	mov    0x30(%rsp),%rax
  7f4501:	movzwl 0x2(%r12),%ecx
  7f4507:	mov    (%rax,%rcx,8),%rsi
  7f450b:	mov    %r15,%rdi
  7f450e:	mov    $0xa,%edx
  7f4513:	vzeroupper
  7f4516:	call   9d05b0 <MVM_bigint_to_str@plt>
  7f451b:	jmp    7f708f <MVM_interp_run@@Base+0xd22f>
  7f4520:	mov    0x30(%rsp),%rax
  7f4525:	movzwl 0x2(%r12),%ecx
  7f452b:	mov    (%rax,%rcx,8),%rsi
  7f452f:	movzwl 0x4(%r12),%ecx
  7f4535:	mov    (%rax,%rcx,8),%rdx
  7f4539:	mov    %r15,%rdi
  7f453c:	vzeroupper
  7f453f:	call   9d05d0 <MVM_coerce_sI@plt>
  7f4544:	jmp    7f54b4 <MVM_interp_run@@Base+0xb654>
  7f4549:	mov    0x30(%rsp),%rax
  7f454e:	movzwl 0x2(%r12),%ecx
  7f4554:	mov    (%rax,%rcx,8),%rdx
  7f4558:	testb  $0x1,0xc(%rdx)
  7f455c:	jne    7f4626 <MVM_interp_run@@Base+0xa7c6>
  7f4562:	mov    0x10(%rdx),%rsi
  7f4566:	mov    0x10(%rsi),%rax
  7f456a:	lea    0x18(%rdx),%rcx
  7f456e:	mov    %r15,%rdi
  7f4571:	mov    $0x13,%r8d
  7f4577:	vzeroupper
  7f457a:	call   *0x88(%rax)
  7f4580:	cmpl   $0xffffffff,(%rax)
  7f4583:	je     7f45a6 <MVM_interp_run@@Base+0xa746>
  7f4585:	mov    (%rax),%rax
  7f4588:	mov    $0x1,%ecx
  7f458d:	cmpl   $0x1,(%rax)
  7f4590:	jg     7f45aa <MVM_interp_run@@Base+0xa74a>
  7f4592:	mov    0x10(%rax),%rax
  7f4596:	xor    %ecx,%ecx
  7f4598:	cmpq   $0x7fffffff,(%rax)
  7f459f:	seta   %al
  7f45a2:	mov    %al,%cl
  7f45a4:	jmp    7f45aa <MVM_interp_run@@Base+0xa74a>
  7f45a6:	xor    %eax,%eax
  7f45a8:	mov    %eax,%ecx
  7f45aa:	mov    0x30(%rsp),%rax
  7f45af:	mov    0x28(%rsp),%rdx
  7f45b4:	movzwl (%rdx),%edx
  7f45b7:	mov    %rcx,(%rax,%rdx,8)
  7f45bb:	mov    0x28(%rsp),%rax
  7f45c0:	lea    0x4(%rax),%rcx
  7f45c4:	add    $0x6,%rax
  7f45c8:	mov    %rax,%r12
  7f45cb:	movzwl (%rcx),%eax
  7f45ce:	mov    %r12,0x28(%rsp)
  7f45d3:	mov    %eax,%r13d
  7f45d6:	jmp    *0x0(%rbp,%r13,8)
  7f45db:	mov    0x30(%rsp),%rax
  7f45e0:	movzwl 0x2(%r12),%ecx
  7f45e6:	mov    (%rax,%rcx,8),%rdx
  7f45ea:	testb  $0x1,0xc(%rdx)
  7f45ee:	jne    7f4626 <MVM_interp_run@@Base+0xa7c6>
  7f45f0:	mov    0x10(%rdx),%rsi
  7f45f4:	mov    0x10(%rsi),%rax
  7f45f8:	lea    0x18(%rdx),%rcx
  7f45fc:	mov    %r15,%rdi
  7f45ff:	mov    $0x13,%r8d
  7f4605:	vzeroupper
  7f4608:	call   *0x88(%rax)
  7f460e:	cmpl   $0xffffffff,(%rax)
  7f4611:	je     7f4618 <MVM_interp_run@@Base+0xa7b8>
  7f4613:	mov    (%rax),%rax
  7f4616:	jmp    7f461c <MVM_interp_run@@Base+0xa7bc>
  7f4618:	add    $0x4,%rax
  7f461c:	xor    %ecx,%ecx
  7f461e:	cmpl   $0x0,(%rax)
  7f4621:	setne  %al
  7f4624:	jmp    7f4632 <MVM_interp_run@@Base+0xa7d2>
  7f4626:	lea    -0x5ad455(%rip),%rsi        # 2471d8 <MVM_running_threads_context@@Base+0x2071b0>
  7f462d:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f4632:	mov    %al,%cl
  7f4634:	mov    %ecx,%eax
  7f4636:	jmp    7f708f <MVM_interp_run@@Base+0xd22f>
  7f463b:	mov    0x30(%rsp),%rax
  7f4640:	movzwl 0x2(%r12),%ecx
  7f4646:	mov    (%rax,%rcx,8),%rsi
  7f464a:	movzwl 0x4(%r12),%ecx
  7f4650:	mov    (%rax,%rcx,8),%edx
  7f4653:	mov    %r15,%rdi
  7f4656:	vzeroupper
  7f4659:	call   9d05b0 <MVM_bigint_to_str@plt>
  7f465e:	jmp    7f54b4 <MVM_interp_run@@Base+0xb654>
  7f4663:	mov    0x30(%rsp),%rax
  7f4668:	movzwl 0x2(%r12),%ecx
  7f466e:	mov    (%rax,%rcx,8),%rsi
  7f4672:	movzwl 0x4(%r12),%ecx
  7f4678:	mov    (%rax,%rcx,8),%rdx
  7f467c:	movzwl 0x6(%r12),%ecx
  7f4682:	mov    (%rax,%rcx,8),%rcx
  7f4686:	movzwl 0x8(%r12),%edi
  7f468c:	mov    (%rax,%rdi,8),%r8
  7f4690:	movzwl 0xa(%r12),%edi
  7f4696:	mov    (%rax,%rdi,8),%r9
  7f469a:	mov    %r15,%rdi
  7f469d:	vzeroupper
  7f46a0:	call   9d05e0 <MVM_bigint_radix@plt>
  7f46a5:	mov    0x30(%rsp),%rcx
  7f46aa:	mov    0x28(%rsp),%rdx
  7f46af:	movzwl (%rdx),%edx
  7f46b2:	mov    %rax,(%rcx,%rdx,8)
  7f46b6:	mov    0x28(%rsp),%rax
  7f46bb:	lea    0xc(%rax),%rcx
  7f46bf:	add    $0xe,%rax
  7f46c3:	mov    %rax,%r12
  7f46c6:	movzwl (%rcx),%eax
  7f46c9:	mov    %r12,0x28(%rsp)
  7f46ce:	mov    %eax,%r13d
  7f46d1:	jmp    *0x0(%rbp,%r13,8)
  7f46d6:	cs nopw 0x0(%rax,%rax,1)
  7f46e0:	mov    0x30(%rsp),%rax
  7f46e5:	movzwl 0x2(%r12),%ecx
  7f46eb:	mov    (%rax,%rcx,8),%rsi
  7f46ef:	movzwl 0x4(%r12),%ecx
  7f46f5:	mov    (%rax,%rcx,8),%rdx
  7f46f9:	mov    %r15,%rdi
  7f46fc:	vzeroupper
  7f46ff:	call   9d05f0 <MVM_bigint_div_num@plt>
  7f4704:	mov    0x30(%rsp),%rax
  7f4709:	mov    0x28(%rsp),%rcx
  7f470e:	movzwl (%rcx),%ecx
  7f4711:	vmovsd %xmm0,(%rax,%rcx,8)
  7f4716:	mov    0x28(%rsp),%rax
  7f471b:	lea    0x6(%rax),%rcx
  7f471f:	add    $0x8,%rax
  7f4723:	mov    %rax,%r12
  7f4726:	movzwl (%rcx),%eax
  7f4729:	mov    %r12,0x28(%rsp)
  7f472e:	mov    %eax,%r13d
  7f4731:	jmp    *0x0(%rbp,%r13,8)
  7f4736:	cs nopw 0x0(%rax,%rax,1)
  7f4740:	mov    0x30(%rsp),%rax
  7f4745:	movzwl (%r12),%ecx
  7f474a:	mov    (%rax,%rcx,8),%rsi
  7f474e:	movzwl 0x2(%r12),%ecx
  7f4754:	mov    (%rax,%rcx,8),%rdx
  7f4758:	mov    %r15,%rdi
  7f475b:	vzeroupper
  7f475e:	call   9d0600 <MVM_file_copy@plt>
  7f4763:	mov    0x28(%rsp),%rax
  7f4768:	lea    0x4(%rax),%rcx
  7f476c:	add    $0x6,%rax
  7f4770:	mov    %rax,%r12
  7f4773:	movzwl (%rcx),%eax
  7f4776:	mov    %r12,0x28(%rsp)
  7f477b:	mov    %eax,%r13d
  7f477e:	jmp    *0x0(%rbp,%r13,8)
  7f4783:	lea    -0x590b96(%rip),%rsi        # 263bf4 <MVM_running_threads_context@@Base+0x223bcc>
  7f478a:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f478f:	nop
  7f4790:	mov    0x30(%rsp),%rax
  7f4795:	movzwl (%r12),%ecx
  7f479a:	mov    (%rax,%rcx,8),%rsi
  7f479e:	movzwl 0x2(%r12),%ecx
  7f47a4:	mov    (%rax,%rcx,8),%rdx
  7f47a8:	mov    %r15,%rdi
  7f47ab:	vzeroupper
  7f47ae:	call   9d0610 <MVM_file_rename@plt>
  7f47b3:	mov    0x28(%rsp),%rax
  7f47b8:	lea    0x4(%rax),%rcx
  7f47bc:	add    $0x6,%rax
  7f47c0:	mov    %rax,%r12
  7f47c3:	movzwl (%rcx),%eax
  7f47c6:	mov    %r12,0x28(%rsp)
  7f47cb:	mov    %eax,%r13d
  7f47ce:	jmp    *0x0(%rbp,%r13,8)
  7f47d3:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f47e0:	mov    0x30(%rsp),%rax
  7f47e5:	movzwl (%r12),%ecx
  7f47ea:	mov    (%rax,%rcx,8),%rsi
  7f47ee:	mov    %r15,%rdi
  7f47f1:	vzeroupper
  7f47f4:	call   9d1220 <MVM_string_utf8_c8_encode_C_string@plt>
  7f47f9:	mov    %rax,%r14
  7f47fc:	xor    %ecx,%ecx
  7f47fe:	lea    0xa0(%rsp),%rsi
  7f4806:	mov    %rcx,%rdi
  7f4809:	mov    %rax,%rdx
  7f480c:	call   9ce610 <uv_fs_unlink@plt>
  7f4811:	test   %eax,%eax
  7f4813:	setns  %cl
  7f4816:	cmp    $0xfffffffe,%eax
  7f4819:	sete   %al
  7f481c:	mov    %r14,%rdi
  7f481f:	or     %cl,%al
  7f4821:	je     7f4848 <MVM_interp_run@@Base+0xa9e8>
  7f4823:	call   9ccf10 <mi_free@plt>
  7f4828:	mov    0x28(%rsp),%rax
  7f482d:	lea    0x2(%rax),%rcx
  7f4831:	add    $0x4,%rax
  7f4835:	mov    %rax,%r12
  7f4838:	movzwl (%rcx),%eax
  7f483b:	mov    %r12,0x28(%rsp)
  7f4840:	mov    %eax,%r13d
  7f4843:	jmp    *0x0(%rbp,%r13,8)
  7f4848:	call   9ccf10 <mi_free@plt>
  7f484d:	mov    0xf8(%rsp),%edi
  7f4854:	call   9cd850 <uv_strerror@plt>
  7f4859:	lea    -0x5a79b7(%rip),%rsi        # 24cea9 <MVM_running_threads_context@@Base+0x20ce81>
  7f4860:	jmp    7fa9ba <MVM_interp_run@@Base+0x10b5a>
  7f4865:	data16 cs nopw 0x0(%rax,%rax,1)
  7f4870:	mov    0x30(%rsp),%rax
  7f4875:	movzwl (%r12),%ecx
  7f487a:	mov    (%rax,%rcx,8),%rsi
  7f487e:	movzwl 0x2(%r12),%ecx
  7f4884:	mov    (%rax,%rcx,8),%ebp
  7f4887:	mov    %r15,%rdi
  7f488a:	vzeroupper
  7f488d:	call   9d1220 <MVM_string_utf8_c8_encode_C_string@plt>
  7f4892:	mov    %rax,%r14
  7f4895:	xor    %ecx,%ecx
  7f4897:	mov    %ecx,%edi
  7f4899:	lea    0xa0(%rsp),%rsi
  7f48a1:	mov    %rax,%rdx
  7f48a4:	mov    %ebp,%ecx
  7f48a6:	mov    %rdi,%r8
  7f48a9:	call   9ce480 <uv_fs_chmod@plt>
  7f48ae:	mov    %r14,%rdi
  7f48b1:	test   %eax,%eax
  7f48b3:	js     7f48e1 <MVM_interp_run@@Base+0xaa81>
  7f48b5:	call   9ccf10 <mi_free@plt>
  7f48ba:	mov    0x28(%rsp),%rax
  7f48bf:	lea    0x4(%rax),%rcx
  7f48c3:	add    $0x6,%rax
  7f48c7:	mov    %rax,%r12
  7f48ca:	lea    0x1e033f(%rip),%rbp        # 9d4c10 <MVM_zig_repr_ops@@Base+0xc48>
  7f48d1:	movzwl (%rcx),%eax
  7f48d4:	mov    %r12,0x28(%rsp)
  7f48d9:	mov    %eax,%r13d
  7f48dc:	jmp    *0x0(%rbp,%r13,8)
  7f48e1:	call   9ccf10 <mi_free@plt>
  7f48e6:	mov    0xf8(%rsp),%edi
  7f48ed:	call   9cd850 <uv_strerror@plt>
  7f48f2:	lea    -0x5a7d38(%rip),%rsi        # 24cbc1 <MVM_running_threads_context@@Base+0x20cb99>
  7f48f9:	jmp    7fa9ba <MVM_interp_run@@Base+0x10b5a>
  7f48fe:	xchg   %ax,%ax
  7f4900:	mov    0x30(%rsp),%rax
  7f4905:	movzwl (%r12),%ecx
  7f490a:	mov    (%rax,%rcx,8),%rsi
  7f490e:	movzwl 0x2(%r12),%ecx
  7f4914:	mov    (%rax,%rcx,8),%ebp
  7f4917:	movzwl 0x4(%r12),%ecx
  7f491d:	mov    (%rax,%rcx,8),%r12d
  7f4921:	mov    %r15,%rdi
  7f4924:	vzeroupper
  7f4927:	call   9d1220 <MVM_string_utf8_c8_encode_C_string@plt>
  7f492c:	mov    %rax,%r14
  7f492f:	xor    %ecx,%ecx
  7f4931:	mov    %ecx,%edi
  7f4933:	lea    0xa0(%rsp),%rsi
  7f493b:	mov    %rax,%rdx
  7f493e:	mov    %ebp,%ecx
  7f4940:	mov    %r12d,%r8d
  7f4943:	mov    %rdi,%r9
  7f4946:	call   9ce490 <uv_fs_chown@plt>
  7f494b:	mov    %r14,%rdi
  7f494e:	test   %eax,%eax
  7f4950:	js     7f497e <MVM_interp_run@@Base+0xab1e>
  7f4952:	call   9ccf10 <mi_free@plt>
  7f4957:	mov    0x28(%rsp),%rax
  7f495c:	lea    0x6(%rax),%rcx
  7f4960:	add    $0x8,%rax
  7f4964:	mov    %rax,%r12
  7f4967:	lea    0x1e02a2(%rip),%rbp        # 9d4c10 <MVM_zig_repr_ops@@Base+0xc48>
  7f496e:	movzwl (%rcx),%eax
  7f4971:	mov    %r12,0x28(%rsp)
  7f4976:	mov    %eax,%r13d
  7f4979:	jmp    *0x0(%rbp,%r13,8)
  7f497e:	call   9ccf10 <mi_free@plt>
  7f4983:	mov    0xf8(%rsp),%edi
  7f498a:	call   9cd850 <uv_strerror@plt>
  7f498f:	lea    -0x5a7daf(%rip),%rsi        # 24cbe7 <MVM_running_threads_context@@Base+0x20cbbf>
  7f4996:	jmp    7fa9ba <MVM_interp_run@@Base+0x10b5a>
  7f499b:	nopl   0x0(%rax,%rax,1)
  7f49a0:	mov    0x30(%rsp),%rax
  7f49a5:	movzwl 0x2(%r12),%ecx
  7f49ab:	mov    (%rax,%rcx,8),%rsi
  7f49af:	mov    %r15,%rdi
  7f49b2:	vzeroupper
  7f49b5:	call   9d1220 <MVM_string_utf8_c8_encode_C_string@plt>
  7f49ba:	mov    %rax,%r14
  7f49bd:	xor    %eax,%eax
  7f49bf:	mov    %eax,%ecx
  7f49c1:	lea    0xa0(%rsp),%rsi
  7f49c9:	mov    %rcx,%rdi
  7f49cc:	mov    %r14,%rdx
  7f49cf:	call   9ce030 <uv_fs_stat@plt>
  7f49d4:	xor    %ecx,%ecx
  7f49d6:	test   %eax,%eax
  7f49d8:	setns  %al
  7f49db:	mov    %al,%cl
  7f49dd:	mov    %ecx,%ebx
  7f49df:	mov    %r14,%rdi
  7f49e2:	call   9ccf10 <mi_free@plt>
  7f49e7:	mov    0x30(%rsp),%rax
  7f49ec:	mov    0x28(%rsp),%rcx
  7f49f1:	movzwl (%rcx),%ecx
  7f49f4:	mov    %rbx,(%rax,%rcx,8)
  7f49f8:	mov    0x28(%rsp),%rax
  7f49fd:	lea    0x4(%rax),%rcx
  7f4a01:	add    $0x6,%rax
  7f4a05:	mov    %rax,%r12
  7f4a08:	movzwl (%rcx),%eax
  7f4a0b:	mov    %r12,0x28(%rsp)
  7f4a10:	mov    %eax,%r13d
  7f4a13:	jmp    *0x0(%rbp,%r13,8)
  7f4a18:	nopl   0x0(%rax,%rax,1)
  7f4a20:	mov    0x30(%rsp),%rax
  7f4a25:	movzwl (%r12),%ecx
  7f4a2a:	mov    (%rax,%rcx,8),%rsi
  7f4a2e:	movzwl 0x2(%r12),%ecx
  7f4a34:	mov    (%rax,%rcx,8),%rdx
  7f4a38:	mov    %r15,%rdi
  7f4a3b:	vzeroupper
  7f4a3e:	call   9d0620 <MVM_dir_mkdir@plt>
  7f4a43:	mov    0x28(%rsp),%rax
  7f4a48:	lea    0x4(%rax),%rcx
  7f4a4c:	add    $0x6,%rax
  7f4a50:	mov    %rax,%r12
  7f4a53:	movzwl (%rcx),%eax
  7f4a56:	mov    %r12,0x28(%rsp)
  7f4a5b:	mov    %eax,%r13d
  7f4a5e:	jmp    *0x0(%rbp,%r13,8)
  7f4a63:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f4a70:	mov    0x30(%rsp),%rax
  7f4a75:	movzwl (%r12),%ecx
  7f4a7a:	mov    (%rax,%rcx,8),%rsi
  7f4a7e:	mov    %r15,%rdi
  7f4a81:	vzeroupper
  7f4a84:	call   9d0630 <MVM_dir_rmdir@plt>
  7f4a89:	mov    0x28(%rsp),%rax
  7f4a8e:	lea    0x2(%rax),%rcx
  7f4a92:	add    $0x4,%rax
  7f4a96:	mov    %rax,%r12
  7f4a99:	movzwl (%rcx),%eax
  7f4a9c:	mov    %r12,0x28(%rsp)
  7f4aa1:	mov    %eax,%r13d
  7f4aa4:	jmp    *0x0(%rbp,%r13,8)
  7f4aa9:	mov    0x30(%rsp),%rax
  7f4aae:	movzwl 0x2(%r12),%ecx
  7f4ab4:	mov    (%rax,%rcx,8),%rsi
  7f4ab8:	mov    %r15,%rdi
  7f4abb:	vzeroupper
  7f4abe:	call   9d0640 <MVM_dir_open@plt>
  7f4ac3:	jmp    7f708f <MVM_interp_run@@Base+0xd22f>
  7f4ac8:	mov    0x30(%rsp),%rax
  7f4acd:	movzwl 0x2(%r12),%ecx
  7f4ad3:	mov    (%rax,%rcx,8),%rsi
  7f4ad7:	mov    %r15,%rdi
  7f4ada:	vzeroupper
  7f4add:	call   9d0650 <MVM_dir_read@plt>
  7f4ae2:	jmp    7f708f <MVM_interp_run@@Base+0xd22f>
  7f4ae7:	nopw   0x0(%rax,%rax,1)
  7f4af0:	mov    0x30(%rsp),%rax
  7f4af5:	movzwl (%r12),%ecx
  7f4afa:	mov    (%rax,%rcx,8),%rsi
  7f4afe:	mov    %r15,%rdi
  7f4b01:	vzeroupper
  7f4b04:	call   9d0660 <MVM_dir_close@plt>
  7f4b09:	mov    0x28(%rsp),%rax
  7f4b0e:	lea    0x2(%rax),%rcx
  7f4b12:	add    $0x4,%rax
  7f4b16:	mov    %rax,%r12
  7f4b19:	movzwl (%rcx),%eax
  7f4b1c:	mov    %r12,0x28(%rsp)
  7f4b21:	mov    %eax,%r13d
  7f4b24:	jmp    *0x0(%rbp,%r13,8)
  7f4b29:	mov    0x30(%rsp),%rax
  7f4b2e:	movzwl 0x2(%r12),%ecx
  7f4b34:	mov    (%rax,%rcx,8),%rsi
  7f4b38:	movzwl 0x4(%r12),%ecx
  7f4b3e:	mov    (%rax,%rcx,8),%rdx
  7f4b42:	mov    %r15,%rdi
  7f4b45:	vzeroupper
  7f4b48:	call   9d0670 <MVM_file_open_fh@plt>
  7f4b4d:	jmp    7f54b4 <MVM_interp_run@@Base+0xb654>
  7f4b52:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f4b60:	mov    0x30(%rsp),%rax
  7f4b65:	movzwl (%r12),%ecx
  7f4b6a:	mov    (%rax,%rcx,8),%rsi
  7f4b6e:	mov    %r15,%rdi
  7f4b71:	vzeroupper
  7f4b74:	call   9d0680 <MVM_io_close@plt>
  7f4b79:	mov    0x28(%rsp),%rax
  7f4b7e:	lea    0x2(%rax),%rcx
  7f4b82:	add    $0x4,%rax
  7f4b86:	mov    %rax,%r12
  7f4b89:	movzwl (%rcx),%eax
  7f4b8c:	mov    %r12,0x28(%rsp)
  7f4b91:	mov    %eax,%r13d
  7f4b94:	jmp    *0x0(%rbp,%r13,8)
  7f4b99:	nopl   0x0(%rax)
  7f4ba0:	mov    0x30(%rsp),%rax
  7f4ba5:	movzwl (%r12),%ecx
  7f4baa:	mov    (%rax,%rcx,8),%rsi
  7f4bae:	movzwl 0x2(%r12),%ecx
  7f4bb4:	mov    (%rax,%rcx,8),%rdx
  7f4bb8:	movzwl 0x4(%r12),%ecx
  7f4bbe:	mov    (%rax,%rcx,8),%rcx
  7f4bc2:	mov    %r15,%rdi
  7f4bc5:	vzeroupper
  7f4bc8:	call   9d0690 <MVM_io_seek@plt>
  7f4bcd:	mov    0x28(%rsp),%rax
  7f4bd2:	lea    0x6(%rax),%rcx
  7f4bd6:	add    $0x8,%rax
  7f4bda:	mov    %rax,%r12
  7f4bdd:	movzwl (%rcx),%eax
  7f4be0:	mov    %r12,0x28(%rsp)
  7f4be5:	mov    %eax,%r13d
  7f4be8:	jmp    *0x0(%rbp,%r13,8)
  7f4bed:	mov    0x30(%rsp),%rax
  7f4bf2:	movzwl 0x2(%r12),%ecx
  7f4bf8:	mov    (%rax,%rcx,8),%rsi
  7f4bfc:	movzwl 0x4(%r12),%ecx
  7f4c02:	mov    (%rax,%rcx,8),%rdx
  7f4c06:	mov    %r15,%rdi
  7f4c09:	vzeroupper
  7f4c0c:	call   9d06a0 <MVM_io_lock@plt>
  7f4c11:	jmp    7f54b4 <MVM_interp_run@@Base+0xb654>
  7f4c16:	cs nopw 0x0(%rax,%rax,1)
  7f4c20:	mov    0x30(%rsp),%rax
  7f4c25:	movzwl (%r12),%ecx
  7f4c2a:	mov    (%rax,%rcx,8),%rsi
  7f4c2e:	mov    %r15,%rdi
  7f4c31:	vzeroupper
  7f4c34:	call   9d06b0 <MVM_io_unlock@plt>
  7f4c39:	mov    0x28(%rsp),%rax
  7f4c3e:	lea    0x2(%rax),%rcx
  7f4c42:	add    $0x4,%rax
  7f4c46:	mov    %rax,%r12
  7f4c49:	movzwl (%rcx),%eax
  7f4c4c:	mov    %r12,0x28(%rsp)
  7f4c51:	mov    %eax,%r13d
  7f4c54:	jmp    *0x0(%rbp,%r13,8)
  7f4c59:	nopl   0x0(%rax)
  7f4c60:	mov    0x30(%rsp),%rax
  7f4c65:	movzwl (%r12),%ecx
  7f4c6a:	mov    (%rax,%rcx,8),%rsi
  7f4c6e:	mov    %r15,%rdi
  7f4c71:	mov    $0x1,%edx
  7f4c76:	vzeroupper
  7f4c79:	call   9d06c0 <MVM_io_flush@plt>
  7f4c7e:	mov    0x28(%rsp),%rax
  7f4c83:	lea    0x2(%rax),%rcx
  7f4c87:	add    $0x4,%rax
  7f4c8b:	mov    %rax,%r12
  7f4c8e:	movzwl (%rcx),%eax
  7f4c91:	mov    %r12,0x28(%rsp)
  7f4c96:	mov    %eax,%r13d
  7f4c99:	jmp    *0x0(%rbp,%r13,8)
  7f4c9e:	xchg   %ax,%ax
  7f4ca0:	mov    0x30(%rsp),%rax
  7f4ca5:	movzwl (%r12),%ecx
  7f4caa:	mov    (%rax,%rcx,8),%rsi
  7f4cae:	movzwl 0x2(%r12),%ecx
  7f4cb4:	mov    (%rax,%rcx,8),%rdx
  7f4cb8:	mov    %r15,%rdi
  7f4cbb:	vzeroupper
  7f4cbe:	call   9d06d0 <MVM_io_truncate@plt>
  7f4cc3:	mov    0x28(%rsp),%rax
  7f4cc8:	lea    0x4(%rax),%rcx
  7f4ccc:	add    $0x6,%rax
  7f4cd0:	mov    %rax,%r12
  7f4cd3:	movzwl (%rcx),%eax
  7f4cd6:	mov    %r12,0x28(%rsp)
  7f4cdb:	mov    %eax,%r13d
  7f4cde:	jmp    *0x0(%rbp,%r13,8)
  7f4ce3:	mov    0x30(%rsp),%rax
  7f4ce8:	movzwl 0x2(%r12),%ecx
  7f4cee:	mov    (%rax,%rcx,8),%rsi
  7f4cf2:	mov    %r15,%rdi
  7f4cf5:	vzeroupper
  7f4cf8:	call   9d06e0 <MVM_io_eof@plt>
  7f4cfd:	jmp    7f708f <MVM_interp_run@@Base+0xd22f>
  7f4d02:	mov    0x10(%r15),%rcx
  7f4d06:	mov    0x498(%rcx),%rax
  7f4d0d:	test   %rax,%rax
  7f4d10:	je     7f4d1f <MVM_interp_run@@Base+0xaebf>
  7f4d12:	cmp    0x708(%rcx),%rax
  7f4d19:	jne    7f6605 <MVM_interp_run@@Base+0xc7a5>
  7f4d1f:	lea    -0x591518(%rip),%rsi        # 26380e <MVM_running_threads_context@@Base+0x2237e6>
  7f4d26:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f4d2b:	mov    0x10(%r15),%rcx
  7f4d2f:	mov    0x4a0(%rcx),%rax
  7f4d36:	test   %rax,%rax
  7f4d39:	je     7f4d48 <MVM_interp_run@@Base+0xaee8>
  7f4d3b:	cmp    0x708(%rcx),%rax
  7f4d42:	jne    7f6605 <MVM_interp_run@@Base+0xc7a5>
  7f4d48:	lea    -0x591591(%rip),%rsi        # 2637be <MVM_running_threads_context@@Base+0x223796>
  7f4d4f:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f4d54:	mov    0x10(%r15),%rcx
  7f4d58:	mov    0x4a8(%rcx),%rax
  7f4d5f:	test   %rax,%rax
  7f4d62:	je     7f4d71 <MVM_interp_run@@Base+0xaf11>
  7f4d64:	cmp    0x708(%rcx),%rax
  7f4d6b:	jne    7f6605 <MVM_interp_run@@Base+0xc7a5>
  7f4d71:	lea    -0x591592(%rip),%rsi        # 2637e6 <MVM_running_threads_context@@Base+0x2237be>
  7f4d78:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f4d7d:	nopl   (%rax)
  7f4d80:	mov    0x30(%rsp),%rax
  7f4d85:	movzwl (%r12),%ecx
  7f4d8a:	mov    (%rax,%rcx,8),%rsi
  7f4d8e:	movzwl 0x2(%r12),%ecx
  7f4d94:	mov    (%rax,%rcx,8),%rdx
  7f4d98:	movzwl 0x4(%r12),%ecx
  7f4d9e:	mov    (%rax,%rcx,8),%rcx
  7f4da2:	movzwl 0x6(%r12),%edi
  7f4da8:	movzwl (%rax,%rdi,8),%r8d
  7f4dad:	mov    %r15,%rdi
  7f4db0:	vzeroupper
  7f4db3:	call   9d06f0 <MVM_io_connect@plt>
  7f4db8:	mov    0x28(%rsp),%rax
  7f4dbd:	lea    0x8(%rax),%rcx
  7f4dc1:	add    $0xa,%rax
  7f4dc5:	mov    %rax,%r12
  7f4dc8:	movzwl (%rcx),%eax
  7f4dcb:	mov    %r12,0x28(%rsp)
  7f4dd0:	mov    %eax,%r13d
  7f4dd3:	jmp    *0x0(%rbp,%r13,8)
  7f4dd8:	mov    %r15,%rdi
  7f4ddb:	vzeroupper
  7f4dde:	call   9d0700 <MVM_io_socket_create@plt>
  7f4de3:	jmp    7f708f <MVM_interp_run@@Base+0xd22f>
  7f4de8:	nopl   0x0(%rax,%rax,1)
  7f4df0:	mov    0x30(%rsp),%rax
  7f4df5:	movzwl (%r12),%ecx
  7f4dfa:	mov    (%rax,%rcx,8),%rsi
  7f4dfe:	movzwl 0x2(%r12),%ecx
  7f4e04:	mov    (%rax,%rcx,8),%rdx
  7f4e08:	movzwl 0x4(%r12),%ecx
  7f4e0e:	mov    (%rax,%rcx,8),%rcx
  7f4e12:	movzwl 0x6(%r12),%edi
  7f4e18:	movzwl (%rax,%rdi,8),%r8d
  7f4e1d:	movzwl 0x8(%r12),%edi
  7f4e23:	mov    (%rax,%rdi,8),%r9d
  7f4e27:	mov    %r15,%rdi
  7f4e2a:	vzeroupper
  7f4e2d:	call   9d0710 <MVM_io_bind@plt>
  7f4e32:	mov    0x28(%rsp),%rax
  7f4e37:	lea    0xa(%rax),%rcx
  7f4e3b:	add    $0xc,%rax
  7f4e3f:	mov    %rax,%r12
  7f4e42:	movzwl (%rcx),%eax
  7f4e45:	mov    %r12,0x28(%rsp)
  7f4e4a:	mov    %eax,%r13d
  7f4e4d:	jmp    *0x0(%rbp,%r13,8)
  7f4e52:	mov    0x30(%rsp),%rax
  7f4e57:	movzwl 0x2(%r12),%ecx
  7f4e5d:	mov    (%rax,%rcx,8),%rsi
  7f4e61:	mov    %r15,%rdi
  7f4e64:	vzeroupper
  7f4e67:	call   9d0720 <MVM_io_accept@plt>
  7f4e6c:	jmp    7f708f <MVM_interp_run@@Base+0xd22f>
  7f4e71:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f4e80:	mov    0x30(%rsp),%rax
  7f4e85:	movzwl (%r12),%ecx
  7f4e8a:	mov    (%rax,%rcx,8),%rsi
  7f4e8e:	test   %rsi,%rsi
  7f4e91:	je     7f4f10 <MVM_interp_run@@Base+0xb0b0>
  7f4e93:	testb  $0x1,0xc(%rsi)
  7f4e97:	jne    7f4f2a <MVM_interp_run@@Base+0xb0ca>
  7f4e9d:	mov    %rsp,%rax
  7f4ea0:	movl   $0x0,(%rax)
  7f4ea6:	xor    %eax,%eax
  7f4ea8:	mov    %eax,%ecx
  7f4eaa:	lea    0xa0(%rsp),%rdx
  7f4eb2:	mov    $0xffffffffffffffff,%r8
  7f4eb9:	mov    %r15,%rdi
  7f4ebc:	mov    %rcx,%r9
  7f4ebf:	vzeroupper
  7f4ec2:	call   9d20d0 <MVM_string_utf8_encode_substr@plt>
  7f4ec7:	mov    %rax,%r14
  7f4eca:	mov    0x10(%r15),%rax
  7f4ece:	mov    0x4a0(%rax),%rsi
  7f4ed5:	mov    0xa0(%rsp),%rcx
  7f4edd:	mov    %r15,%rdi
  7f4ee0:	mov    %r14,%rdx
  7f4ee3:	call   9d1540 <MVM_io_write_bytes_c@plt>
  7f4ee8:	mov    %r14,%rdi
  7f4eeb:	call   9ccf10 <mi_free@plt>
  7f4ef0:	mov    0x28(%rsp),%rax
  7f4ef5:	lea    0x2(%rax),%rcx
  7f4ef9:	add    $0x4,%rax
  7f4efd:	mov    %rax,%r12
  7f4f00:	movzwl (%rcx),%eax
  7f4f03:	mov    %r12,0x28(%rsp)
  7f4f08:	mov    %eax,%r13d
  7f4f0b:	jmp    *0x0(%rbp,%r13,8)
  7f4f10:	lea    -0x5a9609(%rip),%rsi        # 24b90e <MVM_running_threads_context@@Base+0x20b8e6>
  7f4f17:	lea    -0x5b1acc(%rip),%rdx        # 243452 <MVM_running_threads_context@@Base+0x20342a>
  7f4f1e:	lea    -0x59ed19(%rip),%rcx        # 25620c <MVM_running_threads_context@@Base+0x2161e4>
  7f4f25:	jmp    7ea3ac <MVM_interp_run@@Base+0x54c>
  7f4f2a:	lea    -0x5a9623(%rip),%rsi        # 24b90e <MVM_running_threads_context@@Base+0x20b8e6>
  7f4f31:	lea    -0x5b1ae6(%rip),%rdx        # 243452 <MVM_running_threads_context@@Base+0x20342a>
  7f4f38:	jmp    7ea3a5 <MVM_interp_run@@Base+0x545>
  7f4f3d:	nopl   (%rax)
  7f4f40:	mov    0x30(%rsp),%rax
  7f4f45:	movzwl (%r12),%ecx
  7f4f4a:	mov    (%rax,%rcx,8),%rsi
  7f4f4e:	mov    %r15,%rdi
  7f4f51:	vzeroupper
  7f4f54:	call   9d0730 <MVM_string_say@plt>
  7f4f59:	mov    0x28(%rsp),%rax
  7f4f5e:	lea    0x2(%rax),%rcx
  7f4f62:	add    $0x4,%rax
  7f4f66:	mov    %rax,%r12
  7f4f69:	movzwl (%rcx),%eax
  7f4f6c:	mov    %r12,0x28(%rsp)
  7f4f71:	mov    %eax,%r13d
  7f4f74:	jmp    *0x0(%rbp,%r13,8)
  7f4f79:	mov    0x30(%rsp),%rax
  7f4f7e:	movzwl 0x2(%r12),%ecx
  7f4f84:	mov    (%rax,%rcx,8),%rsi
  7f4f88:	mov    %r15,%rdi
  7f4f8b:	vzeroupper
  7f4f8e:	call   9d0740 <MVM_io_tell@plt>
  7f4f93:	jmp    7f708f <MVM_interp_run@@Base+0xd22f>
  7f4f98:	mov    0x30(%rsp),%rax
  7f4f9d:	movzwl 0x2(%r12),%ecx
  7f4fa3:	mov    (%rax,%rcx,8),%rsi
  7f4fa7:	movzwl 0x4(%r12),%ecx
  7f4fad:	mov    (%rax,%rcx,8),%rdx
  7f4fb1:	mov    %r15,%rdi
  7f4fb4:	xor    %ecx,%ecx
  7f4fb6:	vzeroupper
  7f4fb9:	call   9d0750 <MVM_file_stat@plt>
  7f4fbe:	jmp    7f54b4 <MVM_interp_run@@Base+0xb654>
  7f4fc3:	lea    -0x59fc6a(%rip),%rsi        # 255360 <MVM_running_threads_context@@Base+0x215338>
  7f4fca:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f4fcf:	nop
  7f4fd0:	mov    0x30(%rsp),%rax
  7f4fd5:	movzwl (%r12),%ecx
  7f4fda:	mov    (%rax,%rcx,8),%rsi
  7f4fde:	mov    %r15,%rdi
  7f4fe1:	vzeroupper
  7f4fe4:	call   9d1220 <MVM_string_utf8_c8_encode_C_string@plt>
  7f4fe9:	mov    %rax,%r14
  7f4fec:	mov    %rax,%rdi
  7f4fef:	call   9cdd70 <uv_chdir@plt>
  7f4ff4:	mov    %eax,%ebp
  7f4ff6:	mov    %r14,%rdi
  7f4ff9:	call   9ccf10 <mi_free@plt>
  7f4ffe:	test   %ebp,%ebp
  7f5000:	jne    7f5029 <MVM_interp_run@@Base+0xb1c9>
  7f5002:	mov    0x28(%rsp),%rax
  7f5007:	lea    0x2(%rax),%rcx
  7f500b:	add    $0x4,%rax
  7f500f:	mov    %rax,%r12
  7f5012:	lea    0x1dfbf7(%rip),%rbp        # 9d4c10 <MVM_zig_repr_ops@@Base+0xc48>
  7f5019:	movzwl (%rcx),%eax
  7f501c:	mov    %r12,0x28(%rsp)
  7f5021:	mov    %eax,%r13d
  7f5024:	jmp    *0x0(%rbp,%r13,8)
  7f5029:	call   83e150 <MVM_dir_mkdir@@Base+0x110>
  7f502e:	mov    %rax,%r14
  7f5031:	mov    $0x400,%edx
  7f5036:	mov    %ebp,%edi
  7f5038:	mov    %rax,%rsi
  7f503b:	call   9cd840 <uv_strerror_r@plt>
  7f5040:	mov    %r14,0xa0(%rsp)
  7f5048:	movq   $0x0,0xa8(%rsp)
  7f5054:	lea    -0x5a8004(%rip),%rdx        # 24d057 <MVM_running_threads_context@@Base+0x20d02f>
  7f505b:	xor    %eax,%eax
  7f505d:	lea    0xa0(%rsp),%rsi
  7f5065:	mov    %r15,%rdi
  7f5068:	mov    %r14,%rcx
  7f506b:	call   9cd720 <MVM_exception_throw_adhoc_free@plt>
  7f5070:	mov    0x30(%rsp),%rax
  7f5075:	movzwl (%r12),%ecx
  7f507a:	mov    (%rax,%rcx,8),%rsi
  7f507e:	mov    %r15,%rdi
  7f5081:	vzeroupper
  7f5084:	call   9d0760 <MVM_proc_seed@plt>
  7f5089:	lea    0x2(%r12),%rax
  7f508e:	add    $0x4,%r12
  7f5092:	movzwl (%rax),%eax
  7f5095:	mov    %r12,0x28(%rsp)
  7f509a:	mov    %eax,%r13d
  7f509d:	jmp    *0x0(%rbp,%r13,8)
  7f50a2:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f50b0:	mov    0x260(%r15),%rax
  7f50b7:	mov    0x268(%r15),%rcx
  7f50be:	rorx   $0x39,%rcx,%rdx
  7f50c4:	sub    %rdx,%rax
  7f50c7:	mov    0x270(%r15),%rdx
  7f50ce:	rorx   $0x33,%rdx,%rsi
  7f50d4:	xor    %rcx,%rsi
  7f50d7:	mov    %rsi,0x260(%r15)
  7f50de:	mov    0x278(%r15),%rcx
  7f50e5:	rorx   $0x1b,%rcx,%rdi
  7f50eb:	add    %rdx,%rdi
  7f50ee:	mov    %rdi,0x268(%r15)
  7f50f5:	add    %rax,%rcx
  7f50f8:	mov    %rcx,0x270(%r15)
  7f50ff:	add    %rax,%rsi
  7f5102:	mov    %rsi,0x278(%r15)
  7f5109:	mov    0x30(%rsp),%rax
  7f510e:	movzwl (%r12),%ecx
  7f5113:	mov    %rsi,(%rax,%rcx,8)
  7f5117:	mov    0x28(%rsp),%rax
  7f511c:	lea    0x2(%rax),%rcx
  7f5120:	add    $0x4,%rax
  7f5124:	mov    %rax,%r12
  7f5127:	movzwl (%rcx),%eax
  7f512a:	mov    %r12,0x28(%rsp)
  7f512f:	mov    %eax,%r13d
  7f5132:	jmp    *0x0(%rbp,%r13,8)
  7f5137:	nopw   0x0(%rax,%rax,1)
  7f5140:	mov    0x260(%r15),%rax
  7f5147:	mov    0x268(%r15),%rcx
  7f514e:	rorx   $0x39,%rcx,%rdx
  7f5154:	sub    %rdx,%rax
  7f5157:	mov    0x270(%r15),%rdx
  7f515e:	rorx   $0x33,%rdx,%rsi
  7f5164:	xor    %rcx,%rsi
  7f5167:	mov    %rsi,0x260(%r15)
  7f516e:	mov    0x278(%r15),%rcx
  7f5175:	rorx   $0x1b,%rcx,%rdi
  7f517b:	add    %rdx,%rdi
  7f517e:	mov    %rdi,0x268(%r15)
  7f5185:	add    %rax,%rcx
  7f5188:	mov    %rcx,0x270(%r15)
  7f518f:	add    %rax,%rsi
  7f5192:	mov    %rsi,%rax
  7f5195:	shr    $0xb,%rax
  7f5199:	vxorps %xmm15,%xmm15,%xmm15
  7f519e:	vcvtsi2sd %rax,%xmm15,%xmm0
  7f51a3:	mov    %rsi,0x278(%r15)
  7f51aa:	vmulsd -0x41ec32(%rip),%xmm0,%xmm0        # 3d6580 <MVM_running_threads_context@@Base+0x396558>
  7f51b2:	mov    0x30(%rsp),%rax
  7f51b7:	movzwl (%r12),%ecx
  7f51bc:	vmovsd %xmm0,(%rax,%rcx,8)
  7f51c1:	mov    0x28(%rsp),%rax
  7f51c6:	lea    0x2(%rax),%rcx
  7f51ca:	add    $0x4,%rax
  7f51ce:	mov    %rax,%r12
  7f51d1:	movzwl (%rcx),%eax
  7f51d4:	mov    %r12,0x28(%rsp)
  7f51d9:	mov    %eax,%r13d
  7f51dc:	jmp    *0x0(%rbp,%r13,8)
  7f51e1:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f51f0:	mov    0x30(%rsp),%rax
  7f51f5:	movzwl (%r12),%ecx
  7f51fa:	vmovsd (%rax,%rcx,8),%xmm0
  7f51ff:	vmovsd %xmm0,0x388(%rsp)
  7f5208:	xor    %eax,%eax
  7f520a:	mov    $0x2,%ecx
  7f520f:	lock cmpxchg %rcx,0x40(%r15)
  7f5215:	je     7f525a <MVM_interp_run@@Base+0xb3fa>
  7f5217:	nopw   0x0(%rax,%rax,1)
  7f5220:	mov    $0xe,%ecx
  7f5225:	mov    $0x5,%eax
  7f522a:	lock cmpxchg %rcx,0x40(%r15)
  7f5230:	je     7f525a <MVM_interp_run@@Base+0xb3fa>
  7f5232:	mov    0x40(%r15),%rax
  7f5236:	cmp    $0x1,%rax
  7f523a:	jne    7f6808 <MVM_interp_run@@Base+0xc9a8>
  7f5240:	mov    %r15,%rdi
  7f5243:	vzeroupper
  7f5246:	call   7ab6b0 <MVMP6str_get_str@@Base+0xf00>
  7f524b:	xor    %eax,%eax
  7f524d:	mov    $0x2,%ecx
  7f5252:	lock cmpxchg %rcx,0x40(%r15)
  7f5258:	jne    7f5220 <MVM_interp_run@@Base+0xb3c0>
  7f525a:	vmovsd 0x388(%rsp),%xmm0
  7f5263:	vzeroupper
  7f5266:	call   9cce00 <MVM_platform_sleep@plt>
  7f526b:	mov    %r15,%rdi
  7f526e:	call   7b11c0 <MVM_ptr_hash_fetch_and_delete@@Base+0x3030>
  7f5273:	mov    0x28(%rsp),%rax
  7f5278:	lea    0x2(%rax),%rcx
  7f527c:	add    $0x4,%rax
  7f5280:	mov    %rax,%r12
  7f5283:	movzwl (%rcx),%eax
  7f5286:	mov    %r12,0x28(%rsp)
  7f528b:	mov    %eax,%r13d
  7f528e:	jmp    *0x0(%rbp,%r13,8)
  7f5293:	mov    0x30(%rsp),%rax
  7f5298:	movzwl 0x2(%r12),%ecx
  7f529e:	mov    (%rax,%rcx,8),%rsi
  7f52a2:	movzwl 0x4(%r12),%ecx
  7f52a8:	mov    (%rax,%rcx,8),%rdx
  7f52ac:	mov    %r15,%rdi
  7f52af:	vzeroupper
  7f52b2:	call   9d0770 <MVM_thread_new@plt>
  7f52b7:	jmp    7f54b4 <MVM_interp_run@@Base+0xb654>
  7f52bc:	nopl   0x0(%rax)
  7f52c0:	mov    0x30(%rsp),%rax
  7f52c5:	movzwl (%r12),%ecx
  7f52ca:	mov    (%rax,%rcx,8),%rsi
  7f52ce:	mov    %r15,%rdi
  7f52d1:	vzeroupper
  7f52d4:	call   9d0780 <MVM_thread_join@plt>
  7f52d9:	mov    0x28(%rsp),%rax
  7f52de:	lea    0x2(%rax),%rcx
  7f52e2:	add    $0x4,%rax
  7f52e6:	mov    %rax,%r12
  7f52e9:	movzwl (%rcx),%eax
  7f52ec:	mov    %r12,0x28(%rsp)
  7f52f1:	mov    %eax,%r13d
  7f52f4:	jmp    *0x0(%rbp,%r13,8)
  7f52f9:	mov    0x30(%rsp),%rax
  7f52fe:	movzwl (%r12),%ecx
  7f5303:	mov    (%rax,%rcx,8),%rbx
  7f5307:	mov    0x10(%r15),%rdi
  7f530b:	cmpl   $0x0,0x248(%rdi)
  7f5312:	jne    7f5328 <MVM_interp_run@@Base+0xb4c8>
  7f5314:	mov    0x40(%rsp),%rdi
  7f5319:	vzeroupper
  7f531c:	call   9d07a0 <MVM_io_flush_standard_handles@plt>
  7f5321:	mov    %ebx,%edi
  7f5323:	call   9cff60 <exit@plt>
  7f5328:	vzeroupper
  7f532b:	call   9d0790 <MVM_vm_destroy_instance@plt>
  7f5330:	mov    %ebx,%edi
  7f5332:	call   9cff60 <exit@plt>
  7f5337:	mov    %r15,%rdi
  7f533a:	vzeroupper
  7f533d:	call   9d07c0 <MVM_proc_clargs@plt>
  7f5342:	jmp    7f5c49 <MVM_interp_run@@Base+0xbde9>
  7f5347:	mov    %r15,%rdi
  7f534a:	vzeroupper
  7f534d:	call   9d07d0 <MVM_proc_getenvhash@plt>
  7f5352:	jmp    7f5c49 <MVM_interp_run@@Base+0xbde9>
  7f5357:	nopw   0x0(%rax,%rax,1)
  7f5360:	mov    0x30(%rsp),%rax
  7f5365:	movzwl (%r12),%ecx
  7f536a:	mov    (%rax,%rcx,8),%rsi
  7f536e:	movzwl 0x2(%r12),%ecx
  7f5374:	mov    (%rax,%rcx,8),%rdx
  7f5378:	mov    %r15,%rdi
  7f537b:	vzeroupper
  7f537e:	call   9d07e0 <MVM_dll_load@plt>
  7f5383:	mov    0x28(%rsp),%rax
  7f5388:	lea    0x4(%rax),%rcx
  7f538c:	add    $0x6,%rax
  7f5390:	mov    %rax,%r12
  7f5393:	movzwl (%rcx),%eax
  7f5396:	mov    %r12,0x28(%rsp)
  7f539b:	mov    %eax,%r13d
  7f539e:	jmp    *0x0(%rbp,%r13,8)
  7f53a3:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f53b0:	mov    0x30(%rsp),%rax
  7f53b5:	movzwl (%r12),%ecx
  7f53ba:	mov    (%rax,%rcx,8),%rsi
  7f53be:	mov    %r15,%rdi
  7f53c1:	vzeroupper
  7f53c4:	call   9d07f0 <MVM_dll_free@plt>
  7f53c9:	mov    0x28(%rsp),%rax
  7f53ce:	lea    0x2(%rax),%rcx
  7f53d2:	add    $0x4,%rax
  7f53d6:	mov    %rax,%r12
  7f53d9:	movzwl (%rcx),%eax
  7f53dc:	mov    %r12,0x28(%rsp)
  7f53e1:	mov    %eax,%r13d
  7f53e4:	jmp    *0x0(%rbp,%r13,8)
  7f53e9:	mov    0x30(%rsp),%rax
  7f53ee:	movzwl 0x2(%r12),%ecx
  7f53f4:	mov    (%rax,%rcx,8),%rsi
  7f53f8:	movzwl 0x4(%r12),%ecx
  7f53fe:	mov    (%rax,%rcx,8),%rdx
  7f5402:	mov    %r15,%rdi
  7f5405:	vzeroupper
  7f5408:	call   9d0800 <MVM_dll_find_symbol@plt>
  7f540d:	test   %rax,%rax
  7f5410:	je     7f5423 <MVM_interp_run@@Base+0xb5c3>
  7f5412:	mov    0x10(%r15),%rcx
  7f5416:	cmp    0x708(%rcx),%rax
  7f541d:	jne    7f54b4 <MVM_interp_run@@Base+0xb654>
  7f5423:	mov    0x30(%rsp),%rax
  7f5428:	mov    0x28(%rsp),%rcx
  7f542d:	movzwl 0x2(%rcx),%ecx
  7f5431:	mov    (%rax,%rcx,8),%rsi
  7f5435:	mov    %r15,%rdi
  7f5438:	call   9cd710 <MVM_string_utf8_encode_C_string@plt>
  7f543d:	mov    %rax,%r14
  7f5440:	mov    0x30(%rsp),%rax
  7f5445:	mov    0x28(%rsp),%rcx
  7f544a:	movzwl 0x4(%rcx),%ecx
  7f544e:	mov    (%rax,%rcx,8),%rsi
  7f5452:	mov    %r15,%rdi
  7f5455:	call   9cd710 <MVM_string_utf8_encode_C_string@plt>
  7f545a:	mov    %r14,0x5c0(%rsp)
  7f5462:	mov    %rax,0x5c8(%rsp)
  7f546a:	movq   $0x0,0x5d0(%rsp)
  7f5476:	lea    -0x4270a1(%rip),%rdx        # 3ce3dc <MVM_running_threads_context@@Base+0x38e3b4>
  7f547d:	xor    %ecx,%ecx
  7f547f:	mov    %ecx,%r8d
  7f5482:	lea    0x5c0(%rsp),%rsi
  7f548a:	jmp    7f30eb <MVM_interp_run@@Base+0x928b>
  7f548f:	mov    0x30(%rsp),%rax
  7f5494:	movzwl 0x4(%r12),%ecx
  7f549a:	mov    (%rax,%rcx,8),%rsi
  7f549e:	movzwl 0x2(%r12),%ecx
  7f54a4:	vmovsd (%rax,%rcx,8),%xmm0
  7f54a9:	mov    %r15,%rdi
  7f54ac:	vzeroupper
  7f54af:	call   9d05c0 <MVM_bigint_from_num@plt>
  7f54b4:	mov    0x30(%rsp),%rcx
  7f54b9:	mov    0x28(%rsp),%rdx
  7f54be:	movzwl (%rdx),%edx
  7f54c1:	mov    %rax,(%rcx,%rdx,8)
  7f54c5:	mov    0x28(%rsp),%rax
  7f54ca:	lea    0x6(%rax),%rcx
  7f54ce:	add    $0x8,%rax
  7f54d2:	mov    %rax,%r12
  7f54d5:	movzwl (%rcx),%eax
  7f54d8:	mov    %r12,0x28(%rsp)
  7f54dd:	mov    %eax,%r13d
  7f54e0:	jmp    *0x0(%rbp,%r13,8)
  7f54e5:	data16 cs nopw 0x0(%rax,%rax,1)
  7f54f0:	mov    0x30(%rsp),%rax
  7f54f5:	movzwl (%r12),%ecx
  7f54fa:	mov    (%rax,%rcx,8),%rax
  7f54fe:	mov    0x10(%rax),%rcx
  7f5502:	mov    0x10(%rcx),%rcx
  7f5506:	cmpl   $0x18,0x1c8(%rcx)
  7f550d:	jne    7f5544 <MVM_interp_run@@Base+0xb6e4>
  7f550f:	mov    0x20(%rax),%rcx
  7f5513:	test   %rcx,%rcx
  7f5516:	je     7f552b <MVM_interp_run@@Base+0xb6cb>
  7f5518:	lock decq 0x10(%rcx)
  7f551d:	vxorps %xmm0,%xmm0,%xmm0
  7f5521:	vmovups %xmm0,0x18(%rax)
  7f5526:	mov    0x28(%rsp),%r12
  7f552b:	lea    0x2(%r12),%rax
  7f5530:	add    $0x4,%r12
  7f5534:	movzwl (%rax),%eax
  7f5537:	mov    %r12,0x28(%rsp)
  7f553c:	mov    %eax,%r13d
  7f553f:	jmp    *0x0(%rbp,%r13,8)
  7f5544:	lea    -0x5a0757(%rip),%rsi        # 254df4 <MVM_running_threads_context@@Base+0x214dcc>
  7f554b:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f5550:	mov    0x30(%rsp),%rax
  7f5555:	movzwl (%r12),%ecx
  7f555a:	mov    (%rax,%rcx,8),%rsi
  7f555e:	movzwl 0x2(%r12),%ecx
  7f5564:	mov    (%rax,%rcx,8),%rdx
  7f5568:	mov    %r15,%rdi
  7f556b:	vzeroupper
  7f556e:	call   9d0810 <MVM_ext_load@plt>
  7f5573:	mov    0x28(%rsp),%rax
  7f5578:	lea    0x4(%rax),%rcx
  7f557c:	add    $0x6,%rax
  7f5580:	mov    %rax,%r12
  7f5583:	movzwl (%rcx),%eax
  7f5586:	mov    %r12,0x28(%rsp)
  7f558b:	mov    %eax,%r13d
  7f558e:	jmp    *0x0(%rbp,%r13,8)
  7f5593:	mov    %r15,%rdi
  7f5596:	vzeroupper
  7f5599:	call   9d0820 <MVM_backend_config@plt>
  7f559e:	jmp    7f5c49 <MVM_interp_run@@Base+0xbde9>
  7f55a3:	mov    0x30(%rsp),%rax
  7f55a8:	movzwl 0x2(%r12),%ecx
  7f55ae:	mov    (%rax,%rcx,8),%rax
  7f55b2:	mov    %rax,0x2e0(%rsp)
  7f55ba:	mov    0x60(%r15),%ecx
  7f55be:	cmp    $0xf,%rcx
  7f55c2:	ja     7f563c <MVM_interp_run@@Base+0xb7dc>
  7f55c4:	mov    0x70(%r15),%rsi
  7f55c8:	lea    0x2e0(%rsp),%rdi
  7f55d0:	mov    %rdi,(%rsi,%rcx,8)
  7f55d4:	inc    %ecx
  7f55d6:	mov    %ecx,0x60(%r15)
  7f55da:	mov    %rax,%rsi
  7f55dd:	mov    0x1a8(%r15),%rax
  7f55e4:	mov    0x20(%rax),%rdx
  7f55e8:	mov    %r15,%rdi
  7f55eb:	vzeroupper
  7f55ee:	call   9d0fb0 <MVM_frame_find_lexical_by_name_rel@plt>
  7f55f3:	decl   0x60(%r15)
  7f55f7:	test   %rax,%rax
  7f55fa:	jne    7f5659 <MVM_interp_run@@Base+0xb7f9>
  7f55fc:	mov    0x2e0(%rsp),%rsi
  7f5604:	mov    %r15,%rdi
  7f5607:	call   9cd710 <MVM_string_utf8_encode_C_string@plt>
  7f560c:	mov    %rax,%rcx
  7f560f:	mov    %rax,0xa0(%rsp)
  7f5617:	movq   $0x0,0xa8(%rsp)
  7f5623:	lea    -0x424a21(%rip),%rdx        # 3d0c09 <MVM_running_threads_context@@Base+0x390be1>
  7f562a:	xor    %eax,%eax
  7f562c:	lea    0xa0(%rsp),%rsi
  7f5634:	mov    %r15,%rdi
  7f5637:	call   9cd720 <MVM_exception_throw_adhoc_free@plt>
  7f563c:	lea    0x2e0(%rsp),%rsi
  7f5644:	mov    %r15,%rdi
  7f5647:	vzeroupper
  7f564a:	call   7ab120 <MVMP6str_get_str@@Base+0x970>
  7f564f:	mov    0x2e0(%rsp),%rsi
  7f5657:	jmp    7f55dd <MVM_interp_run@@Base+0xb77d>
  7f5659:	mov    (%rax),%rax
  7f565c:	jmp    7f708f <MVM_interp_run@@Base+0xd22f>
  7f5661:	mov    0x30(%rsp),%rax
  7f5666:	movzwl 0x2(%r12),%ecx
  7f566c:	mov    (%rax,%rcx,8),%rsi
  7f5670:	mov    0x10(%rsi),%rcx
  7f5674:	mov    0x10(%rcx),%rdx
  7f5678:	cmpl   $0x10,0x1c8(%rdx)
  7f567f:	jne    7f56a1 <MVM_interp_run@@Base+0xb841>
  7f5681:	testb  $0x1,0xc(%rsi)
  7f5685:	jne    7f56a1 <MVM_interp_run@@Base+0xb841>
  7f5687:	movzwl 0x4(%r12),%ecx
  7f568d:	mov    (%rax,%rcx,8),%rdx
  7f5691:	mov    %r15,%rdi
  7f5694:	vzeroupper
  7f5697:	call   9d0830 <MVM_context_lexical_lookup@plt>
  7f569c:	jmp    7f54b4 <MVM_interp_run@@Base+0xb654>
  7f56a1:	mov    0x1c0(%rdx),%rdx
  7f56a8:	mov    0x98(%rcx),%rax
  7f56af:	test   %rax,%rax
  7f56b2:	lea    -0x41fecb(%rip),%rcx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7f56b9:	cmovne %rax,%rcx
  7f56bd:	lea    -0x427c06(%rip),%rsi        # 3cdabe <MVM_running_threads_context@@Base+0x38da96>
  7f56c4:	jmp    7ea3ac <MVM_interp_run@@Base+0x54c>
  7f56c9:	mov    0x30(%rsp),%rax
  7f56ce:	movzwl 0x2(%r12),%ecx
  7f56d4:	mov    (%rax,%rcx,8),%rsi
  7f56d8:	mov    0x10(%rsi),%rcx
  7f56dc:	mov    0x10(%rcx),%rdx
  7f56e0:	cmpl   $0x10,0x1c8(%rdx)
  7f56e7:	jne    7f5709 <MVM_interp_run@@Base+0xb8a9>
  7f56e9:	testb  $0x1,0xc(%rsi)
  7f56ed:	jne    7f5709 <MVM_interp_run@@Base+0xb8a9>
  7f56ef:	movzwl 0x4(%r12),%ecx
  7f56f5:	mov    (%rax,%rcx,8),%rdx
  7f56f9:	mov    %r15,%rdi
  7f56fc:	vzeroupper
  7f56ff:	call   9d0840 <MVM_context_dynamic_lookup@plt>
  7f5704:	jmp    7f54b4 <MVM_interp_run@@Base+0xb654>
  7f5709:	mov    0x1c0(%rdx),%rdx
  7f5710:	mov    0x98(%rcx),%rax
  7f5717:	test   %rax,%rax
  7f571a:	lea    -0x41ff33(%rip),%rcx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7f5721:	cmovne %rax,%rcx
  7f5725:	lea    -0x427cb8(%rip),%rsi        # 3cda74 <MVM_running_threads_context@@Base+0x38da4c>
  7f572c:	xor    %eax,%eax
  7f572e:	mov    %r15,%rdi
  7f5731:	vzeroupper
  7f5734:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7f5739:	mov    0x30(%rsp),%rax
  7f573e:	movzwl 0x2(%r12),%ecx
  7f5744:	mov    (%rax,%rcx,8),%rsi
  7f5748:	mov    0x10(%rsi),%rcx
  7f574c:	mov    0x10(%rcx),%rdx
  7f5750:	cmpl   $0x10,0x1c8(%rdx)
  7f5757:	jne    7f5779 <MVM_interp_run@@Base+0xb919>
  7f5759:	testb  $0x1,0xc(%rsi)
  7f575d:	jne    7f5779 <MVM_interp_run@@Base+0xb919>
  7f575f:	movzwl 0x4(%r12),%ecx
  7f5765:	mov    (%rax,%rcx,8),%rdx
  7f5769:	mov    %r15,%rdi
  7f576c:	vzeroupper
  7f576f:	call   9d0850 <MVM_context_caller_lookup@plt>
  7f5774:	jmp    7f54b4 <MVM_interp_run@@Base+0xb654>
  7f5779:	mov    0x1c0(%rdx),%rdx
  7f5780:	mov    0x98(%rcx),%rax
  7f5787:	test   %rax,%rax
  7f578a:	lea    -0x41ffa3(%rip),%rcx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7f5791:	cmovne %rax,%rcx
  7f5795:	lea    -0x427d75(%rip),%rsi        # 3cda27 <MVM_running_threads_context@@Base+0x38d9ff>
  7f579c:	xor    %eax,%eax
  7f579e:	mov    %r15,%rdi
  7f57a1:	vzeroupper
  7f57a4:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7f57a9:	mov    0x30(%rsp),%rax
  7f57ae:	movzwl 0x2(%r12),%ecx
  7f57b4:	mov    (%rax,%rcx,8),%rdx
  7f57b8:	mov    0x1a8(%r15),%rax
  7f57bf:	mov    0x28(%rax),%rax
  7f57c3:	mov    %rax,0xa0(%rsp)
  7f57cb:	movq   $0x0,0xb8(%rsp)
  7f57d7:	movw   $0x0,0xc2(%rsp)
  7f57e1:	movb   $0x0,0xc4(%rsp)
  7f57e9:	movl   $0xfffffffe,0xb4(%rsp)
  7f57f4:	mov    0x60(%r15),%eax
  7f57f8:	cmp    $0xf,%rax
  7f57fc:	ja     7f586d <MVM_interp_run@@Base+0xba0d>
  7f57fe:	mov    0x70(%r15),%rsi
  7f5802:	lea    0xa0(%rsp),%rdi
  7f580a:	mov    %rdi,(%rsi,%rax,8)
  7f580e:	inc    %eax
  7f5810:	mov    %eax,0x60(%r15)
  7f5814:	cmp    $0xf,%eax
  7f5817:	ja     7f588f <MVM_interp_run@@Base+0xba2f>
  7f5819:	mov    0x70(%r15),%rcx
  7f581d:	mov    %eax,%esi
  7f581f:	lea    0xb8(%rsp),%rdi
  7f5827:	mov    %rdi,(%rcx,%rsi,8)
  7f582b:	inc    %eax
  7f582d:	mov    %eax,0x60(%r15)
  7f5831:	movw   $0x101,0xc0(%rsp)
  7f583b:	lea    0xa0(%rsp),%rsi
  7f5843:	mov    %r15,%rdi
  7f5846:	mov    $0x8,%ecx
  7f584b:	vzeroupper
  7f584e:	call   9d0fa0 <MVM_frame_lexical_lookup_using_frame_walker@plt>
  7f5853:	test   %rax,%rax
  7f5856:	jne    7f5659 <MVM_interp_run@@Base+0xb7f9>
  7f585c:	mov    $0x708,%eax
  7f5861:	add    0x10(%r15),%rax
  7f5865:	mov    (%rax),%rax
  7f5868:	jmp    7f708f <MVM_interp_run@@Base+0xd22f>
  7f586d:	lea    0xa0(%rsp),%rsi
  7f5875:	mov    %r15,%rdi
  7f5878:	mov    %rdx,%rbx
  7f587b:	vzeroupper
  7f587e:	call   7ab120 <MVMP6str_get_str@@Base+0x970>
  7f5883:	mov    %rbx,%rdx
  7f5886:	mov    0x60(%r15),%eax
  7f588a:	cmp    $0xf,%eax
  7f588d:	jbe    7f5819 <MVM_interp_run@@Base+0xb9b9>
  7f588f:	mov    %r15,%rdi
  7f5892:	lea    0xb8(%rsp),%rsi
  7f589a:	mov    %rdx,%rbx
  7f589d:	vzeroupper
  7f58a0:	call   7ab120 <MVMP6str_get_str@@Base+0x970>
  7f58a5:	mov    %rbx,%rdx
  7f58a8:	jmp    7f5831 <MVM_interp_run@@Base+0xb9d1>
  7f58aa:	mov    0x30(%rsp),%rax
  7f58af:	movzwl 0x2(%r12),%ecx
  7f58b5:	mov    (%rax,%rcx,8),%rsi
  7f58b9:	movzwl 0x4(%r12),%ecx
  7f58bf:	mov    (%rax,%rcx,8),%rdx
  7f58c3:	mov    %r15,%rdi
  7f58c6:	vzeroupper
  7f58c9:	call   9d0860 <MVM_string_bitand@plt>
  7f58ce:	jmp    7f54b4 <MVM_interp_run@@Base+0xb654>
  7f58d3:	mov    0x30(%rsp),%rax
  7f58d8:	movzwl 0x2(%r12),%ecx
  7f58de:	mov    (%rax,%rcx,8),%rsi
  7f58e2:	movzwl 0x4(%r12),%ecx
  7f58e8:	mov    (%rax,%rcx,8),%rdx
  7f58ec:	mov    %r15,%rdi
  7f58ef:	vzeroupper
  7f58f2:	call   9d0870 <MVM_string_bitor@plt>
  7f58f7:	jmp    7f54b4 <MVM_interp_run@@Base+0xb654>
  7f58fc:	mov    0x30(%rsp),%rax
  7f5901:	movzwl 0x2(%r12),%ecx
  7f5907:	mov    (%rax,%rcx,8),%rsi
  7f590b:	movzwl 0x4(%r12),%ecx
  7f5911:	mov    (%rax,%rcx,8),%rdx
  7f5915:	mov    %r15,%rdi
  7f5918:	vzeroupper
  7f591b:	call   9d0880 <MVM_string_bitxor@plt>
  7f5920:	jmp    7f54b4 <MVM_interp_run@@Base+0xb654>
  7f5925:	mov    0x30(%rsp),%rax
  7f592a:	movzwl 0x2(%r12),%ecx
  7f5930:	mov    $0x3f,%dl
  7f5932:	bzhi   %rdx,(%rax,%rcx,8),%rcx
  7f5938:	movabs $0x7fefffffffffffff,%rdx
  7f5942:	xor    %esi,%esi
  7f5944:	cmp    %rdx,%rcx
  7f5947:	setg   %cl
  7f594a:	mov    %cl,%sil
  7f594d:	mov    %esi,%ecx
  7f594f:	movzwl (%r12),%edx
  7f5954:	mov    %rcx,(%rax,%rdx,8)
  7f5958:	mov    0x28(%rsp),%rax
  7f595d:	lea    0x4(%rax),%rcx
  7f5961:	add    $0x6,%rax
  7f5965:	mov    %rax,%r12
  7f5968:	movzwl (%rcx),%eax
  7f596b:	mov    %r12,0x28(%rsp)
  7f5970:	mov    %eax,%r13d
  7f5973:	jmp    *0x0(%rbp,%r13,8)
  7f5978:	nopl   0x0(%rax,%rax,1)
  7f5980:	mov    0x30(%rsp),%rax
  7f5985:	movzwl (%r12),%ecx
  7f598a:	movabs $0x7ff0000000000000,%rdx
  7f5994:	mov    %rdx,(%rax,%rcx,8)
  7f5998:	mov    0x28(%rsp),%rax
  7f599d:	lea    0x2(%rax),%rcx
  7f59a1:	add    $0x4,%rax
  7f59a5:	mov    %rax,%r12
  7f59a8:	movzwl (%rcx),%eax
  7f59ab:	mov    %r12,0x28(%rsp)
  7f59b0:	mov    %eax,%r13d
  7f59b3:	jmp    *0x0(%rbp,%r13,8)
  7f59b8:	nopl   0x0(%rax,%rax,1)
  7f59c0:	mov    0x30(%rsp),%rax
  7f59c5:	movzwl (%r12),%ecx
  7f59ca:	movabs $0xfff0000000000000,%rdx
  7f59d4:	mov    %rdx,(%rax,%rcx,8)
  7f59d8:	mov    0x28(%rsp),%rax
  7f59dd:	lea    0x2(%rax),%rcx
  7f59e1:	add    $0x4,%rax
  7f59e5:	mov    %rax,%r12
  7f59e8:	movzwl (%rcx),%eax
  7f59eb:	mov    %r12,0x28(%rsp)
  7f59f0:	mov    %eax,%r13d
  7f59f3:	jmp    *0x0(%rbp,%r13,8)
  7f59f8:	nopl   0x0(%rax,%rax,1)
  7f5a00:	mov    0x30(%rsp),%rax
  7f5a05:	movzwl (%r12),%ecx
  7f5a0a:	movabs $0x7ff8000000000000,%rdx
  7f5a14:	mov    %rdx,(%rax,%rcx,8)
  7f5a18:	mov    0x28(%rsp),%rax
  7f5a1d:	lea    0x2(%rax),%rcx
  7f5a21:	add    $0x4,%rax
  7f5a25:	mov    %rax,%r12
  7f5a28:	movzwl (%rcx),%eax
  7f5a2b:	mov    %r12,0x28(%rsp)
  7f5a30:	mov    %eax,%r13d
  7f5a33:	jmp    *0x0(%rbp,%r13,8)
  7f5a38:	vzeroupper
  7f5a3b:	call   9cd250 <getpid@plt>
  7f5a40:	cltq
  7f5a42:	jmp    7f5c49 <MVM_interp_run@@Base+0xbde9>
  7f5a47:	mov    0x30(%rsp),%rax
  7f5a4c:	movzwl 0x2(%r12),%ecx
  7f5a52:	mov    (%rax,%rcx,8),%rsi
  7f5a56:	mov    %r15,%rdi
  7f5a59:	xor    %edx,%edx
  7f5a5b:	vzeroupper
  7f5a5e:	call   9d0890 <MVM_file_isreadable@plt>
  7f5a63:	jmp    7f708f <MVM_interp_run@@Base+0xd22f>
  7f5a68:	mov    0x30(%rsp),%rax
  7f5a6d:	movzwl 0x2(%r12),%ecx
  7f5a73:	mov    (%rax,%rcx,8),%rsi
  7f5a77:	mov    %r15,%rdi
  7f5a7a:	xor    %edx,%edx
  7f5a7c:	vzeroupper
  7f5a7f:	call   9d08a0 <MVM_file_iswritable@plt>
  7f5a84:	jmp    7f708f <MVM_interp_run@@Base+0xd22f>
  7f5a89:	mov    0x30(%rsp),%rax
  7f5a8e:	movzwl 0x2(%r12),%ecx
  7f5a94:	mov    (%rax,%rcx,8),%rsi
  7f5a98:	mov    %r15,%rdi
  7f5a9b:	xor    %edx,%edx
  7f5a9d:	vzeroupper
  7f5aa0:	call   9d08b0 <MVM_file_isexecutable@plt>
  7f5aa5:	jmp    7f708f <MVM_interp_run@@Base+0xd22f>
  7f5aaa:	mov    0x30(%rsp),%rax
  7f5aaf:	movzwl 0x2(%r12),%ecx
  7f5ab5:	mov    (%rax,%rcx,8),%rsi
  7f5ab9:	mov    %r15,%rdi
  7f5abc:	vzeroupper
  7f5abf:	call   9d08c0 <MVM_capture_get_nameds@plt>
  7f5ac4:	jmp    7f708f <MVM_interp_run@@Base+0xd22f>
  7f5ac9:	nopl   0x0(%rax)
  7f5ad0:	mov    0x30(%rsp),%rax
  7f5ad5:	movzwl (%r12),%ecx
  7f5ada:	mov    (%rax,%rcx,8),%rsi
  7f5ade:	movzwl 0x2(%r12),%ecx
  7f5ae4:	mov    (%rax,%rcx,8),%rdx
  7f5ae8:	movzwl 0x4(%r12),%ecx
  7f5aee:	mov    (%rax,%rcx,8),%rcx
  7f5af2:	mov    %r15,%rdi
  7f5af5:	vzeroupper
  7f5af8:	call   9d08d0 <MVM_io_read_bytes@plt>
  7f5afd:	mov    0x28(%rsp),%rax
  7f5b02:	lea    0x6(%rax),%rcx
  7f5b06:	add    $0x8,%rax
  7f5b0a:	mov    %rax,%r12
  7f5b0d:	movzwl (%rcx),%eax
  7f5b10:	mov    %r12,0x28(%rsp)
  7f5b15:	mov    %eax,%r13d
  7f5b18:	jmp    *0x0(%rbp,%r13,8)
  7f5b1d:	nopl   (%rax)
  7f5b20:	mov    0x30(%rsp),%rax
  7f5b25:	movzwl (%r12),%ecx
  7f5b2a:	mov    (%rax,%rcx,8),%rsi
  7f5b2e:	movzwl 0x2(%r12),%ecx
  7f5b34:	mov    (%rax,%rcx,8),%rdx
  7f5b38:	mov    %r15,%rdi
  7f5b3b:	vzeroupper
  7f5b3e:	call   9d08e0 <MVM_io_write_bytes@plt>
  7f5b43:	mov    0x28(%rsp),%rax
  7f5b48:	lea    0x4(%rax),%rcx
  7f5b4c:	add    $0x6,%rax
  7f5b50:	mov    %rax,%r12
  7f5b53:	movzwl (%rcx),%eax
  7f5b56:	mov    %r12,0x28(%rsp)
  7f5b5b:	mov    %eax,%r13d
  7f5b5e:	jmp    *0x0(%rbp,%r13,8)
  7f5b63:	mov    0x30(%rsp),%rax
  7f5b68:	movzwl 0x2(%r12),%ecx
  7f5b6e:	mov    (%rax,%rcx,8),%rsi
  7f5b72:	movzwl 0x4(%r12),%ecx
  7f5b78:	mov    (%rax,%rcx,8),%rdx
  7f5b7c:	movzwl 0x6(%r12),%ecx
  7f5b82:	mov    (%rax,%rcx,8),%rcx
  7f5b86:	movzwl 0x8(%r12),%edi
  7f5b8c:	mov    (%rax,%rdi,8),%r8
  7f5b90:	mov    %r15,%rdi
  7f5b93:	vzeroupper
  7f5b96:	call   9d08f0 <MVM_string_replace@plt>
  7f5b9b:	jmp    7f73a5 <MVM_interp_run@@Base+0xd545>
  7f5ba0:	mov    0x10(%r15),%rax
  7f5ba4:	mov    0x6b0(%rax),%rax
  7f5bab:	mov    0x10(%rax),%rsi
  7f5baf:	mov    0x10(%rsi),%rax
  7f5bb3:	mov    %r15,%rdi
  7f5bb6:	vzeroupper
  7f5bb9:	call   *0x8(%rax)
  7f5bbc:	mov    %rax,0xa0(%rsp)
  7f5bc4:	mov    0x10(%rax),%rcx
  7f5bc8:	mov    0x10(%rcx),%rdx
  7f5bcc:	mov    0x10(%rdx),%rdx
  7f5bd0:	test   %rdx,%rdx
  7f5bd3:	je     7f5c49 <MVM_interp_run@@Base+0xbde9>
  7f5bd5:	mov    0x60(%r15),%esi
  7f5bd9:	cmp    $0xf,%rsi
  7f5bdd:	ja     7f5c18 <MVM_interp_run@@Base+0xbdb8>
  7f5bdf:	mov    0x70(%r15),%r8
  7f5be3:	lea    0xa0(%rsp),%r9
  7f5beb:	mov    %r9,(%r8,%rsi,8)
  7f5bef:	inc    %esi
  7f5bf1:	mov    %esi,0x60(%r15)
  7f5bf5:	mov    %rdx,%rdi
  7f5bf8:	mov    %rcx,%rsi
  7f5bfb:	mov    %rax,%rdx
  7f5bfe:	mov    %rdi,%rax
  7f5c01:	lea    0x18(%rdx),%rcx
  7f5c05:	mov    %r15,%rdi
  7f5c08:	call   *%rax
  7f5c0a:	decl   0x60(%r15)
  7f5c0e:	mov    0xa0(%rsp),%rax
  7f5c16:	jmp    7f5c49 <MVM_interp_run@@Base+0xbde9>
  7f5c18:	lea    0xa0(%rsp),%rsi
  7f5c20:	mov    %r15,%rdi
  7f5c23:	call   7ab120 <MVMP6str_get_str@@Base+0x970>
  7f5c28:	mov    0xa0(%rsp),%rdx
  7f5c30:	mov    0x10(%rdx),%rsi
  7f5c34:	mov    0x10(%rsi),%rax
  7f5c38:	mov    0x10(%rax),%rdi
  7f5c3c:	jmp    7f5bfe <MVM_interp_run@@Base+0xbd9e>
  7f5c3e:	mov    %r15,%rdi
  7f5c41:	vzeroupper
  7f5c44:	call   9d07b0 <MVM_dir_cwd@plt>
  7f5c49:	mov    0x30(%rsp),%rcx
  7f5c4e:	mov    0x28(%rsp),%rdx
  7f5c53:	movzwl (%rdx),%edx
  7f5c56:	mov    %rax,(%rcx,%rdx,8)
  7f5c5a:	mov    0x28(%rsp),%rax
  7f5c5f:	lea    0x2(%rax),%rcx
  7f5c63:	add    $0x4,%rax
  7f5c67:	mov    %rax,%r12
  7f5c6a:	movzwl (%rcx),%eax
  7f5c6d:	mov    %r12,0x28(%rsp)
  7f5c72:	mov    %eax,%r13d
  7f5c75:	jmp    *0x0(%rbp,%r13,8)
  7f5c7a:	nopw   0x0(%rax,%rax,1)
  7f5c80:	mov    0x30(%rsp),%rax
  7f5c85:	movzwl (%r12),%ecx
  7f5c8a:	mov    (%rax,%rcx,8),%rsi
  7f5c8e:	movzwl 0x2(%r12),%ecx
  7f5c94:	mov    (%rax,%rcx,8),%rdx
  7f5c98:	movzwl 0x4(%r12),%ecx
  7f5c9e:	mov    (%rax,%rcx,8),%rcx
  7f5ca2:	mov    %r15,%rdi
  7f5ca5:	vzeroupper
  7f5ca8:	call   9d0900 <MVM_io_eventloop_permit@plt>
  7f5cad:	mov    0x28(%rsp),%rax
  7f5cb2:	lea    0x6(%rax),%rcx
  7f5cb6:	add    $0x8,%rax
  7f5cba:	mov    %rax,%r12
  7f5cbd:	movzwl (%rcx),%eax
  7f5cc0:	mov    %r12,0x28(%rsp)
  7f5cc5:	mov    %eax,%r13d
  7f5cc8:	jmp    *0x0(%rbp,%r13,8)
  7f5ccd:	mov    0x30(%rsp),%rax
  7f5cd2:	movzwl 0x2(%r12),%ecx
  7f5cd8:	mov    (%rax,%rcx,8),%rsi
  7f5cdc:	mov    %r15,%rdi
  7f5cdf:	vzeroupper
  7f5ce2:	call   9cfe40 <MVM_exception_backtrace@plt>
  7f5ce7:	jmp    7f708f <MVM_interp_run@@Base+0xd22f>
  7f5cec:	nopl   0x0(%rax)
  7f5cf0:	mov    0x30(%rsp),%rax
  7f5cf5:	movzwl (%r12),%ecx
  7f5cfa:	mov    (%rax,%rcx,8),%rsi
  7f5cfe:	movzwl 0x2(%r12),%ecx
  7f5d04:	mov    (%rax,%rcx,8),%rdx
  7f5d08:	mov    %r15,%rdi
  7f5d0b:	vzeroupper
  7f5d0e:	call   9d0910 <MVM_file_symlink@plt>
  7f5d13:	mov    0x28(%rsp),%rax
  7f5d18:	lea    0x4(%rax),%rcx
  7f5d1c:	add    $0x6,%rax
  7f5d20:	mov    %rax,%r12
  7f5d23:	movzwl (%rcx),%eax
  7f5d26:	mov    %r12,0x28(%rsp)
  7f5d2b:	mov    %eax,%r13d
  7f5d2e:	jmp    *0x0(%rbp,%r13,8)
  7f5d33:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f5d40:	mov    0x30(%rsp),%rax
  7f5d45:	movzwl (%r12),%ecx
  7f5d4a:	mov    (%rax,%rcx,8),%rsi
  7f5d4e:	movzwl 0x2(%r12),%ecx
  7f5d54:	mov    (%rax,%rcx,8),%rdx
  7f5d58:	mov    %r15,%rdi
  7f5d5b:	vzeroupper
  7f5d5e:	call   9d0920 <MVM_file_link@plt>
  7f5d63:	mov    0x28(%rsp),%rax
  7f5d68:	lea    0x4(%rax),%rcx
  7f5d6c:	add    $0x6,%rax
  7f5d70:	mov    %rax,%r12
  7f5d73:	movzwl (%rcx),%eax
  7f5d76:	mov    %r12,0x28(%rsp)
  7f5d7b:	mov    %eax,%r13d
  7f5d7e:	jmp    *0x0(%rbp,%r13,8)
  7f5d83:	movq   $0x41,0x2e0(%rsp)
  7f5d8f:	lea    0xa0(%rsp),%rdi
  7f5d97:	lea    0x2e0(%rsp),%rsi
  7f5d9f:	vzeroupper
  7f5da2:	call   9cdec0 <uv_os_gethostname@plt>
  7f5da7:	test   %eax,%eax
  7f5da9:	js     7f5ddc <MVM_interp_run@@Base+0xbf7c>
  7f5dab:	mov    0x10(%r15),%rax
  7f5daf:	mov    0x610(%rax),%r14
  7f5db6:	lea    0xa0(%rsp),%r12
  7f5dbe:	mov    %r12,%rdi
  7f5dc1:	call   7a73e0 <uv_exepath@@Base+0x90>
  7f5dc6:	mov    %r15,%rdi
  7f5dc9:	mov    %r14,%rsi
  7f5dcc:	mov    %r12,%rdx
  7f5dcf:	mov    %rax,%rcx
  7f5dd2:	call   9d1410 <MVM_string_ascii_decode@plt>
  7f5dd7:	jmp    7f5c49 <MVM_interp_run@@Base+0xbde9>
  7f5ddc:	mov    %eax,%edx
  7f5dde:	lea    -0x59b58a(%rip),%rsi        # 25a85b <MVM_running_threads_context@@Base+0x21a833>
  7f5de5:	xor    %eax,%eax
  7f5de7:	mov    %r15,%rdi
  7f5dea:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7f5def:	nop
  7f5df0:	mov    0x30(%rsp),%rax
  7f5df5:	movzwl (%r12),%ecx
  7f5dfa:	mov    (%rax,%rcx,8),%rax
  7f5dfe:	mov    0x10(%rax),%rcx
  7f5e02:	mov    0x10(%rcx),%rdx
  7f5e06:	testb  $0x1,0xc(%rax)
  7f5e0a:	jne    7f5e32 <MVM_interp_run@@Base+0xbfd2>
  7f5e0c:	cmpl   $0x15,0x1c8(%rdx)
  7f5e13:	jne    7f5e32 <MVM_interp_run@@Base+0xbfd2>
  7f5e15:	movb   $0x1,0x2c(%rax)
  7f5e19:	lea    0x2(%r12),%rax
  7f5e1e:	add    $0x4,%r12
  7f5e22:	movzwl (%rax),%eax
  7f5e25:	mov    %r12,0x28(%rsp)
  7f5e2a:	mov    %eax,%r13d
  7f5e2d:	jmp    *0x0(%rbp,%r13,8)
  7f5e32:	mov    0x1c0(%rdx),%rdx
  7f5e39:	mov    0x98(%rcx),%rax
  7f5e40:	test   %rax,%rax
  7f5e43:	lea    -0x42065c(%rip),%rcx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7f5e4a:	cmovne %rax,%rcx
  7f5e4e:	lea    -0x428294(%rip),%rsi        # 3cdbc1 <MVM_running_threads_context@@Base+0x38db99>
  7f5e55:	xor    %eax,%eax
  7f5e57:	mov    %r15,%rdi
  7f5e5a:	vzeroupper
  7f5e5d:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7f5e62:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f5e70:	mov    0x30(%rsp),%rax
  7f5e75:	movzwl (%r12),%ecx
  7f5e7a:	mov    (%rax,%rcx,8),%rsi
  7f5e7e:	movzwl 0x2(%r12),%ecx
  7f5e84:	mov    (%rax,%rcx,8),%rdx
  7f5e88:	mov    %r15,%rdi
  7f5e8b:	vzeroupper
  7f5e8e:	call   9d0930 <MVM_vm_event_subscription_configure@plt>
  7f5e93:	mov    0x28(%rsp),%rax
  7f5e98:	lea    0x4(%rax),%rcx
  7f5e9c:	add    $0x6,%rax
  7f5ea0:	mov    %rax,%r12
  7f5ea3:	movzwl (%rcx),%eax
  7f5ea6:	mov    %r12,0x28(%rsp)
  7f5eab:	mov    %eax,%r13d
  7f5eae:	jmp    *0x0(%rbp,%r13,8)
  7f5eb3:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f5ec0:	mov    0x30(%rsp),%rax
  7f5ec5:	movzwl (%r12),%ecx
  7f5eca:	lea    (%rax,%rcx,8),%rcx
  7f5ece:	movzwl 0x2(%r12),%edx
  7f5ed4:	mov    (%rax,%rdx,8),%rsi
  7f5ed8:	movzwl 0x4(%r12),%edx
  7f5ede:	mov    (%rax,%rdx,8),%rdx
  7f5ee2:	add    $0x6,%r12
  7f5ee6:	mov    %r12,0x28(%rsp)
  7f5eeb:	mov    %r15,%rdi
  7f5eee:	vzeroupper
  7f5ef1:	call   9d0940 <MVM_continuation_reset@plt>
  7f5ef6:	mov    0x28(%rsp),%rax
  7f5efb:	lea    0x2(%rax),%r12
  7f5eff:	movzwl (%rax),%eax
  7f5f02:	mov    %r12,0x28(%rsp)
  7f5f07:	mov    %eax,%r13d
  7f5f0a:	jmp    *0x0(%rbp,%r13,8)
  7f5f0f:	nop
  7f5f10:	mov    0x30(%rsp),%rax
  7f5f15:	movzwl (%r12),%ecx
  7f5f1a:	lea    (%rax,%rcx,8),%r8
  7f5f1e:	movzwl 0x2(%r12),%ecx
  7f5f24:	mov    (%rax,%rcx,8),%rsi
  7f5f28:	movzwl 0x4(%r12),%ecx
  7f5f2e:	mov    (%rax,%rcx,8),%rdx
  7f5f32:	movzwl 0x6(%r12),%ecx
  7f5f38:	mov    (%rax,%rcx,8),%rcx
  7f5f3c:	add    $0x8,%r12
  7f5f40:	mov    %r12,0x28(%rsp)
  7f5f45:	mov    %r15,%rdi
  7f5f48:	vzeroupper
  7f5f4b:	call   9d0950 <MVM_continuation_control@plt>
  7f5f50:	mov    0x28(%rsp),%rax
  7f5f55:	lea    0x2(%rax),%r12
  7f5f59:	movzwl (%rax),%eax
  7f5f5c:	mov    %r12,0x28(%rsp)
  7f5f61:	mov    %eax,%r13d
  7f5f64:	jmp    *0x0(%rbp,%r13,8)
  7f5f69:	nopl   0x0(%rax)
  7f5f70:	mov    0x30(%rsp),%rax
  7f5f75:	movzwl (%r12),%ecx
  7f5f7a:	lea    (%rax,%rcx,8),%rcx
  7f5f7e:	movzwl 0x2(%r12),%edx
  7f5f84:	mov    (%rax,%rdx,8),%rsi
  7f5f88:	movzwl 0x4(%r12),%edx
  7f5f8e:	mov    (%rax,%rdx,8),%rdx
  7f5f92:	add    $0x6,%r12
  7f5f96:	mov    %r12,0x28(%rsp)
  7f5f9b:	xor    %eax,%eax
  7f5f9d:	mov    %eax,%r8d
  7f5fa0:	mov    %r15,%rdi
  7f5fa3:	vzeroupper
  7f5fa6:	call   9d0960 <MVM_continuation_invoke@plt>
  7f5fab:	mov    0x28(%rsp),%rax
  7f5fb0:	lea    0x2(%rax),%r12
  7f5fb4:	movzwl (%rax),%eax
  7f5fb7:	mov    %r12,0x28(%rsp)
  7f5fbc:	mov    %eax,%r13d
  7f5fbf:	jmp    *0x0(%rbp,%r13,8)
  7f5fc4:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f5fd0:	mov    0x260(%r15),%rax
  7f5fd7:	mov    0x268(%r15),%rcx
  7f5fde:	rorx   $0x39,%rcx,%rdx
  7f5fe4:	sub    %rdx,%rax
  7f5fe7:	mov    0x270(%r15),%rdx
  7f5fee:	rorx   $0x33,%rdx,%rsi
  7f5ff4:	xor    %rcx,%rsi
  7f5ff7:	mov    %rsi,0x260(%r15)
  7f5ffe:	mov    0x278(%r15),%rcx
  7f6005:	rorx   $0x1b,%rcx,%rdi
  7f600b:	add    %rdx,%rdi
  7f600e:	mov    %rdi,0x268(%r15)
  7f6015:	add    %rax,%rcx
  7f6018:	mov    %rcx,0x270(%r15)
  7f601f:	add    %rax,%rsi
  7f6022:	mov    %rsi,0x278(%r15)
  7f6029:	shr    $0xb,%rsi
  7f602d:	vxorps %xmm15,%xmm15,%xmm15
  7f6032:	vcvtsi2sd %rsi,%xmm15,%xmm0
  7f6037:	vmulsd -0x41fabf(%rip),%xmm0,%xmm0        # 3d6580 <MVM_running_threads_context@@Base+0x396558>
  7f603f:	mov    0x30(%rsp),%rax
  7f6044:	movzwl 0x2(%r12),%ecx
  7f604a:	vmulsd (%rax,%rcx,8),%xmm0,%xmm0
  7f604f:	movzwl (%r12),%ecx
  7f6054:	vmovsd %xmm0,(%rax,%rcx,8)
  7f6059:	mov    0x28(%rsp),%rax
  7f605e:	lea    0x4(%rax),%rcx
  7f6062:	add    $0x6,%rax
  7f6066:	mov    %rax,%r12
  7f6069:	movzwl (%rcx),%eax
  7f606c:	mov    %r12,0x28(%rsp)
  7f6071:	mov    %eax,%r13d
  7f6074:	jmp    *0x0(%rbp,%r13,8)
  7f6079:	mov    0x30(%rsp),%rax
  7f607e:	movzwl 0x2(%r12),%ecx
  7f6084:	mov    (%rax,%rcx,8),%rsi
  7f6088:	movzwl 0x4(%r12),%ecx
  7f608e:	mov    (%rax,%rcx,8),%rdx
  7f6092:	movzwl 0x6(%r12),%ecx
  7f6098:	mov    (%rax,%rcx,8),%rcx
  7f609c:	mov    %r15,%rdi
  7f609f:	vzeroupper
  7f60a2:	call   9d0970 <MVM_unicode_is_in_block@plt>
  7f60a7:	mov    %eax,%eax
  7f60a9:	jmp    7f3f83 <MVM_interp_run@@Base+0xa123>
  7f60ae:	xchg   %ax,%ax
  7f60b0:	mov    0x30(%rsp),%rax
  7f60b5:	movzwl (%r12),%ecx
  7f60ba:	cmpq   $0x0,(%rax,%rcx,8)
  7f60bf:	jne    7f611b <MVM_interp_run@@Base+0xc2bb>
  7f60c1:	mov    0x1a8(%r15),%rax
  7f60c8:	mov    0x30(%rax),%rax
  7f60cc:	mov    %r12,%rcx
  7f60cf:	sub    0x48(%rsp),%rcx
  7f60d4:	add    $0xfffffffffffffffe,%rcx
  7f60d8:	movzbl 0x34(%rax),%edx
  7f60dc:	sarx   %rdx,%rcx,%rcx
  7f60e1:	mov    %ecx,%ecx
  7f60e3:	shl    $0x3,%rcx
  7f60e7:	mov    %rcx,%rsi
  7f60ea:	add    0x28(%rax),%rsi
  7f60ee:	add    $0x2,%r12
  7f60f2:	mov    %r12,0x28(%rsp)
  7f60f7:	mov    %r15,%rdi
  7f60fa:	vzeroupper
  7f60fd:	call   9cfd40 <MVM_args_bind_failed@plt>
  7f6102:	mov    0x28(%rsp),%rax
  7f6107:	lea    0x2(%rax),%r12
  7f610b:	movzwl (%rax),%eax
  7f610e:	mov    %r12,0x28(%rsp)
  7f6113:	mov    %eax,%r13d
  7f6116:	jmp    *0x0(%rbp,%r13,8)
  7f611b:	add    $0x2,%r12
  7f611f:	lea    0x2(%r12),%rax
  7f6124:	mov    %r12,%rcx
  7f6127:	mov    %rax,%r12
  7f612a:	movzwl (%rcx),%eax
  7f612d:	mov    %r12,0x28(%rsp)
  7f6132:	mov    %eax,%r13d
  7f6135:	jmp    *0x0(%rbp,%r13,8)
  7f613a:	mov    0x30(%rsp),%rax
  7f613f:	movzwl 0x2(%r12),%ecx
  7f6145:	mov    (%rax,%rcx,8),%rdx
  7f6149:	mov    0x10(%rdx),%rsi
  7f614d:	mov    0x10(%rsi),%r8
  7f6151:	movzwl 0x4(%r12),%ecx
  7f6157:	mov    (%rax,%rcx,8),%rcx
  7f615b:	mov    %r15,%rdi
  7f615e:	vzeroupper
  7f6161:	call   *0x30(%r8)
  7f6165:	jmp    7f54b4 <MVM_interp_run@@Base+0xb654>
  7f616a:	nopw   0x0(%rax,%rax,1)
  7f6170:	mov    0x1a8(%r15),%rsi
  7f6177:	mov    0x40(%rsi),%rax
  7f617b:	movzwl 0xc(%rax),%ecx
  7f617f:	cmp    0x8(%rax),%cx
  7f6183:	je     7f6199 <MVM_interp_run@@Base+0xc339>
  7f6185:	add    $0x40,%rsi
  7f6189:	mov    %r15,%rdi
  7f618c:	vzeroupper
  7f618f:	call   9cfc50 <MVM_args_assert_nameds_used@plt>
  7f6194:	mov    0x28(%rsp),%r12
  7f6199:	mov    %r12,%rax
  7f619c:	add    $0x2,%r12
  7f61a0:	movzwl (%rax),%eax
  7f61a3:	mov    %r12,0x28(%rsp)
  7f61a8:	mov    %eax,%r13d
  7f61ab:	jmp    *0x0(%rbp,%r13,8)
  7f61b0:	mov    0x30(%rsp),%rax
  7f61b5:	movzwl 0x2(%r12),%ecx
  7f61bb:	mov    (%rax,%rcx,8),%rsi
  7f61bf:	mov    %r15,%rdi
  7f61c2:	vzeroupper
  7f61c5:	call   9d0980 <MVM_unicode_get_name@plt>
  7f61ca:	jmp    7f708f <MVM_interp_run@@Base+0xd22f>
  7f61cf:	mov    0x30(%rsp),%rax
  7f61d4:	movzwl 0x4(%r12),%ecx
  7f61da:	mov    (%rax,%rcx,8),%rdx
  7f61de:	test   %rdx,%rdx
  7f61e1:	je     7f6262 <MVM_interp_run@@Base+0xc402>
  7f61e3:	movzwl 0x2(%r12),%ecx
  7f61e9:	mov    (%rax,%rcx,8),%rsi
  7f61ed:	mov    %r15,%rdi
  7f61f0:	vzeroupper
  7f61f3:	call   92ad60 <MVM_unicode_codepoint_get_property_int@@Base+0x20>
  7f61f8:	movslq %eax,%rcx
  7f61fb:	mov    0x30(%rsp),%rax
  7f6200:	mov    0x28(%rsp),%r12
  7f6205:	movzwl (%r12),%edx
  7f620a:	mov    %rcx,(%rax,%rdx,8)
  7f620e:	mov    0x28(%rsp),%rax
  7f6213:	lea    0x6(%rax),%rcx
  7f6217:	add    $0x8,%rax
  7f621b:	mov    %rax,%r12
  7f621e:	movzwl (%rcx),%eax
  7f6221:	mov    %r12,0x28(%rsp)
  7f6226:	mov    %eax,%r13d
  7f6229:	jmp    *0x0(%rbp,%r13,8)
  7f622e:	mov    0x30(%rsp),%rax
  7f6233:	movzwl 0x4(%r12),%ecx
  7f6239:	mov    (%rax,%rcx,8),%rdx
  7f623d:	test   %rdx,%rdx
  7f6240:	je     7f6262 <MVM_interp_run@@Base+0xc402>
  7f6242:	movzwl 0x2(%r12),%ecx
  7f6248:	mov    (%rax,%rcx,8),%rsi
  7f624c:	mov    %r15,%rdi
  7f624f:	vzeroupper
  7f6252:	call   92ad60 <MVM_unicode_codepoint_get_property_int@@Base+0x20>
  7f6257:	xor    %ecx,%ecx
  7f6259:	test   %eax,%eax
  7f625b:	setne  %al
  7f625e:	mov    %al,%cl
  7f6260:	jmp    7f61fb <MVM_interp_run@@Base+0xc39b>
  7f6262:	xor    %ecx,%ecx
  7f6264:	movzwl (%r12),%edx
  7f6269:	mov    %rcx,(%rax,%rdx,8)
  7f626d:	mov    0x28(%rsp),%rax
  7f6272:	lea    0x6(%rax),%rcx
  7f6276:	add    $0x8,%rax
  7f627a:	mov    %rax,%r12
  7f627d:	movzwl (%rcx),%eax
  7f6280:	mov    %r12,0x28(%rsp)
  7f6285:	mov    %eax,%r13d
  7f6288:	jmp    *0x0(%rbp,%r13,8)
  7f628d:	mov    0x30(%rsp),%rax
  7f6292:	movzwl 0x2(%r12),%ecx
  7f6298:	mov    (%rax,%rcx,8),%rsi
  7f629c:	movzwl 0x4(%r12),%ecx
  7f62a2:	mov    (%rax,%rcx,8),%rdx
  7f62a6:	mov    %r15,%rdi
  7f62a9:	vzeroupper
  7f62ac:	call   92dbf0 <MVM_unicode_codepoint_get_property_str@@Base+0x50>
  7f62b1:	mov    0x10(%r15),%rcx
  7f62b5:	test   %rax,%rax
  7f62b8:	je     7f62e2 <MVM_interp_run@@Base+0xc482>
  7f62ba:	mov    %rax,%r14
  7f62bd:	mov    0x610(%rcx),%r12
  7f62c4:	mov    %rax,%rdi
  7f62c7:	call   7a73e0 <uv_exepath@@Base+0x90>
  7f62cc:	mov    %r15,%rdi
  7f62cf:	mov    %r12,%rsi
  7f62d2:	mov    %r14,%rdx
  7f62d5:	mov    %rax,%rcx
  7f62d8:	call   9d1410 <MVM_string_ascii_decode@plt>
  7f62dd:	jmp    7f54b4 <MVM_interp_run@@Base+0xb654>
  7f62e2:	mov    0x710(%rcx),%rax
  7f62e9:	jmp    7f54b4 <MVM_interp_run@@Base+0xb654>
  7f62ee:	xchg   %ax,%ax
  7f62f0:	mov    0x30(%rsp),%rax
  7f62f5:	movzwl 0x4(%r12),%ecx
  7f62fb:	mov    (%rax,%rcx,8),%rdx
  7f62ff:	test   %rdx,%rdx
  7f6302:	je     7f6362 <MVM_interp_run@@Base+0xc502>
  7f6304:	movzwl 0x6(%r12),%ecx
  7f630a:	mov    (%rax,%rcx,8),%rbx
  7f630e:	movzwl 0x2(%r12),%ecx
  7f6314:	mov    (%rax,%rcx,8),%rsi
  7f6318:	mov    %r15,%rdi
  7f631b:	vzeroupper
  7f631e:	call   92ad60 <MVM_unicode_codepoint_get_property_int@@Base+0x20>
  7f6323:	cltq
  7f6325:	xor    %ecx,%ecx
  7f6327:	cmp    %rax,%rbx
  7f632a:	sete   %al
  7f632d:	mov    %al,%cl
  7f632f:	mov    0x30(%rsp),%rax
  7f6334:	mov    0x28(%rsp),%r12
  7f6339:	movzwl (%r12),%edx
  7f633e:	mov    %rcx,(%rax,%rdx,8)
  7f6342:	mov    0x28(%rsp),%rax
  7f6347:	lea    0x8(%rax),%rcx
  7f634b:	add    $0xa,%rax
  7f634f:	mov    %rax,%r12
  7f6352:	movzwl (%rcx),%eax
  7f6355:	mov    %r12,0x28(%rsp)
  7f635a:	mov    %eax,%r13d
  7f635d:	jmp    *0x0(%rbp,%r13,8)
  7f6362:	xor    %ecx,%ecx
  7f6364:	movzwl (%r12),%edx
  7f6369:	mov    %rcx,(%rax,%rdx,8)
  7f636d:	mov    0x28(%rsp),%rax
  7f6372:	lea    0x8(%rax),%rcx
  7f6376:	add    $0xa,%rax
  7f637a:	mov    %rax,%r12
  7f637d:	movzwl (%rcx),%eax
  7f6380:	mov    %r12,0x28(%rsp)
  7f6385:	mov    %eax,%r13d
  7f6388:	jmp    *0x0(%rbp,%r13,8)
  7f638d:	nopl   (%rax)
  7f6390:	mov    0x30(%rsp),%rax
  7f6395:	movzwl 0x2(%r12),%ecx
  7f639b:	mov    (%rax,%rcx,8),%rsi
  7f639f:	movzwl 0x4(%r12),%ecx
  7f63a5:	mov    (%rax,%rcx,8),%rdx
  7f63a9:	movzwl 0x6(%r12),%ecx
  7f63af:	mov    (%rax,%rcx,8),%rcx
  7f63b3:	movzwl 0x8(%r12),%edi
  7f63b9:	mov    (%rax,%rdi,8),%r8
  7f63bd:	movzwl 0xa(%r12),%edi
  7f63c3:	mov    (%rax,%rdi,8),%r9
  7f63c7:	movzwl 0xc(%r12),%edi
  7f63cd:	mov    (%rax,%rdi,8),%rax
  7f63d1:	mov    %rsp,%rdi
  7f63d4:	mov    %rax,(%rdi)
  7f63d7:	mov    %r15,%rdi
  7f63da:	vzeroupper
  7f63dd:	call   9d0990 <MVM_nativecall_build@plt>
  7f63e2:	mov    0x30(%rsp),%rax
  7f63e7:	mov    0x28(%rsp),%rcx
  7f63ec:	movzwl (%rcx),%ecx
  7f63ef:	movq   $0x0,(%rax,%rcx,8)
  7f63f7:	mov    0x28(%rsp),%rax
  7f63fc:	lea    0xe(%rax),%rcx
  7f6400:	add    $0x10,%rax
  7f6404:	mov    %rax,%r12
  7f6407:	movzwl (%rcx),%eax
  7f640a:	mov    %r12,0x28(%rsp)
  7f640f:	mov    %eax,%r13d
  7f6412:	jmp    *0x0(%rbp,%r13,8)
  7f6417:	mov    0x30(%rsp),%rax
  7f641c:	movzwl 0x2(%r12),%ecx
  7f6422:	mov    (%rax,%rcx,8),%rsi
  7f6426:	movzwl 0x4(%r12),%ecx
  7f642c:	mov    (%rax,%rcx,8),%rdx
  7f6430:	movzwl 0x6(%r12),%ecx
  7f6436:	mov    (%rax,%rcx,8),%rcx
  7f643a:	mov    %r15,%rdi
  7f643d:	vzeroupper
  7f6440:	call   9d09a0 <MVM_nativecall_invoke@plt>
  7f6445:	jmp    7f3f83 <MVM_interp_run@@Base+0xa123>
  7f644a:	mov    0x30(%rsp),%rax
  7f644f:	movzwl (%r12),%ecx
  7f6454:	mov    (%rax,%rcx,8),%rdx
  7f6458:	testb  $0x1,0xc(%rdx)
  7f645c:	jne    7f6519 <MVM_interp_run@@Base+0xc6b9>
  7f6462:	movl   $0x0,0xc0(%rsp)
  7f646d:	vxorps %xmm0,%xmm0,%xmm0
  7f6471:	vmovaps %xmm0,0xa0(%rsp)
  7f647a:	movq   $0x0,0xb0(%rsp)
  7f6486:	cs nopw 0x0(%rax,%rax,1)
  7f6490:	lea    0xa0(%rsp),%rsi
  7f6498:	mov    %r15,%rdi
  7f649b:	vzeroupper
  7f649e:	call   820840 <MVM_nativecall_refresh@@Base+0xd0>
  7f64a3:	mov    0xa8(%rsp),%rax
  7f64ab:	test   %rax,%rax
  7f64ae:	je     7f64cb <MVM_interp_run@@Base+0xc66b>
  7f64b0:	mov    0xa0(%rsp),%rcx
  7f64b8:	lea    -0x1(%rax),%rdx
  7f64bc:	mov    %rdx,0xa8(%rsp)
  7f64c4:	mov    -0x8(%rcx,%rax,8),%rdx
  7f64c9:	jmp    7f6490 <MVM_interp_run@@Base+0xc630>
  7f64cb:	mov    0xa0(%rsp),%rdi
  7f64d3:	call   9ccf10 <mi_free@plt>
  7f64d8:	cmpl   $0x0,0xc0(%rsp)
  7f64e0:	je     7f6519 <MVM_interp_run@@Base+0xc6b9>
  7f64e2:	mov    0xb8(%rsp),%rax
  7f64ea:	test   %rax,%rax
  7f64ed:	je     7f6519 <MVM_interp_run@@Base+0xc6b9>
  7f64ef:	cmpb   $0x0,(%rax)
  7f64f2:	js     7f6511 <MVM_interp_run@@Base+0xc6b1>
  7f64f4:	movzbl 0x14(%rax),%ecx
  7f64f8:	movzbl 0x17(%rax),%edx
  7f64fc:	mov    $0x1,%esi
  7f6501:	shlx   %ecx,%esi,%ecx
  7f6506:	add    %edx,%ecx
  7f6508:	dec    %ecx
  7f650a:	shl    $0x4,%rcx
  7f650e:	sub    %rcx,%rax
  7f6511:	mov    %rax,%rdi
  7f6514:	call   9ccf10 <mi_free@plt>
  7f6519:	mov    0x28(%rsp),%rax
  7f651e:	lea    0x2(%rax),%rcx
  7f6522:	add    $0x4,%rax
  7f6526:	mov    %rax,%r12
  7f6529:	movzwl (%rcx),%eax
  7f652c:	mov    %r12,0x28(%rsp)
  7f6531:	mov    %eax,%r13d
  7f6534:	jmp    *0x0(%rbp,%r13,8)
  7f6539:	nopl   0x0(%rax)
  7f6540:	mov    0x30(%rsp),%rax
  7f6545:	movzwl (%r12),%ecx
  7f654a:	mov    (%rax,%rcx,8),%rsi
  7f654e:	mov    %r15,%rdi
  7f6551:	vzeroupper
  7f6554:	call   9d09b0 <MVM_thread_run@plt>
  7f6559:	mov    0x28(%rsp),%rax
  7f655e:	lea    0x2(%rax),%rcx
  7f6562:	add    $0x4,%rax
  7f6566:	mov    %rax,%r12
  7f6569:	movzwl (%rcx),%eax
  7f656c:	mov    %r12,0x28(%rsp)
  7f6571:	mov    %eax,%r13d
  7f6574:	jmp    *0x0(%rbp,%r13,8)
  7f6579:	mov    0x30(%rsp),%rax
  7f657e:	movzwl 0x2(%r12),%ecx
  7f6584:	mov    (%rax,%rcx,8),%rcx
  7f6588:	mov    0x10(%rcx),%rdx
  7f658c:	mov    0x10(%rdx),%rdx
  7f6590:	cmpl   $0xe,0x1c8(%rdx)
  7f6597:	jne    7f65cb <MVM_interp_run@@Base+0xc76b>
  7f6599:	testb  $0x1,0xc(%rcx)
  7f659d:	jne    7f65cb <MVM_interp_run@@Base+0xc76b>
  7f659f:	mov    0x48(%rcx),%ecx
  7f65a2:	movzwl (%r12),%edx
  7f65a7:	mov    %rcx,(%rax,%rdx,8)
  7f65ab:	mov    0x28(%rsp),%rax
  7f65b0:	lea    0x4(%rax),%rcx
  7f65b4:	add    $0x6,%rax
  7f65b8:	mov    %rax,%r12
  7f65bb:	movzwl (%rcx),%eax
  7f65be:	mov    %r12,0x28(%rsp)
  7f65c3:	mov    %eax,%r13d
  7f65c6:	jmp    *0x0(%rbp,%r13,8)
  7f65cb:	lea    -0x590bea(%rip),%rsi        # 2659e8 <MVM_running_threads_context@@Base+0x2259c0>
  7f65d2:	xor    %eax,%eax
  7f65d4:	mov    %r15,%rdi
  7f65d7:	vzeroupper
  7f65da:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7f65df:	nop
  7f65e0:	vzeroupper
  7f65e3:	call   9ccfa0 <sched_yield@plt>
  7f65e8:	mov    0x28(%rsp),%rax
  7f65ed:	lea    0x2(%rax),%r12
  7f65f1:	movzwl (%rax),%eax
  7f65f4:	mov    %r12,0x28(%rsp)
  7f65f9:	mov    %eax,%r13d
  7f65fc:	jmp    *0x0(%rbp,%r13,8)
  7f6601:	mov    0x8(%r15),%rax
  7f6605:	mov    0x30(%rsp),%rcx
  7f660a:	movzwl (%r12),%edx
  7f660f:	mov    %rax,(%rcx,%rdx,8)
  7f6613:	mov    0x28(%rsp),%rax
  7f6618:	lea    0x2(%rax),%rcx
  7f661c:	add    $0x4,%rax
  7f6620:	mov    %rax,%r12
  7f6623:	movzwl (%rcx),%eax
  7f6626:	mov    %r12,0x28(%rsp)
  7f662b:	mov    %eax,%r13d
  7f662e:	jmp    *0x0(%rbp,%r13,8)
  7f6633:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f6640:	mov    0x30(%rsp),%rax
  7f6645:	movzwl (%r12),%ecx
  7f664a:	mov    (%rax,%rcx,8),%rsi
  7f664e:	mov    %r15,%rdi
  7f6651:	vzeroupper
  7f6654:	call   9d09c0 <MVM_reentrantmutex_lock_checked@plt>
  7f6659:	mov    0x28(%rsp),%rax
  7f665e:	lea    0x2(%rax),%rcx
  7f6662:	add    $0x4,%rax
  7f6666:	mov    %rax,%r12
  7f6669:	movzwl (%rcx),%eax
  7f666c:	mov    %r12,0x28(%rsp)
  7f6671:	mov    %eax,%r13d
  7f6674:	jmp    *0x0(%rbp,%r13,8)
  7f6679:	nopl   0x0(%rax)
  7f6680:	mov    0x30(%rsp),%rax
  7f6685:	movzwl (%r12),%ecx
  7f668a:	mov    (%rax,%rcx,8),%rax
  7f668e:	mov    0x10(%rax),%rcx
  7f6692:	mov    0x10(%rcx),%rcx
  7f6696:	cmpl   $0x1f,0x1c8(%rcx)
  7f669d:	jne    7f66f2 <MVM_interp_run@@Base+0xc892>
  7f669f:	testb  $0x1,0xc(%rax)
  7f66a3:	jne    7f66f2 <MVM_interp_run@@Base+0xc892>
  7f66a5:	mov    0x20(%rax),%rcx
  7f66a9:	mov    (%r15),%edx
  7f66ac:	cmp    %rdx,%rcx
  7f66af:	jne    7f66fe <MVM_interp_run@@Base+0xc89e>
  7f66b1:	lock decq 0x28(%rax)
  7f66b6:	jne    7f6519 <MVM_interp_run@@Base+0xc6b9>
  7f66bc:	xor    %ecx,%ecx
  7f66be:	xchg   %rcx,0x20(%rax)
  7f66c2:	mov    0x18(%rax),%rdi
  7f66c6:	vzeroupper
  7f66c9:	call   9ccfd0 <uv_mutex_unlock@plt>
  7f66ce:	decq   0x18(%r15)
  7f66d2:	mov    0x28(%rsp),%rax
  7f66d7:	lea    0x2(%rax),%rcx
  7f66db:	add    $0x4,%rax
  7f66df:	mov    %rax,%r12
  7f66e2:	movzwl (%rcx),%eax
  7f66e5:	mov    %r12,0x28(%rsp)
  7f66ea:	mov    %eax,%r13d
  7f66ed:	jmp    *0x0(%rbp,%r13,8)
  7f66f2:	lea    -0x5b57a4(%rip),%rsi        # 240f55 <MVM_running_threads_context@@Base+0x200f2d>
  7f66f9:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f66fe:	lea    -0x5b1611(%rip),%rsi        # 2450f4 <MVM_running_threads_context@@Base+0x2050cc>
  7f6705:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f670a:	nopw   0x0(%rax,%rax,1)
  7f6710:	mov    0x30(%rsp),%rax
  7f6715:	movzwl (%r12),%ecx
  7f671a:	mov    (%rax,%rcx,8),%rax
  7f671e:	mov    0x10(%rax),%rcx
  7f6722:	mov    0x10(%rcx),%rdx
  7f6726:	cmpl   $0x21,0x1c8(%rdx)
  7f672d:	jne    7f6822 <MVM_interp_run@@Base+0xc9c2>
  7f6733:	testb  $0x1,0xc(%rax)
  7f6737:	jne    7f6822 <MVM_interp_run@@Base+0xc9c2>
  7f673d:	mov    %rax,0xa0(%rsp)
  7f6745:	mov    0x60(%r15),%eax
  7f6749:	cmp    $0xf,%rax
  7f674d:	ja     7f67f0 <MVM_interp_run@@Base+0xc990>
  7f6753:	mov    0x70(%r15),%rdx
  7f6757:	lea    0xa0(%rsp),%rsi
  7f675f:	mov    %rsi,(%rdx,%rax,8)
  7f6763:	inc    %eax
  7f6765:	mov    %eax,0x60(%r15)
  7f6769:	nopl   0x0(%rax)
  7f6770:	xor    %eax,%eax
  7f6772:	mov    $0x2,%ecx
  7f6777:	lock cmpxchg %rcx,0x40(%r15)
  7f677d:	je     7f67b0 <MVM_interp_run@@Base+0xc950>
  7f677f:	mov    $0xe,%ecx
  7f6784:	mov    $0x5,%eax
  7f6789:	lock cmpxchg %rcx,0x40(%r15)
  7f678f:	je     7f67b0 <MVM_interp_run@@Base+0xc950>
  7f6791:	mov    0x40(%r15),%rax
  7f6795:	cmp    $0x1,%rax
  7f6799:	jne    7f6808 <MVM_interp_run@@Base+0xc9a8>
  7f679b:	mov    %r15,%rdi
  7f679e:	vzeroupper
  7f67a1:	call   7ab6b0 <MVMP6str_get_str@@Base+0xf00>
  7f67a6:	jmp    7f6770 <MVM_interp_run@@Base+0xc910>
  7f67a8:	nopl   0x0(%rax,%rax,1)
  7f67b0:	mov    0xa0(%rsp),%rax
  7f67b8:	mov    0x18(%rax),%rdi
  7f67bc:	vzeroupper
  7f67bf:	call   9ce250 <uv_sem_wait@plt>
  7f67c4:	mov    %r15,%rdi
  7f67c7:	call   7b11c0 <MVM_ptr_hash_fetch_and_delete@@Base+0x3030>
  7f67cc:	decl   0x60(%r15)
  7f67d0:	mov    0x28(%rsp),%rax
  7f67d5:	lea    0x2(%rax),%rcx
  7f67d9:	add    $0x4,%rax
  7f67dd:	mov    %rax,%r12
  7f67e0:	movzwl (%rcx),%eax
  7f67e3:	mov    %r12,0x28(%rsp)
  7f67e8:	mov    %eax,%r13d
  7f67eb:	jmp    *0x0(%rbp,%r13,8)
  7f67f0:	lea    0xa0(%rsp),%rsi
  7f67f8:	mov    %r15,%rdi
  7f67fb:	vzeroupper
  7f67fe:	call   7ab120 <MVMP6str_get_str@@Base+0x970>
  7f6803:	jmp    7f6770 <MVM_interp_run@@Base+0xc910>
  7f6808:	mov    0x40(%r15),%rdx
  7f680c:	lea    -0x59a454(%rip),%rsi        # 25c3bf <MVM_running_threads_context@@Base+0x21c397>
  7f6813:	xor    %eax,%eax
  7f6815:	mov    $0x13,%edi
  7f681a:	vzeroupper
  7f681d:	call   9cd010 <MVM_panic@plt>
  7f6822:	mov    0x1c0(%rdx),%rdx
  7f6829:	mov    0x98(%rcx),%rax
  7f6830:	test   %rax,%rax
  7f6833:	lea    -0x42104c(%rip),%rcx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7f683a:	cmovne %rax,%rcx
  7f683e:	lea    -0x428adb(%rip),%rsi        # 3cdd6a <MVM_running_threads_context@@Base+0x38dd42>
  7f6845:	jmp    7ea3ac <MVM_interp_run@@Base+0x54c>
  7f684a:	mov    0x30(%rsp),%rax
  7f684f:	movzwl 0x2(%r12),%ecx
  7f6855:	mov    (%rax,%rcx,8),%rax
  7f6859:	mov    0x10(%rax),%rcx
  7f685d:	mov    0x10(%rcx),%rdx
  7f6861:	cmpl   $0x21,0x1c8(%rdx)
  7f6868:	jne    7f6888 <MVM_interp_run@@Base+0xca28>
  7f686a:	testb  $0x1,0xc(%rax)
  7f686e:	jne    7f6888 <MVM_interp_run@@Base+0xca28>
  7f6870:	mov    0x18(%rax),%rdi
  7f6874:	vzeroupper
  7f6877:	call   9cece0 <uv_sem_trywait@plt>
  7f687c:	xor    %ecx,%ecx
  7f687e:	test   %eax,%eax
  7f6880:	sete   %al
  7f6883:	jmp    7f4632 <MVM_interp_run@@Base+0xa7d2>
  7f6888:	mov    0x1c0(%rdx),%rdx
  7f688f:	mov    0x98(%rcx),%rax
  7f6896:	test   %rax,%rax
  7f6899:	lea    -0x4210b2(%rip),%rcx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7f68a0:	cmovne %rax,%rcx
  7f68a4:	lea    -0x428b8b(%rip),%rsi        # 3cdd20 <MVM_running_threads_context@@Base+0x38dcf8>
  7f68ab:	jmp    7ea3ac <MVM_interp_run@@Base+0x54c>
  7f68b0:	mov    0x30(%rsp),%rax
  7f68b5:	movzwl (%r12),%ecx
  7f68ba:	mov    (%rax,%rcx,8),%rax
  7f68be:	mov    0x10(%rax),%rcx
  7f68c2:	mov    0x10(%rcx),%rdx
  7f68c6:	cmpl   $0x21,0x1c8(%rdx)
  7f68cd:	jne    7f6901 <MVM_interp_run@@Base+0xcaa1>
  7f68cf:	testb  $0x1,0xc(%rax)
  7f68d3:	jne    7f6901 <MVM_interp_run@@Base+0xcaa1>
  7f68d5:	mov    0x18(%rax),%rdi
  7f68d9:	vzeroupper
  7f68dc:	call   9ce280 <uv_sem_post@plt>
  7f68e1:	mov    0x28(%rsp),%rax
  7f68e6:	lea    0x2(%rax),%rcx
  7f68ea:	add    $0x4,%rax
  7f68ee:	mov    %rax,%r12
  7f68f1:	movzwl (%rcx),%eax
  7f68f4:	mov    %r12,0x28(%rsp)
  7f68f9:	mov    %eax,%r13d
  7f68fc:	jmp    *0x0(%rbp,%r13,8)
  7f6901:	mov    0x1c0(%rdx),%rdx
  7f6908:	mov    0x98(%rcx),%rax
  7f690f:	test   %rax,%rax
  7f6912:	lea    -0x42112b(%rip),%rcx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7f6919:	cmovne %rax,%rcx
  7f691d:	lea    -0x428c4b(%rip),%rsi        # 3cdcd9 <MVM_running_threads_context@@Base+0x38dcb1>
  7f6924:	jmp    7ea3ac <MVM_interp_run@@Base+0x54c>
  7f6929:	mov    0x30(%rsp),%rax
  7f692e:	movzwl 0x2(%r12),%ecx
  7f6934:	mov    (%rax,%rcx,8),%rsi
  7f6938:	mov    0x10(%rsi),%rcx
  7f693c:	mov    0x10(%rcx),%rdx
  7f6940:	cmpl   $0x1f,0x1c8(%rdx)
  7f6947:	jne    7f6969 <MVM_interp_run@@Base+0xcb09>
  7f6949:	testb  $0x1,0xc(%rsi)
  7f694d:	jne    7f6969 <MVM_interp_run@@Base+0xcb09>
  7f694f:	movzwl 0x4(%r12),%ecx
  7f6955:	mov    (%rax,%rcx,8),%rdx
  7f6959:	mov    %r15,%rdi
  7f695c:	vzeroupper
  7f695f:	call   9d09d0 <MVM_conditionvariable_from_lock@plt>
  7f6964:	jmp    7f54b4 <MVM_interp_run@@Base+0xb654>
  7f6969:	mov    0x1c0(%rdx),%rdx
  7f6970:	mov    0x98(%rcx),%rax
  7f6977:	test   %rax,%rax
  7f697a:	lea    -0x421193(%rip),%rcx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7f6981:	cmovne %rax,%rcx
  7f6985:	lea    -0x4290a1(%rip),%rsi        # 3cd8eb <MVM_running_threads_context@@Base+0x38d8c3>
  7f698c:	jmp    7ea3ac <MVM_interp_run@@Base+0x54c>
  7f6991:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f69a0:	mov    0x30(%rsp),%rax
  7f69a5:	movzwl (%r12),%ecx
  7f69aa:	mov    (%rax,%rcx,8),%rsi
  7f69ae:	mov    0x10(%rsi),%rax
  7f69b2:	mov    0x10(%rax),%rcx
  7f69b6:	cmpl   $0x20,0x1c8(%rcx)
  7f69bd:	jne    7f69f0 <MVM_interp_run@@Base+0xcb90>
  7f69bf:	testb  $0x1,0xc(%rsi)
  7f69c3:	jne    7f69f0 <MVM_interp_run@@Base+0xcb90>
  7f69c5:	mov    %r15,%rdi
  7f69c8:	vzeroupper
  7f69cb:	call   9d09e0 <MVM_conditionvariable_wait@plt>
  7f69d0:	mov    0x28(%rsp),%rax
  7f69d5:	lea    0x2(%rax),%rcx
  7f69d9:	add    $0x4,%rax
  7f69dd:	mov    %rax,%r12
  7f69e0:	movzwl (%rcx),%eax
  7f69e3:	mov    %r12,0x28(%rsp)
  7f69e8:	mov    %eax,%r13d
  7f69eb:	jmp    *0x0(%rbp,%r13,8)
  7f69f0:	mov    0x1c0(%rcx),%rdx
  7f69f7:	mov    0x98(%rax),%rax
  7f69fe:	test   %rax,%rax
  7f6a01:	lea    -0x42121a(%rip),%rcx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7f6a08:	cmovne %rax,%rcx
  7f6a0c:	lea    -0x428c62(%rip),%rsi        # 3cddb1 <MVM_running_threads_context@@Base+0x38dd89>
  7f6a13:	jmp    7ea3ac <MVM_interp_run@@Base+0x54c>
  7f6a18:	nopl   0x0(%rax,%rax,1)
  7f6a20:	mov    0x30(%rsp),%rax
  7f6a25:	movzwl (%r12),%ecx
  7f6a2a:	mov    (%rax,%rcx,8),%rax
  7f6a2e:	mov    0x10(%rax),%rcx
  7f6a32:	mov    0x10(%rcx),%rdx
  7f6a36:	cmpl   $0x20,0x1c8(%rdx)
  7f6a3d:	jne    7f6a71 <MVM_interp_run@@Base+0xcc11>
  7f6a3f:	testb  $0x1,0xc(%rax)
  7f6a43:	jne    7f6a71 <MVM_interp_run@@Base+0xcc11>
  7f6a45:	mov    0x20(%rax),%rdi
  7f6a49:	vzeroupper
  7f6a4c:	call   9ce1b0 <uv_cond_signal@plt>
  7f6a51:	mov    0x28(%rsp),%rax
  7f6a56:	lea    0x2(%rax),%rcx
  7f6a5a:	add    $0x4,%rax
  7f6a5e:	mov    %rax,%r12
  7f6a61:	movzwl (%rcx),%eax
  7f6a64:	mov    %r12,0x28(%rsp)
  7f6a69:	mov    %eax,%r13d
  7f6a6c:	jmp    *0x0(%rbp,%r13,8)
  7f6a71:	mov    0x1c0(%rdx),%rdx
  7f6a78:	mov    0x98(%rcx),%rax
  7f6a7f:	test   %rax,%rax
  7f6a82:	lea    -0x42129b(%rip),%rcx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7f6a89:	cmovne %rax,%rcx
  7f6a8d:	lea    -0x428c44(%rip),%rsi        # 3cde50 <MVM_running_threads_context@@Base+0x38de28>
  7f6a94:	jmp    7ea3ac <MVM_interp_run@@Base+0x54c>
  7f6a99:	nopl   0x0(%rax)
  7f6aa0:	mov    0x30(%rsp),%rax
  7f6aa5:	movzwl (%r12),%ecx
  7f6aaa:	mov    (%rax,%rcx,8),%rax
  7f6aae:	mov    0x10(%rax),%rcx
  7f6ab2:	mov    0x10(%rcx),%rdx
  7f6ab6:	cmpl   $0x20,0x1c8(%rdx)
  7f6abd:	jne    7f6af1 <MVM_interp_run@@Base+0xcc91>
  7f6abf:	testb  $0x1,0xc(%rax)
  7f6ac3:	jne    7f6af1 <MVM_interp_run@@Base+0xcc91>
  7f6ac5:	mov    0x20(%rax),%rdi
  7f6ac9:	vzeroupper
  7f6acc:	call   9ccfe0 <uv_cond_broadcast@plt>
  7f6ad1:	mov    0x28(%rsp),%rax
  7f6ad6:	lea    0x2(%rax),%rcx
  7f6ada:	add    $0x4,%rax
  7f6ade:	mov    %rax,%r12
  7f6ae1:	movzwl (%rcx),%eax
  7f6ae4:	mov    %r12,0x28(%rsp)
  7f6ae9:	mov    %eax,%r13d
  7f6aec:	jmp    *0x0(%rbp,%r13,8)
  7f6af1:	mov    0x1c0(%rdx),%rdx
  7f6af8:	mov    0x98(%rcx),%rax
  7f6aff:	test   %rax,%rax
  7f6b02:	lea    -0x42131b(%rip),%rcx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7f6b09:	cmovne %rax,%rcx
  7f6b0d:	lea    -0x428d16(%rip),%rsi        # 3cddfe <MVM_running_threads_context@@Base+0x38ddd6>
  7f6b14:	jmp    7ea3ac <MVM_interp_run@@Base+0x54c>
  7f6b19:	mov    0x30(%rsp),%rax
  7f6b1e:	movzwl 0x2(%r12),%ecx
  7f6b24:	mov    (%rax,%rcx,8),%rsi
  7f6b28:	mov    0x10(%rsi),%rax
  7f6b2c:	mov    0x10(%rax),%rcx
  7f6b30:	cmpl   $0x22,0x1c8(%rcx)
  7f6b37:	jne    7f6b4f <MVM_interp_run@@Base+0xccef>
  7f6b39:	testb  $0x1,0xc(%rsi)
  7f6b3d:	jne    7f6b4f <MVM_interp_run@@Base+0xccef>
  7f6b3f:	mov    %r15,%rdi
  7f6b42:	vzeroupper
  7f6b45:	call   9d09f0 <MVM_concblockingqueue_poll@plt>
  7f6b4a:	jmp    7f708f <MVM_interp_run@@Base+0xd22f>
  7f6b4f:	mov    0x1c0(%rcx),%rdx
  7f6b56:	mov    0x98(%rax),%rax
  7f6b5d:	test   %rax,%rax
  7f6b60:	lea    -0x421379(%rip),%rcx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7f6b67:	cmovne %rax,%rcx
  7f6b6b:	lea    -0x428ee7(%rip),%rsi        # 3cdc8b <MVM_running_threads_context@@Base+0x38dc63>
  7f6b72:	jmp    7ea3ac <MVM_interp_run@@Base+0x54c>
  7f6b77:	lea    -0x5a1a37(%rip),%rsi        # 255147 <MVM_running_threads_context@@Base+0x21511f>
  7f6b7e:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f6b83:	mov    0x30(%rsp),%rax
  7f6b88:	movzwl 0x2(%r12),%ecx
  7f6b8e:	mov    (%rax,%rcx,8),%rsi
  7f6b92:	mov    0x10(%rsi),%rax
  7f6b96:	mov    0x10(%rax),%rcx
  7f6b9a:	testb  $0x1,0xc(%rsi)
  7f6b9e:	jne    7f6bbe <MVM_interp_run@@Base+0xcd5e>
  7f6ba0:	cmpl   $0x10,0x1c8(%rcx)
  7f6ba7:	jne    7f6bbe <MVM_interp_run@@Base+0xcd5e>
  7f6ba9:	mov    %r15,%rdi
  7f6bac:	mov    $0x3,%edx
  7f6bb1:	vzeroupper
  7f6bb4:	call   9d0450 <MVM_context_apply_traversal@plt>
  7f6bb9:	jmp    7f708f <MVM_interp_run@@Base+0xd22f>
  7f6bbe:	mov    0x1c0(%rcx),%rdx
  7f6bc5:	mov    0x98(%rax),%rax
  7f6bcc:	test   %rax,%rax
  7f6bcf:	lea    -0x4213e8(%rip),%rcx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7f6bd6:	cmovne %rax,%rcx
  7f6bda:	lea    -0x42924d(%rip),%rsi        # 3cd994 <MVM_running_threads_context@@Base+0x38d96c>
  7f6be1:	xor    %eax,%eax
  7f6be3:	mov    %r15,%rdi
  7f6be6:	vzeroupper
  7f6be9:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7f6bee:	mov    0x30(%rsp),%rax
  7f6bf3:	movzwl 0x2(%r12),%ecx
  7f6bf9:	mov    (%rax,%rcx,8),%rsi
  7f6bfd:	mov    0x10(%rsi),%rax
  7f6c01:	mov    0x10(%rax),%rcx
  7f6c05:	testb  $0x1,0xc(%rsi)
  7f6c09:	jne    7f6c29 <MVM_interp_run@@Base+0xcdc9>
  7f6c0b:	cmpl   $0x10,0x1c8(%rcx)
  7f6c12:	jne    7f6c29 <MVM_interp_run@@Base+0xcdc9>
  7f6c14:	mov    %r15,%rdi
  7f6c17:	mov    $0x4,%edx
  7f6c1c:	vzeroupper
  7f6c1f:	call   9d0450 <MVM_context_apply_traversal@plt>
  7f6c24:	jmp    7f708f <MVM_interp_run@@Base+0xd22f>
  7f6c29:	mov    0x1c0(%rcx),%rdx
  7f6c30:	mov    0x98(%rax),%rax
  7f6c37:	test   %rax,%rax
  7f6c3a:	lea    -0x421453(%rip),%rcx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7f6c41:	cmovne %rax,%rcx
  7f6c45:	lea    -0x429311(%rip),%rsi        # 3cd93b <MVM_running_threads_context@@Base+0x38d913>
  7f6c4c:	xor    %eax,%eax
  7f6c4e:	mov    %r15,%rdi
  7f6c51:	vzeroupper
  7f6c54:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7f6c59:	mov    0x30(%rsp),%rax
  7f6c5e:	movzwl 0x2(%r12),%ecx
  7f6c64:	mov    (%rax,%rcx,8),%rsi
  7f6c68:	movzwl 0x4(%r12),%ecx
  7f6c6e:	mov    (%rax,%rcx,8),%rdx
  7f6c72:	movzwl 0x6(%r12),%ecx
  7f6c78:	mov    (%rax,%rcx,8),%rcx
  7f6c7c:	movzwl 0x8(%r12),%edi
  7f6c82:	mov    (%rax,%rdi,8),%r8
  7f6c86:	movzwl 0xa(%r12),%edi
  7f6c8c:	mov    (%rax,%rdi,8),%r9
  7f6c90:	mov    %r15,%rdi
  7f6c93:	vzeroupper
  7f6c96:	call   9d0a00 <MVM_io_timer_create@plt>
  7f6c9b:	jmp    7f46a5 <MVM_interp_run@@Base+0xa845>
  7f6ca0:	mov    0x30(%rsp),%rax
  7f6ca5:	movzwl (%r12),%ecx
  7f6caa:	mov    (%rax,%rcx,8),%rsi
  7f6cae:	xor    %eax,%eax
  7f6cb0:	mov    %eax,%ecx
  7f6cb2:	mov    %r15,%rdi
  7f6cb5:	mov    %rcx,%rdx
  7f6cb8:	vzeroupper
  7f6cbb:	call   9d0a10 <MVM_io_eventloop_cancel_work@plt>
  7f6cc0:	mov    0x28(%rsp),%rax
  7f6cc5:	lea    0x2(%rax),%rcx
  7f6cc9:	add    $0x4,%rax
  7f6ccd:	mov    %rax,%r12
  7f6cd0:	movzwl (%rcx),%eax
  7f6cd3:	mov    %r12,0x28(%rsp)
  7f6cd8:	mov    %eax,%r13d
  7f6cdb:	jmp    *0x0(%rbp,%r13,8)
  7f6ce0:	mov    0x30(%rsp),%rax
  7f6ce5:	movzwl 0x2(%r12),%ecx
  7f6ceb:	mov    (%rax,%rcx,8),%rsi
  7f6cef:	movzwl 0x4(%r12),%ecx
  7f6cf5:	mov    (%rax,%rcx,8),%rdx
  7f6cf9:	movzwl 0x6(%r12),%ecx
  7f6cff:	mov    (%rax,%rcx,8),%rcx
  7f6d03:	movzwl 0x8(%r12),%edi
  7f6d09:	mov    (%rax,%rdi,8),%r8
  7f6d0d:	movzwl 0xa(%r12),%edi
  7f6d13:	mov    (%rax,%rdi,8),%r9
  7f6d17:	movzwl 0xc(%r12),%edi
  7f6d1d:	mov    (%rax,%rdi,8),%rax
  7f6d21:	mov    %rsp,%rdi
  7f6d24:	mov    %rax,(%rdi)
  7f6d27:	mov    %r15,%rdi
  7f6d2a:	vzeroupper
  7f6d2d:	call   9d0a20 <MVM_io_signal_handle@plt>
  7f6d32:	mov    0x30(%rsp),%rcx
  7f6d37:	mov    0x28(%rsp),%rdx
  7f6d3c:	movzwl (%rdx),%edx
  7f6d3f:	mov    %rax,(%rcx,%rdx,8)
  7f6d43:	mov    0x28(%rsp),%rax
  7f6d48:	lea    0xe(%rax),%rcx
  7f6d4c:	add    $0x10,%rax
  7f6d50:	mov    %rax,%r12
  7f6d53:	movzwl (%rcx),%eax
  7f6d56:	mov    %r12,0x28(%rsp)
  7f6d5b:	mov    %eax,%r13d
  7f6d5e:	jmp    *0x0(%rbp,%r13,8)
  7f6d63:	mov    0x30(%rsp),%rax
  7f6d68:	movzwl 0x2(%r12),%ecx
  7f6d6e:	mov    (%rax,%rcx,8),%rsi
  7f6d72:	movzwl 0x4(%r12),%ecx
  7f6d78:	mov    (%rax,%rcx,8),%rdx
  7f6d7c:	movzwl 0x6(%r12),%ecx
  7f6d82:	mov    (%rax,%rcx,8),%rcx
  7f6d86:	movzwl 0x8(%r12),%edi
  7f6d8c:	mov    (%rax,%rdi,8),%r8
  7f6d90:	mov    %r15,%rdi
  7f6d93:	vzeroupper
  7f6d96:	call   9d0a30 <MVM_io_file_watch@plt>
  7f6d9b:	jmp    7f73a5 <MVM_interp_run@@Base+0xd545>
  7f6da0:	mov    0x30(%rsp),%rax
  7f6da5:	movzwl 0x2(%r12),%ecx
  7f6dab:	mov    (%rax,%rcx,8),%rsi
  7f6daf:	movzwl 0x4(%r12),%ecx
  7f6db5:	mov    (%rax,%rcx,8),%rdx
  7f6db9:	movzwl 0x6(%r12),%ecx
  7f6dbf:	mov    (%rax,%rcx,8),%rcx
  7f6dc3:	movzwl 0x8(%r12),%edi
  7f6dc9:	mov    (%rax,%rdi,8),%r8
  7f6dcd:	movzwl 0xa(%r12),%edi
  7f6dd3:	mov    (%rax,%rdi,8),%r9
  7f6dd7:	mov    %r15,%rdi
  7f6dda:	vzeroupper
  7f6ddd:	call   9d0a40 <MVM_io_socket_connect_async@plt>
  7f6de2:	jmp    7f46a5 <MVM_interp_run@@Base+0xa845>
  7f6de7:	mov    0x30(%rsp),%rax
  7f6dec:	movzwl 0x2(%r12),%ecx
  7f6df2:	mov    (%rax,%rcx,8),%rsi
  7f6df6:	movzwl 0x4(%r12),%ecx
  7f6dfc:	mov    (%rax,%rcx,8),%rdx
  7f6e00:	movzwl 0x6(%r12),%ecx
  7f6e06:	mov    (%rax,%rcx,8),%rcx
  7f6e0a:	movzwl 0x8(%r12),%edi
  7f6e10:	mov    (%rax,%rdi,8),%r8
  7f6e14:	movzwl 0xa(%r12),%edi
  7f6e1a:	mov    (%rax,%rdi,8),%r9d
  7f6e1e:	movzwl 0xc(%r12),%edi
  7f6e24:	mov    (%rax,%rdi,8),%rax
  7f6e28:	mov    %rsp,%rdi
  7f6e2b:	mov    %rax,(%rdi)
  7f6e2e:	mov    %r15,%rdi
  7f6e31:	vzeroupper
  7f6e34:	call   9d0a50 <MVM_io_socket_listen_async@plt>
  7f6e39:	jmp    7f6d32 <MVM_interp_run@@Base+0xced2>
  7f6e3e:	mov    0x30(%rsp),%rax
  7f6e43:	movzwl 0x2(%r12),%ecx
  7f6e49:	mov    (%rax,%rcx,8),%rsi
  7f6e4d:	movzwl 0x4(%r12),%ecx
  7f6e53:	mov    (%rax,%rcx,8),%rdx
  7f6e57:	movzwl 0x6(%r12),%ecx
  7f6e5d:	mov    (%rax,%rcx,8),%rcx
  7f6e61:	movzwl 0x8(%r12),%edi
  7f6e67:	mov    (%rax,%rdi,8),%r8
  7f6e6b:	movzwl 0xa(%r12),%edi
  7f6e71:	mov    (%rax,%rdi,8),%r9
  7f6e75:	mov    %r15,%rdi
  7f6e78:	vzeroupper
  7f6e7b:	call   9d0a60 <MVM_io_write_bytes_async@plt>
  7f6e80:	jmp    7f46a5 <MVM_interp_run@@Base+0xa845>
  7f6e85:	mov    0x30(%rsp),%rax
  7f6e8a:	movzwl 0x2(%r12),%ecx
  7f6e90:	mov    (%rax,%rcx,8),%rsi
  7f6e94:	movzwl 0x4(%r12),%ecx
  7f6e9a:	mov    (%rax,%rcx,8),%rdx
  7f6e9e:	movzwl 0x6(%r12),%ecx
  7f6ea4:	mov    (%rax,%rcx,8),%rcx
  7f6ea8:	movzwl 0x8(%r12),%edi
  7f6eae:	mov    (%rax,%rdi,8),%r8
  7f6eb2:	movzwl 0xa(%r12),%edi
  7f6eb8:	mov    (%rax,%rdi,8),%r9
  7f6ebc:	mov    %r15,%rdi
  7f6ebf:	vzeroupper
  7f6ec2:	call   9d0a70 <MVM_io_read_bytes_async@plt>
  7f6ec7:	jmp    7f46a5 <MVM_interp_run@@Base+0xa845>
  7f6ecc:	mov    0x1a8(%r15),%rax
  7f6ed3:	mov    0x30(%rax),%rax
  7f6ed7:	mov    %r12,%rcx
  7f6eda:	sub    0x48(%rsp),%rcx
  7f6edf:	add    $0xfffffffffffffffe,%rcx
  7f6ee3:	movzbl 0x34(%rax),%edx
  7f6ee7:	sarx   %rdx,%rcx,%rcx
  7f6eec:	mov    0x28(%rax),%rax
  7f6ef0:	mov    %ecx,%ecx
  7f6ef2:	lea    (%rax,%rcx,8),%rsi
  7f6ef6:	mov    (%rax,%rcx,8),%rax
  7f6efa:	mov    0x30(%rsp),%rcx
  7f6eff:	movzwl 0x2(%r12),%edx
  7f6f05:	mov    (%rcx,%rdx,8),%rdx
  7f6f09:	mov    %r15,%rdi
  7f6f0c:	vzeroupper
  7f6f0f:	call   *(%rax)
  7f6f11:	jmp    7f708f <MVM_interp_run@@Base+0xd22f>
  7f6f16:	cs nopw 0x0(%rax,%rax,1)
  7f6f20:	mov    0x30(%rsp),%rax
  7f6f25:	movzwl 0x2(%r12),%ecx
  7f6f2b:	mov    (%rax,%rcx,8),%rdx
  7f6f2f:	mov    0x1a8(%r15),%rax
  7f6f36:	mov    %rax,0xa0(%rsp)
  7f6f3e:	movq   $0x0,0xb8(%rsp)
  7f6f4a:	movw   $0x0,0xc2(%rsp)
  7f6f54:	movb   $0x0,0xc4(%rsp)
  7f6f5c:	movl   $0xfffffffe,0xb4(%rsp)
  7f6f67:	mov    0x60(%r15),%eax
  7f6f6b:	cmp    $0xf,%rax
  7f6f6f:	ja     7f7040 <MVM_interp_run@@Base+0xd1e0>
  7f6f75:	mov    0x70(%r15),%rsi
  7f6f79:	lea    0xa0(%rsp),%rdi
  7f6f81:	mov    %rdi,(%rsi,%rax,8)
  7f6f85:	inc    %eax
  7f6f87:	mov    %eax,0x60(%r15)
  7f6f8b:	cmp    $0xf,%eax
  7f6f8e:	ja     7f7066 <MVM_interp_run@@Base+0xd206>
  7f6f94:	mov    0x70(%r15),%rcx
  7f6f98:	mov    %eax,%esi
  7f6f9a:	lea    0xb8(%rsp),%rdi
  7f6fa2:	mov    %rdi,(%rcx,%rsi,8)
  7f6fa6:	inc    %eax
  7f6fa8:	mov    %eax,0x60(%r15)
  7f6fac:	movw   $0x1,0xc0(%rsp)
  7f6fb6:	lea    0xa0(%rsp),%rsi
  7f6fbe:	mov    %r15,%rdi
  7f6fc1:	mov    $0x8,%ecx
  7f6fc6:	vzeroupper
  7f6fc9:	call   9d0fa0 <MVM_frame_lexical_lookup_using_frame_walker@plt>
  7f6fce:	test   %rax,%rax
  7f6fd1:	je     7f7084 <MVM_interp_run@@Base+0xd224>
  7f6fd7:	mov    (%rax),%rsi
  7f6fda:	mov    0x30(%rsp),%rax
  7f6fdf:	mov    0x28(%rsp),%rcx
  7f6fe4:	movzwl (%rcx),%ecx
  7f6fe7:	mov    %rsi,(%rax,%rcx,8)
  7f6feb:	mov    0x1a8(%r15),%rax
  7f6ff2:	cmpq   $0x0,0x70(%rax)
  7f6ff7:	jne    7f70a0 <MVM_interp_run@@Base+0xd240>
  7f6ffd:	cmpl   $0x0,0x94(%rax)
  7f7004:	je     7f70a0 <MVM_interp_run@@Base+0xd240>
  7f700a:	cmpq   $0x0,0x1f0(%r15)
  7f7012:	je     7f70a0 <MVM_interp_run@@Base+0xd240>
  7f7018:	mov    %r15,%rdi
  7f701b:	call   9d0030 <MVM_spesh_log_type@plt>
  7f7020:	mov    0x28(%rsp),%rax
  7f7025:	lea    0x4(%rax),%rcx
  7f7029:	add    $0x6,%rax
  7f702d:	mov    %rax,%r12
  7f7030:	movzwl (%rcx),%eax
  7f7033:	mov    %r12,0x28(%rsp)
  7f7038:	mov    %eax,%r13d
  7f703b:	jmp    *0x0(%rbp,%r13,8)
  7f7040:	lea    0xa0(%rsp),%rsi
  7f7048:	mov    %r15,%rdi
  7f704b:	mov    %rdx,%rbx
  7f704e:	vzeroupper
  7f7051:	call   7ab120 <MVMP6str_get_str@@Base+0x970>
  7f7056:	mov    %rbx,%rdx
  7f7059:	mov    0x60(%r15),%eax
  7f705d:	cmp    $0xf,%eax
  7f7060:	jbe    7f6f94 <MVM_interp_run@@Base+0xd134>
  7f7066:	mov    %r15,%rdi
  7f7069:	lea    0xb8(%rsp),%rsi
  7f7071:	mov    %rdx,%rbx
  7f7074:	vzeroupper
  7f7077:	call   7ab120 <MVMP6str_get_str@@Base+0x970>
  7f707c:	mov    %rbx,%rdx
  7f707f:	jmp    7f6fac <MVM_interp_run@@Base+0xd14c>
  7f7084:	mov    0x10(%r15),%rax
  7f7088:	mov    0x708(%rax),%rax
  7f708f:	mov    0x30(%rsp),%rcx
  7f7094:	mov    0x28(%rsp),%rdx
  7f7099:	movzwl (%rdx),%edx
  7f709c:	mov    %rax,(%rcx,%rdx,8)
  7f70a0:	mov    0x28(%rsp),%rax
  7f70a5:	lea    0x4(%rax),%rcx
  7f70a9:	add    $0x6,%rax
  7f70ad:	mov    %rax,%r12
  7f70b0:	movzwl (%rcx),%eax
  7f70b3:	mov    %r12,0x28(%rsp)
  7f70b8:	mov    %eax,%r13d
  7f70bb:	jmp    *0x0(%rbp,%r13,8)
  7f70c0:	mov    0x10(%r15),%rax
  7f70c4:	mov    0x4c0(%rax),%r14
  7f70cb:	test   %r14,%r14
  7f70ce:	je     7f70fd <MVM_interp_run@@Base+0xd29d>
  7f70d0:	mov    0x610(%rax),%r12
  7f70d7:	mov    %r14,%rdi
  7f70da:	vzeroupper
  7f70dd:	call   7a73e0 <uv_exepath@@Base+0x90>
  7f70e2:	mov    %r15,%rdi
  7f70e5:	mov    %r12,%rsi
  7f70e8:	mov    %r14,%rdx
  7f70eb:	mov    %rax,%rcx
  7f70ee:	call   9d1600 <MVM_string_utf8_c8_decode@plt>
  7f70f3:	mov    0x28(%rsp),%r12
  7f70f8:	jmp    7f6605 <MVM_interp_run@@Base+0xc7a5>
  7f70fd:	mov    0x710(%rax),%rax
  7f7104:	jmp    7f6605 <MVM_interp_run@@Base+0xc7a5>
  7f7109:	movswq 0x2(%r12),%rax
  7f710f:	mov    0x30(%rsp),%rcx
  7f7114:	movzwl (%r12),%edx
  7f7119:	jmp    7f709c <MVM_interp_run@@Base+0xd23c>
  7f711b:	movslq 0x2(%r12),%rax
  7f7120:	mov    0x30(%rsp),%rcx
  7f7125:	movzwl (%r12),%edx
  7f712a:	mov    %rax,(%rcx,%rdx,8)
  7f712e:	mov    0x28(%rsp),%rax
  7f7133:	lea    0x6(%rax),%rcx
  7f7137:	add    $0x8,%rax
  7f713b:	mov    %rax,%r12
  7f713e:	movzwl (%rcx),%eax
  7f7141:	mov    %r12,0x28(%rsp)
  7f7146:	mov    %eax,%r13d
  7f7149:	jmp    *0x0(%rbp,%r13,8)
  7f714e:	mov    0x30(%rsp),%rax
  7f7153:	movzwl 0x2(%r12),%ecx
  7f7159:	mov    (%rax,%rcx,8),%rcx
  7f715d:	test   %rcx,%rcx
  7f7160:	je     7f71a0 <MVM_interp_run@@Base+0xd340>
  7f7162:	mov    0x10(%r15),%rdx
  7f7166:	xor    %esi,%esi
  7f7168:	cmp    0x708(%rdx),%rcx
  7f716f:	setne  %cl
  7f7172:	mov    %cl,%sil
  7f7175:	mov    %esi,%ecx
  7f7177:	movzwl (%r12),%edx
  7f717c:	mov    %rcx,(%rax,%rdx,8)
  7f7180:	mov    0x28(%rsp),%rax
  7f7185:	lea    0x4(%rax),%rcx
  7f7189:	add    $0x6,%rax
  7f718d:	mov    %rax,%r12
  7f7190:	movzwl (%rcx),%eax
  7f7193:	mov    %r12,0x28(%rsp)
  7f7198:	mov    %eax,%r13d
  7f719b:	jmp    *0x0(%rbp,%r13,8)
  7f71a0:	xor    %ecx,%ecx
  7f71a2:	movzwl (%r12),%edx
  7f71a7:	mov    %rcx,(%rax,%rdx,8)
  7f71ab:	mov    0x28(%rsp),%rax
  7f71b0:	lea    0x4(%rax),%rcx
  7f71b4:	add    $0x6,%rax
  7f71b8:	mov    %rax,%r12
  7f71bb:	movzwl (%rcx),%eax
  7f71be:	mov    %r12,0x28(%rsp)
  7f71c3:	mov    %eax,%r13d
  7f71c6:	jmp    *0x0(%rbp,%r13,8)
  7f71cb:	mov    0x1a8(%r15),%rbx
  7f71d2:	mov    0x38(%rsp),%rsi
  7f71d7:	mov    0x2(%r12),%eax
  7f71dc:	mov    0x70(%rsi),%rcx
  7f71e0:	mov    (%rcx,%rax,8),%rdx
  7f71e4:	test   %rdx,%rdx
  7f71e7:	jne    7f71f9 <MVM_interp_run@@Base+0xd399>
  7f71e9:	mov    %eax,%edx
  7f71eb:	mov    %r15,%rdi
  7f71ee:	vzeroupper
  7f71f1:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7f71f6:	mov    %rax,%rdx
  7f71f9:	mov    %rbx,%rsi
  7f71fc:	add    $0x40,%rsi
  7f7200:	mov    %r15,%rdi
  7f7203:	xor    %ecx,%ecx
  7f7205:	vzeroupper
  7f7208:	call   9cfc10 <MVM_args_get_named_int@plt>
  7f720d:	mov    0x28(%rsp),%rcx
  7f7212:	test   $0xff00,%edx
  7f7218:	jne    7f725c <MVM_interp_run@@Base+0xd3fc>
  7f721a:	mov    0x1a8(%r15),%rbx
  7f7221:	mov    0x38(%rsp),%rsi
  7f7226:	mov    0x6(%rcx),%eax
  7f7229:	mov    0x70(%rsi),%rcx
  7f722d:	mov    (%rcx,%rax,8),%rdx
  7f7231:	test   %rdx,%rdx
  7f7234:	jne    7f7243 <MVM_interp_run@@Base+0xd3e3>
  7f7236:	mov    %eax,%edx
  7f7238:	mov    %r15,%rdi
  7f723b:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7f7240:	mov    %rax,%rdx
  7f7243:	mov    %rbx,%rsi
  7f7246:	add    $0x40,%rsi
  7f724a:	mov    %r15,%rdi
  7f724d:	mov    $0x1,%ecx
  7f7252:	call   9cfc10 <MVM_args_get_named_int@plt>
  7f7257:	mov    0x28(%rsp),%rcx
  7f725c:	mov    0x30(%rsp),%rdx
  7f7261:	movzwl (%rcx),%ecx
  7f7264:	mov    %rax,(%rdx,%rcx,8)
  7f7268:	mov    0x28(%rsp),%rax
  7f726d:	lea    0xa(%rax),%rcx
  7f7271:	add    $0xc,%rax
  7f7275:	mov    %rax,%r12
  7f7278:	movzwl (%rcx),%eax
  7f727b:	mov    %r12,0x28(%rsp)
  7f7280:	mov    %eax,%r13d
  7f7283:	jmp    *0x0(%rbp,%r13,8)
  7f7288:	mov    0x1a8(%r15),%rbx
  7f728f:	mov    0x38(%rsp),%rsi
  7f7294:	mov    0x2(%r12),%eax
  7f7299:	mov    0x70(%rsi),%rcx
  7f729d:	mov    (%rcx,%rax,8),%rdx
  7f72a1:	test   %rdx,%rdx
  7f72a4:	jne    7f72b6 <MVM_interp_run@@Base+0xd456>
  7f72a6:	mov    %eax,%edx
  7f72a8:	mov    %r15,%rdi
  7f72ab:	vzeroupper
  7f72ae:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7f72b3:	mov    %rax,%rdx
  7f72b6:	mov    %rbx,%rsi
  7f72b9:	add    $0x40,%rsi
  7f72bd:	mov    %r15,%rdi
  7f72c0:	xor    %ecx,%ecx
  7f72c2:	vzeroupper
  7f72c5:	call   9cfc20 <MVM_args_get_named_num@plt>
  7f72ca:	mov    0x28(%rsp),%rcx
  7f72cf:	test   $0xff00,%edx
  7f72d5:	jne    7f725c <MVM_interp_run@@Base+0xd3fc>
  7f72d7:	mov    0x1a8(%r15),%rbx
  7f72de:	mov    0x38(%rsp),%rsi
  7f72e3:	mov    0x6(%rcx),%eax
  7f72e6:	mov    0x70(%rsi),%rcx
  7f72ea:	mov    (%rcx,%rax,8),%rdx
  7f72ee:	test   %rdx,%rdx
  7f72f1:	jne    7f7300 <MVM_interp_run@@Base+0xd4a0>
  7f72f3:	mov    %eax,%edx
  7f72f5:	mov    %r15,%rdi
  7f72f8:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7f72fd:	mov    %rax,%rdx
  7f7300:	mov    %rbx,%rsi
  7f7303:	add    $0x40,%rsi
  7f7307:	mov    %r15,%rdi
  7f730a:	mov    $0x1,%ecx
  7f730f:	call   9cfc20 <MVM_args_get_named_num@plt>
  7f7314:	jmp    7f7257 <MVM_interp_run@@Base+0xd3f7>
  7f7319:	mov    0x1a8(%r15),%rbx
  7f7320:	mov    0x38(%rsp),%rsi
  7f7325:	mov    0x2(%r12),%eax
  7f732a:	mov    0x70(%rsi),%rcx
  7f732e:	mov    (%rcx,%rax,8),%rdx
  7f7332:	test   %rdx,%rdx
  7f7335:	jne    7f7347 <MVM_interp_run@@Base+0xd4e7>
  7f7337:	mov    %eax,%edx
  7f7339:	mov    %r15,%rdi
  7f733c:	vzeroupper
  7f733f:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7f7344:	mov    %rax,%rdx
  7f7347:	mov    %rbx,%rsi
  7f734a:	add    $0x40,%rsi
  7f734e:	mov    %r15,%rdi
  7f7351:	xor    %ecx,%ecx
  7f7353:	vzeroupper
  7f7356:	call   9cfc30 <MVM_args_get_named_str@plt>
  7f735b:	test   $0xff00,%edx
  7f7361:	jne    7f73a5 <MVM_interp_run@@Base+0xd545>
  7f7363:	mov    0x1a8(%r15),%rbx
  7f736a:	mov    0x38(%rsp),%rsi
  7f736f:	mov    0x28(%rsp),%rax
  7f7374:	mov    0x6(%rax),%eax
  7f7377:	mov    0x70(%rsi),%rcx
  7f737b:	mov    (%rcx,%rax,8),%rdx
  7f737f:	test   %rdx,%rdx
  7f7382:	jne    7f7391 <MVM_interp_run@@Base+0xd531>
  7f7384:	mov    %eax,%edx
  7f7386:	mov    %r15,%rdi
  7f7389:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7f738e:	mov    %rax,%rdx
  7f7391:	mov    %rbx,%rsi
  7f7394:	add    $0x40,%rsi
  7f7398:	mov    %r15,%rdi
  7f739b:	mov    $0x1,%ecx
  7f73a0:	call   9cfc30 <MVM_args_get_named_str@plt>
  7f73a5:	mov    0x30(%rsp),%rcx
  7f73aa:	mov    0x28(%rsp),%rdx
  7f73af:	movzwl (%rdx),%edx
  7f73b2:	mov    %rax,(%rcx,%rdx,8)
  7f73b6:	mov    0x28(%rsp),%rax
  7f73bb:	lea    0xa(%rax),%rcx
  7f73bf:	add    $0xc,%rax
  7f73c3:	mov    %rax,%r12
  7f73c6:	movzwl (%rcx),%eax
  7f73c9:	mov    %r12,0x28(%rsp)
  7f73ce:	mov    %eax,%r13d
  7f73d1:	jmp    *0x0(%rbp,%r13,8)
  7f73d6:	mov    0x1a8(%r15),%rbx
  7f73dd:	mov    0x38(%rsp),%rsi
  7f73e2:	mov    0x2(%r12),%eax
  7f73e7:	mov    0x70(%rsi),%rcx
  7f73eb:	mov    (%rcx,%rax,8),%rdx
  7f73ef:	test   %rdx,%rdx
  7f73f2:	jne    7f7404 <MVM_interp_run@@Base+0xd5a4>
  7f73f4:	mov    %eax,%edx
  7f73f6:	mov    %r15,%rdi
  7f73f9:	vzeroupper
  7f73fc:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7f7401:	mov    %rax,%rdx
  7f7404:	mov    %rbx,%rsi
  7f7407:	add    $0x40,%rsi
  7f740b:	mov    %r15,%rdi
  7f740e:	xor    %ecx,%ecx
  7f7410:	vzeroupper
  7f7413:	call   9cfc00 <MVM_args_get_named_obj@plt>
  7f7418:	test   $0xff00,%edx
  7f741e:	jne    7f73a5 <MVM_interp_run@@Base+0xd545>
  7f7420:	mov    0x1a8(%r15),%rbx
  7f7427:	mov    0x38(%rsp),%rsi
  7f742c:	mov    0x28(%rsp),%rax
  7f7431:	mov    0x6(%rax),%eax
  7f7434:	mov    0x70(%rsi),%rcx
  7f7438:	mov    (%rcx,%rax,8),%rdx
  7f743c:	test   %rdx,%rdx
  7f743f:	jne    7f744e <MVM_interp_run@@Base+0xd5ee>
  7f7441:	mov    %eax,%edx
  7f7443:	mov    %r15,%rdi
  7f7446:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7f744b:	mov    %rax,%rdx
  7f744e:	mov    %rbx,%rsi
  7f7451:	add    $0x40,%rsi
  7f7455:	mov    %r15,%rdi
  7f7458:	mov    $0x1,%ecx
  7f745d:	call   9cfc00 <MVM_args_get_named_obj@plt>
  7f7462:	jmp    7f73a5 <MVM_interp_run@@Base+0xd545>
  7f7467:	nopw   0x0(%rax,%rax,1)
  7f7470:	mov    0x1a8(%r15),%rbx
  7f7477:	mov    0x38(%rsp),%rsi
  7f747c:	mov    0x2(%r12),%eax
  7f7481:	mov    0x70(%rsi),%rcx
  7f7485:	mov    (%rcx,%rax,8),%rdx
  7f7489:	test   %rdx,%rdx
  7f748c:	jne    7f749e <MVM_interp_run@@Base+0xd63e>
  7f748e:	mov    %eax,%edx
  7f7490:	mov    %r15,%rdi
  7f7493:	vzeroupper
  7f7496:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7f749b:	mov    %rax,%rdx
  7f749e:	mov    %rbx,%rsi
  7f74a1:	add    $0x40,%rsi
  7f74a5:	mov    %r15,%rdi
  7f74a8:	xor    %ecx,%ecx
  7f74aa:	vzeroupper
  7f74ad:	call   9cfc10 <MVM_args_get_named_int@plt>
  7f74b2:	test   $0xff00,%edx
  7f74b8:	jne    7f7501 <MVM_interp_run@@Base+0xd6a1>
  7f74ba:	mov    0x1a8(%r15),%rbx
  7f74c1:	mov    0x38(%rsp),%rsi
  7f74c6:	mov    0x28(%rsp),%rax
  7f74cb:	mov    0x6(%rax),%eax
  7f74ce:	mov    0x70(%rsi),%rcx
  7f74d2:	mov    (%rcx,%rax,8),%rdx
  7f74d6:	test   %rdx,%rdx
  7f74d9:	jne    7f74e8 <MVM_interp_run@@Base+0xd688>
  7f74db:	mov    %eax,%edx
  7f74dd:	mov    %r15,%rdi
  7f74e0:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7f74e5:	mov    %rax,%rdx
  7f74e8:	mov    %rbx,%rsi
  7f74eb:	add    $0x40,%rsi
  7f74ef:	mov    %r15,%rdi
  7f74f2:	xor    %ecx,%ecx
  7f74f4:	call   9cfc10 <MVM_args_get_named_int@plt>
  7f74f9:	test   $0xff00,%edx
  7f74ff:	je     7f7533 <MVM_interp_run@@Base+0xd6d3>
  7f7501:	mov    0x30(%rsp),%rcx
  7f7506:	mov    0x28(%rsp),%rdx
  7f750b:	movzwl (%rdx),%edx
  7f750e:	mov    %rax,(%rcx,%rdx,8)
  7f7512:	mov    0x28(%rsp),%rax
  7f7517:	mov    0xa(%rax),%eax
  7f751a:	add    0x48(%rsp),%rax
  7f751f:	lea    0x2(%rax),%r12
  7f7523:	movzwl (%rax),%eax
  7f7526:	mov    %r12,0x28(%rsp)
  7f752b:	mov    %eax,%r13d
  7f752e:	jmp    *0x0(%rbp,%r13,8)
  7f7533:	mov    0x28(%rsp),%rax
  7f7538:	add    $0xe,%rax
  7f753c:	lea    0x2(%rax),%r12
  7f7540:	movzwl (%rax),%eax
  7f7543:	mov    %r12,0x28(%rsp)
  7f7548:	mov    %eax,%r13d
  7f754b:	jmp    *0x0(%rbp,%r13,8)
  7f7550:	mov    0x1a8(%r15),%rbx
  7f7557:	mov    0x38(%rsp),%rsi
  7f755c:	mov    0x2(%r12),%eax
  7f7561:	mov    0x70(%rsi),%rcx
  7f7565:	mov    (%rcx,%rax,8),%rdx
  7f7569:	test   %rdx,%rdx
  7f756c:	jne    7f757e <MVM_interp_run@@Base+0xd71e>
  7f756e:	mov    %eax,%edx
  7f7570:	mov    %r15,%rdi
  7f7573:	vzeroupper
  7f7576:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7f757b:	mov    %rax,%rdx
  7f757e:	mov    %rbx,%rsi
  7f7581:	add    $0x40,%rsi
  7f7585:	mov    %r15,%rdi
  7f7588:	xor    %ecx,%ecx
  7f758a:	vzeroupper
  7f758d:	call   9cfc20 <MVM_args_get_named_num@plt>
  7f7592:	test   $0xff00,%edx
  7f7598:	jne    7f75fe <MVM_interp_run@@Base+0xd79e>
  7f759a:	mov    0x1a8(%r15),%rbx
  7f75a1:	mov    0x38(%rsp),%rsi
  7f75a6:	mov    0x28(%rsp),%rax
  7f75ab:	mov    0x6(%rax),%eax
  7f75ae:	mov    0x70(%rsi),%rcx
  7f75b2:	mov    (%rcx,%rax,8),%rdx
  7f75b6:	test   %rdx,%rdx
  7f75b9:	jne    7f75c8 <MVM_interp_run@@Base+0xd768>
  7f75bb:	mov    %eax,%edx
  7f75bd:	mov    %r15,%rdi
  7f75c0:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7f75c5:	mov    %rax,%rdx
  7f75c8:	mov    %rbx,%rsi
  7f75cb:	add    $0x40,%rsi
  7f75cf:	mov    %r15,%rdi
  7f75d2:	xor    %ecx,%ecx
  7f75d4:	call   9cfc20 <MVM_args_get_named_num@plt>
  7f75d9:	test   $0xff00,%edx
  7f75df:	jne    7f75fe <MVM_interp_run@@Base+0xd79e>
  7f75e1:	mov    0x28(%rsp),%rax
  7f75e6:	add    $0xe,%rax
  7f75ea:	lea    0x2(%rax),%r12
  7f75ee:	movzwl (%rax),%eax
  7f75f1:	mov    %r12,0x28(%rsp)
  7f75f6:	mov    %eax,%r13d
  7f75f9:	jmp    *0x0(%rbp,%r13,8)
  7f75fe:	mov    0x30(%rsp),%rcx
  7f7603:	mov    0x28(%rsp),%rdx
  7f7608:	movzwl (%rdx),%edx
  7f760b:	mov    %rax,(%rcx,%rdx,8)
  7f760f:	mov    0x28(%rsp),%rax
  7f7614:	mov    0xa(%rax),%eax
  7f7617:	add    0x48(%rsp),%rax
  7f761c:	lea    0x2(%rax),%r12
  7f7620:	movzwl (%rax),%eax
  7f7623:	mov    %r12,0x28(%rsp)
  7f7628:	mov    %eax,%r13d
  7f762b:	jmp    *0x0(%rbp,%r13,8)
  7f7630:	mov    0x1a8(%r15),%rbx
  7f7637:	mov    0x38(%rsp),%rsi
  7f763c:	mov    0x2(%r12),%eax
  7f7641:	mov    0x70(%rsi),%rcx
  7f7645:	mov    (%rcx,%rax,8),%rdx
  7f7649:	test   %rdx,%rdx
  7f764c:	jne    7f765e <MVM_interp_run@@Base+0xd7fe>
  7f764e:	mov    %eax,%edx
  7f7650:	mov    %r15,%rdi
  7f7653:	vzeroupper
  7f7656:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7f765b:	mov    %rax,%rdx
  7f765e:	mov    %rbx,%rsi
  7f7661:	add    $0x40,%rsi
  7f7665:	mov    %r15,%rdi
  7f7668:	xor    %ecx,%ecx
  7f766a:	vzeroupper
  7f766d:	call   9cfc30 <MVM_args_get_named_str@plt>
  7f7672:	test   $0xff00,%edx
  7f7678:	jne    7f75fe <MVM_interp_run@@Base+0xd79e>
  7f767a:	mov    0x1a8(%r15),%rbx
  7f7681:	mov    0x38(%rsp),%rsi
  7f7686:	mov    0x28(%rsp),%rax
  7f768b:	mov    0x6(%rax),%eax
  7f768e:	mov    0x70(%rsi),%rcx
  7f7692:	mov    (%rcx,%rax,8),%rdx
  7f7696:	test   %rdx,%rdx
  7f7699:	jne    7f76a8 <MVM_interp_run@@Base+0xd848>
  7f769b:	mov    %eax,%edx
  7f769d:	mov    %r15,%rdi
  7f76a0:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7f76a5:	mov    %rax,%rdx
  7f76a8:	mov    %rbx,%rsi
  7f76ab:	add    $0x40,%rsi
  7f76af:	mov    %r15,%rdi
  7f76b2:	xor    %ecx,%ecx
  7f76b4:	call   9cfc30 <MVM_args_get_named_str@plt>
  7f76b9:	jmp    7f75d9 <MVM_interp_run@@Base+0xd779>
  7f76be:	mov    0x1a8(%r15),%rbx
  7f76c5:	mov    0x38(%rsp),%rsi
  7f76ca:	mov    0x2(%r12),%eax
  7f76cf:	mov    0x70(%rsi),%rcx
  7f76d3:	mov    (%rcx,%rax,8),%rdx
  7f76d7:	test   %rdx,%rdx
  7f76da:	jne    7f76ec <MVM_interp_run@@Base+0xd88c>
  7f76dc:	mov    %eax,%edx
  7f76de:	mov    %r15,%rdi
  7f76e1:	vzeroupper
  7f76e4:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7f76e9:	mov    %rax,%rdx
  7f76ec:	mov    %rbx,%rsi
  7f76ef:	add    $0x40,%rsi
  7f76f3:	mov    %r15,%rdi
  7f76f6:	xor    %ecx,%ecx
  7f76f8:	vzeroupper
  7f76fb:	call   9cfc00 <MVM_args_get_named_obj@plt>
  7f7700:	test   $0xff00,%edx
  7f7706:	jne    7f75fe <MVM_interp_run@@Base+0xd79e>
  7f770c:	mov    0x1a8(%r15),%rbx
  7f7713:	mov    0x38(%rsp),%rsi
  7f7718:	mov    0x28(%rsp),%rax
  7f771d:	mov    0x6(%rax),%eax
  7f7720:	mov    0x70(%rsi),%rcx
  7f7724:	mov    (%rcx,%rax,8),%rdx
  7f7728:	test   %rdx,%rdx
  7f772b:	jne    7f773a <MVM_interp_run@@Base+0xd8da>
  7f772d:	mov    %eax,%edx
  7f772f:	mov    %r15,%rdi
  7f7732:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7f7737:	mov    %rax,%rdx
  7f773a:	mov    %rbx,%rsi
  7f773d:	add    $0x40,%rsi
  7f7741:	mov    %r15,%rdi
  7f7744:	xor    %ecx,%ecx
  7f7746:	call   9cfc00 <MVM_args_get_named_obj@plt>
  7f774b:	jmp    7f75d9 <MVM_interp_run@@Base+0xd779>
  7f7750:	mov    0x1a8(%r15),%rax
  7f7757:	cmpq   $0x0,0x70(%rax)
  7f775c:	je     7f7790 <MVM_interp_run@@Base+0xd930>
  7f775e:	mov    %r15,%rdi
  7f7761:	vzeroupper
  7f7764:	call   9d0a80 <MVM_spesh_osr_poll_for_result@plt>
  7f7769:	mov    0x28(%rsp),%rax
  7f776e:	lea    0x2(%rax),%r12
  7f7772:	movzwl (%rax),%eax
  7f7775:	mov    %r12,0x28(%rsp)
  7f777a:	mov    %eax,%r13d
  7f777d:	jmp    *0x0(%rbp,%r13,8)
  7f7782:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f7790:	mov    0x94(%rax),%eax
  7f7796:	test   %eax,%eax
  7f7798:	je     7f775e <MVM_interp_run@@Base+0xd8fe>
  7f779a:	mov    0x1f0(%r15),%rsi
  7f77a1:	test   %rsi,%rsi
  7f77a4:	je     7f775e <MVM_interp_run@@Base+0xd8fe>
  7f77a6:	mov    0x20(%rsi),%rcx
  7f77aa:	mov    0x28(%rsi),%edx
  7f77ad:	lea    (%rdx,%rdx,2),%rdx
  7f77b1:	movl   $0x5,(%rcx,%rdx,8)
  7f77b8:	mov    %eax,0x4(%rcx,%rdx,8)
  7f77bc:	mov    0xc0(%r15),%rax
  7f77c3:	mov    0xc8(%r15),%rdi
  7f77ca:	mov    (%rax),%eax
  7f77cc:	sub    (%rdi),%eax
  7f77ce:	add    $0xfffffffe,%eax
  7f77d1:	mov    %eax,0x8(%rcx,%rdx,8)
  7f77d5:	mov    0x28(%rsi),%eax
  7f77d8:	inc    %eax
  7f77da:	mov    %eax,0x28(%rsi)
  7f77dd:	cmp    0x2c(%rsi),%eax
  7f77e0:	jne    7f775e <MVM_interp_run@@Base+0xd8fe>
  7f77e6:	mov    %r15,%rdi
  7f77e9:	vzeroupper
  7f77ec:	call   8e9cf0 <MVM_spesh_log_new_compunit@@Base+0x1a0>
  7f77f1:	jmp    7f775e <MVM_interp_run@@Base+0xd8fe>
  7f77f6:	mov    0x30(%rsp),%rax
  7f77fb:	movzwl 0x2(%r12),%ecx
  7f7801:	mov    (%rax,%rcx,8),%rsi
  7f7805:	movzwl 0x4(%r12),%ecx
  7f780b:	mov    (%rax,%rcx,8),%rdx
  7f780f:	movzwl 0x6(%r12),%ecx
  7f7815:	mov    (%rax,%rcx,8),%rcx
  7f7819:	mov    %r15,%rdi
  7f781c:	vzeroupper
  7f781f:	call   9d0a90 <MVM_nativecall_cast@plt>
  7f7824:	jmp    7f3f83 <MVM_interp_run@@Base+0xa123>
  7f7829:	mov    0x30(%rsp),%rax
  7f782e:	movzwl 0x2(%r12),%ecx
  7f7834:	mov    (%rax,%rcx,8),%rsi
  7f7838:	movzwl 0x4(%r12),%ecx
  7f783e:	mov    (%rax,%rcx,8),%rdx
  7f7842:	movzwl 0x6(%r12),%ecx
  7f7848:	mov    (%rax,%rcx,8),%rcx
  7f784c:	movzwl 0x8(%r12),%edi
  7f7852:	mov    (%rax,%rdi,8),%r8
  7f7856:	movzwl 0xa(%r12),%edi
  7f785c:	mov    (%rax,%rdi,8),%r9
  7f7860:	movzwl 0xc(%r12),%edi
  7f7866:	mov    (%rax,%rdi,8),%rax
  7f786a:	mov    %rsp,%rdi
  7f786d:	mov    %rax,(%rdi)
  7f7870:	mov    %r15,%rdi
  7f7873:	vzeroupper
  7f7876:	call   9d0aa0 <MVM_proc_spawn_async@plt>
  7f787b:	jmp    7f6d32 <MVM_interp_run@@Base+0xced2>
  7f7880:	mov    0x30(%rsp),%rax
  7f7885:	movzwl (%r12),%ecx
  7f788a:	mov    (%rax,%rcx,8),%rcx
  7f788e:	mov    0x10(%rcx),%rdx
  7f7892:	mov    0x10(%rdx),%rdx
  7f7896:	cmpl   $0x7,0x1c8(%rdx)
  7f789d:	jne    7f78f4 <MVM_interp_run@@Base+0xda94>
  7f789f:	lea    0x1e904a(%rip),%rdx        # 9e08f0 <MVM_zig_repr_ops@@Base+0xc928>
  7f78a6:	cmp    %rdx,0x18(%rcx)
  7f78aa:	jne    7f78f4 <MVM_interp_run@@Base+0xda94>
  7f78ac:	movzwl 0x2(%r12),%edx
  7f78b2:	mov    (%rax,%rdx,8),%rax
  7f78b6:	mov    0x20(%rcx),%rcx
  7f78ba:	mov    %rax,0x10(%rcx)
  7f78be:	mov    0x8(%rcx),%rsi
  7f78c2:	xor    %eax,%eax
  7f78c4:	mov    %eax,%ecx
  7f78c6:	mov    %r15,%rdi
  7f78c9:	mov    %rcx,%rdx
  7f78cc:	vzeroupper
  7f78cf:	call   9d0a10 <MVM_io_eventloop_cancel_work@plt>
  7f78d4:	mov    0x28(%rsp),%rax
  7f78d9:	lea    0x4(%rax),%rcx
  7f78dd:	add    $0x6,%rax
  7f78e1:	mov    %rax,%r12
  7f78e4:	movzwl (%rcx),%eax
  7f78e7:	mov    %r12,0x28(%rsp)
  7f78ec:	mov    %eax,%r13d
  7f78ef:	jmp    *0x0(%rbp,%r13,8)
  7f78f4:	lea    -0x596c4c(%rip),%rsi        # 260caf <MVM_running_threads_context@@Base+0x220c87>
  7f78fb:	xor    %eax,%eax
  7f78fd:	mov    %r15,%rdi
  7f7900:	vzeroupper
  7f7903:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7f7908:	nopl   0x0(%rax,%rax,1)
  7f7910:	mov    0x30(%rsp),%rax
  7f7915:	movzwl (%r12),%ecx
  7f791a:	mov    (%rax,%rcx,8),%rsi
  7f791e:	mov    %r15,%rdi
  7f7921:	vzeroupper
  7f7924:	call   9d0ab0 <MVM_profile_start@plt>
  7f7929:	mov    0x28(%rsp),%rax
  7f792e:	lea    0x2(%rax),%rcx
  7f7932:	add    $0x4,%rax
  7f7936:	mov    %rax,%r12
  7f7939:	movzwl (%rcx),%eax
  7f793c:	mov    %r12,0x28(%rsp)
  7f7941:	mov    %eax,%r13d
  7f7944:	jmp    *0x0(%rbp,%r13,8)
  7f7949:	mov    0x10(%r15),%rax
  7f794d:	cmpl   $0x0,0xadc(%rax)
  7f7954:	je     7f796e <MVM_interp_run@@Base+0xdb0e>
  7f7956:	mov    %r15,%rdi
  7f7959:	vzeroupper
  7f795c:	call   953bf0 <MVM_profile_log_exit@@Base+0x10>
  7f7961:	mov    %r15,%rdi
  7f7964:	call   9d22c0 <MVM_profile_instrumented_end@plt>
  7f7969:	jmp    7f5c49 <MVM_interp_run@@Base+0xbde9>
  7f796e:	cmpq   $0x0,0xae0(%rax)
  7f7976:	je     7f7988 <MVM_interp_run@@Base+0xdb28>
  7f7978:	mov    %r15,%rdi
  7f797b:	vzeroupper
  7f797e:	call   9d2300 <MVM_profile_heap_end@plt>
  7f7983:	jmp    7f5c49 <MVM_interp_run@@Base+0xbde9>
  7f7988:	lea    -0x59b0d6(%rip),%rsi        # 25c8b9 <MVM_running_threads_context@@Base+0x21c891>
  7f798f:	xor    %eax,%eax
  7f7991:	mov    %r15,%rdi
  7f7994:	vzeroupper
  7f7997:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7f799c:	mov    0x30(%rsp),%rax
  7f79a1:	movzwl 0x2(%r12),%ecx
  7f79a7:	mov    (%rax,%rcx,8),%rsi
  7f79ab:	mov    %r15,%rdi
  7f79ae:	vzeroupper
  7f79b1:	call   7b75c0 <MVM_gc_object_id@@Base>
  7f79b6:	jmp    7f708f <MVM_interp_run@@Base+0xd22f>
  7f79bb:	nopl   0x0(%rax,%rax,1)
  7f79c0:	mov    0x30(%rsp),%rax
  7f79c5:	movzwl (%r12),%ecx
  7f79ca:	movzwl 0x2(%r12),%edx
  7f79d0:	xor    %edi,%edi
  7f79d2:	cmpq   $0x0,(%rax,%rdx,8)
  7f79d7:	mov    (%rax,%rcx,8),%rax
  7f79db:	setne  %cl
  7f79de:	mov    0x10(%rax),%rsi
  7f79e2:	movzwl 0x26(%rsi),%eax
  7f79e6:	and    $0xfffffff7,%eax
  7f79e9:	mov    %cl,%dil
  7f79ec:	mov    %edi,%ecx
  7f79ee:	lea    (%rax,%rcx,8),%eax
  7f79f1:	mov    %ax,0x26(%rsi)
  7f79f5:	cmpl   $0x0,(%rsi)
  7f79f8:	je     7f7a0a <MVM_interp_run@@Base+0xdbaa>
  7f79fa:	mov    %r15,%rdi
  7f79fd:	vzeroupper
  7f7a00:	call   9cd180 <MVM_sc_wb_hit_st@plt>
  7f7a05:	mov    0x28(%rsp),%r12
  7f7a0a:	lea    0x4(%r12),%rax
  7f7a0f:	add    $0x6,%r12
  7f7a13:	movzwl (%rax),%eax
  7f7a16:	mov    %r12,0x28(%rsp)
  7f7a1b:	mov    %eax,%r13d
  7f7a1e:	jmp    *0x0(%rbp,%r13,8)
  7f7a23:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f7a30:	mov    %r15,%rdi
  7f7a33:	vzeroupper
  7f7a36:	call   7abab0 <MVMP6str_get_str@@Base+0x1300>
  7f7a3b:	mov    0x28(%rsp),%rax
  7f7a40:	lea    0x2(%rax),%r12
  7f7a44:	movzwl (%rax),%eax
  7f7a47:	mov    %r12,0x28(%rsp)
  7f7a4c:	mov    %eax,%r13d
  7f7a4f:	jmp    *0x0(%rbp,%r13,8)
  7f7a54:	mov    0x30(%rsp),%rax
  7f7a59:	movzwl 0x2(%r12),%ecx
  7f7a5f:	mov    (%rax,%rcx,8),%rsi
  7f7a63:	movzwl 0x4(%r12),%ecx
  7f7a69:	mov    (%rax,%rcx,8),%rdx
  7f7a6d:	movzwl 0x6(%r12),%ecx
  7f7a73:	mov    (%rax,%rcx,8),%rcx
  7f7a77:	movzwl 0x8(%r12),%edi
  7f7a7d:	mov    (%rax,%rdi,8),%r8
  7f7a81:	mov    %r15,%rdi
  7f7a84:	vzeroupper
  7f7a87:	call   9d0ac0 <MVM_nativecall_global@plt>
  7f7a8c:	jmp    7f8e75 <MVM_interp_run@@Base+0xf015>
  7f7a91:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f7aa0:	mov    0x30(%rsp),%rax
  7f7aa5:	movzwl (%r12),%ecx
  7f7aaa:	mov    (%rax,%rcx,8),%rsi
  7f7aae:	movzwl 0x2(%r12),%ecx
  7f7ab4:	mov    (%rax,%rcx,8),%rdx
  7f7ab8:	mov    %r15,%rdi
  7f7abb:	vzeroupper
  7f7abe:	call   9d0ad0 <MVM_6model_parametric_setup@plt>
  7f7ac3:	mov    0x28(%rsp),%rax
  7f7ac8:	lea    0x4(%rax),%rcx
  7f7acc:	add    $0x6,%rax
  7f7ad0:	mov    %rax,%r12
  7f7ad3:	movzwl (%rcx),%eax
  7f7ad6:	mov    %r12,0x28(%rsp)
  7f7adb:	mov    %eax,%r13d
  7f7ade:	jmp    *0x0(%rbp,%r13,8)
  7f7ae3:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f7af0:	mov    0x30(%rsp),%rax
  7f7af5:	movzwl 0x2(%r12),%ecx
  7f7afb:	mov    (%rax,%rcx,8),%rsi
  7f7aff:	movzwl 0x4(%r12),%ecx
  7f7b05:	mov    (%rax,%rcx,8),%rdx
  7f7b09:	movzwl (%r12),%ecx
  7f7b0e:	lea    (%rax,%rcx,8),%rcx
  7f7b12:	add    $0x6,%r12
  7f7b16:	mov    %r12,0x28(%rsp)
  7f7b1b:	mov    %r15,%rdi
  7f7b1e:	vzeroupper
  7f7b21:	call   9d0ae0 <MVM_6model_parametric_parameterize@plt>
  7f7b26:	mov    0x28(%rsp),%rax
  7f7b2b:	lea    0x2(%rax),%r12
  7f7b2f:	movzwl (%rax),%eax
  7f7b32:	mov    %r12,0x28(%rsp)
  7f7b37:	mov    %eax,%r13d
  7f7b3a:	jmp    *0x0(%rbp,%r13,8)
  7f7b3f:	mov    0x30(%rsp),%rax
  7f7b44:	movzwl 0x2(%r12),%ecx
  7f7b4a:	mov    (%rax,%rcx,8),%rcx
  7f7b4e:	mov    0x10(%rcx),%rcx
  7f7b52:	testb  $0x20,0x26(%rcx)
  7f7b56:	jne    7f7b8d <MVM_interp_run@@Base+0xdd2d>
  7f7b58:	mov    $0x708,%ecx
  7f7b5d:	add    0x10(%r15),%rcx
  7f7b61:	mov    (%rcx),%rcx
  7f7b64:	movzwl (%r12),%edx
  7f7b69:	mov    %rcx,(%rax,%rdx,8)
  7f7b6d:	mov    0x28(%rsp),%rax
  7f7b72:	lea    0x4(%rax),%rcx
  7f7b76:	add    $0x6,%rax
  7f7b7a:	mov    %rax,%r12
  7f7b7d:	movzwl (%rcx),%eax
  7f7b80:	mov    %r12,0x28(%rsp)
  7f7b85:	mov    %eax,%r13d
  7f7b88:	jmp    *0x0(%rbp,%r13,8)
  7f7b8d:	add    $0x78,%rcx
  7f7b91:	mov    (%rcx),%rcx
  7f7b94:	movzwl (%r12),%edx
  7f7b99:	mov    %rcx,(%rax,%rdx,8)
  7f7b9d:	mov    0x28(%rsp),%rax
  7f7ba2:	lea    0x4(%rax),%rcx
  7f7ba6:	add    $0x6,%rax
  7f7baa:	mov    %rax,%r12
  7f7bad:	movzwl (%rcx),%eax
  7f7bb0:	mov    %r12,0x28(%rsp)
  7f7bb5:	mov    %eax,%r13d
  7f7bb8:	jmp    *0x0(%rbp,%r13,8)
  7f7bbd:	mov    0x30(%rsp),%rax
  7f7bc2:	movzwl 0x2(%r12),%ecx
  7f7bc8:	mov    (%rax,%rcx,8),%rcx
  7f7bcc:	mov    0x10(%rcx),%rcx
  7f7bd0:	testb  $0x20,0x26(%rcx)
  7f7bd4:	je     7f7c40 <MVM_interp_run@@Base+0xdde0>
  7f7bd6:	mov    0x80(%rcx),%rcx
  7f7bdd:	movzwl (%r12),%edx
  7f7be2:	mov    %rcx,(%rax,%rdx,8)
  7f7be6:	mov    0x28(%rsp),%rax
  7f7beb:	lea    0x4(%rax),%rcx
  7f7bef:	add    $0x6,%rax
  7f7bf3:	mov    %rax,%r12
  7f7bf6:	movzwl (%rcx),%eax
  7f7bf9:	mov    %r12,0x28(%rsp)
  7f7bfe:	mov    %eax,%r13d
  7f7c01:	jmp    *0x0(%rbp,%r13,8)
  7f7c06:	mov    0x30(%rsp),%rax
  7f7c0b:	movzwl 0x2(%r12),%ecx
  7f7c11:	mov    (%rax,%rcx,8),%rcx
  7f7c15:	mov    0x10(%rcx),%rcx
  7f7c19:	testb  $0x20,0x26(%rcx)
  7f7c1d:	je     7f7c40 <MVM_interp_run@@Base+0xdde0>
  7f7c1f:	movzwl 0x4(%r12),%edx
  7f7c25:	mov    (%rax,%rdx,8),%rdx
  7f7c29:	mov    0x80(%rcx),%rsi
  7f7c30:	mov    %r15,%rdi
  7f7c33:	vzeroupper
  7f7c36:	call   9cfdb0 <MVM_repr_at_pos_o@plt>
  7f7c3b:	jmp    7fa2d1 <MVM_interp_run@@Base+0x10471>
  7f7c40:	lea    -0x59463b(%rip),%rsi        # 26360c <MVM_running_threads_context@@Base+0x2235e4>
  7f7c47:	xor    %eax,%eax
  7f7c49:	mov    %r15,%rdi
  7f7c4c:	vzeroupper
  7f7c4f:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7f7c54:	mov    0x30(%rsp),%rax
  7f7c59:	movzwl 0x2(%r12),%ecx
  7f7c5f:	mov    (%rax,%rcx,8),%rsi
  7f7c63:	mov    %r15,%rdi
  7f7c66:	vzeroupper
  7f7c69:	call   9d0af0 <MVM_file_readlink@plt>
  7f7c6e:	jmp    7eaba2 <MVM_interp_run@@Base+0xd42>
  7f7c73:	mov    0x30(%rsp),%rax
  7f7c78:	movzwl 0x2(%r12),%ecx
  7f7c7e:	mov    (%rax,%rcx,8),%rcx
  7f7c82:	test   %rcx,%rcx
  7f7c85:	je     7fb08d <MVM_interp_run@@Base+0x1122d>
  7f7c8b:	testb  $0x1,0xc(%rcx)
  7f7c8f:	jne    7fb08d <MVM_interp_run@@Base+0x1122d>
  7f7c95:	mov    0x10(%rcx),%rcx
  7f7c99:	lea    0x1e91f8(%rip),%rdx        # 9e0e98 <MVM_zig_repr_ops@@Base+0xced0>
  7f7ca0:	cmp    %rdx,0x38(%rcx)
  7f7ca4:	jne    7fb08d <MVM_interp_run@@Base+0x1122d>
  7f7caa:	mov    0x10(%rcx),%rdx
  7f7cae:	cmpl   $0x25,0x1c8(%rdx)
  7f7cb5:	jne    7fb08d <MVM_interp_run@@Base+0x1122d>
  7f7cbb:	mov    0x18(%rcx),%rcx
  7f7cbf:	cmpw   $0x1,(%rcx)
  7f7cc3:	jne    7fb08d <MVM_interp_run@@Base+0x1122d>
  7f7cc9:	xor    %edx,%edx
  7f7ccb:	cmpb   $0x0,0x4(%rcx)
  7f7ccf:	sete   %cl
  7f7cd2:	mov    %cl,%dl
  7f7cd4:	mov    %edx,%ecx
  7f7cd6:	movzwl (%r12),%edx
  7f7cdb:	mov    %rcx,(%rax,%rdx,8)
  7f7cdf:	mov    0x28(%rsp),%rax
  7f7ce4:	lea    0x4(%rax),%rcx
  7f7ce8:	add    $0x6,%rax
  7f7cec:	mov    %rax,%r12
  7f7cef:	movzwl (%rcx),%eax
  7f7cf2:	mov    %r12,0x28(%rsp)
  7f7cf7:	mov    %eax,%r13d
  7f7cfa:	jmp    *0x0(%rbp,%r13,8)
  7f7cff:	mov    0x30(%rsp),%rax
  7f7d04:	movzwl 0x2(%r12),%ecx
  7f7d0a:	mov    (%rax,%rcx,8),%rcx
  7f7d0e:	test   %rcx,%rcx
  7f7d11:	je     7fb08d <MVM_interp_run@@Base+0x1122d>
  7f7d17:	testb  $0x1,0xc(%rcx)
  7f7d1b:	jne    7fb08d <MVM_interp_run@@Base+0x1122d>
  7f7d21:	mov    0x10(%rcx),%rcx
  7f7d25:	lea    0x1e916c(%rip),%rdx        # 9e0e98 <MVM_zig_repr_ops@@Base+0xced0>
  7f7d2c:	cmp    %rdx,0x38(%rcx)
  7f7d30:	jne    7fb08d <MVM_interp_run@@Base+0x1122d>
  7f7d36:	mov    0x10(%rcx),%rdx
  7f7d3a:	cmpl   $0x25,0x1c8(%rdx)
  7f7d41:	jne    7fb08d <MVM_interp_run@@Base+0x1122d>
  7f7d47:	mov    0x18(%rcx),%rcx
  7f7d4b:	xor    %edx,%edx
  7f7d4d:	cmpw   $0x2,(%rcx)
  7f7d51:	jmp    7f7ccf <MVM_interp_run@@Base+0xde6f>
  7f7d56:	mov    0x30(%rsp),%rax
  7f7d5b:	movzwl 0x2(%r12),%ecx
  7f7d61:	mov    (%rax,%rcx,8),%rcx
  7f7d65:	test   %rcx,%rcx
  7f7d68:	je     7fb08d <MVM_interp_run@@Base+0x1122d>
  7f7d6e:	testb  $0x1,0xc(%rcx)
  7f7d72:	jne    7fb08d <MVM_interp_run@@Base+0x1122d>
  7f7d78:	mov    0x10(%rcx),%rcx
  7f7d7c:	lea    0x1e9115(%rip),%rdx        # 9e0e98 <MVM_zig_repr_ops@@Base+0xced0>
  7f7d83:	cmp    %rdx,0x38(%rcx)
  7f7d87:	jne    7fb08d <MVM_interp_run@@Base+0x1122d>
  7f7d8d:	mov    0x10(%rcx),%rdx
  7f7d91:	cmpl   $0x25,0x1c8(%rdx)
  7f7d98:	jne    7fb08d <MVM_interp_run@@Base+0x1122d>
  7f7d9e:	mov    0x18(%rcx),%rcx
  7f7da2:	xor    %edx,%edx
  7f7da4:	cmpw   $0x3,(%rcx)
  7f7da8:	jmp    7f7ccf <MVM_interp_run@@Base+0xde6f>
  7f7dad:	nopl   (%rax)
  7f7db0:	mov    0x30(%rsp),%rax
  7f7db5:	movzwl (%r12),%ecx
  7f7dba:	mov    (%rax,%rcx,8),%rsi
  7f7dbe:	movzwl 0x2(%r12),%ecx
  7f7dc4:	mov    (%rax,%rcx,8),%rdx
  7f7dc8:	add    $0x4,%r12
  7f7dcc:	mov    %r12,0x28(%rsp)
  7f7dd1:	mov    0x10(%rsi),%rax
  7f7dd5:	mov    0x38(%rax),%rax
  7f7dd9:	test   %rax,%rax
  7f7ddc:	je     7fd016 <MVM_interp_run@@Base+0x131b6>
  7f7de2:	testb  $0x1,0xc(%rsi)
  7f7de6:	jne    7fd016 <MVM_interp_run@@Base+0x131b6>
  7f7dec:	mov    %r15,%rdi
  7f7def:	vzeroupper
  7f7df2:	call   *0x38(%rax)
  7f7df5:	mov    0x28(%rsp),%rax
  7f7dfa:	lea    0x2(%rax),%r12
  7f7dfe:	movzwl (%rax),%eax
  7f7e01:	mov    %r12,0x28(%rsp)
  7f7e06:	mov    %eax,%r13d
  7f7e09:	jmp    *0x0(%rbp,%r13,8)
  7f7e0e:	xchg   %ax,%ax
  7f7e10:	mov    0x30(%rsp),%rax
  7f7e15:	movzwl (%r12),%ecx
  7f7e1a:	mov    (%rax,%rcx,8),%rsi
  7f7e1e:	movzwl 0x2(%r12),%ecx
  7f7e24:	vmovsd (%rax,%rcx,8),%xmm0
  7f7e29:	add    $0x4,%r12
  7f7e2d:	mov    %r12,0x28(%rsp)
  7f7e32:	mov    0x10(%rsi),%rax
  7f7e36:	mov    0x38(%rax),%rax
  7f7e3a:	test   %rax,%rax
  7f7e3d:	je     7fd016 <MVM_interp_run@@Base+0x131b6>
  7f7e43:	testb  $0x1,0xc(%rsi)
  7f7e47:	jne    7fd016 <MVM_interp_run@@Base+0x131b6>
  7f7e4d:	mov    %r15,%rdi
  7f7e50:	vzeroupper
  7f7e53:	call   *0x48(%rax)
  7f7e56:	mov    0x28(%rsp),%rax
  7f7e5b:	lea    0x2(%rax),%r12
  7f7e5f:	movzwl (%rax),%eax
  7f7e62:	mov    %r12,0x28(%rsp)
  7f7e67:	mov    %eax,%r13d
  7f7e6a:	jmp    *0x0(%rbp,%r13,8)
  7f7e6f:	nop
  7f7e70:	mov    0x30(%rsp),%rax
  7f7e75:	movzwl (%r12),%ecx
  7f7e7a:	mov    (%rax,%rcx,8),%rsi
  7f7e7e:	movzwl 0x2(%r12),%ecx
  7f7e84:	mov    (%rax,%rcx,8),%rdx
  7f7e88:	add    $0x4,%r12
  7f7e8c:	mov    %r12,0x28(%rsp)
  7f7e91:	mov    0x10(%rsi),%rax
  7f7e95:	mov    0x38(%rax),%rax
  7f7e99:	test   %rax,%rax
  7f7e9c:	je     7fd016 <MVM_interp_run@@Base+0x131b6>
  7f7ea2:	testb  $0x1,0xc(%rsi)
  7f7ea6:	jne    7fd016 <MVM_interp_run@@Base+0x131b6>
  7f7eac:	mov    %r15,%rdi
  7f7eaf:	vzeroupper
  7f7eb2:	call   *0x50(%rax)
  7f7eb5:	mov    0x28(%rsp),%rax
  7f7eba:	lea    0x2(%rax),%r12
  7f7ebe:	movzwl (%rax),%eax
  7f7ec1:	mov    %r12,0x28(%rsp)
  7f7ec6:	mov    %eax,%r13d
  7f7ec9:	jmp    *0x0(%rbp,%r13,8)
  7f7ece:	xchg   %ax,%ax
  7f7ed0:	mov    0x30(%rsp),%rax
  7f7ed5:	movzwl 0x2(%r12),%ecx
  7f7edb:	mov    (%rax,%rcx,8),%rdx
  7f7edf:	movzwl (%r12),%ecx
  7f7ee4:	lea    (%rax,%rcx,8),%r14
  7f7ee8:	add    $0x4,%r12
  7f7eec:	mov    %r12,0x28(%rsp)
  7f7ef1:	mov    0x10(%rdx),%rsi
  7f7ef5:	mov    0x38(%rsi),%rax
  7f7ef9:	test   %rax,%rax
  7f7efc:	setne  %dil
  7f7f00:	movzbl 0xc(%rdx),%ecx
  7f7f04:	test   $0x1,%cl
  7f7f07:	sete   %r8b
  7f7f0b:	and    %dil,%r8b
  7f7f0e:	cmp    $0x1,%r8b
  7f7f12:	jne    7f7f40 <MVM_interp_run@@Base+0xe0e0>
  7f7f14:	mov    %r15,%rdi
  7f7f17:	mov    %rdx,%rsi
  7f7f1a:	mov    %r14,%rdx
  7f7f1d:	vzeroupper
  7f7f20:	call   *0x10(%rax)
  7f7f23:	mov    0x28(%rsp),%rax
  7f7f28:	lea    0x2(%rax),%r12
  7f7f2c:	movzwl (%rax),%eax
  7f7f2f:	mov    %r12,0x28(%rsp)
  7f7f34:	mov    %eax,%r13d
  7f7f37:	jmp    *0x0(%rbp,%r13,8)
  7f7f3c:	nopl   0x0(%rax)
  7f7f40:	test   $0x1,%cl
  7f7f43:	jne    7f7f72 <MVM_interp_run@@Base+0xe112>
  7f7f45:	mov    0x10(%rsi),%rax
  7f7f49:	lea    0x18(%rdx),%rcx
  7f7f4d:	mov    %r15,%rdi
  7f7f50:	vzeroupper
  7f7f53:	call   *0x50(%rax)
  7f7f56:	mov    %rax,(%r14)
  7f7f59:	mov    0x28(%rsp),%rax
  7f7f5e:	lea    0x2(%rax),%r12
  7f7f62:	movzwl (%rax),%eax
  7f7f65:	mov    %r12,0x28(%rsp)
  7f7f6a:	mov    %eax,%r13d
  7f7f6d:	jmp    *0x0(%rbp,%r13,8)
  7f7f72:	mov    0x98(%rsi),%rax
  7f7f79:	test   %rax,%rax
  7f7f7c:	lea    -0x422795(%rip),%rdx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7f7f83:	cmovne %rax,%rdx
  7f7f87:	lea    -0x434143(%rip),%rsi        # 3c3e4b <MVM_running_threads_context@@Base+0x383e23>
  7f7f8e:	xor    %eax,%eax
  7f7f90:	mov    %r15,%rdi
  7f7f93:	vzeroupper
  7f7f96:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7f7f9b:	nopl   0x0(%rax,%rax,1)
  7f7fa0:	mov    0x30(%rsp),%rax
  7f7fa5:	movzwl 0x2(%r12),%ecx
  7f7fab:	mov    (%rax,%rcx,8),%rdx
  7f7faf:	movzwl (%r12),%ecx
  7f7fb4:	lea    (%rax,%rcx,8),%r14
  7f7fb8:	add    $0x4,%r12
  7f7fbc:	mov    %r12,0x28(%rsp)
  7f7fc1:	mov    0x10(%rdx),%rsi
  7f7fc5:	mov    0x38(%rsi),%rax
  7f7fc9:	test   %rax,%rax
  7f7fcc:	setne  %dil
  7f7fd0:	movzbl 0xc(%rdx),%ecx
  7f7fd4:	test   $0x1,%cl
  7f7fd7:	sete   %r8b
  7f7fdb:	and    %dil,%r8b
  7f7fde:	cmp    $0x1,%r8b
  7f7fe2:	jne    7f8010 <MVM_interp_run@@Base+0xe1b0>
  7f7fe4:	mov    %r15,%rdi
  7f7fe7:	mov    %rdx,%rsi
  7f7fea:	mov    %r14,%rdx
  7f7fed:	vzeroupper
  7f7ff0:	call   *0x20(%rax)
  7f7ff3:	mov    0x28(%rsp),%rax
  7f7ff8:	lea    0x2(%rax),%r12
  7f7ffc:	movzwl (%rax),%eax
  7f7fff:	mov    %r12,0x28(%rsp)
  7f8004:	mov    %eax,%r13d
  7f8007:	jmp    *0x0(%rbp,%r13,8)
  7f800c:	nopl   0x0(%rax)
  7f8010:	test   $0x1,%cl
  7f8013:	jne    7f8044 <MVM_interp_run@@Base+0xe1e4>
  7f8015:	mov    0x10(%rsi),%rax
  7f8019:	lea    0x18(%rdx),%rcx
  7f801d:	mov    %r15,%rdi
  7f8020:	vzeroupper
  7f8023:	call   *0x60(%rax)
  7f8026:	vmovsd %xmm0,(%r14)
  7f802b:	mov    0x28(%rsp),%rax
  7f8030:	lea    0x2(%rax),%r12
  7f8034:	movzwl (%rax),%eax
  7f8037:	mov    %r12,0x28(%rsp)
  7f803c:	mov    %eax,%r13d
  7f803f:	jmp    *0x0(%rbp,%r13,8)
  7f8044:	mov    0x98(%rsi),%rax
  7f804b:	test   %rax,%rax
  7f804e:	lea    -0x422867(%rip),%rdx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7f8055:	cmovne %rax,%rdx
  7f8059:	lea    -0x433f40(%rip),%rsi        # 3c4120 <MVM_running_threads_context@@Base+0x3840f8>
  7f8060:	xor    %eax,%eax
  7f8062:	mov    %r15,%rdi
  7f8065:	vzeroupper
  7f8068:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7f806d:	nopl   (%rax)
  7f8070:	mov    0x30(%rsp),%rax
  7f8075:	movzwl 0x2(%r12),%ecx
  7f807b:	mov    (%rax,%rcx,8),%rdx
  7f807f:	movzwl (%r12),%ecx
  7f8084:	lea    (%rax,%rcx,8),%r14
  7f8088:	add    $0x4,%r12
  7f808c:	mov    %r12,0x28(%rsp)
  7f8091:	mov    0x10(%rdx),%rsi
  7f8095:	mov    0x38(%rsi),%rax
  7f8099:	test   %rax,%rax
  7f809c:	setne  %dil
  7f80a0:	movzbl 0xc(%rdx),%ecx
  7f80a4:	test   $0x1,%cl
  7f80a7:	sete   %r8b
  7f80ab:	and    %dil,%r8b
  7f80ae:	cmp    $0x1,%r8b
  7f80b2:	jne    7f80e0 <MVM_interp_run@@Base+0xe280>
  7f80b4:	mov    %r15,%rdi
  7f80b7:	mov    %rdx,%rsi
  7f80ba:	mov    %r14,%rdx
  7f80bd:	vzeroupper
  7f80c0:	call   *0x28(%rax)
  7f80c3:	mov    0x28(%rsp),%rax
  7f80c8:	lea    0x2(%rax),%r12
  7f80cc:	movzwl (%rax),%eax
  7f80cf:	mov    %r12,0x28(%rsp)
  7f80d4:	mov    %eax,%r13d
  7f80d7:	jmp    *0x0(%rbp,%r13,8)
  7f80dc:	nopl   0x0(%rax)
  7f80e0:	test   $0x1,%cl
  7f80e3:	jne    7f8112 <MVM_interp_run@@Base+0xe2b2>
  7f80e5:	mov    0x10(%rsi),%rax
  7f80e9:	lea    0x18(%rdx),%rcx
  7f80ed:	mov    %r15,%rdi
  7f80f0:	vzeroupper
  7f80f3:	call   *0x70(%rax)
  7f80f6:	mov    %rax,(%r14)
  7f80f9:	mov    0x28(%rsp),%rax
  7f80fe:	lea    0x2(%rax),%r12
  7f8102:	movzwl (%rax),%eax
  7f8105:	mov    %r12,0x28(%rsp)
  7f810a:	mov    %eax,%r13d
  7f810d:	jmp    *0x0(%rbp,%r13,8)
  7f8112:	mov    0x98(%rsi),%rax
  7f8119:	test   %rax,%rax
  7f811c:	lea    -0x422935(%rip),%rdx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7f8123:	cmovne %rax,%rdx
  7f8127:	lea    -0x43418d(%rip),%rsi        # 3c3fa1 <MVM_running_threads_context@@Base+0x383f79>
  7f812e:	xor    %eax,%eax
  7f8130:	mov    %r15,%rdi
  7f8133:	vzeroupper
  7f8136:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7f813b:	nopl   0x0(%rax,%rax,1)
  7f8140:	mov    0x30(%rsp),%rax
  7f8145:	movzwl (%r12),%ecx
  7f814a:	mov    (%rax,%rcx,8),%rsi
  7f814e:	mov    %r15,%rdi
  7f8151:	vzeroupper
  7f8154:	call   9d0b00 <MVM_proc_getrusage@plt>
  7f8159:	mov    0x28(%rsp),%rax
  7f815e:	lea    0x2(%rax),%rcx
  7f8162:	add    $0x4,%rax
  7f8166:	mov    %rax,%r12
  7f8169:	movzwl (%rcx),%eax
  7f816c:	mov    %r12,0x28(%rsp)
  7f8171:	mov    %eax,%r13d
  7f8174:	jmp    *0x0(%rbp,%r13,8)
  7f8179:	mov    0x30(%rsp),%rax
  7f817e:	movzwl 0x2(%r12),%ecx
  7f8184:	mov    (%rax,%rcx,8),%rcx
  7f8188:	mov    0x10(%rcx),%rdx
  7f818c:	mov    0x10(%rdx),%rdx
  7f8190:	cmpl   $0xe,0x1c8(%rdx)
  7f8197:	jne    7f81d9 <MVM_interp_run@@Base+0xe379>
  7f8199:	testb  $0x1,0xc(%rcx)
  7f819d:	jne    7f81d9 <MVM_interp_run@@Base+0xe379>
  7f819f:	mov    0x28(%rcx),%rcx
  7f81a3:	test   %rcx,%rcx
  7f81a6:	je     7fb08d <MVM_interp_run@@Base+0x1122d>
  7f81ac:	mov    0x18(%rcx),%rcx
  7f81b0:	movzwl (%r12),%edx
  7f81b5:	mov    %rcx,(%rax,%rdx,8)
  7f81b9:	mov    0x28(%rsp),%rax
  7f81be:	lea    0x4(%rax),%rcx
  7f81c2:	add    $0x6,%rax
  7f81c6:	mov    %rax,%r12
  7f81c9:	movzwl (%rcx),%eax
  7f81cc:	mov    %r12,0x28(%rsp)
  7f81d1:	mov    %eax,%r13d
  7f81d4:	jmp    *0x0(%rbp,%r13,8)
  7f81d9:	lea    -0x59290c(%rip),%rsi        # 2658d4 <MVM_running_threads_context@@Base+0x2258ac>
  7f81e0:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f81e5:	data16 cs nopw 0x0(%rax,%rax,1)
  7f81f0:	mov    0x1a8(%r15),%rax
  7f81f7:	mov    0x1c8(%r15),%rdi
  7f81fe:	mov    0x30(%rax),%rax
  7f8202:	mov    %r12,%rcx
  7f8205:	sub    0x48(%rsp),%rcx
  7f820a:	add    $0xfffffffffffffffe,%rcx
  7f820e:	movzbl 0x34(%rax),%edx
  7f8212:	sarx   %rdx,%rcx,%rcx
  7f8217:	mov    %ecx,%ecx
  7f8219:	shl    $0x3,%rcx
  7f821d:	add    0x28(%rax),%rcx
  7f8221:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f8230:	mov    (%rdi),%rdx
  7f8233:	movzbl 0x8(%rdx),%esi
  7f8237:	mov    %rdx,%rdi
  7f823a:	cmp    $0x1,%esi
  7f823d:	je     7f8230 <MVM_interp_run@@Base+0xe3d0>
  7f823f:	cmp    $0xb,%esi
  7f8242:	jne    7f826b <MVM_interp_run@@Base+0xe40b>
  7f8244:	cmpl   $0x1,0x10(%rdx)
  7f8248:	jne    7f826b <MVM_interp_run@@Base+0xe40b>
  7f824a:	movl   $0x3,0x10(%rdx)
  7f8251:	mov    %rcx,0x28(%rdx)
  7f8255:	mov    %rax,0x30(%rdx)
  7f8259:	mov    %r15,%rdi
  7f825c:	xor    %esi,%esi
  7f825e:	vzeroupper
  7f8261:	call   9d1020 <MVM_callstack_unwind_frame@plt>
  7f8266:	mov    0x28(%rsp),%r12
  7f826b:	mov    %r12,%rax
  7f826e:	add    $0x2,%r12
  7f8272:	movzwl (%rax),%eax
  7f8275:	mov    %r12,0x28(%rsp)
  7f827a:	mov    %eax,%r13d
  7f827d:	jmp    *0x0(%rbp,%r13,8)
  7f8282:	movzwl 0x4(%r12),%esi
  7f8288:	movzwl 0x2(%r12),%edx
  7f828e:	mov    %r15,%rdi
  7f8291:	vzeroupper
  7f8294:	call   9d0b30 <MVM_nativeref_lex_s@plt>
  7f8299:	jmp    7fa2d1 <MVM_interp_run@@Base+0x10471>
  7f829e:	mov    0x38(%rsp),%rsi
  7f82a3:	mov    0x2(%r12),%eax
  7f82a8:	mov    0x70(%rsi),%rcx
  7f82ac:	mov    (%rcx,%rax,8),%rcx
  7f82b0:	test   %rcx,%rcx
  7f82b3:	jne    7f82c5 <MVM_interp_run@@Base+0xe465>
  7f82b5:	mov    %eax,%edx
  7f82b7:	mov    %r15,%rdi
  7f82ba:	vzeroupper
  7f82bd:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7f82c2:	mov    %rax,%rcx
  7f82c5:	mov    %rcx,%rsi
  7f82c8:	mov    %r15,%rdi
  7f82cb:	vzeroupper
  7f82ce:	call   9d0b40 <MVM_nativeref_lex_name_i@plt>
  7f82d3:	jmp    7fa2d1 <MVM_interp_run@@Base+0x10471>
  7f82d8:	mov    0x38(%rsp),%rsi
  7f82dd:	mov    0x2(%r12),%eax
  7f82e2:	mov    0x70(%rsi),%rcx
  7f82e6:	mov    (%rcx,%rax,8),%rcx
  7f82ea:	test   %rcx,%rcx
  7f82ed:	jne    7f82ff <MVM_interp_run@@Base+0xe49f>
  7f82ef:	mov    %eax,%edx
  7f82f1:	mov    %r15,%rdi
  7f82f4:	vzeroupper
  7f82f7:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7f82fc:	mov    %rax,%rcx
  7f82ff:	mov    %rcx,%rsi
  7f8302:	mov    %r15,%rdi
  7f8305:	vzeroupper
  7f8308:	call   9d0b50 <MVM_nativeref_lex_name_u@plt>
  7f830d:	jmp    7fa2d1 <MVM_interp_run@@Base+0x10471>
  7f8312:	mov    0x38(%rsp),%rsi
  7f8317:	mov    0x2(%r12),%eax
  7f831c:	mov    0x70(%rsi),%rcx
  7f8320:	mov    (%rcx,%rax,8),%rcx
  7f8324:	test   %rcx,%rcx
  7f8327:	jne    7f8339 <MVM_interp_run@@Base+0xe4d9>
  7f8329:	mov    %eax,%edx
  7f832b:	mov    %r15,%rdi
  7f832e:	vzeroupper
  7f8331:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7f8336:	mov    %rax,%rcx
  7f8339:	mov    %rcx,%rsi
  7f833c:	mov    %r15,%rdi
  7f833f:	vzeroupper
  7f8342:	call   9d0b60 <MVM_nativeref_lex_name_n@plt>
  7f8347:	jmp    7fa2d1 <MVM_interp_run@@Base+0x10471>
  7f834c:	mov    0x38(%rsp),%rsi
  7f8351:	mov    0x2(%r12),%eax
  7f8356:	mov    0x70(%rsi),%rcx
  7f835a:	mov    (%rcx,%rax,8),%rcx
  7f835e:	test   %rcx,%rcx
  7f8361:	jne    7f8373 <MVM_interp_run@@Base+0xe513>
  7f8363:	mov    %eax,%edx
  7f8365:	mov    %r15,%rdi
  7f8368:	vzeroupper
  7f836b:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7f8370:	mov    %rax,%rcx
  7f8373:	mov    %rcx,%rsi
  7f8376:	mov    %r15,%rdi
  7f8379:	vzeroupper
  7f837c:	call   9d0b70 <MVM_nativeref_lex_name_s@plt>
  7f8381:	jmp    7fa2d1 <MVM_interp_run@@Base+0x10471>
  7f8386:	mov    0x30(%rsp),%rax
  7f838b:	movzwl 0x2(%r12),%ecx
  7f8391:	mov    (%rax,%rcx,8),%rsi
  7f8395:	movzwl 0x4(%r12),%ecx
  7f839b:	mov    (%rax,%rcx,8),%rdx
  7f839f:	mov    %r15,%rdi
  7f83a2:	vzeroupper
  7f83a5:	call   9d0b80 <MVM_nativeref_pos_i@plt>
  7f83aa:	jmp    7fa2d1 <MVM_interp_run@@Base+0x10471>
  7f83af:	mov    0x30(%rsp),%rax
  7f83b4:	movzwl 0x2(%r12),%ecx
  7f83ba:	mov    (%rax,%rcx,8),%rsi
  7f83be:	movzwl 0x4(%r12),%ecx
  7f83c4:	mov    (%rax,%rcx,8),%rdx
  7f83c8:	mov    %r15,%rdi
  7f83cb:	vzeroupper
  7f83ce:	call   9d0b90 <MVM_nativeref_pos_n@plt>
  7f83d3:	jmp    7fa2d1 <MVM_interp_run@@Base+0x10471>
  7f83d8:	mov    0x30(%rsp),%rax
  7f83dd:	movzwl 0x2(%r12),%ecx
  7f83e3:	mov    (%rax,%rcx,8),%rsi
  7f83e7:	movzwl 0x4(%r12),%ecx
  7f83ed:	mov    (%rax,%rcx,8),%rdx
  7f83f1:	mov    %r15,%rdi
  7f83f4:	vzeroupper
  7f83f7:	call   9d0ba0 <MVM_nativeref_pos_s@plt>
  7f83fc:	jmp    7fa2d1 <MVM_interp_run@@Base+0x10471>
  7f8401:	mov    0x30(%rsp),%rax
  7f8406:	movzwl 0x2(%r12),%ecx
  7f840c:	mov    (%rax,%rcx,8),%r14
  7f8410:	movzwl 0x4(%r12),%ecx
  7f8416:	mov    (%rax,%rcx,8),%r13
  7f841a:	mov    0x38(%rsp),%rsi
  7f841f:	mov    0x6(%r12),%eax
  7f8424:	mov    0x70(%rsi),%rcx
  7f8428:	mov    (%rcx,%rax,8),%r8
  7f842c:	test   %r8,%r8
  7f842f:	jne    7f8441 <MVM_interp_run@@Base+0xe5e1>
  7f8431:	mov    %eax,%edx
  7f8433:	mov    %r15,%rdi
  7f8436:	vzeroupper
  7f8439:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7f843e:	mov    %rax,%r8
  7f8441:	mov    0x1a8(%r15),%rax
  7f8448:	mov    0x30(%rax),%rax
  7f844c:	mov    0x20(%rax),%rax
  7f8450:	mov    0xc8(%rax),%rax
  7f8457:	mov    0x98(%rax),%rsi
  7f845e:	test   %rsi,%rsi
  7f8461:	je     7f8639 <MVM_interp_run@@Base+0xe7d9>
  7f8467:	mov    %r15,%rdi
  7f846a:	mov    %r14,%rdx
  7f846d:	mov    %r13,%rcx
  7f8470:	vzeroupper
  7f8473:	call   886ac0 <MVM_nativeref_attr_i@@Base+0x40>
  7f8478:	mov    0x30(%rsp),%rcx
  7f847d:	mov    0x28(%rsp),%rdx
  7f8482:	movzwl (%rdx),%edx
  7f8485:	mov    %rax,(%rcx,%rdx,8)
  7f8489:	mov    0x28(%rsp),%rax
  7f848e:	lea    0xc(%rax),%rcx
  7f8492:	add    $0xe,%rax
  7f8496:	mov    %rax,%r12
  7f8499:	movzwl (%rcx),%eax
  7f849c:	mov    %r12,0x28(%rsp)
  7f84a1:	mov    %eax,%r13d
  7f84a4:	jmp    *0x0(%rbp,%r13,8)
  7f84a9:	mov    0x30(%rsp),%rax
  7f84ae:	movzwl 0x2(%r12),%ecx
  7f84b4:	mov    (%rax,%rcx,8),%r14
  7f84b8:	movzwl 0x4(%r12),%ecx
  7f84be:	mov    (%rax,%rcx,8),%r13
  7f84c2:	mov    0x38(%rsp),%rsi
  7f84c7:	mov    0x6(%r12),%eax
  7f84cc:	mov    0x70(%rsi),%rcx
  7f84d0:	mov    (%rcx,%rax,8),%r8
  7f84d4:	test   %r8,%r8
  7f84d7:	jne    7f84e9 <MVM_interp_run@@Base+0xe689>
  7f84d9:	mov    %eax,%edx
  7f84db:	mov    %r15,%rdi
  7f84de:	vzeroupper
  7f84e1:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7f84e6:	mov    %rax,%r8
  7f84e9:	mov    0x1a8(%r15),%rax
  7f84f0:	mov    0x30(%rax),%rax
  7f84f4:	mov    0x20(%rax),%rax
  7f84f8:	mov    0xc8(%rax),%rax
  7f84ff:	mov    0xa0(%rax),%rsi
  7f8506:	test   %rsi,%rsi
  7f8509:	jne    7f8467 <MVM_interp_run@@Base+0xe607>
  7f850f:	lea    -0x51566f(%rip),%rsi        # 2e2ea7 <MVM_running_threads_context@@Base+0x2a2e7f>
  7f8516:	xor    %eax,%eax
  7f8518:	mov    %r15,%rdi
  7f851b:	vzeroupper
  7f851e:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7f8523:	mov    0x30(%rsp),%rax
  7f8528:	movzwl 0x2(%r12),%ecx
  7f852e:	mov    (%rax,%rcx,8),%r14
  7f8532:	movzwl 0x4(%r12),%ecx
  7f8538:	mov    (%rax,%rcx,8),%r13
  7f853c:	mov    0x38(%rsp),%rsi
  7f8541:	mov    0x6(%r12),%eax
  7f8546:	mov    0x70(%rsi),%rcx
  7f854a:	mov    (%rcx,%rax,8),%r8
  7f854e:	test   %r8,%r8
  7f8551:	jne    7f8563 <MVM_interp_run@@Base+0xe703>
  7f8553:	mov    %eax,%edx
  7f8555:	mov    %r15,%rdi
  7f8558:	vzeroupper
  7f855b:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7f8560:	mov    %rax,%r8
  7f8563:	mov    0x1a8(%r15),%rax
  7f856a:	mov    0x30(%rax),%rax
  7f856e:	mov    0x20(%rax),%rax
  7f8572:	mov    0xc8(%rax),%rax
  7f8579:	mov    0xa8(%rax),%rsi
  7f8580:	test   %rsi,%rsi
  7f8583:	jne    7f8467 <MVM_interp_run@@Base+0xe607>
  7f8589:	lea    -0x515637(%rip),%rsi        # 2e2f59 <MVM_running_threads_context@@Base+0x2a2f31>
  7f8590:	xor    %eax,%eax
  7f8592:	mov    %r15,%rdi
  7f8595:	vzeroupper
  7f8598:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7f859d:	mov    0x30(%rsp),%rax
  7f85a2:	movzwl 0x2(%r12),%ecx
  7f85a8:	mov    (%rax,%rcx,8),%r14
  7f85ac:	movzwl 0x4(%r12),%ecx
  7f85b2:	mov    (%rax,%rcx,8),%r13
  7f85b6:	mov    0x38(%rsp),%rsi
  7f85bb:	mov    0x6(%r12),%eax
  7f85c0:	mov    0x70(%rsi),%rcx
  7f85c4:	mov    (%rcx,%rax,8),%r8
  7f85c8:	test   %r8,%r8
  7f85cb:	jne    7f85dd <MVM_interp_run@@Base+0xe77d>
  7f85cd:	mov    %eax,%edx
  7f85cf:	mov    %r15,%rdi
  7f85d2:	vzeroupper
  7f85d5:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7f85da:	mov    %rax,%r8
  7f85dd:	mov    0x1a8(%r15),%rax
  7f85e4:	mov    0x30(%rax),%rax
  7f85e8:	mov    0x20(%rax),%rax
  7f85ec:	mov    0xc8(%rax),%rax
  7f85f3:	mov    0xb0(%rax),%rsi
  7f85fa:	test   %rsi,%rsi
  7f85fd:	jne    7f8467 <MVM_interp_run@@Base+0xe607>
  7f8603:	lea    -0x5156ec(%rip),%rsi        # 2e2f1e <MVM_running_threads_context@@Base+0x2a2ef6>
  7f860a:	xor    %eax,%eax
  7f860c:	mov    %r15,%rdi
  7f860f:	vzeroupper
  7f8612:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7f8617:	mov    0x1a8(%r15),%rax
  7f861e:	mov    0x30(%rax),%rax
  7f8622:	mov    0x20(%rax),%rax
  7f8626:	mov    0xc8(%rax),%rax
  7f862d:	mov    0x98(%rax),%rsi
  7f8634:	test   %rsi,%rsi
  7f8637:	jne    7f864d <MVM_interp_run@@Base+0xe7ed>
  7f8639:	lea    -0x51575d(%rip),%rsi        # 2e2ee3 <MVM_running_threads_context@@Base+0x2a2ebb>
  7f8640:	xor    %eax,%eax
  7f8642:	mov    %r15,%rdi
  7f8645:	vzeroupper
  7f8648:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7f864d:	mov    0x30(%rsp),%rax
  7f8652:	movzwl 0x6(%r12),%ecx
  7f8658:	mov    (%rax,%rcx,8),%r8
  7f865c:	movzwl 0x4(%r12),%ecx
  7f8662:	mov    (%rax,%rcx,8),%rcx
  7f8666:	movzwl 0x2(%r12),%edx
  7f866c:	mov    (%rax,%rdx,8),%rdx
  7f8670:	mov    %r15,%rdi
  7f8673:	vzeroupper
  7f8676:	call   886ac0 <MVM_nativeref_attr_i@@Base+0x40>
  7f867b:	jmp    7f890f <MVM_interp_run@@Base+0xeaaf>
  7f8680:	mov    0x1a8(%r15),%rax
  7f8687:	mov    0x30(%rax),%rax
  7f868b:	mov    0x20(%rax),%rax
  7f868f:	mov    0xc8(%rax),%rax
  7f8696:	mov    0xa0(%rax),%rsi
  7f869d:	test   %rsi,%rsi
  7f86a0:	je     7f850f <MVM_interp_run@@Base+0xe6af>
  7f86a6:	mov    0x30(%rsp),%rax
  7f86ab:	movzwl 0x6(%r12),%ecx
  7f86b1:	mov    (%rax,%rcx,8),%r8
  7f86b5:	movzwl 0x4(%r12),%ecx
  7f86bb:	mov    (%rax,%rcx,8),%rcx
  7f86bf:	movzwl 0x2(%r12),%edx
  7f86c5:	mov    (%rax,%rdx,8),%rdx
  7f86c9:	mov    %r15,%rdi
  7f86cc:	vzeroupper
  7f86cf:	call   886ac0 <MVM_nativeref_attr_i@@Base+0x40>
  7f86d4:	jmp    7f3f83 <MVM_interp_run@@Base+0xa123>
  7f86d9:	mov    0x1a8(%r15),%rax
  7f86e0:	mov    0x30(%rax),%rax
  7f86e4:	mov    0x20(%rax),%rax
  7f86e8:	mov    0xc8(%rax),%rax
  7f86ef:	mov    0xa8(%rax),%rsi
  7f86f6:	test   %rsi,%rsi
  7f86f9:	jne    7f864d <MVM_interp_run@@Base+0xe7ed>
  7f86ff:	jmp    7f8589 <MVM_interp_run@@Base+0xe729>
  7f8704:	mov    0x1a8(%r15),%rax
  7f870b:	mov    0x30(%rax),%rax
  7f870f:	mov    0x20(%rax),%rax
  7f8713:	mov    0xc8(%rax),%rax
  7f871a:	mov    0xb0(%rax),%rsi
  7f8721:	test   %rsi,%rsi
  7f8724:	jne    7f864d <MVM_interp_run@@Base+0xe7ed>
  7f872a:	jmp    7f8603 <MVM_interp_run@@Base+0xe7a3>
  7f872f:	mov    0x30(%rsp),%rax
  7f8734:	movzwl 0x2(%r12),%ecx
  7f873a:	mov    (%rax,%rcx,8),%rsi
  7f873e:	mov    %r15,%rdi
  7f8741:	vzeroupper
  7f8744:	call   9d0bb0 <MVM_nativecall_sizeof@plt>
  7f8749:	jmp    7eaba2 <MVM_interp_run@@Base+0xd42>
  7f874e:	lea    -0x500d90(%rip),%rsi        # 2f79c5 <MVM_running_threads_context@@Base+0x2b799d>
  7f8755:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7f875a:	nopw   0x0(%rax,%rax,1)
  7f8760:	mov    0x30(%rsp),%rcx
  7f8765:	movzwl 0x2(%r12),%eax
  7f876b:	mov    (%rcx,%rax,8),%rax
  7f876f:	lea    -0x1(%rax),%rdx
  7f8773:	cmp    $0x4,%rdx
  7f8777:	jae    7f87c2 <MVM_interp_run@@Base+0xe962>
  7f8779:	movzwl 0x4(%r12),%edx
  7f877f:	mov    (%rcx,%rdx,8),%rdx
  7f8783:	movzwl (%r12),%esi
  7f8788:	mov    (%rcx,%rsi,8),%rsi
  7f878c:	lea    -0x421a03(%rip),%rcx        # 3d6d90 <MVM_running_threads_context@@Base+0x396d68>
  7f8793:	mov    -0x4(%rcx,%rax,4),%ecx
  7f8797:	mov    %r15,%rdi
  7f879a:	vzeroupper
  7f879d:	call   9d0bc0 <MVM_unicode_normalize_codepoints@plt>
  7f87a2:	mov    0x28(%rsp),%rax
  7f87a7:	lea    0x6(%rax),%rcx
  7f87ab:	add    $0x8,%rax
  7f87af:	mov    %rax,%r12
  7f87b2:	movzwl (%rcx),%eax
  7f87b5:	mov    %r12,0x28(%rsp)
  7f87ba:	mov    %eax,%r13d
  7f87bd:	jmp    *0x0(%rbp,%r13,8)
  7f87c2:	mov    %eax,%edx
  7f87c4:	lea    -0x5925f8(%rip),%rsi        # 2661d3 <MVM_running_threads_context@@Base+0x2261ab>
  7f87cb:	xor    %eax,%eax
  7f87cd:	mov    %r15,%rdi
  7f87d0:	vzeroupper
  7f87d3:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7f87d8:	mov    0x30(%rsp),%rax
  7f87dd:	movzwl 0x2(%r12),%ecx
  7f87e3:	mov    (%rax,%rcx,8),%rax
  7f87e7:	testb  $0x1,0xc(%rax)
  7f87eb:	jne    7f8833 <MVM_interp_run@@Base+0xe9d3>
  7f87ed:	mov    0x10(%rax),%rcx
  7f87f1:	mov    0x10(%rcx),%rdx
  7f87f5:	cmpl   $0x1,0x1c8(%rdx)
  7f87fc:	jne    7f8833 <MVM_interp_run@@Base+0xe9d3>
  7f87fe:	mov    0x18(%rcx),%rcx
  7f8802:	movzbl 0x8(%rcx),%ecx
  7f8806:	cmp    $0x3,%ecx
  7f8809:	je     7f8810 <MVM_interp_run@@Base+0xe9b0>
  7f880b:	cmp    $0x9,%ecx
  7f880e:	jne    7f8833 <MVM_interp_run@@Base+0xe9d3>
  7f8810:	mov    0x18(%rax),%rdx
  7f8814:	mov    0x20(%rax),%rcx
  7f8818:	shl    $0x2,%rcx
  7f881c:	mov    %rcx,%rsi
  7f881f:	add    0x30(%rax),%rsi
  7f8823:	mov    %r15,%rdi
  7f8826:	vzeroupper
  7f8829:	call   9d21a0 <MVM_unicode_codepoints_c_array_to_nfg_string@plt>
  7f882e:	jmp    7eaba2 <MVM_interp_run@@Base+0xd42>
  7f8833:	lea    -0x5ab3ba(%rip),%rsi        # 24d480 <MVM_running_threads_context@@Base+0x20d458>
  7f883a:	lea    -0x5b0d7b(%rip),%rdx        # 247ac6 <MVM_running_threads_context@@Base+0x207a9e>
  7f8841:	xor    %eax,%eax
  7f8843:	mov    %r15,%rdi
  7f8846:	vzeroupper
  7f8849:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7f884e:	xchg   %ax,%ax
  7f8850:	mov    0x30(%rsp),%rax
  7f8855:	movzwl 0x2(%r12),%ecx
  7f885b:	mov    (%rax,%rcx,8),%rcx
  7f885f:	lea    -0x1(%rcx),%rdx
  7f8863:	cmp    $0x4,%rdx
  7f8867:	jae    7f88b2 <MVM_interp_run@@Base+0xea52>
  7f8869:	movzwl (%r12),%edx
  7f886e:	mov    (%rax,%rdx,8),%rsi
  7f8872:	lea    -0x421ae9(%rip),%rdx        # 3d6d90 <MVM_running_threads_context@@Base+0x396d68>
  7f8879:	mov    -0x4(%rdx,%rcx,4),%edx
  7f887d:	movzwl 0x4(%r12),%ecx
  7f8883:	mov    (%rax,%rcx,8),%rcx
  7f8887:	mov    %r15,%rdi
  7f888a:	vzeroupper
  7f888d:	call   9d0bd0 <MVM_unicode_string_to_codepoints@plt>
  7f8892:	mov    0x28(%rsp),%rax
  7f8897:	lea    0x6(%rax),%rcx
  7f889b:	add    $0x8,%rax
  7f889f:	mov    %rax,%r12
  7f88a2:	movzwl (%rcx),%eax
  7f88a5:	mov    %r12,0x28(%rsp)
  7f88aa:	mov    %eax,%r13d
  7f88ad:	jmp    *0x0(%rbp,%r13,8)
  7f88b2:	mov    %ecx,%edx
  7f88b4:	jmp    7f87c4 <MVM_interp_run@@Base+0xe964>
  7f88b9:	mov    0x30(%rsp),%rax
  7f88be:	movzwl 0x2(%r12),%ecx
  7f88c4:	mov    (%rax,%rcx,8),%rsi
  7f88c8:	mov    %r15,%rdi
  7f88cb:	vzeroupper
  7f88ce:	call   9d0be0 <MVM_code_location@plt>
  7f88d3:	jmp    7eaba2 <MVM_interp_run@@Base+0xd42>
  7f88d8:	mov    0x30(%rsp),%rax
  7f88dd:	movzwl 0x2(%r12),%ecx
  7f88e3:	mov    (%rax,%rcx,8),%rsi
  7f88e7:	movzwl 0x4(%r12),%ecx
  7f88ed:	mov    (%rax,%rcx,8),%rdx
  7f88f1:	movzwl 0x6(%r12),%ecx
  7f88f7:	mov    (%rax,%rcx,8),%rcx
  7f88fb:	mov    %r15,%rdi
  7f88fe:	mov    $0x1,%r8d
  7f8904:	xor    %r9d,%r9d
  7f8907:	vzeroupper
  7f890a:	call   921050 <MVM_string_equal_at_ignore_case@@Base+0x10>
  7f890f:	mov    0x30(%rsp),%rcx
  7f8914:	mov    0x28(%rsp),%rdx
  7f8919:	movzwl (%rdx),%edx
  7f891c:	mov    %rax,(%rcx,%rdx,8)
  7f8920:	mov    0x28(%rsp),%rax
  7f8925:	lea    0x8(%rax),%rcx
  7f8929:	add    $0xa,%rax
  7f892d:	mov    %rax,%r12
  7f8930:	movzwl (%rcx),%eax
  7f8933:	mov    %r12,0x28(%rsp)
  7f8938:	mov    %eax,%r13d
  7f893b:	jmp    *0x0(%rbp,%r13,8)
  7f8940:	mov    0x30(%rsp),%rax
  7f8945:	movzwl 0x2(%r12),%ecx
  7f894b:	mov    (%rax,%rcx,8),%rsi
  7f894f:	test   %rsi,%rsi
  7f8952:	je     7f89d3 <MVM_interp_run@@Base+0xeb73>
  7f8954:	testb  $0x1,0xc(%rsi)
  7f8958:	jne    7f89c3 <MVM_interp_run@@Base+0xeb63>
  7f895a:	movzwl 0x4(%r12),%ecx
  7f8960:	mov    (%rax,%rcx,8),%rdx
  7f8964:	mov    $0xffffffffffffffff,%rcx
  7f896b:	test   %rdx,%rdx
  7f896e:	js     7f899a <MVM_interp_run@@Base+0xeb3a>
  7f8970:	mov    0x24(%rsi),%edi
  7f8973:	cmp    %rdi,%rdx
  7f8976:	jae    7f899a <MVM_interp_run@@Base+0xeb3a>
  7f8978:	mov    %r15,%rdi
  7f897b:	vzeroupper
  7f897e:	call   91c1f0 <MVM_string_substrings_equal_nocheck@@Base+0xb80>
  7f8983:	mov    %r15,%rdi
  7f8986:	mov    %eax,%esi
  7f8988:	call   9224f0 <MVM_string_equal_at_ignore_case@@Base+0x14b0>
  7f898d:	movslq %eax,%rcx
  7f8990:	mov    0x30(%rsp),%rax
  7f8995:	mov    0x28(%rsp),%r12
  7f899a:	movzwl (%r12),%edx
  7f899f:	mov    %rcx,(%rax,%rdx,8)
  7f89a3:	mov    0x28(%rsp),%rax
  7f89a8:	lea    0x6(%rax),%rcx
  7f89ac:	add    $0x8,%rax
  7f89b0:	mov    %rax,%r12
  7f89b3:	movzwl (%rcx),%eax
  7f89b6:	mov    %r12,0x28(%rsp)
  7f89bb:	mov    %eax,%r13d
  7f89be:	jmp    *0x0(%rbp,%r13,8)
  7f89c3:	lea    -0x5ad0bc(%rip),%rsi        # 24b90e <MVM_running_threads_context@@Base+0x20b8e6>
  7f89ca:	lea    -0x5b205b(%rip),%rdx        # 246976 <MVM_running_threads_context@@Base+0x20694e>
  7f89d1:	jmp    7f89f5 <MVM_interp_run@@Base+0xeb95>
  7f89d3:	lea    -0x5ad0cc(%rip),%rsi        # 24b90e <MVM_running_threads_context@@Base+0x20b8e6>
  7f89da:	lea    -0x5b206b(%rip),%rdx        # 246976 <MVM_running_threads_context@@Base+0x20694e>
  7f89e1:	lea    -0x5a27dc(%rip),%rcx        # 25620c <MVM_running_threads_context@@Base+0x2161e4>
  7f89e8:	xor    %eax,%eax
  7f89ea:	mov    %r15,%rdi
  7f89ed:	vzeroupper
  7f89f0:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7f89f5:	lea    -0x5b24fd(%rip),%rcx        # 2464ff <MVM_running_threads_context@@Base+0x2064d7>
  7f89fc:	xor    %eax,%eax
  7f89fe:	mov    %r15,%rdi
  7f8a01:	vzeroupper
  7f8a04:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7f8a09:	nopl   0x0(%rax)
  7f8a10:	mov    0x30(%rsp),%rax
  7f8a15:	movzwl (%r12),%ecx
  7f8a1a:	mov    (%rax,%rcx,8),%rax
  7f8a1e:	movzbl 0xc(%rax),%ecx
  7f8a22:	test   $0x1,%cl
  7f8a25:	jne    7f8a50 <MVM_interp_run@@Base+0xebf0>
  7f8a27:	or     $0x20,%cl
  7f8a2a:	mov    %cl,0xc(%rax)
  7f8a2d:	lea    0x2(%r12),%rax
  7f8a32:	add    $0x4,%r12
  7f8a36:	movzwl (%rax),%eax
  7f8a39:	mov    %r12,0x28(%rsp)
  7f8a3e:	mov    %eax,%r13d
  7f8a41:	jmp    *0x0(%rbp,%r13,8)
  7f8a46:	cs nopw 0x0(%rax,%rax,1)
  7f8a50:	mov    0x10(%rax),%rax
  7f8a54:	orw    $0x40,0x26(%rax)
  7f8a59:	lea    0x2(%r12),%rax
  7f8a5e:	add    $0x4,%r12
  7f8a62:	movzwl (%rax),%eax
  7f8a65:	mov    %r12,0x28(%rsp)
  7f8a6a:	mov    %eax,%r13d
  7f8a6d:	jmp    *0x0(%rbp,%r13,8)
  7f8a72:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f8a80:	mov    0x30(%rsp),%rax
  7f8a85:	movzwl (%r12),%ecx
  7f8a8a:	mov    (%rax,%rcx,8),%rsi
  7f8a8e:	mov    %r15,%rdi
  7f8a91:	vzeroupper
  7f8a94:	call   9d0bf0 <MVM_sc_disclaim@plt>
  7f8a99:	mov    0x28(%rsp),%rax
  7f8a9e:	lea    0x2(%rax),%rcx
  7f8aa2:	add    $0x4,%rax
  7f8aa6:	mov    %rax,%r12
  7f8aa9:	movzwl (%rcx),%eax
  7f8aac:	mov    %r12,0x28(%rsp)
  7f8ab1:	mov    %eax,%r13d
  7f8ab4:	jmp    *0x0(%rbp,%r13,8)
  7f8ab9:	nopl   0x0(%rax)
  7f8ac0:	mov    0x30(%rsp),%rax
  7f8ac5:	movzwl (%r12),%ecx
  7f8aca:	mov    (%rax,%rcx,8),%rsi
  7f8ace:	mov    %r15,%rdi
  7f8ad1:	vzeroupper
  7f8ad4:	call   9d0c00 <MVM_thread_set_self_name@plt>
  7f8ad9:	mov    0x28(%rsp),%rax
  7f8ade:	lea    0x2(%rax),%rcx
  7f8ae2:	add    $0x4,%rax
  7f8ae6:	mov    %rax,%r12
  7f8ae9:	movzwl (%rcx),%eax
  7f8aec:	mov    %r12,0x28(%rsp)
  7f8af1:	mov    %eax,%r13d
  7f8af4:	jmp    *0x0(%rbp,%r13,8)
  7f8af9:	mov    0x30(%rsp),%rax
  7f8afe:	movzwl 0x2(%r12),%ecx
  7f8b04:	mov    (%rax,%rcx,8),%rdx
  7f8b08:	movzwl 0x4(%r12),%ecx
  7f8b0e:	mov    (%rax,%rcx,8),%rcx
  7f8b12:	movzwl 0x6(%r12),%esi
  7f8b18:	mov    (%rax,%rsi,8),%rax
  7f8b1c:	mov    %rcx,0xa0(%rsp)
  7f8b24:	mov    %rax,0xa8(%rsp)
  7f8b2c:	testb  $0x1,0xc(%rdx)
  7f8b30:	jne    7f8b55 <MVM_interp_run@@Base+0xecf5>
  7f8b32:	mov    0x10(%rdx),%rsi
  7f8b36:	mov    0x10(%rsi),%rax
  7f8b3a:	lea    0x18(%rdx),%rcx
  7f8b3e:	mov    %rsp,%rdi
  7f8b41:	lea    0x2e0(%rsp),%r8
  7f8b49:	mov    %r8,(%rdi)
  7f8b4c:	movl   $0x4,0x8(%rdi)
  7f8b53:	jmp    7f8b67 <MVM_interp_run@@Base+0xed07>
  7f8b55:	lea    -0x59e425(%rip),%rsi        # 25a737 <MVM_running_threads_context@@Base+0x21a70f>
  7f8b5c:	mov    %r15,%rdi
  7f8b5f:	vzeroupper
  7f8b62:	call   9cfee0 <MVM_exception_throw_not_concrete@plt>
  7f8b67:	lea    0xa0(%rsp),%r9
  7f8b6f:	mov    $0x2,%r8d
  7f8b75:	mov    %r15,%rdi
  7f8b78:	vzeroupper
  7f8b7b:	call   *0xd8(%rax)
  7f8b81:	mov    0x2e0(%rsp),%rax
  7f8b89:	jmp    7f890f <MVM_interp_run@@Base+0xeaaf>
  7f8b8e:	mov    0x30(%rsp),%rax
  7f8b93:	movzwl 0x2(%r12),%ecx
  7f8b99:	mov    (%rax,%rcx,8),%rdx
  7f8b9d:	movzwl 0x4(%r12),%ecx
  7f8ba3:	mov    (%rax,%rcx,8),%rcx
  7f8ba7:	movzwl 0x6(%r12),%esi
  7f8bad:	mov    (%rax,%rsi,8),%rax
  7f8bb1:	mov    %rcx,0xa0(%rsp)
  7f8bb9:	mov    %rax,0xa8(%rsp)
  7f8bc1:	testb  $0x1,0xc(%rdx)
  7f8bc5:	jne    7f8c0f <MVM_interp_run@@Base+0xedaf>
  7f8bc7:	mov    0x10(%rdx),%rsi
  7f8bcb:	mov    0x10(%rsi),%rax
  7f8bcf:	lea    0x18(%rdx),%rcx
  7f8bd3:	mov    %rsp,%rdi
  7f8bd6:	lea    0x2e0(%rsp),%r8
  7f8bde:	mov    %r8,(%rdi)
  7f8be1:	movl   $0x14,0x8(%rdi)
  7f8be8:	lea    0xa0(%rsp),%r9
  7f8bf0:	mov    $0x2,%r8d
  7f8bf6:	mov    %r15,%rdi
  7f8bf9:	vzeroupper
  7f8bfc:	call   *0xd8(%rax)
  7f8c02:	mov    0x2e0(%rsp),%rax
  7f8c0a:	jmp    7f3f83 <MVM_interp_run@@Base+0xa123>
  7f8c0f:	lea    -0x5b6f8b(%rip),%rsi        # 241c8b <MVM_running_threads_context@@Base+0x201c63>
  7f8c16:	mov    %r15,%rdi
  7f8c19:	vzeroupper
  7f8c1c:	call   9cfee0 <MVM_exception_throw_not_concrete@plt>
  7f8c21:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f8c30:	mov    0x30(%rsp),%rax
  7f8c35:	movzwl 0x2(%r12),%ecx
  7f8c3b:	mov    (%rax,%rcx,8),%rdx
  7f8c3f:	movzwl 0x4(%r12),%ecx
  7f8c45:	mov    (%rax,%rcx,8),%rcx
  7f8c49:	movzwl 0x6(%r12),%esi
  7f8c4f:	mov    (%rax,%rsi,8),%rax
  7f8c53:	mov    %rcx,0xa0(%rsp)
  7f8c5b:	mov    %rax,0xa8(%rsp)
  7f8c63:	testb  $0x1,0xc(%rdx)
  7f8c67:	jne    7f8cdf <MVM_interp_run@@Base+0xee7f>
  7f8c69:	mov    0x10(%rdx),%rsi
  7f8c6d:	mov    0x10(%rsi),%rax
  7f8c71:	lea    0x18(%rdx),%rcx
  7f8c75:	mov    %rsp,%rdi
  7f8c78:	lea    0x2e0(%rsp),%r8
  7f8c80:	mov    %r8,(%rdi)
  7f8c83:	movl   $0x6,0x8(%rdi)
  7f8c8a:	lea    0xa0(%rsp),%r9
  7f8c92:	mov    $0x2,%r8d
  7f8c98:	mov    %r15,%rdi
  7f8c9b:	vzeroupper
  7f8c9e:	call   *0xd8(%rax)
  7f8ca4:	vmovsd 0x2e0(%rsp),%xmm0
  7f8cad:	mov    0x30(%rsp),%rax
  7f8cb2:	mov    0x28(%rsp),%rcx
  7f8cb7:	movzwl (%rcx),%ecx
  7f8cba:	vmovsd %xmm0,(%rax,%rcx,8)
  7f8cbf:	mov    0x28(%rsp),%rax
  7f8cc4:	lea    0x8(%rax),%rcx
  7f8cc8:	add    $0xa,%rax
  7f8ccc:	mov    %rax,%r12
  7f8ccf:	movzwl (%rcx),%eax
  7f8cd2:	mov    %r12,0x28(%rsp)
  7f8cd7:	mov    %eax,%r13d
  7f8cda:	jmp    *0x0(%rbp,%r13,8)
  7f8cdf:	lea    -0x5a3fd5(%rip),%rsi        # 254d11 <MVM_running_threads_context@@Base+0x214ce9>
  7f8ce6:	mov    %r15,%rdi
  7f8ce9:	vzeroupper
  7f8cec:	call   9cfee0 <MVM_exception_throw_not_concrete@plt>
  7f8cf1:	mov    0x30(%rsp),%rax
  7f8cf6:	movzwl 0x2(%r12),%ecx
  7f8cfc:	mov    (%rax,%rcx,8),%rdx
  7f8d00:	movzwl 0x4(%r12),%ecx
  7f8d06:	mov    (%rax,%rcx,8),%rcx
  7f8d0a:	movzwl 0x6(%r12),%esi
  7f8d10:	mov    (%rax,%rsi,8),%rax
  7f8d14:	mov    %rcx,0xa0(%rsp)
  7f8d1c:	mov    %rax,0xa8(%rsp)
  7f8d24:	testb  $0x1,0xc(%rdx)
  7f8d28:	jne    7f8d50 <MVM_interp_run@@Base+0xeef0>
  7f8d2a:	mov    0x10(%rdx),%rsi
  7f8d2e:	mov    0x10(%rsi),%rax
  7f8d32:	lea    0x18(%rdx),%rcx
  7f8d36:	mov    %rsp,%rdi
  7f8d39:	lea    0x2e0(%rsp),%r8
  7f8d41:	mov    %r8,(%rdi)
  7f8d44:	movl   $0x7,0x8(%rdi)
  7f8d4b:	jmp    7f8b67 <MVM_interp_run@@Base+0xed07>
  7f8d50:	lea    -0x5ad6b2(%rip),%rsi        # 24b6a5 <MVM_running_threads_context@@Base+0x20b67d>
  7f8d57:	mov    %r15,%rdi
  7f8d5a:	vzeroupper
  7f8d5d:	call   9cfee0 <MVM_exception_throw_not_concrete@plt>
  7f8d62:	mov    0x30(%rsp),%rax
  7f8d67:	movzwl 0x2(%r12),%ecx
  7f8d6d:	mov    (%rax,%rcx,8),%rdx
  7f8d71:	movzwl 0x4(%r12),%ecx
  7f8d77:	mov    (%rax,%rcx,8),%rcx
  7f8d7b:	movzwl 0x6(%r12),%esi
  7f8d81:	mov    (%rax,%rsi,8),%rax
  7f8d85:	mov    %rcx,0xa0(%rsp)
  7f8d8d:	mov    %rax,0xa8(%rsp)
  7f8d95:	testb  $0x1,0xc(%rdx)
  7f8d99:	jne    7f8dc1 <MVM_interp_run@@Base+0xef61>
  7f8d9b:	mov    0x10(%rdx),%rsi
  7f8d9f:	mov    0x10(%rsi),%rax
  7f8da3:	lea    0x18(%rdx),%rcx
  7f8da7:	mov    %rsp,%rdi
  7f8daa:	lea    0x2e0(%rsp),%r8
  7f8db2:	mov    %r8,(%rdi)
  7f8db5:	movl   $0x8,0x8(%rdi)
  7f8dbc:	jmp    7f8b67 <MVM_interp_run@@Base+0xed07>
  7f8dc1:	lea    -0x5a7576(%rip),%rsi        # 251852 <MVM_running_threads_context@@Base+0x21182a>
  7f8dc8:	mov    %r15,%rdi
  7f8dcb:	vzeroupper
  7f8dce:	call   9cfee0 <MVM_exception_throw_not_concrete@plt>
  7f8dd3:	mov    0x30(%rsp),%rax
  7f8dd8:	movzwl 0x2(%r12),%ecx
  7f8dde:	mov    (%rax,%rcx,8),%rdx
  7f8de2:	movzwl 0x4(%r12),%ecx
  7f8de8:	mov    (%rax,%rcx,8),%rcx
  7f8dec:	movzwl 0x6(%r12),%esi
  7f8df2:	mov    (%rax,%rsi,8),%rsi
  7f8df6:	movzwl 0x8(%r12),%edi
  7f8dfc:	mov    (%rax,%rdi,8),%rax
  7f8e00:	mov    %rcx,0xa0(%rsp)
  7f8e08:	mov    %rsi,0xa8(%rsp)
  7f8e10:	mov    %rax,0xb0(%rsp)
  7f8e18:	testb  $0x1,0xc(%rdx)
  7f8e1c:	jne    7f8e41 <MVM_interp_run@@Base+0xefe1>
  7f8e1e:	mov    0x10(%rdx),%rsi
  7f8e22:	mov    0x10(%rsi),%rax
  7f8e26:	lea    0x18(%rdx),%rcx
  7f8e2a:	mov    %rsp,%rdi
  7f8e2d:	lea    0x2e0(%rsp),%r8
  7f8e35:	mov    %r8,(%rdi)
  7f8e38:	movl   $0x4,0x8(%rdi)
  7f8e3f:	jmp    7f8e53 <MVM_interp_run@@Base+0xeff3>
  7f8e41:	lea    -0x59e727(%rip),%rsi        # 25a721 <MVM_running_threads_context@@Base+0x21a6f9>
  7f8e48:	mov    %r15,%rdi
  7f8e4b:	vzeroupper
  7f8e4e:	call   9cfee0 <MVM_exception_throw_not_concrete@plt>
  7f8e53:	lea    0xa0(%rsp),%r9
  7f8e5b:	mov    $0x3,%r8d
  7f8e61:	mov    %r15,%rdi
  7f8e64:	vzeroupper
  7f8e67:	call   *0xd8(%rax)
  7f8e6d:	mov    0x2e0(%rsp),%rax
  7f8e75:	mov    0x30(%rsp),%rcx
  7f8e7a:	mov    0x28(%rsp),%rdx
  7f8e7f:	movzwl (%rdx),%edx
  7f8e82:	mov    %rax,(%rcx,%rdx,8)
  7f8e86:	mov    0x28(%rsp),%rax
  7f8e8b:	lea    0xa(%rax),%rcx
  7f8e8f:	add    $0xc,%rax
  7f8e93:	mov    %rax,%r12
  7f8e96:	movzwl (%rcx),%eax
  7f8e99:	mov    %r12,0x28(%rsp)
  7f8e9e:	mov    %eax,%r13d
  7f8ea1:	jmp    *0x0(%rbp,%r13,8)
  7f8ea6:	mov    0x30(%rsp),%rax
  7f8eab:	movzwl 0x2(%r12),%ecx
  7f8eb1:	mov    (%rax,%rcx,8),%rdx
  7f8eb5:	movzwl 0x4(%r12),%ecx
  7f8ebb:	mov    (%rax,%rcx,8),%rcx
  7f8ebf:	movzwl 0x6(%r12),%esi
  7f8ec5:	mov    (%rax,%rsi,8),%rsi
  7f8ec9:	movzwl 0x8(%r12),%edi
  7f8ecf:	mov    (%rax,%rdi,8),%rax
  7f8ed3:	mov    %rcx,0xa0(%rsp)
  7f8edb:	mov    %rsi,0xa8(%rsp)
  7f8ee3:	mov    %rax,0xb0(%rsp)
  7f8eeb:	testb  $0x1,0xc(%rdx)
  7f8eef:	jne    7f8f17 <MVM_interp_run@@Base+0xf0b7>
  7f8ef1:	mov    0x10(%rdx),%rsi
  7f8ef5:	mov    0x10(%rsi),%rax
  7f8ef9:	lea    0x18(%rdx),%rcx
  7f8efd:	mov    %rsp,%rdi
  7f8f00:	lea    0x2e0(%rsp),%r8
  7f8f08:	mov    %r8,(%rdi)
  7f8f0b:	movl   $0x14,0x8(%rdi)
  7f8f12:	jmp    7f8e53 <MVM_interp_run@@Base+0xeff3>
  7f8f17:	lea    -0x5b72a9(%rip),%rsi        # 241c75 <MVM_running_threads_context@@Base+0x201c4d>
  7f8f1e:	mov    %r15,%rdi
  7f8f21:	vzeroupper
  7f8f24:	call   9cfee0 <MVM_exception_throw_not_concrete@plt>
  7f8f29:	nopl   0x0(%rax)
  7f8f30:	mov    0x30(%rsp),%rax
  7f8f35:	movzwl 0x2(%r12),%ecx
  7f8f3b:	mov    (%rax,%rcx,8),%rdx
  7f8f3f:	movzwl 0x4(%r12),%ecx
  7f8f45:	mov    (%rax,%rcx,8),%rcx
  7f8f49:	movzwl 0x6(%r12),%esi
  7f8f4f:	mov    (%rax,%rsi,8),%rsi
  7f8f53:	movzwl 0x8(%r12),%edi
  7f8f59:	mov    (%rax,%rdi,8),%rax
  7f8f5d:	mov    %rcx,0xa0(%rsp)
  7f8f65:	mov    %rsi,0xa8(%rsp)
  7f8f6d:	mov    %rax,0xb0(%rsp)
  7f8f75:	testb  $0x1,0xc(%rdx)
  7f8f79:	jne    7f8ff1 <MVM_interp_run@@Base+0xf191>
  7f8f7b:	mov    0x10(%rdx),%rsi
  7f8f7f:	mov    0x10(%rsi),%rax
  7f8f83:	lea    0x18(%rdx),%rcx
  7f8f87:	mov    %rsp,%rdi
  7f8f8a:	lea    0x2e0(%rsp),%r8
  7f8f92:	mov    %r8,(%rdi)
  7f8f95:	movl   $0x6,0x8(%rdi)
  7f8f9c:	lea    0xa0(%rsp),%r9
  7f8fa4:	mov    $0x3,%r8d
  7f8faa:	mov    %r15,%rdi
  7f8fad:	vzeroupper
  7f8fb0:	call   *0xd8(%rax)
  7f8fb6:	vmovsd 0x2e0(%rsp),%xmm0
  7f8fbf:	mov    0x30(%rsp),%rax
  7f8fc4:	mov    0x28(%rsp),%rcx
  7f8fc9:	movzwl (%rcx),%ecx
  7f8fcc:	vmovsd %xmm0,(%rax,%rcx,8)
  7f8fd1:	mov    0x28(%rsp),%rax
  7f8fd6:	lea    0xa(%rax),%rcx
  7f8fda:	add    $0xc,%rax
  7f8fde:	mov    %rax,%r12
  7f8fe1:	movzwl (%rcx),%eax
  7f8fe4:	mov    %r12,0x28(%rsp)
  7f8fe9:	mov    %eax,%r13d
  7f8fec:	jmp    *0x0(%rbp,%r13,8)
  7f8ff1:	lea    -0x5a42fd(%rip),%rsi        # 254cfb <MVM_running_threads_context@@Base+0x214cd3>
  7f8ff8:	mov    %r15,%rdi
  7f8ffb:	vzeroupper
  7f8ffe:	call   9cfee0 <MVM_exception_throw_not_concrete@plt>
  7f9003:	mov    0x30(%rsp),%rax
  7f9008:	movzwl 0x2(%r12),%ecx
  7f900e:	mov    (%rax,%rcx,8),%rdx
  7f9012:	movzwl 0x4(%r12),%ecx
  7f9018:	mov    (%rax,%rcx,8),%rcx
  7f901c:	movzwl 0x6(%r12),%esi
  7f9022:	mov    (%rax,%rsi,8),%rsi
  7f9026:	movzwl 0x8(%r12),%edi
  7f902c:	mov    (%rax,%rdi,8),%rax
  7f9030:	mov    %rcx,0xa0(%rsp)
  7f9038:	mov    %rsi,0xa8(%rsp)
  7f9040:	mov    %rax,0xb0(%rsp)
  7f9048:	testb  $0x1,0xc(%rdx)
  7f904c:	jne    7f9074 <MVM_interp_run@@Base+0xf214>
  7f904e:	mov    0x10(%rdx),%rsi
  7f9052:	mov    0x10(%rsi),%rax
  7f9056:	lea    0x18(%rdx),%rcx
  7f905a:	mov    %rsp,%rdi
  7f905d:	lea    0x2e0(%rsp),%r8
  7f9065:	mov    %r8,(%rdi)
  7f9068:	movl   $0x7,0x8(%rdi)
  7f906f:	jmp    7f8e53 <MVM_interp_run@@Base+0xeff3>
  7f9074:	lea    -0x5ad9ec(%rip),%rsi        # 24b68f <MVM_running_threads_context@@Base+0x20b667>
  7f907b:	mov    %r15,%rdi
  7f907e:	vzeroupper
  7f9081:	call   9cfee0 <MVM_exception_throw_not_concrete@plt>
  7f9086:	mov    0x30(%rsp),%rax
  7f908b:	movzwl 0x2(%r12),%ecx
  7f9091:	mov    (%rax,%rcx,8),%rdx
  7f9095:	movzwl 0x4(%r12),%ecx
  7f909b:	mov    (%rax,%rcx,8),%rcx
  7f909f:	movzwl 0x6(%r12),%esi
  7f90a5:	mov    (%rax,%rsi,8),%rsi
  7f90a9:	movzwl 0x8(%r12),%edi
  7f90af:	mov    (%rax,%rdi,8),%rax
  7f90b3:	mov    %rcx,0xa0(%rsp)
  7f90bb:	mov    %rsi,0xa8(%rsp)
  7f90c3:	mov    %rax,0xb0(%rsp)
  7f90cb:	testb  $0x1,0xc(%rdx)
  7f90cf:	jne    7f90f7 <MVM_interp_run@@Base+0xf297>
  7f90d1:	mov    0x10(%rdx),%rsi
  7f90d5:	mov    0x10(%rsi),%rax
  7f90d9:	lea    0x18(%rdx),%rcx
  7f90dd:	mov    %rsp,%rdi
  7f90e0:	lea    0x2e0(%rsp),%r8
  7f90e8:	mov    %r8,(%rdi)
  7f90eb:	movl   $0x8,0x8(%rdi)
  7f90f2:	jmp    7f8e53 <MVM_interp_run@@Base+0xeff3>
  7f90f7:	lea    -0x5a78c2(%rip),%rsi        # 25183c <MVM_running_threads_context@@Base+0x211814>
  7f90fe:	mov    %r15,%rdi
  7f9101:	vzeroupper
  7f9104:	call   9cfee0 <MVM_exception_throw_not_concrete@plt>
  7f9109:	mov    0x30(%rsp),%rax
  7f910e:	movzwl 0x2(%r12),%ecx
  7f9114:	mov    (%rax,%rcx,8),%r14
  7f9118:	testb  $0x1,0xc(%r14)
  7f911d:	jne    7f916e <MVM_interp_run@@Base+0xf30e>
  7f911f:	movzwl 0x4(%r12),%ecx
  7f9125:	mov    (%rax,%rcx,8),%rsi
  7f9129:	lea    0xa0(%rsp),%rdx
  7f9131:	mov    %r15,%rdi
  7f9134:	vzeroupper
  7f9137:	call   9d16b0 <MVM_repr_populate_indices_array@plt>
  7f913c:	mov    0x10(%r14),%rsi
  7f9140:	mov    0x10(%rsi),%rax
  7f9144:	lea    0x18(%r14),%rcx
  7f9148:	mov    0xa0(%rsp),%r8
  7f9150:	mov    0x2d8(%r15),%r9
  7f9157:	mov    %rsp,%rdx
  7f915a:	lea    0x2e0(%rsp),%rdi
  7f9162:	mov    %rdi,(%rdx)
  7f9165:	movl   $0x4,0x8(%rdx)
  7f916c:	jmp    7f9183 <MVM_interp_run@@Base+0xf323>
  7f916e:	lea    -0x59eaa4(%rip),%rsi        # 25a6d1 <MVM_running_threads_context@@Base+0x21a6a9>
  7f9175:	mov    %r15,%rdi
  7f9178:	mov    %r14,%rdx
  7f917b:	vzeroupper
  7f917e:	call   9cfee0 <MVM_exception_throw_not_concrete@plt>
  7f9183:	mov    %r15,%rdi
  7f9186:	mov    %r14,%rdx
  7f9189:	call   *0xd8(%rax)
  7f918f:	mov    0x2e0(%rsp),%rax
  7f9197:	jmp    7fa2d1 <MVM_interp_run@@Base+0x10471>
  7f919c:	mov    0x30(%rsp),%rax
  7f91a1:	movzwl 0x2(%r12),%ecx
  7f91a7:	mov    (%rax,%rcx,8),%r14
  7f91ab:	testb  $0x1,0xc(%r14)
  7f91b0:	jne    7f9218 <MVM_interp_run@@Base+0xf3b8>
  7f91b2:	movzwl 0x4(%r12),%ecx
  7f91b8:	mov    (%rax,%rcx,8),%rsi
  7f91bc:	lea    0xa0(%rsp),%rdx
  7f91c4:	mov    %r15,%rdi
  7f91c7:	vzeroupper
  7f91ca:	call   9d16b0 <MVM_repr_populate_indices_array@plt>
  7f91cf:	mov    0x10(%r14),%rsi
  7f91d3:	mov    0x10(%rsi),%rax
  7f91d7:	lea    0x18(%r14),%rcx
  7f91db:	mov    0xa0(%rsp),%r8
  7f91e3:	mov    0x2d8(%r15),%r9
  7f91ea:	mov    %rsp,%rdx
  7f91ed:	lea    0x2e0(%rsp),%rdi
  7f91f5:	mov    %rdi,(%rdx)
  7f91f8:	movl   $0x14,0x8(%rdx)
  7f91ff:	mov    %r15,%rdi
  7f9202:	mov    %r14,%rdx
  7f9205:	call   *0xd8(%rax)
  7f920b:	mov    0x2e0(%rsp),%rax
  7f9213:	jmp    7f54b4 <MVM_interp_run@@Base+0xb654>
  7f9218:	lea    -0x5b75cd(%rip),%rsi        # 241c52 <MVM_running_threads_context@@Base+0x201c2a>
  7f921f:	mov    %r15,%rdi
  7f9222:	mov    %r14,%rdx
  7f9225:	vzeroupper
  7f9228:	call   9cfee0 <MVM_exception_throw_not_concrete@plt>
  7f922d:	mov    0x30(%rsp),%rax
  7f9232:	movzwl 0x2(%r12),%ecx
  7f9238:	mov    (%rax,%rcx,8),%r14
  7f923c:	testb  $0x1,0xc(%r14)
  7f9241:	jne    7f92aa <MVM_interp_run@@Base+0xf44a>
  7f9243:	movzwl 0x4(%r12),%ecx
  7f9249:	mov    (%rax,%rcx,8),%rsi
  7f924d:	lea    0xa0(%rsp),%rdx
  7f9255:	mov    %r15,%rdi
  7f9258:	vzeroupper
  7f925b:	call   9d16b0 <MVM_repr_populate_indices_array@plt>
  7f9260:	mov    0x10(%r14),%rsi
  7f9264:	mov    0x10(%rsi),%rax
  7f9268:	lea    0x18(%r14),%rcx
  7f926c:	mov    0xa0(%rsp),%r8
  7f9274:	mov    0x2d8(%r15),%r9
  7f927b:	mov    %rsp,%rdx
  7f927e:	lea    0x2e0(%rsp),%rdi
  7f9286:	mov    %rdi,(%rdx)
  7f9289:	movl   $0x6,0x8(%rdx)
  7f9290:	mov    %r15,%rdi
  7f9293:	mov    %r14,%rdx
  7f9296:	call   *0xd8(%rax)
  7f929c:	vmovsd 0x2e0(%rsp),%xmm0
  7f92a5:	jmp    7fa929 <MVM_interp_run@@Base+0x10ac9>
  7f92aa:	lea    -0x5a4600(%rip),%rsi        # 254cb1 <MVM_running_threads_context@@Base+0x214c89>
  7f92b1:	mov    %r15,%rdi
  7f92b4:	mov    %r14,%rdx
  7f92b7:	vzeroupper
  7f92ba:	call   9cfee0 <MVM_exception_throw_not_concrete@plt>
  7f92bf:	mov    0x30(%rsp),%rax
  7f92c4:	movzwl 0x2(%r12),%ecx
  7f92ca:	mov    (%rax,%rcx,8),%r14
  7f92ce:	testb  $0x1,0xc(%r14)
  7f92d3:	jne    7f9327 <MVM_interp_run@@Base+0xf4c7>
  7f92d5:	movzwl 0x4(%r12),%ecx
  7f92db:	mov    (%rax,%rcx,8),%rsi
  7f92df:	lea    0xa0(%rsp),%rdx
  7f92e7:	mov    %r15,%rdi
  7f92ea:	vzeroupper
  7f92ed:	call   9d16b0 <MVM_repr_populate_indices_array@plt>
  7f92f2:	mov    0x10(%r14),%rsi
  7f92f6:	mov    0x10(%rsi),%rax
  7f92fa:	lea    0x18(%r14),%rcx
  7f92fe:	mov    0xa0(%rsp),%r8
  7f9306:	mov    0x2d8(%r15),%r9
  7f930d:	mov    %rsp,%rdx
  7f9310:	lea    0x2e0(%rsp),%rdi
  7f9318:	mov    %rdi,(%rdx)
  7f931b:	movl   $0x7,0x8(%rdx)
  7f9322:	jmp    7f9183 <MVM_interp_run@@Base+0xf323>
  7f9327:	lea    -0x5adcd5(%rip),%rsi        # 24b659 <MVM_running_threads_context@@Base+0x20b631>
  7f932e:	mov    %r15,%rdi
  7f9331:	mov    %r14,%rdx
  7f9334:	vzeroupper
  7f9337:	call   9cfee0 <MVM_exception_throw_not_concrete@plt>
  7f933c:	mov    0x30(%rsp),%rax
  7f9341:	movzwl 0x2(%r12),%ecx
  7f9347:	mov    (%rax,%rcx,8),%r14
  7f934b:	testb  $0x1,0xc(%r14)
  7f9350:	jne    7f93a4 <MVM_interp_run@@Base+0xf544>
  7f9352:	movzwl 0x4(%r12),%ecx
  7f9358:	mov    (%rax,%rcx,8),%rsi
  7f935c:	lea    0xa0(%rsp),%rdx
  7f9364:	mov    %r15,%rdi
  7f9367:	vzeroupper
  7f936a:	call   9d16b0 <MVM_repr_populate_indices_array@plt>
  7f936f:	mov    0x10(%r14),%rsi
  7f9373:	mov    0x10(%rsi),%rax
  7f9377:	lea    0x18(%r14),%rcx
  7f937b:	mov    0xa0(%rsp),%r8
  7f9383:	mov    0x2d8(%r15),%r9
  7f938a:	mov    %rsp,%rdx
  7f938d:	lea    0x2e0(%rsp),%rdi
  7f9395:	mov    %rdi,(%rdx)
  7f9398:	movl   $0x8,0x8(%rdx)
  7f939f:	jmp    7f9183 <MVM_interp_run@@Base+0xf323>
  7f93a4:	lea    -0x5a7bac(%rip),%rsi        # 2517ff <MVM_running_threads_context@@Base+0x2117d7>
  7f93ab:	mov    %r15,%rdi
  7f93ae:	mov    %r14,%rdx
  7f93b1:	vzeroupper
  7f93b4:	call   9cfee0 <MVM_exception_throw_not_concrete@plt>
  7f93b9:	mov    0x30(%rsp),%rax
  7f93be:	movzwl (%r12),%ecx
  7f93c3:	mov    (%rax,%rcx,8),%rdx
  7f93c7:	movzwl 0x2(%r12),%ecx
  7f93cd:	mov    (%rax,%rcx,8),%rcx
  7f93d1:	movzwl 0x4(%r12),%esi
  7f93d7:	mov    (%rax,%rsi,8),%rsi
  7f93db:	movzwl 0x6(%r12),%edi
  7f93e1:	mov    (%rax,%rdi,8),%rax
  7f93e5:	mov    %rcx,0xa0(%rsp)
  7f93ed:	mov    %rsi,0xa8(%rsp)
  7f93f5:	testb  $0x1,0xc(%rdx)
  7f93f9:	jne    7f9416 <MVM_interp_run@@Base+0xf5b6>
  7f93fb:	mov    0x10(%rdx),%rsi
  7f93ff:	mov    0x10(%rsi),%r10
  7f9403:	lea    0x18(%rdx),%rcx
  7f9407:	mov    %rsp,%rdi
  7f940a:	mov    %rax,(%rdi)
  7f940d:	movl   $0x4,0x8(%rdi)
  7f9414:	jmp    7f9428 <MVM_interp_run@@Base+0xf5c8>
  7f9416:	lea    -0x59ecdc(%rip),%rsi        # 25a741 <MVM_running_threads_context@@Base+0x21a719>
  7f941d:	mov    %r15,%rdi
  7f9420:	vzeroupper
  7f9423:	call   9cfee0 <MVM_exception_throw_not_concrete@plt>
  7f9428:	lea    0xa0(%rsp),%r9
  7f9430:	mov    $0x2,%r8d
  7f9436:	mov    %r15,%rdi
  7f9439:	vzeroupper
  7f943c:	call   *0xe0(%r10)
  7f9443:	mov    0x28(%rsp),%rax
  7f9448:	lea    0x8(%rax),%rcx
  7f944c:	add    $0xa,%rax
  7f9450:	mov    %rax,%r12
  7f9453:	movzwl (%rcx),%eax
  7f9456:	mov    %r12,0x28(%rsp)
  7f945b:	mov    %eax,%r13d
  7f945e:	jmp    *0x0(%rbp,%r13,8)
  7f9463:	mov    0x30(%rsp),%rax
  7f9468:	movzwl (%r12),%ecx
  7f946d:	mov    (%rax,%rcx,8),%rdx
  7f9471:	movzwl 0x2(%r12),%ecx
  7f9477:	mov    (%rax,%rcx,8),%rcx
  7f947b:	movzwl 0x4(%r12),%esi
  7f9481:	mov    (%rax,%rsi,8),%rsi
  7f9485:	movzwl 0x6(%r12),%edi
  7f948b:	mov    (%rax,%rdi,8),%rax
  7f948f:	mov    %rcx,0xa0(%rsp)
  7f9497:	mov    %rsi,0xa8(%rsp)
  7f949f:	testb  $0x1,0xc(%rdx)
  7f94a3:	jne    7f94c3 <MVM_interp_run@@Base+0xf663>
  7f94a5:	mov    0x10(%rdx),%rsi
  7f94a9:	mov    0x10(%rsi),%r10
  7f94ad:	lea    0x18(%rdx),%rcx
  7f94b1:	mov    %rsp,%rdi
  7f94b4:	mov    %rax,(%rdi)
  7f94b7:	movl   $0x14,0x8(%rdi)
  7f94be:	jmp    7f9428 <MVM_interp_run@@Base+0xf5c8>
  7f94c3:	lea    -0x5b7835(%rip),%rsi        # 241c95 <MVM_running_threads_context@@Base+0x201c6d>
  7f94ca:	mov    %r15,%rdi
  7f94cd:	vzeroupper
  7f94d0:	call   9cfee0 <MVM_exception_throw_not_concrete@plt>
  7f94d5:	mov    0x30(%rsp),%rax
  7f94da:	movzwl (%r12),%ecx
  7f94df:	mov    (%rax,%rcx,8),%rdx
  7f94e3:	movzwl 0x2(%r12),%ecx
  7f94e9:	mov    (%rax,%rcx,8),%rcx
  7f94ed:	movzwl 0x4(%r12),%esi
  7f94f3:	mov    (%rax,%rsi,8),%rsi
  7f94f7:	movzwl 0x6(%r12),%edi
  7f94fd:	mov    (%rax,%rdi,8),%rax
  7f9501:	mov    %rcx,0xa0(%rsp)
  7f9509:	mov    %rsi,0xa8(%rsp)
  7f9511:	testb  $0x1,0xc(%rdx)
  7f9515:	jne    7f9535 <MVM_interp_run@@Base+0xf6d5>
  7f9517:	mov    0x10(%rdx),%rsi
  7f951b:	mov    0x10(%rsi),%r10
  7f951f:	lea    0x18(%rdx),%rcx
  7f9523:	mov    %rsp,%rdi
  7f9526:	mov    %rax,(%rdi)
  7f9529:	movl   $0x6,0x8(%rdi)
  7f9530:	jmp    7f9428 <MVM_interp_run@@Base+0xf5c8>
  7f9535:	lea    -0x5a4821(%rip),%rsi        # 254d1b <MVM_running_threads_context@@Base+0x214cf3>
  7f953c:	mov    %r15,%rdi
  7f953f:	vzeroupper
  7f9542:	call   9cfee0 <MVM_exception_throw_not_concrete@plt>
  7f9547:	mov    0x30(%rsp),%rax
  7f954c:	movzwl (%r12),%ecx
  7f9551:	mov    (%rax,%rcx,8),%rdx
  7f9555:	movzwl 0x2(%r12),%ecx
  7f955b:	mov    (%rax,%rcx,8),%rcx
  7f955f:	movzwl 0x4(%r12),%esi
  7f9565:	mov    (%rax,%rsi,8),%rsi
  7f9569:	movzwl 0x6(%r12),%edi
  7f956f:	mov    (%rax,%rdi,8),%rax
  7f9573:	mov    %rcx,0xa0(%rsp)
  7f957b:	mov    %rsi,0xa8(%rsp)
  7f9583:	testb  $0x1,0xc(%rdx)
  7f9587:	jne    7f95a7 <MVM_interp_run@@Base+0xf747>
  7f9589:	mov    0x10(%rdx),%rsi
  7f958d:	mov    0x10(%rsi),%r10
  7f9591:	lea    0x18(%rdx),%rcx
  7f9595:	mov    %rsp,%rdi
  7f9598:	mov    %rax,(%rdi)
  7f959b:	movl   $0x7,0x8(%rdi)
  7f95a2:	jmp    7f9428 <MVM_interp_run@@Base+0xf5c8>
  7f95a7:	lea    -0x5adeff(%rip),%rsi        # 24b6af <MVM_running_threads_context@@Base+0x20b687>
  7f95ae:	mov    %r15,%rdi
  7f95b1:	vzeroupper
  7f95b4:	call   9cfee0 <MVM_exception_throw_not_concrete@plt>
  7f95b9:	mov    0x30(%rsp),%rax
  7f95be:	movzwl (%r12),%ecx
  7f95c3:	mov    (%rax,%rcx,8),%rdx
  7f95c7:	movzwl 0x2(%r12),%ecx
  7f95cd:	mov    (%rax,%rcx,8),%rcx
  7f95d1:	movzwl 0x4(%r12),%esi
  7f95d7:	mov    (%rax,%rsi,8),%rsi
  7f95db:	movzwl 0x6(%r12),%edi
  7f95e1:	mov    (%rax,%rdi,8),%rax
  7f95e5:	mov    %rcx,0xa0(%rsp)
  7f95ed:	mov    %rsi,0xa8(%rsp)
  7f95f5:	testb  $0x1,0xc(%rdx)
  7f95f9:	jne    7f9619 <MVM_interp_run@@Base+0xf7b9>
  7f95fb:	mov    0x10(%rdx),%rsi
  7f95ff:	mov    0x10(%rsi),%r10
  7f9603:	lea    0x18(%rdx),%rcx
  7f9607:	mov    %rsp,%rdi
  7f960a:	mov    %rax,(%rdi)
  7f960d:	movl   $0x8,0x8(%rdi)
  7f9614:	jmp    7f9428 <MVM_interp_run@@Base+0xf5c8>
  7f9619:	lea    -0x5a7dc4(%rip),%rsi        # 25185c <MVM_running_threads_context@@Base+0x211834>
  7f9620:	mov    %r15,%rdi
  7f9623:	vzeroupper
  7f9626:	call   9cfee0 <MVM_exception_throw_not_concrete@plt>
  7f962b:	mov    0x30(%rsp),%rax
  7f9630:	movzwl (%r12),%ecx
  7f9635:	mov    (%rax,%rcx,8),%rdx
  7f9639:	movzwl 0x2(%r12),%ecx
  7f963f:	mov    (%rax,%rcx,8),%rcx
  7f9643:	movzwl 0x4(%r12),%esi
  7f9649:	mov    (%rax,%rsi,8),%rsi
  7f964d:	movzwl 0x6(%r12),%edi
  7f9653:	mov    (%rax,%rdi,8),%rdi
  7f9657:	movzwl 0x8(%r12),%r8d
  7f965d:	mov    (%rax,%r8,8),%rax
  7f9661:	mov    %rcx,0xa0(%rsp)
  7f9669:	mov    %rsi,0xa8(%rsp)
  7f9671:	mov    %rdi,0xb0(%rsp)
  7f9679:	testb  $0x1,0xc(%rdx)
  7f967d:	jne    7f969a <MVM_interp_run@@Base+0xf83a>
  7f967f:	mov    0x10(%rdx),%rsi
  7f9683:	mov    0x10(%rsi),%r10
  7f9687:	lea    0x18(%rdx),%rcx
  7f968b:	mov    %rsp,%rdi
  7f968e:	mov    %rax,(%rdi)
  7f9691:	movl   $0x4,0x8(%rdi)
  7f9698:	jmp    7f96ac <MVM_interp_run@@Base+0xf84c>
  7f969a:	lea    -0x59ef76(%rip),%rsi        # 25a72b <MVM_running_threads_context@@Base+0x21a703>
  7f96a1:	mov    %r15,%rdi
  7f96a4:	vzeroupper
  7f96a7:	call   9cfee0 <MVM_exception_throw_not_concrete@plt>
  7f96ac:	lea    0xa0(%rsp),%r9
  7f96b4:	mov    $0x3,%r8d
  7f96ba:	mov    %r15,%rdi
  7f96bd:	vzeroupper
  7f96c0:	call   *0xe0(%r10)
  7f96c7:	mov    0x28(%rsp),%rax
  7f96cc:	lea    0xa(%rax),%rcx
  7f96d0:	add    $0xc,%rax
  7f96d4:	mov    %rax,%r12
  7f96d7:	movzwl (%rcx),%eax
  7f96da:	mov    %r12,0x28(%rsp)
  7f96df:	mov    %eax,%r13d
  7f96e2:	jmp    *0x0(%rbp,%r13,8)
  7f96e7:	nopw   0x0(%rax,%rax,1)
  7f96f0:	mov    0x30(%rsp),%rax
  7f96f5:	movzwl (%r12),%ecx
  7f96fa:	mov    (%rax,%rcx,8),%rdx
  7f96fe:	movzwl 0x2(%r12),%ecx
  7f9704:	mov    (%rax,%rcx,8),%rcx
  7f9708:	movzwl 0x4(%r12),%esi
  7f970e:	mov    (%rax,%rsi,8),%rsi
  7f9712:	movzwl 0x6(%r12),%edi
  7f9718:	mov    (%rax,%rdi,8),%rdi
  7f971c:	movzwl 0x8(%r12),%r8d
  7f9722:	mov    (%rax,%r8,8),%rax
  7f9726:	mov    %rcx,0xa0(%rsp)
  7f972e:	mov    %rsi,0xa8(%rsp)
  7f9736:	mov    %rdi,0xb0(%rsp)
  7f973e:	testb  $0x1,0xc(%rdx)
  7f9742:	jne    7f9798 <MVM_interp_run@@Base+0xf938>
  7f9744:	mov    0x10(%rdx),%rsi
  7f9748:	mov    0x10(%rsi),%r10
  7f974c:	lea    0x18(%rdx),%rcx
  7f9750:	mov    %rsp,%rdi
  7f9753:	mov    %rax,(%rdi)
  7f9756:	movl   $0x14,0x8(%rdi)
  7f975d:	lea    0xa0(%rsp),%r9
  7f9765:	mov    $0x3,%r8d
  7f976b:	mov    %r15,%rdi
  7f976e:	vzeroupper
  7f9771:	call   *0xe0(%r10)
  7f9778:	mov    0x28(%rsp),%rax
  7f977d:	lea    0xa(%rax),%rcx
  7f9781:	add    $0xc,%rax
  7f9785:	mov    %rax,%r12
  7f9788:	movzwl (%rcx),%eax
  7f978b:	mov    %r12,0x28(%rsp)
  7f9790:	mov    %eax,%r13d
  7f9793:	jmp    *0x0(%rbp,%r13,8)
  7f9798:	lea    -0x5b7b20(%rip),%rsi        # 241c7f <MVM_running_threads_context@@Base+0x201c57>
  7f979f:	mov    %r15,%rdi
  7f97a2:	vzeroupper
  7f97a5:	call   9cfee0 <MVM_exception_throw_not_concrete@plt>
  7f97aa:	mov    0x30(%rsp),%rax
  7f97af:	movzwl (%r12),%ecx
  7f97b4:	mov    (%rax,%rcx,8),%rdx
  7f97b8:	movzwl 0x2(%r12),%ecx
  7f97be:	mov    (%rax,%rcx,8),%rcx
  7f97c2:	movzwl 0x4(%r12),%esi
  7f97c8:	mov    (%rax,%rsi,8),%rsi
  7f97cc:	movzwl 0x6(%r12),%edi
  7f97d2:	mov    (%rax,%rdi,8),%rdi
  7f97d6:	movzwl 0x8(%r12),%r8d
  7f97dc:	mov    (%rax,%r8,8),%rax
  7f97e0:	mov    %rcx,0xa0(%rsp)
  7f97e8:	mov    %rsi,0xa8(%rsp)
  7f97f0:	mov    %rdi,0xb0(%rsp)
  7f97f8:	testb  $0x1,0xc(%rdx)
  7f97fc:	jne    7f981c <MVM_interp_run@@Base+0xf9bc>
  7f97fe:	mov    0x10(%rdx),%rsi
  7f9802:	mov    0x10(%rsi),%r10
  7f9806:	lea    0x18(%rdx),%rcx
  7f980a:	mov    %rsp,%rdi
  7f980d:	mov    %rax,(%rdi)
  7f9810:	movl   $0x6,0x8(%rdi)
  7f9817:	jmp    7f96ac <MVM_interp_run@@Base+0xf84c>
  7f981c:	lea    -0x5a4b1e(%rip),%rsi        # 254d05 <MVM_running_threads_context@@Base+0x214cdd>
  7f9823:	mov    %r15,%rdi
  7f9826:	vzeroupper
  7f9829:	call   9cfee0 <MVM_exception_throw_not_concrete@plt>
  7f982e:	mov    0x30(%rsp),%rax
  7f9833:	movzwl (%r12),%ecx
  7f9838:	mov    (%rax,%rcx,8),%rdx
  7f983c:	movzwl 0x2(%r12),%ecx
  7f9842:	mov    (%rax,%rcx,8),%rcx
  7f9846:	movzwl 0x4(%r12),%esi
  7f984c:	mov    (%rax,%rsi,8),%rsi
  7f9850:	movzwl 0x6(%r12),%edi
  7f9856:	mov    (%rax,%rdi,8),%rdi
  7f985a:	movzwl 0x8(%r12),%r8d
  7f9860:	mov    (%rax,%r8,8),%rax
  7f9864:	mov    %rcx,0xa0(%rsp)
  7f986c:	mov    %rsi,0xa8(%rsp)
  7f9874:	mov    %rdi,0xb0(%rsp)
  7f987c:	testb  $0x1,0xc(%rdx)
  7f9880:	jne    7f98a0 <MVM_interp_run@@Base+0xfa40>
  7f9882:	mov    0x10(%rdx),%rsi
  7f9886:	mov    0x10(%rsi),%r10
  7f988a:	lea    0x18(%rdx),%rcx
  7f988e:	mov    %rsp,%rdi
  7f9891:	mov    %rax,(%rdi)
  7f9894:	movl   $0x7,0x8(%rdi)
  7f989b:	jmp    7f96ac <MVM_interp_run@@Base+0xf84c>
  7f98a0:	lea    -0x5ae20e(%rip),%rsi        # 24b699 <MVM_running_threads_context@@Base+0x20b671>
  7f98a7:	mov    %r15,%rdi
  7f98aa:	vzeroupper
  7f98ad:	call   9cfee0 <MVM_exception_throw_not_concrete@plt>
  7f98b2:	mov    0x30(%rsp),%rax
  7f98b7:	movzwl (%r12),%ecx
  7f98bc:	mov    (%rax,%rcx,8),%rdx
  7f98c0:	movzwl 0x2(%r12),%ecx
  7f98c6:	mov    (%rax,%rcx,8),%rcx
  7f98ca:	movzwl 0x4(%r12),%esi
  7f98d0:	mov    (%rax,%rsi,8),%rsi
  7f98d4:	movzwl 0x6(%r12),%edi
  7f98da:	mov    (%rax,%rdi,8),%rdi
  7f98de:	movzwl 0x8(%r12),%r8d
  7f98e4:	mov    (%rax,%r8,8),%rax
  7f98e8:	mov    %rcx,0xa0(%rsp)
  7f98f0:	mov    %rsi,0xa8(%rsp)
  7f98f8:	mov    %rdi,0xb0(%rsp)
  7f9900:	testb  $0x1,0xc(%rdx)
  7f9904:	jne    7f9924 <MVM_interp_run@@Base+0xfac4>
  7f9906:	mov    0x10(%rdx),%rsi
  7f990a:	mov    0x10(%rsi),%r10
  7f990e:	lea    0x18(%rdx),%rcx
  7f9912:	mov    %rsp,%rdi
  7f9915:	mov    %rax,(%rdi)
  7f9918:	movl   $0x8,0x8(%rdi)
  7f991f:	jmp    7f96ac <MVM_interp_run@@Base+0xf84c>
  7f9924:	lea    -0x5a80e5(%rip),%rsi        # 251846 <MVM_running_threads_context@@Base+0x21181e>
  7f992b:	mov    %r15,%rdi
  7f992e:	vzeroupper
  7f9931:	call   9cfee0 <MVM_exception_throw_not_concrete@plt>
  7f9936:	mov    0x30(%rsp),%rax
  7f993b:	movzwl (%r12),%ecx
  7f9940:	mov    (%rax,%rcx,8),%r14
  7f9944:	testb  $0x1,0xc(%r14)
  7f9949:	jne    7f999c <MVM_interp_run@@Base+0xfb3c>
  7f994b:	movzwl 0x2(%r12),%ecx
  7f9951:	mov    (%rax,%rcx,8),%rsi
  7f9955:	movzwl 0x4(%r12),%ecx
  7f995b:	mov    (%rax,%rcx,8),%rbx
  7f995f:	lea    0xa0(%rsp),%rdx
  7f9967:	mov    %r15,%rdi
  7f996a:	vzeroupper
  7f996d:	call   9d16b0 <MVM_repr_populate_indices_array@plt>
  7f9972:	mov    0x10(%r14),%rsi
  7f9976:	mov    0x10(%rsi),%rax
  7f997a:	lea    0x18(%r14),%rcx
  7f997e:	mov    0xa0(%rsp),%r8
  7f9986:	mov    0x2d8(%r15),%r9
  7f998d:	mov    %rsp,%rdx
  7f9990:	mov    %rbx,(%rdx)
  7f9993:	movl   $0x4,0x8(%rdx)
  7f999a:	jmp    7f99b1 <MVM_interp_run@@Base+0xfb51>
  7f999c:	lea    -0x59f2c8(%rip),%rsi        # 25a6db <MVM_running_threads_context@@Base+0x21a6b3>
  7f99a3:	mov    %r15,%rdi
  7f99a6:	mov    %r14,%rdx
  7f99a9:	vzeroupper
  7f99ac:	call   9cfee0 <MVM_exception_throw_not_concrete@plt>
  7f99b1:	mov    %r15,%rdi
  7f99b4:	mov    %r14,%rdx
  7f99b7:	call   *0xe0(%rax)
  7f99bd:	mov    0x28(%rsp),%rax
  7f99c2:	lea    0x6(%rax),%rcx
  7f99c6:	add    $0x8,%rax
  7f99ca:	mov    %rax,%r12
  7f99cd:	movzwl (%rcx),%eax
  7f99d0:	mov    %r12,0x28(%rsp)
  7f99d5:	mov    %eax,%r13d
  7f99d8:	jmp    *0x0(%rbp,%r13,8)
  7f99dd:	nopl   (%rax)
  7f99e0:	mov    0x30(%rsp),%rax
  7f99e5:	movzwl (%r12),%ecx
  7f99ea:	mov    (%rax,%rcx,8),%r14
  7f99ee:	testb  $0x1,0xc(%r14)
  7f99f3:	jne    7f9a70 <MVM_interp_run@@Base+0xfc10>
  7f99f5:	movzwl 0x2(%r12),%ecx
  7f99fb:	mov    (%rax,%rcx,8),%rsi
  7f99ff:	movzwl 0x4(%r12),%ecx
  7f9a05:	mov    (%rax,%rcx,8),%rbx
  7f9a09:	lea    0xa0(%rsp),%rdx
  7f9a11:	mov    %r15,%rdi
  7f9a14:	vzeroupper
  7f9a17:	call   9d16b0 <MVM_repr_populate_indices_array@plt>
  7f9a1c:	mov    0x10(%r14),%rsi
  7f9a20:	mov    0x10(%rsi),%rax
  7f9a24:	lea    0x18(%r14),%rcx
  7f9a28:	mov    0xa0(%rsp),%r8
  7f9a30:	mov    0x2d8(%r15),%r9
  7f9a37:	mov    %rsp,%rdx
  7f9a3a:	mov    %rbx,(%rdx)
  7f9a3d:	movl   $0x14,0x8(%rdx)
  7f9a44:	mov    %r15,%rdi
  7f9a47:	mov    %r14,%rdx
  7f9a4a:	call   *0xe0(%rax)
  7f9a50:	mov    0x28(%rsp),%rax
  7f9a55:	lea    0x6(%rax),%rcx
  7f9a59:	add    $0x8,%rax
  7f9a5d:	mov    %rax,%r12
  7f9a60:	movzwl (%rcx),%eax
  7f9a63:	mov    %r12,0x28(%rsp)
  7f9a68:	mov    %eax,%r13d
  7f9a6b:	jmp    *0x0(%rbp,%r13,8)
  7f9a70:	lea    -0x5b7e1b(%rip),%rsi        # 241c5c <MVM_running_threads_context@@Base+0x201c34>
  7f9a77:	mov    %r15,%rdi
  7f9a7a:	mov    %r14,%rdx
  7f9a7d:	vzeroupper
  7f9a80:	call   9cfee0 <MVM_exception_throw_not_concrete@plt>
  7f9a85:	mov    0x30(%rsp),%rax
  7f9a8a:	movzwl (%r12),%ecx
  7f9a8f:	mov    (%rax,%rcx,8),%r14
  7f9a93:	testb  $0x1,0xc(%r14)
  7f9a98:	jne    7f9aee <MVM_interp_run@@Base+0xfc8e>
  7f9a9a:	movzwl 0x2(%r12),%ecx
  7f9aa0:	mov    (%rax,%rcx,8),%rsi
  7f9aa4:	movzwl 0x4(%r12),%ecx
  7f9aaa:	mov    (%rax,%rcx,8),%rbx
  7f9aae:	lea    0xa0(%rsp),%rdx
  7f9ab6:	mov    %r15,%rdi
  7f9ab9:	vzeroupper
  7f9abc:	call   9d16b0 <MVM_repr_populate_indices_array@plt>
  7f9ac1:	mov    0x10(%r14),%rsi
  7f9ac5:	mov    0x10(%rsi),%rax
  7f9ac9:	lea    0x18(%r14),%rcx
  7f9acd:	mov    0xa0(%rsp),%r8
  7f9ad5:	mov    0x2d8(%r15),%r9
  7f9adc:	mov    %rsp,%rdx
  7f9adf:	mov    %rbx,(%rdx)
  7f9ae2:	movl   $0x6,0x8(%rdx)
  7f9ae9:	jmp    7f99b1 <MVM_interp_run@@Base+0xfb51>
  7f9aee:	lea    -0x5a4e3a(%rip),%rsi        # 254cbb <MVM_running_threads_context@@Base+0x214c93>
  7f9af5:	mov    %r15,%rdi
  7f9af8:	mov    %r14,%rdx
  7f9afb:	vzeroupper
  7f9afe:	call   9cfee0 <MVM_exception_throw_not_concrete@plt>
  7f9b03:	mov    0x30(%rsp),%rax
  7f9b08:	movzwl (%r12),%ecx
  7f9b0d:	mov    (%rax,%rcx,8),%r14
  7f9b11:	testb  $0x1,0xc(%r14)
  7f9b16:	jne    7f9b6c <MVM_interp_run@@Base+0xfd0c>
  7f9b18:	movzwl 0x2(%r12),%ecx
  7f9b1e:	mov    (%rax,%rcx,8),%rsi
  7f9b22:	movzwl 0x4(%r12),%ecx
  7f9b28:	mov    (%rax,%rcx,8),%rbx
  7f9b2c:	lea    0xa0(%rsp),%rdx
  7f9b34:	mov    %r15,%rdi
  7f9b37:	vzeroupper
  7f9b3a:	call   9d16b0 <MVM_repr_populate_indices_array@plt>
  7f9b3f:	mov    0x10(%r14),%rsi
  7f9b43:	mov    0x10(%rsi),%rax
  7f9b47:	lea    0x18(%r14),%rcx
  7f9b4b:	mov    0xa0(%rsp),%r8
  7f9b53:	mov    0x2d8(%r15),%r9
  7f9b5a:	mov    %rsp,%rdx
  7f9b5d:	mov    %rbx,(%rdx)
  7f9b60:	movl   $0x7,0x8(%rdx)
  7f9b67:	jmp    7f99b1 <MVM_interp_run@@Base+0xfb51>
  7f9b6c:	lea    -0x5ae510(%rip),%rsi        # 24b663 <MVM_running_threads_context@@Base+0x20b63b>
  7f9b73:	mov    %r15,%rdi
  7f9b76:	mov    %r14,%rdx
  7f9b79:	vzeroupper
  7f9b7c:	call   9cfee0 <MVM_exception_throw_not_concrete@plt>
  7f9b81:	mov    0x30(%rsp),%rax
  7f9b86:	movzwl (%r12),%ecx
  7f9b8b:	mov    (%rax,%rcx,8),%r14
  7f9b8f:	testb  $0x1,0xc(%r14)
  7f9b94:	jne    7f9bea <MVM_interp_run@@Base+0xfd8a>
  7f9b96:	movzwl 0x2(%r12),%ecx
  7f9b9c:	mov    (%rax,%rcx,8),%rsi
  7f9ba0:	movzwl 0x4(%r12),%ecx
  7f9ba6:	mov    (%rax,%rcx,8),%rbx
  7f9baa:	lea    0xa0(%rsp),%rdx
  7f9bb2:	mov    %r15,%rdi
  7f9bb5:	vzeroupper
  7f9bb8:	call   9d16b0 <MVM_repr_populate_indices_array@plt>
  7f9bbd:	mov    0x10(%r14),%rsi
  7f9bc1:	mov    0x10(%rsi),%rax
  7f9bc5:	lea    0x18(%r14),%rcx
  7f9bc9:	mov    0xa0(%rsp),%r8
  7f9bd1:	mov    0x2d8(%r15),%r9
  7f9bd8:	mov    %rsp,%rdx
  7f9bdb:	mov    %rbx,(%rdx)
  7f9bde:	movl   $0x8,0x8(%rdx)
  7f9be5:	jmp    7f99b1 <MVM_interp_run@@Base+0xfb51>
  7f9bea:	lea    -0x5a83e8(%rip),%rsi        # 251809 <MVM_running_threads_context@@Base+0x2117e1>
  7f9bf1:	mov    %r15,%rdi
  7f9bf4:	mov    %r14,%rdx
  7f9bf7:	vzeroupper
  7f9bfa:	call   9cfee0 <MVM_exception_throw_not_concrete@plt>
  7f9bff:	mov    0x30(%rsp),%rax
  7f9c04:	movzwl 0x2(%r12),%ecx
  7f9c0a:	mov    (%rax,%rcx,8),%rsi
  7f9c0e:	mov    %r15,%rdi
  7f9c11:	vzeroupper
  7f9c14:	call   9d0c10 <MVM_repr_dimensions@plt>
  7f9c19:	jmp    7eaba2 <MVM_interp_run@@Base+0xd42>
  7f9c1e:	xchg   %ax,%ax
  7f9c20:	mov    0x30(%rsp),%rax
  7f9c25:	movzwl (%r12),%ecx
  7f9c2a:	mov    (%rax,%rcx,8),%r14
  7f9c2e:	testb  $0x1,0xc(%r14)
  7f9c33:	jne    7f9c99 <MVM_interp_run@@Base+0xfe39>
  7f9c35:	movzwl 0x2(%r12),%ecx
  7f9c3b:	mov    (%rax,%rcx,8),%rsi
  7f9c3f:	lea    0xa0(%rsp),%rdx
  7f9c47:	mov    %r15,%rdi
  7f9c4a:	vzeroupper
  7f9c4d:	call   9d16b0 <MVM_repr_populate_indices_array@plt>
  7f9c52:	mov    0x10(%r14),%rsi
  7f9c56:	mov    0x10(%rsi),%rax
  7f9c5a:	lea    0x18(%r14),%rcx
  7f9c5e:	mov    0xa0(%rsp),%r8
  7f9c66:	mov    0x2d8(%r15),%r9
  7f9c6d:	mov    %r15,%rdi
  7f9c70:	mov    %r14,%rdx
  7f9c73:	call   *0xf0(%rax)
  7f9c79:	mov    0x28(%rsp),%rax
  7f9c7e:	lea    0x4(%rax),%rcx
  7f9c82:	add    $0x6,%rax
  7f9c86:	mov    %rax,%r12
  7f9c89:	movzwl (%rcx),%eax
  7f9c8c:	mov    %r12,0x28(%rsp)
  7f9c91:	mov    %eax,%r13d
  7f9c94:	jmp    *0x0(%rbp,%r13,8)
  7f9c99:	lea    -0x46e44a(%rip),%rsi        # 38b856 <MVM_running_threads_context@@Base+0x34b82e>
  7f9ca0:	xor    %eax,%eax
  7f9ca2:	mov    %r15,%rdi
  7f9ca5:	vzeroupper
  7f9ca8:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7f9cad:	mov    0x30(%rsp),%rax
  7f9cb2:	movzwl 0x2(%r12),%ecx
  7f9cb8:	mov    (%rax,%rcx,8),%rdx
  7f9cbc:	testb  $0x1,0xc(%rdx)
  7f9cc0:	jne    7f9cf7 <MVM_interp_run@@Base+0xfe97>
  7f9cc2:	mov    0x10(%rdx),%rsi
  7f9cc6:	mov    0x10(%rsi),%rax
  7f9cca:	lea    0x18(%rdx),%rcx
  7f9cce:	lea    0xa0(%rsp),%r8
  7f9cd6:	lea    0x2e0(%rsp),%r9
  7f9cde:	mov    %r15,%rdi
  7f9ce1:	vzeroupper
  7f9ce4:	call   *0xe8(%rax)
  7f9cea:	mov    0xa0(%rsp),%rax
  7f9cf2:	jmp    7eaba2 <MVM_interp_run@@Base+0xd42>
  7f9cf7:	lea    -0x46e426(%rip),%rsi        # 38b8d8 <MVM_running_threads_context@@Base+0x34b8b0>
  7f9cfe:	xor    %eax,%eax
  7f9d00:	mov    %r15,%rdi
  7f9d03:	vzeroupper
  7f9d06:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7f9d0b:	mov    0x30(%rsp),%rax
  7f9d10:	movzwl 0x2(%r12),%ecx
  7f9d16:	mov    (%rax,%rcx,8),%rsi
  7f9d1a:	mov    0x10(%rsi),%rax
  7f9d1e:	mov    0x10(%rax),%rcx
  7f9d22:	testb  $0x1,0xc(%rsi)
  7f9d26:	jne    7f9d41 <MVM_interp_run@@Base+0xfee1>
  7f9d28:	cmpl   $0x10,0x1c8(%rcx)
  7f9d2f:	jne    7f9d41 <MVM_interp_run@@Base+0xfee1>
  7f9d31:	mov    %r15,%rdi
  7f9d34:	vzeroupper
  7f9d37:	call   9d0c20 <MVM_context_get_code@plt>
  7f9d3c:	jmp    7eaba2 <MVM_interp_run@@Base+0xd42>
  7f9d41:	mov    0x1c0(%rcx),%rdx
  7f9d48:	mov    0x98(%rax),%rax
  7f9d4f:	test   %rax,%rax
  7f9d52:	lea    -0x42456b(%rip),%rcx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7f9d59:	cmovne %rax,%rcx
  7f9d5d:	lea    -0x42c3a6(%rip),%rsi        # 3cd9be <MVM_running_threads_context@@Base+0x38d996>
  7f9d64:	jmp    7ea3ac <MVM_interp_run@@Base+0x54c>
  7f9d69:	mov    0x30(%rsp),%rax
  7f9d6e:	movzwl 0x2(%r12),%ecx
  7f9d74:	mov    (%rax,%rcx,8),%rsi
  7f9d78:	test   %rsi,%rsi
  7f9d7b:	je     7f9da5 <MVM_interp_run@@Base+0xff45>
  7f9d7d:	testb  $0x1,0xc(%rsi)
  7f9d81:	jne    7f9da5 <MVM_interp_run@@Base+0xff45>
  7f9d83:	mov    0x10(%rsi),%rax
  7f9d87:	mov    0x38(%rax),%rax
  7f9d8b:	test   %rax,%rax
  7f9d8e:	je     7f9da5 <MVM_interp_run@@Base+0xff45>
  7f9d90:	mov    %r15,%rdi
  7f9d93:	vzeroupper
  7f9d96:	call   *0x90(%rax)
  7f9d9c:	mov    $0x1,%ecx
  7f9da1:	test   %eax,%eax
  7f9da3:	jne    7f9da9 <MVM_interp_run@@Base+0xff49>
  7f9da5:	xor    %eax,%eax
  7f9da7:	mov    %eax,%ecx
  7f9da9:	mov    0x30(%rsp),%rax
  7f9dae:	mov    0x28(%rsp),%rdx
  7f9db3:	movzwl (%rdx),%edx
  7f9db6:	mov    %rcx,(%rax,%rdx,8)
  7f9dba:	mov    0x28(%rsp),%rax
  7f9dbf:	lea    0x4(%rax),%rcx
  7f9dc3:	add    $0x6,%rax
  7f9dc7:	mov    %rax,%r12
  7f9dca:	movzwl (%rcx),%eax
  7f9dcd:	mov    %r12,0x28(%rsp)
  7f9dd2:	mov    %eax,%r13d
  7f9dd5:	jmp    *0x0(%rbp,%r13,8)
  7f9dda:	mov    0x30(%rsp),%rax
  7f9ddf:	movzwl 0x2(%r12),%ecx
  7f9de5:	mov    (%rax,%rcx,8),%rsi
  7f9de9:	lea    -0x592a4a(%rip),%rcx        # 2673a6 <MVM_running_threads_context@@Base+0x22737e>
  7f9df0:	mov    %r15,%rdi
  7f9df3:	mov    $0x3,%edx
  7f9df8:	vzeroupper
  7f9dfb:	call   921210 <MVM_string_equal_at_ignore_case@@Base+0x1d0>
  7f9e00:	jmp    7eaba2 <MVM_interp_run@@Base+0xd42>
  7f9e05:	mov    0x30(%rsp),%rax
  7f9e0a:	movzwl 0x2(%r12),%ecx
  7f9e10:	mov    (%rax,%rcx,8),%rsi
  7f9e14:	movzwl 0x4(%r12),%ecx
  7f9e1a:	mov    (%rax,%rcx,8),%rdx
  7f9e1e:	movzwl 0x8(%r12),%ecx
  7f9e24:	mov    (%rax,%rcx,8),%rcx
  7f9e28:	movzwl 0x6(%r12),%edi
  7f9e2e:	mov    (%rax,%rdi,8),%r8
  7f9e32:	mov    $0x1,%r9d
  7f9e38:	mov    %r15,%rdi
  7f9e3b:	vzeroupper
  7f9e3e:	call   9d0d90 <MVM_string_encode_to_buf_config@plt>
  7f9e43:	jmp    7f8e75 <MVM_interp_run@@Base+0xf015>
  7f9e48:	mov    0x30(%rsp),%rax
  7f9e4d:	movzwl 0x2(%r12),%ecx
  7f9e53:	mov    (%rax,%rcx,8),%rsi
  7f9e57:	mov    %r15,%rdi
  7f9e5a:	vzeroupper
  7f9e5d:	call   9d0c30 <MVM_io_is_tty@plt>
  7f9e62:	jmp    7eaba2 <MVM_interp_run@@Base+0xd42>
  7f9e67:	mov    0x1a8(%r15),%rax
  7f9e6e:	mov    0x30(%rax),%rax
  7f9e72:	mov    0x20(%rax),%rax
  7f9e76:	mov    0xc8(%rax),%rax
  7f9e7d:	mov    0xd8(%rax),%rsi
  7f9e84:	test   %rsi,%rsi
  7f9e87:	je     7f9efd <MVM_interp_run@@Base+0x1009d>
  7f9e89:	mov    0x30(%rsp),%rax
  7f9e8e:	movzwl 0x4(%r12),%ecx
  7f9e94:	mov    (%rax,%rcx,8),%rcx
  7f9e98:	movzwl 0x2(%r12),%edx
  7f9e9e:	mov    (%rax,%rdx,8),%rdx
  7f9ea2:	mov    %r15,%rdi
  7f9ea5:	vzeroupper
  7f9ea8:	call   887170 <MVM_nativeref_multidim_i@@Base+0x40>
  7f9ead:	jmp    7fa2d1 <MVM_interp_run@@Base+0x10471>
  7f9eb2:	mov    0x1a8(%r15),%rax
  7f9eb9:	mov    0x30(%rax),%rax
  7f9ebd:	mov    0x20(%rax),%rax
  7f9ec1:	mov    0xc8(%rax),%rax
  7f9ec8:	mov    0xe0(%rax),%rsi
  7f9ecf:	test   %rsi,%rsi
  7f9ed2:	je     7f9efd <MVM_interp_run@@Base+0x1009d>
  7f9ed4:	mov    0x30(%rsp),%rax
  7f9ed9:	movzwl 0x4(%r12),%ecx
  7f9edf:	mov    (%rax,%rcx,8),%rcx
  7f9ee3:	movzwl 0x2(%r12),%edx
  7f9ee9:	mov    (%rax,%rdx,8),%rdx
  7f9eed:	mov    %r15,%rdi
  7f9ef0:	vzeroupper
  7f9ef3:	call   887170 <MVM_nativeref_multidim_i@@Base+0x40>
  7f9ef8:	jmp    7f54b4 <MVM_interp_run@@Base+0xb654>
  7f9efd:	lea    -0x517211(%rip),%rsi        # 2e2cf3 <MVM_running_threads_context@@Base+0x2a2ccb>
  7f9f04:	xor    %eax,%eax
  7f9f06:	mov    %r15,%rdi
  7f9f09:	vzeroupper
  7f9f0c:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7f9f11:	mov    0x1a8(%r15),%rax
  7f9f18:	mov    0x30(%rax),%rax
  7f9f1c:	mov    0x20(%rax),%rax
  7f9f20:	mov    0xc8(%rax),%rax
  7f9f27:	mov    0xe8(%rax),%rsi
  7f9f2e:	test   %rsi,%rsi
  7f9f31:	jne    7f9e89 <MVM_interp_run@@Base+0x10029>
  7f9f37:	lea    -0x5171c1(%rip),%rsi        # 2e2d7d <MVM_running_threads_context@@Base+0x2a2d55>
  7f9f3e:	xor    %eax,%eax
  7f9f40:	mov    %r15,%rdi
  7f9f43:	vzeroupper
  7f9f46:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7f9f4b:	mov    0x1a8(%r15),%rax
  7f9f52:	mov    0x30(%rax),%rax
  7f9f56:	mov    0x20(%rax),%rax
  7f9f5a:	mov    0xc8(%rax),%rax
  7f9f61:	mov    0xf0(%rax),%rsi
  7f9f68:	test   %rsi,%rsi
  7f9f6b:	jne    7f9e89 <MVM_interp_run@@Base+0x10029>
  7f9f71:	lea    -0x517240(%rip),%rsi        # 2e2d38 <MVM_running_threads_context@@Base+0x2a2d10>
  7f9f78:	xor    %eax,%eax
  7f9f7a:	mov    %r15,%rdi
  7f9f7d:	vzeroupper
  7f9f80:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7f9f85:	mov    0x30(%rsp),%rax
  7f9f8a:	movzwl 0x2(%r12),%ecx
  7f9f90:	mov    (%rax,%rcx,8),%rsi
  7f9f94:	mov    %r15,%rdi
  7f9f97:	vzeroupper
  7f9f9a:	call   9d0c40 <MVM_io_fileno@plt>
  7f9f9f:	jmp    7eaba2 <MVM_interp_run@@Base+0xd42>
  7f9fa4:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7f9fb0:	mov    0x30(%rsp),%rax
  7f9fb5:	movzwl 0x2(%r12),%ecx
  7f9fbb:	mov    (%rax,%rcx,8),%rsi
  7f9fbf:	movzwl 0x4(%r12),%ecx
  7f9fc5:	mov    (%rax,%rcx,8),%rdx
  7f9fc9:	movzwl 0x6(%r12),%ecx
  7f9fcf:	mov    (%rax,%rcx,8),%rcx
  7f9fd3:	movzwl 0x8(%r12),%edi
  7f9fd9:	mov    (%rax,%rdi,8),%r8
  7f9fdd:	movzwl 0xa(%r12),%edi
  7f9fe3:	mov    (%rax,%rdi,8),%r9
  7f9fe7:	movzwl 0xc(%r12),%edi
  7f9fed:	mov    (%rax,%rdi,8),%rax
  7f9ff1:	mov    %rsp,%rdi
  7f9ff4:	mov    %rax,(%rdi)
  7f9ff7:	mov    %r15,%rdi
  7f9ffa:	vzeroupper
  7f9ffd:	call   9d0c50 <MVM_io_socket_udp_async@plt>
  7fa002:	mov    0x30(%rsp),%rcx
  7fa007:	mov    0x28(%rsp),%rdx
  7fa00c:	movzwl (%rdx),%edx
  7fa00f:	mov    %rax,(%rcx,%rdx,8)
  7fa013:	mov    0x28(%rsp),%rax
  7fa018:	lea    0xe(%rax),%rcx
  7fa01c:	add    $0x10,%rax
  7fa020:	mov    %rax,%r12
  7fa023:	movzwl (%rcx),%eax
  7fa026:	mov    %r12,0x28(%rsp)
  7fa02b:	mov    %eax,%r13d
  7fa02e:	jmp    *0x0(%rbp,%r13,8)
  7fa033:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fa040:	mov    0x30(%rsp),%rax
  7fa045:	movzwl 0x2(%r12),%ecx
  7fa04b:	mov    (%rax,%rcx,8),%rsi
  7fa04f:	movzwl 0x4(%r12),%ecx
  7fa055:	mov    (%rax,%rcx,8),%rdx
  7fa059:	movzwl 0x6(%r12),%ecx
  7fa05f:	mov    (%rax,%rcx,8),%rcx
  7fa063:	movzwl 0x8(%r12),%edi
  7fa069:	mov    (%rax,%rdi,8),%r8
  7fa06d:	movzwl 0xa(%r12),%edi
  7fa073:	mov    (%rax,%rdi,8),%r9
  7fa077:	movzwl 0xc(%r12),%edi
  7fa07d:	mov    (%rax,%rdi,8),%rdi
  7fa081:	movzwl 0xe(%r12),%r10d
  7fa087:	mov    (%rax,%r10,8),%rax
  7fa08b:	mov    %rsp,%r10
  7fa08e:	mov    %rax,0x8(%r10)
  7fa092:	mov    %rdi,(%r10)
  7fa095:	mov    %r15,%rdi
  7fa098:	vzeroupper
  7fa09b:	call   9d0c60 <MVM_io_write_bytes_to_async@plt>
  7fa0a0:	mov    0x30(%rsp),%rcx
  7fa0a5:	mov    0x28(%rsp),%rdx
  7fa0aa:	movzwl (%rdx),%edx
  7fa0ad:	mov    %rax,(%rcx,%rdx,8)
  7fa0b1:	mov    0x28(%rsp),%rax
  7fa0b6:	lea    0x10(%rax),%rcx
  7fa0ba:	add    $0x12,%rax
  7fa0be:	mov    %rax,%r12
  7fa0c1:	movzwl (%rcx),%eax
  7fa0c4:	mov    %r12,0x28(%rsp)
  7fa0c9:	mov    %eax,%r13d
  7fa0cc:	jmp    *0x0(%rbp,%r13,8)
  7fa0d1:	mov    0x30(%rsp),%rax
  7fa0d6:	movzwl 0x2(%r12),%ecx
  7fa0dc:	mov    (%rax,%rcx,8),%rcx
  7fa0e0:	test   %rcx,%rcx
  7fa0e3:	je     7fb08d <MVM_interp_run@@Base+0x1122d>
  7fa0e9:	mov    0x10(%rcx),%rsi
  7fa0ed:	mov    0x10(%rsi),%rax
  7fa0f1:	mov    %r15,%rdi
  7fa0f4:	vzeroupper
  7fa0f7:	call   *0x150(%rax)
  7fa0fd:	cmpw   $0x0,0x6(%rax)
  7fa102:	je     7fa10a <MVM_interp_run@@Base+0x102aa>
  7fa104:	movzwl 0x2(%rax),%eax
  7fa108:	jmp    7fa10c <MVM_interp_run@@Base+0x102ac>
  7fa10a:	xor    %eax,%eax
  7fa10c:	mov    %rax,%rcx
  7fa10f:	mov    0x30(%rsp),%rax
  7fa114:	mov    0x28(%rsp),%r12
  7fa119:	movzwl (%r12),%edx
  7fa11e:	mov    %rcx,(%rax,%rdx,8)
  7fa122:	mov    0x28(%rsp),%rax
  7fa127:	lea    0x4(%rax),%rcx
  7fa12b:	add    $0x6,%rax
  7fa12f:	mov    %rax,%r12
  7fa132:	movzwl (%rcx),%eax
  7fa135:	mov    %r12,0x28(%rsp)
  7fa13a:	mov    %eax,%r13d
  7fa13d:	jmp    *0x0(%rbp,%r13,8)
  7fa142:	mov    0x30(%rsp),%rax
  7fa147:	movzwl 0x2(%r12),%ecx
  7fa14d:	mov    (%rax,%rcx,8),%rcx
  7fa151:	test   %rcx,%rcx
  7fa154:	je     7fb08d <MVM_interp_run@@Base+0x1122d>
  7fa15a:	mov    0x10(%rcx),%rsi
  7fa15e:	mov    0x10(%rsi),%rax
  7fa162:	mov    %r15,%rdi
  7fa165:	vzeroupper
  7fa168:	call   *0x150(%rax)
  7fa16e:	cmpw   $0x0,0x6(%rax)
  7fa173:	je     7fa10a <MVM_interp_run@@Base+0x102aa>
  7fa175:	movzbl 0xa(%rax),%eax
  7fa179:	jmp    7fa10c <MVM_interp_run@@Base+0x102ac>
  7fa17b:	movzwl 0x4(%r12),%esi
  7fa181:	movzwl 0x2(%r12),%edx
  7fa187:	mov    %r15,%rdi
  7fa18a:	vzeroupper
  7fa18d:	call   9d0b10 <MVM_nativeref_lex_i@plt>
  7fa192:	jmp    7fa2d1 <MVM_interp_run@@Base+0x10471>
  7fa197:	movzwl 0x4(%r12),%esi
  7fa19d:	movzwl 0x2(%r12),%edx
  7fa1a3:	mov    %r15,%rdi
  7fa1a6:	vzeroupper
  7fa1a9:	call   9d0b20 <MVM_nativeref_lex_n@plt>
  7fa1ae:	jmp    7fa2d1 <MVM_interp_run@@Base+0x10471>
  7fa1b3:	mov    0x30(%rsp),%rax
  7fa1b8:	movzwl 0x4(%r12),%ecx
  7fa1be:	mov    (%rax,%rcx,8),%r14
  7fa1c2:	movzwl 0x2(%r12),%ecx
  7fa1c8:	mov    (%rax,%rcx,8),%r12
  7fa1cc:	cmp    $0xe,%r12
  7fa1d0:	ja     7fa1ec <MVM_interp_run@@Base+0x1038c>
  7fa1d2:	mov    %r15,%rdi
  7fa1d5:	mov    %r14,%rsi
  7fa1d8:	mov    %r12,%rdx
  7fa1db:	vzeroupper
  7fa1de:	call   9ccdc0 <MVM_intcache_get@plt>
  7fa1e3:	test   %rax,%rax
  7fa1e6:	jne    7fa2d1 <MVM_interp_run@@Base+0x10471>
  7fa1ec:	mov    0x10(%r14),%rsi
  7fa1f0:	mov    0x10(%rsi),%rax
  7fa1f4:	mov    %r15,%rdi
  7fa1f7:	vzeroupper
  7fa1fa:	call   *0x8(%rax)
  7fa1fd:	mov    %rax,0xa0(%rsp)
  7fa205:	mov    0x10(%rax),%rcx
  7fa209:	mov    0x10(%rcx),%rsi
  7fa20d:	mov    0x10(%rsi),%rdx
  7fa211:	test   %rdx,%rdx
  7fa214:	je     7fa261 <MVM_interp_run@@Base+0x10401>
  7fa216:	mov    0x60(%r15),%esi
  7fa21a:	cmp    $0xf,%rsi
  7fa21e:	ja     7fa282 <MVM_interp_run@@Base+0x10422>
  7fa220:	mov    0x70(%r15),%r8
  7fa224:	lea    0xa0(%rsp),%r9
  7fa22c:	mov    %r9,(%r8,%rsi,8)
  7fa230:	inc    %esi
  7fa232:	mov    %esi,0x60(%r15)
  7fa236:	mov    %rdx,%rdi
  7fa239:	mov    %rcx,%rsi
  7fa23c:	mov    %rax,%rdx
  7fa23f:	mov    %rdi,%rax
  7fa242:	lea    0x18(%rdx),%rcx
  7fa246:	mov    %r15,%rdi
  7fa249:	call   *%rax
  7fa24b:	decl   0x60(%r15)
  7fa24f:	mov    0xa0(%rsp),%r14
  7fa257:	mov    0x10(%r14),%rsi
  7fa25b:	mov    0x10(%rsi),%rdx
  7fa25f:	jmp    7fa26a <MVM_interp_run@@Base+0x1040a>
  7fa261:	mov    %rsi,%rdx
  7fa264:	mov    %rcx,%rsi
  7fa267:	mov    %rax,%r14
  7fa26a:	mov    %rdx,%rax
  7fa26d:	lea    0x18(%r14),%rcx
  7fa271:	mov    %r15,%rdi
  7fa274:	mov    %r14,%rdx
  7fa277:	mov    %r12,%r8
  7fa27a:	call   *0x78(%rax)
  7fa27d:	mov    %r14,%rax
  7fa280:	jmp    7fa2d1 <MVM_interp_run@@Base+0x10471>
  7fa282:	lea    0xa0(%rsp),%rsi
  7fa28a:	mov    %r15,%rdi
  7fa28d:	call   7ab120 <MVMP6str_get_str@@Base+0x970>
  7fa292:	mov    0xa0(%rsp),%rdx
  7fa29a:	mov    0x10(%rdx),%rsi
  7fa29e:	mov    0x10(%rsi),%rax
  7fa2a2:	mov    0x10(%rax),%rdi
  7fa2a6:	jmp    7fa23f <MVM_interp_run@@Base+0x103df>
  7fa2a8:	mov    0x30(%rsp),%rax
  7fa2ad:	movzwl 0x2(%r12),%ecx
  7fa2b3:	mov    (%rax,%rcx,8),%rsi
  7fa2b7:	movzwl 0x4(%r12),%ecx
  7fa2bd:	mov    (%rax,%rcx,8),%rdx
  7fa2c1:	mov    %r15,%rdi
  7fa2c4:	mov    $0x1,%ecx
  7fa2c9:	vzeroupper
  7fa2cc:	call   9d0750 <MVM_file_stat@plt>
  7fa2d1:	mov    0x30(%rsp),%rcx
  7fa2d6:	mov    0x28(%rsp),%rdx
  7fa2db:	movzwl (%rdx),%edx
  7fa2de:	mov    %rax,(%rcx,%rdx,8)
  7fa2e2:	mov    0x28(%rsp),%rax
  7fa2e7:	lea    0x6(%rax),%rcx
  7fa2eb:	add    $0x8,%rax
  7fa2ef:	mov    %rax,%r12
  7fa2f2:	movzwl (%rcx),%eax
  7fa2f5:	mov    %r12,0x28(%rsp)
  7fa2fa:	mov    %eax,%r13d
  7fa2fd:	jmp    *0x0(%rbp,%r13,8)
  7fa302:	mov    0x30(%rsp),%rax
  7fa307:	movzwl 0x2(%r12),%ecx
  7fa30d:	mov    (%rax,%rcx,8),%rdx
  7fa311:	testb  $0x1,0xc(%rdx)
  7fa315:	mov    0x10(%rdx),%rsi
  7fa319:	mov    0x10(%rsi),%rax
  7fa31d:	jne    7fa334 <MVM_interp_run@@Base+0x104d4>
  7fa31f:	lea    0x18(%rdx),%rcx
  7fa323:	mov    %r15,%rdi
  7fa326:	vzeroupper
  7fa329:	call   *0x80(%rax)
  7fa32f:	jmp    7eaba2 <MVM_interp_run@@Base+0xd42>
  7fa334:	mov    0x1c0(%rax),%rdx
  7fa33b:	mov    0x98(%rsi),%rax
  7fa342:	test   %rax,%rax
  7fa345:	lea    -0x424b5e(%rip),%rcx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7fa34c:	cmovne %rax,%rcx
  7fa350:	lea    -0x5b3e4a(%rip),%rsi        # 24650d <MVM_running_threads_context@@Base+0x2064e5>
  7fa357:	xor    %eax,%eax
  7fa359:	mov    %r15,%rdi
  7fa35c:	vzeroupper
  7fa35f:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7fa364:	mov    0x30(%rsp),%rax
  7fa369:	movzwl 0x2(%r12),%ecx
  7fa36f:	mov    (%rax,%rcx,8),%rcx
  7fa373:	movzwl (%r12),%edx
  7fa378:	mov    %rcx,(%rax,%rdx,8)
  7fa37c:	mov    0x28(%rsp),%rax
  7fa381:	lea    0x4(%rax),%rcx
  7fa385:	add    $0x6,%rax
  7fa389:	mov    %rax,%r12
  7fa38c:	movzwl (%rcx),%eax
  7fa38f:	mov    %r12,0x28(%rsp)
  7fa394:	mov    %eax,%r13d
  7fa397:	jmp    *0x0(%rbp,%r13,8)
  7fa39c:	mov    0x30(%rsp),%rax
  7fa3a1:	movzwl 0x2(%r12),%ecx
  7fa3a7:	vmovsd (%rax,%rcx,8),%xmm0
  7fa3ac:	vcvttsd2si %xmm0,%rcx
  7fa3b1:	mov    %rcx,%rdx
  7fa3b4:	sar    $0x3f,%rdx
  7fa3b8:	vsubsd -0x423e38(%rip),%xmm0,%xmm0        # 3d6588 <MVM_running_threads_context@@Base+0x396560>
  7fa3c0:	vcvttsd2si %xmm0,%rsi
  7fa3c5:	and    %rdx,%rsi
  7fa3c8:	or     %rcx,%rsi
  7fa3cb:	movzwl (%r12),%ecx
  7fa3d0:	mov    %rsi,(%rax,%rcx,8)
  7fa3d4:	mov    0x28(%rsp),%rax
  7fa3d9:	lea    0x4(%rax),%rcx
  7fa3dd:	add    $0x6,%rax
  7fa3e1:	mov    %rax,%r12
  7fa3e4:	movzwl (%rcx),%eax
  7fa3e7:	mov    %r12,0x28(%rsp)
  7fa3ec:	mov    %eax,%r13d
  7fa3ef:	jmp    *0x0(%rbp,%r13,8)
  7fa3f4:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fa400:	mov    0x30(%rsp),%rax
  7fa405:	movzwl 0x2(%r12),%ecx
  7fa40b:	vmovsd (%rax,%rcx,8),%xmm0
  7fa410:	vunpcklps -0x4238b8(%rip),%xmm0,%xmm0        # 3d6b60 <MVM_running_threads_context@@Base+0x396b38>
  7fa418:	vsubpd -0x423a60(%rip),%xmm0,%xmm0        # 3d69c0 <MVM_running_threads_context@@Base+0x396998>
  7fa420:	vshufpd $0x1,%xmm0,%xmm0,%xmm1
  7fa425:	vaddsd %xmm0,%xmm1,%xmm0
  7fa429:	movzwl (%r12),%ecx
  7fa42e:	vmovsd %xmm0,(%rax,%rcx,8)
  7fa433:	mov    0x28(%rsp),%rax
  7fa438:	lea    0x4(%rax),%rcx
  7fa43c:	add    $0x6,%rax
  7fa440:	mov    %rax,%r12
  7fa443:	movzwl (%rcx),%eax
  7fa446:	mov    %r12,0x28(%rsp)
  7fa44b:	mov    %eax,%r13d
  7fa44e:	jmp    *0x0(%rbp,%r13,8)
  7fa453:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fa460:	mov    0x30(%rsp),%rax
  7fa465:	movzwl 0x2(%r12),%ecx
  7fa46b:	mov    (%rax,%rcx,8),%rdx
  7fa46f:	movzwl (%r12),%ecx
  7fa474:	lea    (%rax,%rcx,8),%r14
  7fa478:	add    $0x4,%r12
  7fa47c:	mov    %r12,0x28(%rsp)
  7fa481:	mov    0x10(%rdx),%rsi
  7fa485:	mov    0x38(%rsi),%rax
  7fa489:	test   %rax,%rax
  7fa48c:	setne  %dil
  7fa490:	movzbl 0xc(%rdx),%ecx
  7fa494:	test   $0x1,%cl
  7fa497:	sete   %r8b
  7fa49b:	and    %dil,%r8b
  7fa49e:	cmp    $0x1,%r8b
  7fa4a2:	jne    7fa4d0 <MVM_interp_run@@Base+0x10670>
  7fa4a4:	mov    %r15,%rdi
  7fa4a7:	mov    %rdx,%rsi
  7fa4aa:	mov    %r14,%rdx
  7fa4ad:	vzeroupper
  7fa4b0:	call   *0x18(%rax)
  7fa4b3:	mov    0x28(%rsp),%rax
  7fa4b8:	lea    0x2(%rax),%r12
  7fa4bc:	movzwl (%rax),%eax
  7fa4bf:	mov    %r12,0x28(%rsp)
  7fa4c4:	mov    %eax,%r13d
  7fa4c7:	jmp    *0x0(%rbp,%r13,8)
  7fa4cc:	nopl   0x0(%rax)
  7fa4d0:	test   $0x1,%cl
  7fa4d3:	jne    7fa505 <MVM_interp_run@@Base+0x106a5>
  7fa4d5:	mov    0x10(%rsi),%rax
  7fa4d9:	lea    0x18(%rdx),%rcx
  7fa4dd:	mov    %r15,%rdi
  7fa4e0:	vzeroupper
  7fa4e3:	call   *0x80(%rax)
  7fa4e9:	mov    %rax,(%r14)
  7fa4ec:	mov    0x28(%rsp),%rax
  7fa4f1:	lea    0x2(%rax),%r12
  7fa4f5:	movzwl (%rax),%eax
  7fa4f8:	mov    %r12,0x28(%rsp)
  7fa4fd:	mov    %eax,%r13d
  7fa500:	jmp    *0x0(%rbp,%r13,8)
  7fa505:	mov    0x98(%rsi),%rax
  7fa50c:	test   %rax,%rax
  7fa50f:	lea    -0x424d28(%rip),%rdx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7fa516:	cmovne %rax,%rdx
  7fa51a:	lea    -0x436683(%rip),%rsi        # 3c3e9e <MVM_running_threads_context@@Base+0x383e76>
  7fa521:	xor    %eax,%eax
  7fa523:	mov    %r15,%rdi
  7fa526:	vzeroupper
  7fa529:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7fa52e:	movzwl 0x4(%r12),%esi
  7fa534:	movzwl 0x2(%r12),%edx
  7fa53a:	mov    %r15,%rdi
  7fa53d:	vzeroupper
  7fa540:	call   9d0c70 <MVM_nativeref_lex_u@plt>
  7fa545:	jmp    7fa2d1 <MVM_interp_run@@Base+0x10471>
  7fa54a:	mov    0x1a8(%r15),%rsi
  7fa551:	add    $0x40,%rsi
  7fa555:	movzwl 0x2(%r12),%edx
  7fa55b:	mov    %r15,%rdi
  7fa55e:	vzeroupper
  7fa561:	call   9cfbe0 <MVM_args_get_required_pos_uint@plt>
  7fa566:	jmp    7eaba2 <MVM_interp_run@@Base+0xd42>
  7fa56b:	nopl   0x0(%rax,%rax,1)
  7fa570:	mov    0x1a8(%r15),%rsi
  7fa577:	add    $0x40,%rsi
  7fa57b:	movzwl 0x2(%r12),%edx
  7fa581:	mov    %r15,%rdi
  7fa584:	vzeroupper
  7fa587:	call   9cfbf0 <MVM_args_get_optional_pos_uint@plt>
  7fa58c:	test   $0xff00,%edx
  7fa592:	je     7fa5d0 <MVM_interp_run@@Base+0x10770>
  7fa594:	mov    0x30(%rsp),%rcx
  7fa599:	mov    0x28(%rsp),%rdx
  7fa59e:	movzwl (%rdx),%edx
  7fa5a1:	mov    %rax,(%rcx,%rdx,8)
  7fa5a5:	mov    0x28(%rsp),%rax
  7fa5aa:	mov    0x4(%rax),%eax
  7fa5ad:	add    0x48(%rsp),%rax
  7fa5b2:	lea    0x2(%rax),%r12
  7fa5b6:	movzwl (%rax),%eax
  7fa5b9:	mov    %r12,0x28(%rsp)
  7fa5be:	mov    %eax,%r13d
  7fa5c1:	jmp    *0x0(%rbp,%r13,8)
  7fa5c6:	cs nopw 0x0(%rax,%rax,1)
  7fa5d0:	mov    0x28(%rsp),%rax
  7fa5d5:	add    $0x8,%rax
  7fa5d9:	lea    0x2(%rax),%r12
  7fa5dd:	movzwl (%rax),%eax
  7fa5e0:	mov    %r12,0x28(%rsp)
  7fa5e5:	mov    %eax,%r13d
  7fa5e8:	jmp    *0x0(%rbp,%r13,8)
  7fa5ed:	mov    0x1a8(%r15),%rbx
  7fa5f4:	mov    0x38(%rsp),%rsi
  7fa5f9:	mov    0x2(%r12),%eax
  7fa5fe:	mov    0x70(%rsi),%rcx
  7fa602:	mov    (%rcx,%rax,8),%rdx
  7fa606:	test   %rdx,%rdx
  7fa609:	jne    7fa61b <MVM_interp_run@@Base+0x107bb>
  7fa60b:	mov    %eax,%edx
  7fa60d:	mov    %r15,%rdi
  7fa610:	vzeroupper
  7fa613:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7fa618:	mov    %rax,%rdx
  7fa61b:	mov    %rbx,%rsi
  7fa61e:	add    $0x40,%rsi
  7fa622:	mov    %r15,%rdi
  7fa625:	mov    $0x1,%ecx
  7fa62a:	vzeroupper
  7fa62d:	call   9cfc40 <MVM_args_get_named_uint@plt>
  7fa632:	jmp    7fa2d1 <MVM_interp_run@@Base+0x10471>
  7fa637:	nopw   0x0(%rax,%rax,1)
  7fa640:	mov    0x1a8(%r15),%rbx
  7fa647:	mov    0x38(%rsp),%rsi
  7fa64c:	mov    0x2(%r12),%eax
  7fa651:	mov    0x70(%rsi),%rcx
  7fa655:	mov    (%rcx,%rax,8),%rdx
  7fa659:	test   %rdx,%rdx
  7fa65c:	jne    7fa66e <MVM_interp_run@@Base+0x1080e>
  7fa65e:	mov    %eax,%edx
  7fa660:	mov    %r15,%rdi
  7fa663:	vzeroupper
  7fa666:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7fa66b:	mov    %rax,%rdx
  7fa66e:	mov    %rbx,%rsi
  7fa671:	add    $0x40,%rsi
  7fa675:	mov    %r15,%rdi
  7fa678:	xor    %ecx,%ecx
  7fa67a:	vzeroupper
  7fa67d:	call   9cfc40 <MVM_args_get_named_uint@plt>
  7fa682:	test   $0xff00,%edx
  7fa688:	je     7fa6c0 <MVM_interp_run@@Base+0x10860>
  7fa68a:	mov    0x30(%rsp),%rcx
  7fa68f:	mov    0x28(%rsp),%rdx
  7fa694:	movzwl (%rdx),%edx
  7fa697:	mov    %rax,(%rcx,%rdx,8)
  7fa69b:	mov    0x28(%rsp),%rax
  7fa6a0:	mov    0x6(%rax),%eax
  7fa6a3:	add    0x48(%rsp),%rax
  7fa6a8:	lea    0x2(%rax),%r12
  7fa6ac:	movzwl (%rax),%eax
  7fa6af:	mov    %r12,0x28(%rsp)
  7fa6b4:	mov    %eax,%r13d
  7fa6b7:	jmp    *0x0(%rbp,%r13,8)
  7fa6bc:	nopl   0x0(%rax)
  7fa6c0:	mov    0x28(%rsp),%rax
  7fa6c5:	add    $0xa,%rax
  7fa6c9:	lea    0x2(%rax),%r12
  7fa6cd:	movzwl (%rax),%eax
  7fa6d0:	mov    %r12,0x28(%rsp)
  7fa6d5:	mov    %eax,%r13d
  7fa6d8:	jmp    *0x0(%rbp,%r13,8)
  7fa6dd:	nopl   (%rax)
  7fa6e0:	mov    0x1a8(%r15),%rbx
  7fa6e7:	mov    0x38(%rsp),%rsi
  7fa6ec:	mov    0x2(%r12),%eax
  7fa6f1:	mov    0x70(%rsi),%rcx
  7fa6f5:	mov    (%rcx,%rax,8),%rdx
  7fa6f9:	test   %rdx,%rdx
  7fa6fc:	jne    7fa70e <MVM_interp_run@@Base+0x108ae>
  7fa6fe:	mov    %eax,%edx
  7fa700:	mov    %r15,%rdi
  7fa703:	vzeroupper
  7fa706:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7fa70b:	mov    %rax,%rdx
  7fa70e:	mov    %rbx,%rsi
  7fa711:	add    $0x40,%rsi
  7fa715:	mov    %r15,%rdi
  7fa718:	xor    %ecx,%ecx
  7fa71a:	vzeroupper
  7fa71d:	call   9cfc40 <MVM_args_get_named_uint@plt>
  7fa722:	mov    0x28(%rsp),%rcx
  7fa727:	test   $0xff00,%edx
  7fa72d:	jne    7fa771 <MVM_interp_run@@Base+0x10911>
  7fa72f:	mov    0x1a8(%r15),%rbx
  7fa736:	mov    0x38(%rsp),%rsi
  7fa73b:	mov    0x6(%rcx),%eax
  7fa73e:	mov    0x70(%rsi),%rcx
  7fa742:	mov    (%rcx,%rax,8),%rdx
  7fa746:	test   %rdx,%rdx
  7fa749:	jne    7fa758 <MVM_interp_run@@Base+0x108f8>
  7fa74b:	mov    %eax,%edx
  7fa74d:	mov    %r15,%rdi
  7fa750:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7fa755:	mov    %rax,%rdx
  7fa758:	mov    %rbx,%rsi
  7fa75b:	add    $0x40,%rsi
  7fa75f:	mov    %r15,%rdi
  7fa762:	mov    $0x1,%ecx
  7fa767:	call   9cfc40 <MVM_args_get_named_uint@plt>
  7fa76c:	mov    0x28(%rsp),%rcx
  7fa771:	mov    0x30(%rsp),%rdx
  7fa776:	movzwl (%rcx),%ecx
  7fa779:	mov    %rax,(%rdx,%rcx,8)
  7fa77d:	mov    0x28(%rsp),%rax
  7fa782:	lea    0xa(%rax),%rcx
  7fa786:	add    $0xc,%rax
  7fa78a:	mov    %rax,%r12
  7fa78d:	movzwl (%rcx),%eax
  7fa790:	mov    %r12,0x28(%rsp)
  7fa795:	mov    %eax,%r13d
  7fa798:	jmp    *0x0(%rbp,%r13,8)
  7fa79d:	mov    0x1a8(%r15),%rbx
  7fa7a4:	mov    0x38(%rsp),%rsi
  7fa7a9:	mov    0x2(%r12),%eax
  7fa7ae:	mov    0x70(%rsi),%rcx
  7fa7b2:	mov    (%rcx,%rax,8),%rdx
  7fa7b6:	test   %rdx,%rdx
  7fa7b9:	jne    7fa7cb <MVM_interp_run@@Base+0x1096b>
  7fa7bb:	mov    %eax,%edx
  7fa7bd:	mov    %r15,%rdi
  7fa7c0:	vzeroupper
  7fa7c3:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7fa7c8:	mov    %rax,%rdx
  7fa7cb:	mov    %rbx,%rsi
  7fa7ce:	add    $0x40,%rsi
  7fa7d2:	mov    %r15,%rdi
  7fa7d5:	xor    %ecx,%ecx
  7fa7d7:	vzeroupper
  7fa7da:	call   9cfc40 <MVM_args_get_named_uint@plt>
  7fa7df:	test   $0xff00,%edx
  7fa7e5:	jne    7f75fe <MVM_interp_run@@Base+0xd79e>
  7fa7eb:	mov    0x1a8(%r15),%rbx
  7fa7f2:	mov    0x38(%rsp),%rsi
  7fa7f7:	mov    0x28(%rsp),%rax
  7fa7fc:	mov    0x6(%rax),%eax
  7fa7ff:	mov    0x70(%rsi),%rcx
  7fa803:	mov    (%rcx,%rax,8),%rdx
  7fa807:	test   %rdx,%rdx
  7fa80a:	jne    7fa819 <MVM_interp_run@@Base+0x109b9>
  7fa80c:	mov    %eax,%edx
  7fa80e:	mov    %r15,%rdi
  7fa811:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7fa816:	mov    %rax,%rdx
  7fa819:	mov    %rbx,%rsi
  7fa81c:	add    $0x40,%rsi
  7fa820:	mov    %r15,%rdi
  7fa823:	xor    %ecx,%ecx
  7fa825:	call   9cfc40 <MVM_args_get_named_uint@plt>
  7fa82a:	jmp    7f75d9 <MVM_interp_run@@Base+0xd779>
  7fa82f:	mov    0x30(%rsp),%rax
  7fa834:	movzwl 0x2(%r12),%ecx
  7fa83a:	mov    (%rax,%rcx,8),%rsi
  7fa83e:	movzwl 0x4(%r12),%ecx
  7fa844:	mov    (%rax,%rcx,8),%rbx
  7fa848:	mov    %r15,%rdi
  7fa84b:	vzeroupper
  7fa84e:	call   9d1220 <MVM_string_utf8_c8_encode_C_string@plt>
  7fa853:	mov    %rax,%r14
  7fa856:	xor    %ecx,%ecx
  7fa858:	lea    0xa0(%rsp),%rsi
  7fa860:	mov    %rcx,%rdi
  7fa863:	mov    %rax,%rdx
  7fa866:	call   9ce030 <uv_fs_stat@plt>
  7fa86b:	mov    %r14,%rdi
  7fa86e:	test   %eax,%eax
  7fa870:	js     7fa9a2 <MVM_interp_run@@Base+0x10b42>
  7fa876:	call   9ccf10 <mi_free@plt>
  7fa87b:	lea    0xb8(%rsp),%rax
  7fa883:	vmovups 0xd8(%rax),%ymm0
  7fa88b:	vmovups %ymm0,0x360(%rsp)
  7fa894:	vmovupd 0x58(%rax),%ymm0
  7fa899:	vmovupd 0x78(%rax),%ymm1
  7fa89e:	vmovupd 0x98(%rax),%ymm2
  7fa8a6:	vmovupd 0xb8(%rax),%ymm3
  7fa8ae:	vmovupd %ymm3,0x340(%rsp)
  7fa8b7:	vmovupd %ymm2,0x320(%rsp)
  7fa8c0:	vmovupd %ymm1,0x300(%rsp)
  7fa8c9:	vmovupd %ymm0,0x2e0(%rsp)
  7fa8d2:	lea    -0x5(%rbx),%rax
  7fa8d6:	cmp    $0x3,%rax
  7fa8da:	ja     7fa921 <MVM_interp_run@@Base+0x10ac1>
  7fa8dc:	lea    -0x4224e3(%rip),%rax        # 3d8400 <MVM_running_threads_context@@Base+0x3983d8>
  7fa8e3:	mov    -0x28(%rax,%rbx,8),%rax
  7fa8e8:	lea    -0x4224cf(%rip),%rcx        # 3d8420 <MVM_running_threads_context@@Base+0x3983f8>
  7fa8ef:	mov    -0x28(%rcx,%rbx,8),%rcx
  7fa8f4:	vxorps %xmm15,%xmm15,%xmm15
  7fa8f9:	vcvtsi2sdq 0x2e0(%rsp,%rax,1),%xmm15,%xmm0
  7fa903:	vxorps %xmm15,%xmm15,%xmm15
  7fa908:	vcvtsi2sdq 0x2e0(%rsp,%rcx,1),%xmm15,%xmm1
  7fa912:	vfmadd132sd -0x4242e3(%rip),%xmm0,%xmm1        # 3d6638 <MVM_running_threads_context@@Base+0x396610>
  7fa91b:	vmovapd %xmm1,%xmm0
  7fa91f:	jmp    7fa929 <MVM_interp_run@@Base+0x10ac9>
  7fa921:	vmovsd -0x4244f9(%rip),%xmm0        # 3d6430 <MVM_running_threads_context@@Base+0x396408>
  7fa929:	mov    0x30(%rsp),%rax
  7fa92e:	mov    0x28(%rsp),%rcx
  7fa933:	movzwl (%rcx),%ecx
  7fa936:	vmovsd %xmm0,(%rax,%rcx,8)
  7fa93b:	mov    0x28(%rsp),%rax
  7fa940:	lea    0x6(%rax),%rcx
  7fa944:	add    $0x8,%rax
  7fa948:	mov    %rax,%r12
  7fa94b:	movzwl (%rcx),%eax
  7fa94e:	mov    %r12,0x28(%rsp)
  7fa953:	mov    %eax,%r13d
  7fa956:	jmp    *0x0(%rbp,%r13,8)
  7fa95b:	mov    0x30(%rsp),%rax
  7fa960:	movzwl 0x2(%r12),%ecx
  7fa966:	mov    (%rax,%rcx,8),%rsi
  7fa96a:	movzwl 0x4(%r12),%ecx
  7fa970:	mov    (%rax,%rcx,8),%rbx
  7fa974:	mov    %r15,%rdi
  7fa977:	vzeroupper
  7fa97a:	call   9d1220 <MVM_string_utf8_c8_encode_C_string@plt>
  7fa97f:	mov    %rax,%r14
  7fa982:	xor    %ecx,%ecx
  7fa984:	lea    0xa0(%rsp),%rsi
  7fa98c:	mov    %rcx,%rdi
  7fa98f:	mov    %rax,%rdx
  7fa992:	call   9ce500 <uv_fs_lstat@plt>
  7fa997:	mov    %r14,%rdi
  7fa99a:	test   %eax,%eax
  7fa99c:	jns    7fa876 <MVM_interp_run@@Base+0x10a16>
  7fa9a2:	call   9ccf10 <mi_free@plt>
  7fa9a7:	mov    0xf8(%rsp),%edi
  7fa9ae:	call   9cd850 <uv_strerror@plt>
  7fa9b3:	lea    -0x5adc8f(%rip),%rsi        # 24cd2b <MVM_running_threads_context@@Base+0x20cd03>
  7fa9ba:	xor    %ecx,%ecx
  7fa9bc:	mov    %r15,%rdi
  7fa9bf:	mov    %rax,%rdx
  7fa9c2:	mov    %ecx,%eax
  7fa9c4:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7fa9c9:	nopl   0x0(%rax)
  7fa9d0:	mov    0x30(%rsp),%rax
  7fa9d5:	movzwl (%r12),%ecx
  7fa9da:	mov    (%rax,%rcx,8),%rsi
  7fa9de:	movzwl 0x2(%r12),%ecx
  7fa9e4:	mov    (%rax,%rcx,8),%rdx
  7fa9e8:	mov    %r15,%rdi
  7fa9eb:	vzeroupper
  7fa9ee:	call   9d0c80 <MVM_6model_set_debug_name@plt>
  7fa9f3:	mov    0x28(%rsp),%rax
  7fa9f8:	lea    0x4(%rax),%rcx
  7fa9fc:	add    $0x6,%rax
  7faa00:	mov    %rax,%r12
  7faa03:	movzwl (%rcx),%eax
  7faa06:	mov    %r12,0x28(%rsp)
  7faa0b:	mov    %eax,%r13d
  7faa0e:	jmp    *0x0(%rbp,%r13,8)
  7faa13:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7faa20:	mov    0x30(%rsp),%rax
  7faa25:	movzwl (%r12),%ecx
  7faa2a:	mov    (%rax,%rcx,8),%rsi
  7faa2e:	add    $0x2,%r12
  7faa32:	mov    %r12,0x28(%rsp)
  7faa37:	mov    0x1a8(%r15),%rax
  7faa3e:	mov    %r12,0x78(%rax)
  7faa42:	mov    %r15,%rdi
  7faa45:	vzeroupper
  7faa48:	call   9d0c90 <MVM_load_bytecode_buffer@plt>
  7faa4d:	mov    0x28(%rsp),%rax
  7faa52:	lea    0x2(%rax),%r12
  7faa56:	movzwl (%rax),%eax
  7faa59:	mov    %r12,0x28(%rsp)
  7faa5e:	mov    %eax,%r13d
  7faa61:	jmp    *0x0(%rbp,%r13,8)
  7faa66:	cs nopw 0x0(%rax,%rax,1)
  7faa70:	mov    0x30(%rsp),%rax
  7faa75:	movzwl (%r12),%ecx
  7faa7a:	lea    (%rax,%rcx,8),%rdx
  7faa7e:	movzwl 0x2(%r12),%ecx
  7faa84:	mov    (%rax,%rcx,8),%rsi
  7faa88:	add    $0x4,%r12
  7faa8c:	mov    %r12,0x28(%rsp)
  7faa91:	mov    0x1a8(%r15),%rax
  7faa98:	mov    %r12,0x78(%rax)
  7faa9c:	mov    %r15,%rdi
  7faa9f:	vzeroupper
  7faaa2:	call   9d0ca0 <MVM_load_bytecode_buffer_to_cu@plt>
  7faaa7:	mov    0x28(%rsp),%rax
  7faaac:	lea    0x2(%rax),%r12
  7faab0:	movzwl (%rax),%eax
  7faab3:	mov    %r12,0x28(%rsp)
  7faab8:	mov    %eax,%r13d
  7faabb:	jmp    *0x0(%rbp,%r13,8)
  7faac0:	mov    0x30(%rsp),%rax
  7faac5:	movzwl (%r12),%ecx
  7faaca:	mov    (%rax,%rcx,8),%rsi
  7faace:	movzwl 0x2(%r12),%ecx
  7faad4:	mov    (%rax,%rcx,8),%rdx
  7faad8:	add    $0x4,%r12
  7faadc:	mov    %r12,0x28(%rsp)
  7faae1:	mov    0x1a8(%r15),%rax
  7faae8:	mov    %r12,0x78(%rax)
  7faaec:	mov    %r15,%rdi
  7faaef:	vzeroupper
  7faaf2:	call   9d0cb0 <MVM_load_bytecode_fh@plt>
  7faaf7:	mov    0x28(%rsp),%rax
  7faafc:	lea    0x2(%rax),%r12
  7fab00:	movzwl (%rax),%eax
  7fab03:	mov    %r12,0x28(%rsp)
  7fab08:	mov    %eax,%r13d
  7fab0b:	jmp    *0x0(%rbp,%r13,8)
  7fab10:	mov    0x30(%rsp),%rax
  7fab15:	mov    0x2(%r12),%edx
  7fab1a:	movzwl 0xa(%r12),%ecx
  7fab20:	mov    (%rax,%rcx,8),%rcx
  7fab24:	add    $0xc,%r12
  7fab28:	mov    %r12,0x28(%rsp)
  7fab2d:	mov    %r15,%rdi
  7fab30:	mov    $0x1,%esi
  7fab35:	vzeroupper
  7fab38:	call   9cfea0 <MVM_exception_throwpayload@plt>
  7fab3d:	mov    0x28(%rsp),%rax
  7fab42:	lea    0x2(%rax),%r12
  7fab46:	movzwl (%rax),%eax
  7fab49:	mov    %r12,0x28(%rsp)
  7fab4e:	mov    %eax,%r13d
  7fab51:	jmp    *0x0(%rbp,%r13,8)
  7fab56:	cs nopw 0x0(%rax,%rax,1)
  7fab60:	mov    0x30(%rsp),%rax
  7fab65:	mov    0x2(%r12),%edx
  7fab6a:	movzwl 0xa(%r12),%ecx
  7fab70:	mov    (%rax,%rcx,8),%rcx
  7fab74:	add    $0xc,%r12
  7fab78:	mov    %r12,0x28(%rsp)
  7fab7d:	mov    %r15,%rdi
  7fab80:	mov    $0x3,%esi
  7fab85:	vzeroupper
  7fab88:	call   9cfea0 <MVM_exception_throwpayload@plt>
  7fab8d:	mov    0x28(%rsp),%rax
  7fab92:	lea    0x2(%rax),%r12
  7fab96:	movzwl (%rax),%eax
  7fab99:	mov    %r12,0x28(%rsp)
  7fab9e:	mov    %eax,%r13d
  7faba1:	jmp    *0x0(%rbp,%r13,8)
  7faba6:	mov    0x1e0(%r15),%rax
  7fabad:	mov    0x30(%rsp),%rcx
  7fabb2:	movzwl (%r12),%edx
  7fabb7:	mov    %rax,(%rcx,%rdx,8)
  7fabbb:	mov    0x28(%rsp),%rax
  7fabc0:	lea    0x2(%rax),%rcx
  7fabc4:	add    $0x4,%rax
  7fabc8:	mov    %rax,%r12
  7fabcb:	movzwl (%rcx),%eax
  7fabce:	mov    %r12,0x28(%rsp)
  7fabd3:	mov    %eax,%r13d
  7fabd6:	jmp    *0x0(%rbp,%r13,8)
  7fabdb:	nopl   0x0(%rax,%rax,1)
  7fabe0:	mov    0x30(%rsp),%rax
  7fabe5:	movzwl (%r12),%ecx
  7fabea:	mov    (%rax,%rcx,8),%rsi
  7fabee:	movzwl 0x2(%r12),%ecx
  7fabf4:	mov    (%rax,%rcx,8),%rdx
  7fabf8:	movzwl 0x4(%r12),%ecx
  7fabfe:	mov    (%rax,%rcx,8),%rcx
  7fac02:	mov    %r15,%rdi
  7fac05:	vzeroupper
  7fac08:	call   9d0a10 <MVM_io_eventloop_cancel_work@plt>
  7fac0d:	mov    0x28(%rsp),%rax
  7fac12:	lea    0x6(%rax),%rcx
  7fac16:	add    $0x8,%rax
  7fac1a:	mov    %rax,%r12
  7fac1d:	movzwl (%rcx),%eax
  7fac20:	mov    %r12,0x28(%rsp)
  7fac25:	mov    %eax,%r13d
  7fac28:	jmp    *0x0(%rbp,%r13,8)
  7fac2d:	nopl   (%rax)
  7fac30:	mov    0x30(%rsp),%rax
  7fac35:	movzwl (%r12),%ecx
  7fac3a:	mov    (%rax,%rcx,8),%rsi
  7fac3e:	mov    0x10(%rsi),%rcx
  7fac42:	mov    0x10(%rcx),%rcx
  7fac46:	cmpl   $0x29,0x1c8(%rcx)
  7fac4d:	jne    7fac94 <MVM_interp_run@@Base+0x10e34>
  7fac4f:	testb  $0x1,0xc(%rsi)
  7fac53:	jne    7fac94 <MVM_interp_run@@Base+0x10e34>
  7fac55:	movzwl 0x2(%r12),%ecx
  7fac5b:	mov    (%rax,%rcx,8),%rdx
  7fac5f:	movzwl 0x4(%r12),%ecx
  7fac65:	mov    (%rax,%rcx,8),%rcx
  7fac69:	mov    %r15,%rdi
  7fac6c:	vzeroupper
  7fac6f:	call   9d0cc0 <MVM_decoder_configure@plt>
  7fac74:	mov    0x28(%rsp),%rax
  7fac79:	lea    0x6(%rax),%rcx
  7fac7d:	add    $0x8,%rax
  7fac81:	mov    %rax,%r12
  7fac84:	movzwl (%rcx),%eax
  7fac87:	mov    %r12,0x28(%rsp)
  7fac8c:	mov    %eax,%r13d
  7fac8f:	jmp    *0x0(%rbp,%r13,8)
  7fac94:	lea    -0x5a7c2b(%rip),%rsi        # 253070 <MVM_running_threads_context@@Base+0x213048>
  7fac9b:	lea    -0x59b715(%rip),%rdx        # 25f58d <MVM_running_threads_context@@Base+0x21f565>
  7faca2:	xor    %eax,%eax
  7faca4:	mov    %r15,%rdi
  7faca7:	vzeroupper
  7facaa:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7facaf:	nop
  7facb0:	mov    0x30(%rsp),%rax
  7facb5:	movzwl (%r12),%ecx
  7facba:	mov    (%rax,%rcx,8),%rsi
  7facbe:	mov    0x10(%rsi),%rcx
  7facc2:	mov    0x10(%rcx),%rcx
  7facc6:	cmpl   $0x29,0x1c8(%rcx)
  7faccd:	jne    7fad0a <MVM_interp_run@@Base+0x10eaa>
  7faccf:	testb  $0x1,0xc(%rsi)
  7facd3:	jne    7fad0a <MVM_interp_run@@Base+0x10eaa>
  7facd5:	movzwl 0x2(%r12),%ecx
  7facdb:	mov    (%rax,%rcx,8),%rdx
  7facdf:	mov    %r15,%rdi
  7face2:	vzeroupper
  7face5:	call   9d0cd0 <MVM_decoder_set_separators@plt>
  7facea:	mov    0x28(%rsp),%rax
  7facef:	lea    0x4(%rax),%rcx
  7facf3:	add    $0x6,%rax
  7facf7:	mov    %rax,%r12
  7facfa:	movzwl (%rcx),%eax
  7facfd:	mov    %r12,0x28(%rsp)
  7fad02:	mov    %eax,%r13d
  7fad05:	jmp    *0x0(%rbp,%r13,8)
  7fad0a:	lea    -0x5a7ca1(%rip),%rsi        # 253070 <MVM_running_threads_context@@Base+0x213048>
  7fad11:	lea    -0x5b2e87(%rip),%rdx        # 247e91 <MVM_running_threads_context@@Base+0x207e69>
  7fad18:	xor    %eax,%eax
  7fad1a:	mov    %r15,%rdi
  7fad1d:	vzeroupper
  7fad20:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7fad25:	data16 cs nopw 0x0(%rax,%rax,1)
  7fad30:	mov    0x30(%rsp),%rax
  7fad35:	movzwl (%r12),%ecx
  7fad3a:	mov    (%rax,%rcx,8),%rsi
  7fad3e:	mov    0x10(%rsi),%rcx
  7fad42:	mov    0x10(%rcx),%rcx
  7fad46:	cmpl   $0x29,0x1c8(%rcx)
  7fad4d:	jne    7fad8a <MVM_interp_run@@Base+0x10f2a>
  7fad4f:	testb  $0x1,0xc(%rsi)
  7fad53:	jne    7fad8a <MVM_interp_run@@Base+0x10f2a>
  7fad55:	movzwl 0x2(%r12),%ecx
  7fad5b:	mov    (%rax,%rcx,8),%rdx
  7fad5f:	mov    %r15,%rdi
  7fad62:	vzeroupper
  7fad65:	call   9d0ce0 <MVM_decoder_add_bytes@plt>
  7fad6a:	mov    0x28(%rsp),%rax
  7fad6f:	lea    0x4(%rax),%rcx
  7fad73:	add    $0x6,%rax
  7fad77:	mov    %rax,%r12
  7fad7a:	movzwl (%rcx),%eax
  7fad7d:	mov    %r12,0x28(%rsp)
  7fad82:	mov    %eax,%r13d
  7fad85:	jmp    *0x0(%rbp,%r13,8)
  7fad8a:	lea    -0x5a7d21(%rip),%rsi        # 253070 <MVM_running_threads_context@@Base+0x213048>
  7fad91:	lea    -0x5b0945(%rip),%rdx        # 24a453 <MVM_running_threads_context@@Base+0x20a42b>
  7fad98:	xor    %eax,%eax
  7fad9a:	mov    %r15,%rdi
  7fad9d:	vzeroupper
  7fada0:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7fada5:	mov    0x30(%rsp),%rax
  7fadaa:	movzwl 0x2(%r12),%ecx
  7fadb0:	mov    (%rax,%rcx,8),%rsi
  7fadb4:	mov    0x10(%rsi),%rcx
  7fadb8:	mov    0x10(%rcx),%rcx
  7fadbc:	cmpl   $0x29,0x1c8(%rcx)
  7fadc3:	jne    7fadde <MVM_interp_run@@Base+0x10f7e>
  7fadc5:	testb  $0x1,0xc(%rsi)
  7fadc9:	jne    7fadde <MVM_interp_run@@Base+0x10f7e>
  7fadcb:	movzwl 0x4(%r12),%ecx
  7fadd1:	mov    (%rax,%rcx,8),%rdx
  7fadd5:	xor    %eax,%eax
  7fadd7:	mov    %eax,%ecx
  7fadd9:	jmp    7fb3bd <MVM_interp_run@@Base+0x1155d>
  7fadde:	lea    -0x5a7d75(%rip),%rsi        # 253070 <MVM_running_threads_context@@Base+0x213048>
  7fade5:	lea    -0x5b2fce(%rip),%rdx        # 247e1e <MVM_running_threads_context@@Base+0x207df6>
  7fadec:	xor    %eax,%eax
  7fadee:	mov    %r15,%rdi
  7fadf1:	vzeroupper
  7fadf4:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7fadf9:	mov    0x30(%rsp),%rax
  7fadfe:	movzwl 0x2(%r12),%ecx
  7fae04:	mov    (%rax,%rcx,8),%rsi
  7fae08:	mov    0x10(%rsi),%rax
  7fae0c:	mov    0x10(%rax),%rax
  7fae10:	cmpl   $0x29,0x1c8(%rax)
  7fae17:	jne    7fae2f <MVM_interp_run@@Base+0x10fcf>
  7fae19:	testb  $0x1,0xc(%rsi)
  7fae1d:	jne    7fae2f <MVM_interp_run@@Base+0x10fcf>
  7fae1f:	mov    %r15,%rdi
  7fae22:	vzeroupper
  7fae25:	call   9d0d00 <MVM_decoder_take_all_chars@plt>
  7fae2a:	jmp    7eaba2 <MVM_interp_run@@Base+0xd42>
  7fae2f:	lea    -0x5a7dc6(%rip),%rsi        # 253070 <MVM_running_threads_context@@Base+0x213048>
  7fae36:	lea    -0x5b304d(%rip),%rdx        # 247df0 <MVM_running_threads_context@@Base+0x207dc8>
  7fae3d:	xor    %eax,%eax
  7fae3f:	mov    %r15,%rdi
  7fae42:	vzeroupper
  7fae45:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7fae4a:	mov    0x30(%rsp),%rax
  7fae4f:	movzwl 0x2(%r12),%ecx
  7fae55:	mov    (%rax,%rcx,8),%rsi
  7fae59:	mov    0x10(%rsi),%rax
  7fae5d:	mov    0x10(%rax),%rax
  7fae61:	cmpl   $0x29,0x1c8(%rax)
  7fae68:	jne    7fae80 <MVM_interp_run@@Base+0x11020>
  7fae6a:	testb  $0x1,0xc(%rsi)
  7fae6e:	jne    7fae80 <MVM_interp_run@@Base+0x11020>
  7fae70:	mov    %r15,%rdi
  7fae73:	vzeroupper
  7fae76:	call   9d0d10 <MVM_decoder_take_available_chars@plt>
  7fae7b:	jmp    7eaba2 <MVM_interp_run@@Base+0xd42>
  7fae80:	lea    -0x5a7e17(%rip),%rsi        # 253070 <MVM_running_threads_context@@Base+0x213048>
  7fae87:	lea    -0x5b308a(%rip),%rdx        # 247e04 <MVM_running_threads_context@@Base+0x207ddc>
  7fae8e:	xor    %eax,%eax
  7fae90:	mov    %r15,%rdi
  7fae93:	vzeroupper
  7fae96:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7fae9b:	mov    0x30(%rsp),%rax
  7faea0:	movzwl 0x2(%r12),%ecx
  7faea6:	mov    (%rax,%rcx,8),%rsi
  7faeaa:	mov    0x10(%rsi),%rcx
  7faeae:	mov    0x10(%rcx),%rcx
  7faeb2:	cmpl   $0x29,0x1c8(%rcx)
  7faeb9:	jne    7faee5 <MVM_interp_run@@Base+0x11085>
  7faebb:	testb  $0x1,0xc(%rsi)
  7faebf:	jne    7faee5 <MVM_interp_run@@Base+0x11085>
  7faec1:	movzwl 0x4(%r12),%ecx
  7faec7:	mov    (%rax,%rcx,8),%rdx
  7faecb:	movzwl 0x6(%r12),%ecx
  7faed1:	mov    (%rax,%rcx,8),%rcx
  7faed5:	mov    %r15,%rdi
  7faed8:	vzeroupper
  7faedb:	call   9d0d20 <MVM_decoder_take_line@plt>
  7faee0:	jmp    7f890f <MVM_interp_run@@Base+0xeaaf>
  7faee5:	lea    -0x5a7e7c(%rip),%rsi        # 253070 <MVM_running_threads_context@@Base+0x213048>
  7faeec:	lea    -0x59ab81(%rip),%rdx        # 260372 <MVM_running_threads_context@@Base+0x22034a>
  7faef3:	xor    %eax,%eax
  7faef5:	mov    %r15,%rdi
  7faef8:	vzeroupper
  7faefb:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7faf00:	mov    0x30(%rsp),%rax
  7faf05:	movzwl 0x2(%r12),%ecx
  7faf0b:	mov    (%rax,%rcx,8),%rcx
  7faf0f:	mov    0x10(%rcx),%rdx
  7faf13:	mov    0x10(%rdx),%rdx
  7faf17:	cmpl   $0x29,0x1c8(%rdx)
  7faf1e:	jne    7fafc9 <MVM_interp_run@@Base+0x11169>
  7faf24:	testb  $0x1,0xc(%rcx)
  7faf28:	jne    7fafc9 <MVM_interp_run@@Base+0x11169>
  7faf2e:	mov    0x20(%rcx),%rcx
  7faf32:	test   %rcx,%rcx
  7faf35:	je     7fb10c <MVM_interp_run@@Base+0x112ac>
  7faf3b:	mov    (%rcx),%rdx
  7faf3e:	xor    %r8d,%r8d
  7faf41:	test   %rdx,%rdx
  7faf44:	je     7faf9d <MVM_interp_run@@Base+0x1113d>
  7faf46:	mov    %rdx,%rsi
  7faf49:	jmp    7faf5f <MVM_interp_run@@Base+0x110ff>
  7faf4b:	nopl   0x0(%rax,%rax,1)
  7faf50:	add    %r8d,%edi
  7faf53:	mov    0x10(%rsi),%rsi
  7faf57:	mov    %edi,%r8d
  7faf5a:	test   %rsi,%rsi
  7faf5d:	je     7faf71 <MVM_interp_run@@Base+0x11111>
  7faf5f:	mov    %r8d,%edi
  7faf62:	mov    0x8(%rsi),%r8d
  7faf66:	cmp    %rdx,%rsi
  7faf69:	jne    7faf50 <MVM_interp_run@@Base+0x110f0>
  7faf6b:	sub    0x30(%rcx),%r8d
  7faf6f:	jmp    7faf50 <MVM_interp_run@@Base+0x110f0>
  7faf71:	movslq %edi,%rcx
  7faf74:	movzwl (%r12),%edx
  7faf79:	mov    %rcx,(%rax,%rdx,8)
  7faf7d:	mov    0x28(%rsp),%rax
  7faf82:	lea    0x4(%rax),%rcx
  7faf86:	add    $0x6,%rax
  7faf8a:	mov    %rax,%r12
  7faf8d:	movzwl (%rcx),%eax
  7faf90:	mov    %r12,0x28(%rsp)
  7faf95:	mov    %eax,%r13d
  7faf98:	jmp    *0x0(%rbp,%r13,8)
  7faf9d:	mov    %r8d,%ecx
  7fafa0:	movzwl (%r12),%edx
  7fafa5:	mov    %rcx,(%rax,%rdx,8)
  7fafa9:	mov    0x28(%rsp),%rax
  7fafae:	lea    0x4(%rax),%rcx
  7fafb2:	add    $0x6,%rax
  7fafb6:	mov    %rax,%r12
  7fafb9:	movzwl (%rcx),%eax
  7fafbc:	mov    %r12,0x28(%rsp)
  7fafc1:	mov    %eax,%r13d
  7fafc4:	jmp    *0x0(%rbp,%r13,8)
  7fafc9:	lea    -0x5a7f60(%rip),%rsi        # 253070 <MVM_running_threads_context@@Base+0x213048>
  7fafd0:	lea    -0x599a25(%rip),%rdx        # 2615b2 <MVM_running_threads_context@@Base+0x22158a>
  7fafd7:	xor    %eax,%eax
  7fafd9:	mov    %r15,%rdi
  7fafdc:	vzeroupper
  7fafdf:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7fafe4:	mov    0x30(%rsp),%rax
  7fafe9:	movzwl 0x2(%r12),%ecx
  7fafef:	mov    (%rax,%rcx,8),%rsi
  7faff3:	mov    0x10(%rsi),%rcx
  7faff7:	mov    0x10(%rcx),%rcx
  7faffb:	cmpl   $0x29,0x1c8(%rcx)
  7fb002:	jne    7fb02e <MVM_interp_run@@Base+0x111ce>
  7fb004:	testb  $0x1,0xc(%rsi)
  7fb008:	jne    7fb02e <MVM_interp_run@@Base+0x111ce>
  7fb00a:	movzwl 0x4(%r12),%ecx
  7fb010:	mov    (%rax,%rcx,8),%rdx
  7fb014:	movzwl 0x6(%r12),%ecx
  7fb01a:	mov    (%rax,%rcx,8),%rcx
  7fb01e:	mov    %r15,%rdi
  7fb021:	vzeroupper
  7fb024:	call   9d0d30 <MVM_decoder_take_bytes@plt>
  7fb029:	jmp    7f890f <MVM_interp_run@@Base+0xeaaf>
  7fb02e:	lea    -0x5a7fc5(%rip),%rsi        # 253070 <MVM_running_threads_context@@Base+0x213048>
  7fb035:	lea    -0x5b0bfa(%rip),%rdx        # 24a442 <MVM_running_threads_context@@Base+0x20a41a>
  7fb03c:	xor    %eax,%eax
  7fb03e:	mov    %r15,%rdi
  7fb041:	vzeroupper
  7fb044:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7fb049:	mov    0x30(%rsp),%rax
  7fb04e:	movzwl 0x2(%r12),%ecx
  7fb054:	mov    (%rax,%rcx,8),%rcx
  7fb058:	mov    0x10(%rcx),%rdx
  7fb05c:	mov    0x10(%rdx),%rdx
  7fb060:	cmpl   $0x29,0x1c8(%rdx)
  7fb067:	jne    7fb0f1 <MVM_interp_run@@Base+0x11291>
  7fb06d:	testb  $0x1,0xc(%rcx)
  7fb071:	jne    7fb0f1 <MVM_interp_run@@Base+0x11291>
  7fb073:	mov    0x20(%rcx),%rcx
  7fb077:	test   %rcx,%rcx
  7fb07a:	je     7fb10c <MVM_interp_run@@Base+0x112ac>
  7fb080:	cmpq   $0x0,(%rcx)
  7fb084:	jne    7fb08d <MVM_interp_run@@Base+0x1122d>
  7fb086:	cmpq   $0x0,0x10(%rcx)
  7fb08b:	je     7fb0b8 <MVM_interp_run@@Base+0x11258>
  7fb08d:	xor    %ecx,%ecx
  7fb08f:	movzwl (%r12),%edx
  7fb094:	mov    %rcx,(%rax,%rdx,8)
  7fb098:	mov    0x28(%rsp),%rax
  7fb09d:	lea    0x4(%rax),%rcx
  7fb0a1:	add    $0x6,%rax
  7fb0a5:	mov    %rax,%r12
  7fb0a8:	movzwl (%rcx),%eax
  7fb0ab:	mov    %r12,0x28(%rsp)
  7fb0b0:	mov    %eax,%r13d
  7fb0b3:	jmp    *0x0(%rbp,%r13,8)
  7fb0b8:	mov    0x58(%rcx),%edx
  7fb0bb:	xor    %esi,%esi
  7fb0bd:	cmp    0x54(%rcx),%edx
  7fb0c0:	sete   %cl
  7fb0c3:	mov    %cl,%sil
  7fb0c6:	mov    %esi,%ecx
  7fb0c8:	movzwl (%r12),%edx
  7fb0cd:	mov    %rcx,(%rax,%rdx,8)
  7fb0d1:	mov    0x28(%rsp),%rax
  7fb0d6:	lea    0x4(%rax),%rcx
  7fb0da:	add    $0x6,%rax
  7fb0de:	mov    %rax,%r12
  7fb0e1:	movzwl (%rcx),%eax
  7fb0e4:	mov    %r12,0x28(%rsp)
  7fb0e9:	mov    %eax,%r13d
  7fb0ec:	jmp    *0x0(%rbp,%r13,8)
  7fb0f1:	lea    -0x5a8088(%rip),%rsi        # 253070 <MVM_running_threads_context@@Base+0x213048>
  7fb0f8:	lea    -0x5bb38b(%rip),%rdx        # 23fd74 <MVM_running_threads_context@@Base+0x1ffd4c>
  7fb0ff:	xor    %eax,%eax
  7fb101:	mov    %r15,%rdi
  7fb104:	vzeroupper
  7fb107:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7fb10c:	lea    -0x596af3(%rip),%rsi        # 264620 <MVM_running_threads_context@@Base+0x2245f8>
  7fb113:	xor    %eax,%eax
  7fb115:	mov    %r15,%rdi
  7fb118:	vzeroupper
  7fb11b:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7fb120:	mov    0x30(%rsp),%rax
  7fb125:	movzwl 0x2(%r12),%ecx
  7fb12b:	mov    (%rax,%rcx,8),%rsi
  7fb12f:	test   %rsi,%rsi
  7fb132:	je     7fb1c2 <MVM_interp_run@@Base+0x11362>
  7fb138:	testb  $0x1,0xc(%rsi)
  7fb13c:	jne    7fb1af <MVM_interp_run@@Base+0x1134f>
  7fb13e:	cmpw   $0x3,0x20(%rsi)
  7fb143:	jne    7fb186 <MVM_interp_run@@Base+0x11326>
  7fb145:	mov    %r15,%rdi
  7fb148:	vzeroupper
  7fb14b:	call   91d730 <MVM_string_index@@Base+0x12e0>
  7fb150:	mov    %rax,%rsi
  7fb153:	mov    0x30(%rsp),%rax
  7fb158:	mov    0x28(%rsp),%r12
  7fb15d:	movzwl (%r12),%ecx
  7fb162:	mov    %rsi,(%rax,%rcx,8)
  7fb166:	mov    0x28(%rsp),%rax
  7fb16b:	lea    0x4(%rax),%rcx
  7fb16f:	add    $0x6,%rax
  7fb173:	mov    %rax,%r12
  7fb176:	movzwl (%rcx),%eax
  7fb179:	mov    %r12,0x28(%rsp)
  7fb17e:	mov    %eax,%r13d
  7fb181:	jmp    *0x0(%rbp,%r13,8)
  7fb186:	movzwl (%r12),%ecx
  7fb18b:	mov    %rsi,(%rax,%rcx,8)
  7fb18f:	mov    0x28(%rsp),%rax
  7fb194:	lea    0x4(%rax),%rcx
  7fb198:	add    $0x6,%rax
  7fb19c:	mov    %rax,%r12
  7fb19f:	movzwl (%rcx),%eax
  7fb1a2:	mov    %r12,0x28(%rsp)
  7fb1a7:	mov    %eax,%r13d
  7fb1aa:	jmp    *0x0(%rbp,%r13,8)
  7fb1af:	lea    -0x5af8a8(%rip),%rsi        # 24b90e <MVM_running_threads_context@@Base+0x20b8e6>
  7fb1b6:	lea    -0x597b4e(%rip),%rdx        # 26366f <MVM_running_threads_context@@Base+0x223647>
  7fb1bd:	jmp    7f89f5 <MVM_interp_run@@Base+0xeb95>
  7fb1c2:	lea    -0x5af8bb(%rip),%rsi        # 24b90e <MVM_running_threads_context@@Base+0x20b8e6>
  7fb1c9:	lea    -0x597b61(%rip),%rdx        # 26366f <MVM_running_threads_context@@Base+0x223647>
  7fb1d0:	lea    -0x5a4fcb(%rip),%rcx        # 25620c <MVM_running_threads_context@@Base+0x2161e4>
  7fb1d7:	xor    %eax,%eax
  7fb1d9:	mov    %r15,%rdi
  7fb1dc:	vzeroupper
  7fb1df:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7fb1e4:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fb1f0:	mov    0x30(%rsp),%rax
  7fb1f5:	movzwl (%r12),%ecx
  7fb1fa:	mov    (%rax,%rcx,8),%rdx
  7fb1fe:	testb  $0x1,0xc(%rdx)
  7fb202:	jne    7fceca <MVM_interp_run@@Base+0x1306a>
  7fb208:	mov    %r15,%rdi
  7fb20b:	mov    %rdx,%rsi
  7fb20e:	vzeroupper
  7fb211:	call   9d0d40 <MVM_frame_capture_inner@plt>
  7fb216:	mov    0x28(%rsp),%rax
  7fb21b:	lea    0x2(%rax),%rcx
  7fb21f:	add    $0x4,%rax
  7fb223:	mov    %rax,%r12
  7fb226:	movzwl (%rcx),%eax
  7fb229:	mov    %r12,0x28(%rsp)
  7fb22e:	mov    %eax,%r13d
  7fb231:	jmp    *0x0(%rbp,%r13,8)
  7fb236:	mov    0x30(%rsp),%rax
  7fb23b:	movzwl 0x2(%r12),%ecx
  7fb241:	mov    (%rax,%rcx,8),%rsi
  7fb245:	movzwl 0x4(%r12),%ecx
  7fb24b:	mov    (%rax,%rcx,8),%rdx
  7fb24f:	movzwl 0x6(%r12),%ecx
  7fb255:	mov    (%rax,%rcx,8),%rcx
  7fb259:	mov    %r15,%rdi
  7fb25c:	vzeroupper
  7fb25f:	call   9d0d50 <MVM_unicode_string_compare@plt>
  7fb264:	jmp    7f8478 <MVM_interp_run@@Base+0xe618>
  7fb269:	mov    0x30(%rsp),%rax
  7fb26e:	movzwl 0x2(%r12),%ecx
  7fb274:	mov    (%rax,%rcx,8),%rsi
  7fb278:	mov    %r15,%rdi
  7fb27b:	vzeroupper
  7fb27e:	call   9d0d60 <MVM_unicode_string_from_name@plt>
  7fb283:	jmp    7eaba2 <MVM_interp_run@@Base+0xd42>
  7fb288:	mov    0x30(%rsp),%rax
  7fb28d:	movzwl 0x2(%r12),%ecx
  7fb293:	mov    (%rax,%rcx,8),%rsi
  7fb297:	movzwl 0x4(%r12),%ecx
  7fb29d:	mov    (%rax,%rcx,8),%rdx
  7fb2a1:	movzwl 0x6(%r12),%ecx
  7fb2a7:	mov    (%rax,%rcx,8),%rcx
  7fb2ab:	mov    %r15,%rdi
  7fb2ae:	xor    %r8d,%r8d
  7fb2b1:	mov    $0x1,%r9d
  7fb2b7:	vzeroupper
  7fb2ba:	call   922680 <MVM_string_index_ignore_case@@Base+0x10>
  7fb2bf:	jmp    7f890f <MVM_interp_run@@Base+0xeaaf>
  7fb2c4:	mov    0x30(%rsp),%rax
  7fb2c9:	movzwl 0x2(%r12),%ecx
  7fb2cf:	mov    (%rax,%rcx,8),%rsi
  7fb2d3:	mov    %r15,%rdi
  7fb2d6:	vzeroupper
  7fb2d9:	call   9d0d70 <MVM_io_getport@plt>
  7fb2de:	jmp    7eaba2 <MVM_interp_run@@Base+0xd42>
  7fb2e3:	lea    0xa0(%rsp),%rdi
  7fb2eb:	lea    0x2e0(%rsp),%rsi
  7fb2f3:	vzeroupper
  7fb2f6:	call   9cee90 <uv_cpu_info@plt>
  7fb2fb:	test   %eax,%eax
  7fb2fd:	jne    7fb313 <MVM_interp_run@@Base+0x114b3>
  7fb2ff:	mov    0xa0(%rsp),%rdi
  7fb307:	mov    0x2e0(%rsp),%esi
  7fb30e:	call   9cd9b0 <uv_free_cpu_info@plt>
  7fb313:	movslq 0x2e0(%rsp),%rax
  7fb31b:	jmp    7ec773 <MVM_interp_run@@Base+0x2913>
  7fb320:	mov    0x30(%rsp),%rax
  7fb325:	movzwl 0x2(%r12),%ecx
  7fb32b:	mov    (%rax,%rcx,8),%rsi
  7fb32f:	movzwl 0x4(%r12),%ecx
  7fb335:	mov    (%rax,%rcx,8),%rdx
  7fb339:	movzwl 0x6(%r12),%ecx
  7fb33f:	mov    (%rax,%rcx,8),%rcx
  7fb343:	mov    %r15,%rdi
  7fb346:	mov    $0x1,%r8d
  7fb34c:	mov    $0x1,%r9d
  7fb352:	jmp    7f8907 <MVM_interp_run@@Base+0xeaa7>
  7fb357:	mov    0x30(%rsp),%rax
  7fb35c:	movzwl 0x2(%r12),%ecx
  7fb362:	mov    (%rax,%rcx,8),%rsi
  7fb366:	movzwl 0x4(%r12),%ecx
  7fb36c:	mov    (%rax,%rcx,8),%rdx
  7fb370:	movzwl 0x6(%r12),%ecx
  7fb376:	mov    (%rax,%rcx,8),%rcx
  7fb37a:	mov    %r15,%rdi
  7fb37d:	mov    $0x1,%r8d
  7fb383:	jmp    7fb2b1 <MVM_interp_run@@Base+0x11451>
  7fb388:	mov    0x30(%rsp),%rax
  7fb38d:	movzwl 0x2(%r12),%ecx
  7fb393:	mov    (%rax,%rcx,8),%rsi
  7fb397:	mov    0x10(%rsi),%rcx
  7fb39b:	mov    0x10(%rcx),%rcx
  7fb39f:	cmpl   $0x29,0x1c8(%rcx)
  7fb3a6:	jne    7fb3cd <MVM_interp_run@@Base+0x1156d>
  7fb3a8:	testb  $0x1,0xc(%rsi)
  7fb3ac:	jne    7fb3cd <MVM_interp_run@@Base+0x1156d>
  7fb3ae:	movzwl 0x4(%r12),%ecx
  7fb3b4:	mov    (%rax,%rcx,8),%rdx
  7fb3b8:	mov    $0x1,%ecx
  7fb3bd:	mov    %r15,%rdi
  7fb3c0:	vzeroupper
  7fb3c3:	call   9d0cf0 <MVM_decoder_take_chars@plt>
  7fb3c8:	jmp    7fa2d1 <MVM_interp_run@@Base+0x10471>
  7fb3cd:	lea    -0x5a8364(%rip),%rsi        # 253070 <MVM_running_threads_context@@Base+0x213048>
  7fb3d4:	lea    -0x59e46a(%rip),%rdx        # 25cf71 <MVM_running_threads_context@@Base+0x21cf49>
  7fb3db:	xor    %eax,%eax
  7fb3dd:	mov    %r15,%rdi
  7fb3e0:	vzeroupper
  7fb3e3:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7fb3e8:	mov    0x30(%rsp),%rax
  7fb3ed:	movzwl 0x2(%r12),%ecx
  7fb3f3:	mov    (%rax,%rcx,8),%rsi
  7fb3f7:	movzwl 0x4(%r12),%ecx
  7fb3fd:	mov    (%rax,%rcx,8),%rdx
  7fb401:	movzwl 0x6(%r12),%ecx
  7fb407:	mov    (%rax,%rcx,8),%rcx
  7fb40b:	mov    %r15,%rdi
  7fb40e:	mov    $0x1,%r8d
  7fb414:	xor    %r9d,%r9d
  7fb417:	vzeroupper
  7fb41a:	call   922680 <MVM_string_index_ignore_case@@Base+0x10>
  7fb41f:	jmp    7f890f <MVM_interp_run@@Base+0xeaaf>
  7fb424:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fb430:	mov    0x30(%rsp),%rax
  7fb435:	movzwl (%r12),%edi
  7fb43a:	movzwl 0x2(%r12),%ecx
  7fb440:	mov    (%rax,%rcx,8),%rsi
  7fb444:	movzwl 0x4(%r12),%ecx
  7fb44a:	mov    (%rax,%rcx,8),%rdx
  7fb44e:	movzwl 0x6(%r12),%ecx
  7fb454:	mov    (%rax,%rcx,8),%rcx
  7fb458:	add    $0x8,%r12
  7fb45c:	mov    %r12,0x28(%rsp)
  7fb461:	mov    0x10(%rsi),%r8
  7fb465:	testb  $0x1,0xc(%rsi)
  7fb469:	jne    7fb4a6 <MVM_interp_run@@Base+0x11646>
  7fb46b:	mov    0x38(%r8),%r9
  7fb46f:	test   %r9,%r9
  7fb472:	je     7fb4e8 <MVM_interp_run@@Base+0x11688>
  7fb474:	mov    0x98(%r9),%r9
  7fb47b:	test   %r9,%r9
  7fb47e:	je     7fb4c7 <MVM_interp_run@@Base+0x11667>
  7fb480:	lea    (%rax,%rdi,8),%r8
  7fb484:	mov    %r15,%rdi
  7fb487:	vzeroupper
  7fb48a:	call   *%r9
  7fb48d:	mov    0x28(%rsp),%rax
  7fb492:	lea    0x2(%rax),%r12
  7fb496:	movzwl (%rax),%eax
  7fb499:	mov    %r12,0x28(%rsp)
  7fb49e:	mov    %eax,%r13d
  7fb4a1:	jmp    *0x0(%rbp,%r13,8)
  7fb4a6:	mov    0x98(%r8),%rax
  7fb4ad:	test   %rax,%rax
  7fb4b0:	lea    -0x425cc9(%rip),%rdx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7fb4b7:	cmovne %rax,%rdx
  7fb4bb:	lea    -0x5b5186(%rip),%rsi        # 24633c <MVM_running_threads_context@@Base+0x206314>
  7fb4c2:	jmp    7ef4c8 <MVM_interp_run@@Base+0x5668>
  7fb4c7:	mov    0x98(%r8),%rax
  7fb4ce:	test   %rax,%rax
  7fb4d1:	lea    -0x425cea(%rip),%rdx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7fb4d8:	cmovne %rax,%rdx
  7fb4dc:	lea    -0x5aa60e(%rip),%rsi        # 250ed5 <MVM_running_threads_context@@Base+0x210ead>
  7fb4e3:	jmp    7ef4c8 <MVM_interp_run@@Base+0x5668>
  7fb4e8:	mov    0x98(%r8),%rax
  7fb4ef:	test   %rax,%rax
  7fb4f2:	lea    -0x425d0b(%rip),%rdx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7fb4f9:	cmovne %rax,%rdx
  7fb4fd:	lea    -0x5af527(%rip),%rsi        # 24bfdd <MVM_running_threads_context@@Base+0x20bfb5>
  7fb504:	jmp    7ef4c8 <MVM_interp_run@@Base+0x5668>
  7fb509:	mov    0x30(%rsp),%rax
  7fb50e:	movzwl 0x2(%r12),%ecx
  7fb514:	mov    (%rax,%rcx,8),%rsi
  7fb518:	movzwl 0x4(%r12),%ecx
  7fb51e:	mov    (%rax,%rcx,8),%r14
  7fb522:	movzwl 0x6(%r12),%ecx
  7fb528:	mov    (%rax,%rcx,8),%rbx
  7fb52c:	mov    %r15,%rdi
  7fb52f:	vzeroupper
  7fb532:	call   859790 <MVM_6model_container_cas_i@@Base+0x30>
  7fb537:	mov    %rax,%rcx
  7fb53a:	mov    %r14,%rax
  7fb53d:	lock cmpxchg %rbx,(%rcx)
  7fb542:	jmp    7f890f <MVM_interp_run@@Base+0xeaaf>
  7fb547:	mov    0x30(%rsp),%rax
  7fb54c:	movzwl 0x2(%r12),%ecx
  7fb552:	mov    (%rax,%rcx,8),%rsi
  7fb556:	mov    %r15,%rdi
  7fb559:	vzeroupper
  7fb55c:	call   859790 <MVM_6model_container_cas_i@@Base+0x30>
  7fb561:	mov    $0x1,%ecx
  7fb566:	lock xadd %rcx,(%rax)
  7fb56b:	jmp    7f9da9 <MVM_interp_run@@Base+0xff49>
  7fb570:	mov    0x30(%rsp),%rax
  7fb575:	movzwl 0x2(%r12),%ecx
  7fb57b:	mov    (%rax,%rcx,8),%rsi
  7fb57f:	mov    %r15,%rdi
  7fb582:	vzeroupper
  7fb585:	call   859790 <MVM_6model_container_cas_i@@Base+0x30>
  7fb58a:	mov    $0xffffffffffffffff,%rcx
  7fb591:	lock xadd %rcx,(%rax)
  7fb596:	jmp    7f9da9 <MVM_interp_run@@Base+0xff49>
  7fb59b:	nopl   0x0(%rax,%rax,1)
  7fb5a0:	mov    0x30(%rsp),%rax
  7fb5a5:	movzwl 0x2(%r12),%ecx
  7fb5ab:	mov    (%rax,%rcx,8),%rsi
  7fb5af:	movzwl 0x4(%r12),%ecx
  7fb5b5:	mov    (%rax,%rcx,8),%rbx
  7fb5b9:	mov    %r15,%rdi
  7fb5bc:	vzeroupper
  7fb5bf:	call   859790 <MVM_6model_container_cas_i@@Base+0x30>
  7fb5c4:	lock xadd %rbx,(%rax)
  7fb5c9:	mov    0x30(%rsp),%rax
  7fb5ce:	mov    0x28(%rsp),%rcx
  7fb5d3:	movzwl (%rcx),%ecx
  7fb5d6:	mov    %rbx,(%rax,%rcx,8)
  7fb5da:	mov    0x28(%rsp),%rax
  7fb5df:	lea    0x6(%rax),%rcx
  7fb5e3:	add    $0x8,%rax
  7fb5e7:	mov    %rax,%r12
  7fb5ea:	movzwl (%rcx),%eax
  7fb5ed:	mov    %r12,0x28(%rsp)
  7fb5f2:	mov    %eax,%r13d
  7fb5f5:	jmp    *0x0(%rbp,%r13,8)
  7fb5fa:	mov    0x30(%rsp),%rax
  7fb5ff:	movzwl 0x2(%r12),%ecx
  7fb605:	mov    (%rax,%rcx,8),%rsi
  7fb609:	mov    0x10(%rsi),%rax
  7fb60d:	testb  $0x1,0xc(%rsi)
  7fb611:	jne    7fb635 <MVM_interp_run@@Base+0x117d5>
  7fb613:	mov    0x38(%rax),%rcx
  7fb617:	test   %rcx,%rcx
  7fb61a:	je     7fb677 <MVM_interp_run@@Base+0x11817>
  7fb61c:	mov    0xa0(%rcx),%rcx
  7fb623:	test   %rcx,%rcx
  7fb626:	je     7fb656 <MVM_interp_run@@Base+0x117f6>
  7fb628:	mov    %r15,%rdi
  7fb62b:	vzeroupper
  7fb62e:	call   *%rcx
  7fb630:	jmp    7eaba2 <MVM_interp_run@@Base+0xd42>
  7fb635:	mov    0x98(%rax),%rax
  7fb63c:	test   %rax,%rax
  7fb63f:	lea    -0x425e58(%rip),%rdx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7fb646:	cmovne %rax,%rdx
  7fb64a:	lea    -0x5b52dc(%rip),%rsi        # 246375 <MVM_running_threads_context@@Base+0x20634d>
  7fb651:	jmp    7ef4c8 <MVM_interp_run@@Base+0x5668>
  7fb656:	mov    0x98(%rax),%rax
  7fb65d:	test   %rax,%rax
  7fb660:	lea    -0x425e79(%rip),%rdx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7fb667:	cmovne %rax,%rdx
  7fb66b:	lea    -0x595f99(%rip),%rsi        # 2656d9 <MVM_running_threads_context@@Base+0x2256b1>
  7fb672:	jmp    7ef4c8 <MVM_interp_run@@Base+0x5668>
  7fb677:	mov    0x98(%rax),%rax
  7fb67e:	test   %rax,%rax
  7fb681:	lea    -0x425e9a(%rip),%rdx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7fb688:	cmovne %rax,%rdx
  7fb68c:	lea    -0x5af62d(%rip),%rsi        # 24c066 <MVM_running_threads_context@@Base+0x20c03e>
  7fb693:	jmp    7ef4c8 <MVM_interp_run@@Base+0x5668>
  7fb698:	mov    0x30(%rsp),%rax
  7fb69d:	movzwl 0x2(%r12),%ecx
  7fb6a3:	mov    (%rax,%rcx,8),%rsi
  7fb6a7:	mov    %r15,%rdi
  7fb6aa:	vzeroupper
  7fb6ad:	call   859790 <MVM_6model_container_cas_i@@Base+0x30>
  7fb6b2:	mov    (%rax),%rax
  7fb6b5:	jmp    7eaba2 <MVM_interp_run@@Base+0xd42>
  7fb6ba:	nopw   0x0(%rax,%rax,1)
  7fb6c0:	mov    0x30(%rsp),%rax
  7fb6c5:	movzwl (%r12),%ecx
  7fb6ca:	mov    (%rax,%rcx,8),%rsi
  7fb6ce:	movzwl 0x2(%r12),%ecx
  7fb6d4:	mov    (%rax,%rcx,8),%rdx
  7fb6d8:	add    $0x4,%r12
  7fb6dc:	mov    %r12,0x28(%rsp)
  7fb6e1:	mov    0x10(%rsi),%rax
  7fb6e5:	testb  $0x1,0xc(%rsi)
  7fb6e9:	jne    7fb721 <MVM_interp_run@@Base+0x118c1>
  7fb6eb:	mov    0x38(%rax),%rcx
  7fb6ef:	test   %rcx,%rcx
  7fb6f2:	je     7fb763 <MVM_interp_run@@Base+0x11903>
  7fb6f4:	mov    0xa8(%rcx),%rcx
  7fb6fb:	test   %rcx,%rcx
  7fb6fe:	je     7fb742 <MVM_interp_run@@Base+0x118e2>
  7fb700:	mov    %r15,%rdi
  7fb703:	vzeroupper
  7fb706:	call   *%rcx
  7fb708:	mov    0x28(%rsp),%rax
  7fb70d:	lea    0x2(%rax),%r12
  7fb711:	movzwl (%rax),%eax
  7fb714:	mov    %r12,0x28(%rsp)
  7fb719:	mov    %eax,%r13d
  7fb71c:	jmp    *0x0(%rbp,%r13,8)
  7fb721:	mov    0x98(%rax),%rax
  7fb728:	test   %rax,%rax
  7fb72b:	lea    -0x425f44(%rip),%rdx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7fb732:	cmovne %rax,%rdx
  7fb736:	lea    -0x5b542f(%rip),%rsi        # 24630e <MVM_running_threads_context@@Base+0x2062e6>
  7fb73d:	jmp    7ef4c8 <MVM_interp_run@@Base+0x5668>
  7fb742:	mov    0x98(%rax),%rax
  7fb749:	test   %rax,%rax
  7fb74c:	lea    -0x425f65(%rip),%rdx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7fb753:	cmovne %rax,%rdx
  7fb757:	lea    -0x59c1b3(%rip),%rsi        # 25f5ab <MVM_running_threads_context@@Base+0x21f583>
  7fb75e:	jmp    7ef4c8 <MVM_interp_run@@Base+0x5668>
  7fb763:	mov    0x98(%rax),%rax
  7fb76a:	test   %rax,%rax
  7fb76d:	lea    -0x425f86(%rip),%rdx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7fb774:	cmovne %rax,%rdx
  7fb778:	lea    -0x5af759(%rip),%rsi        # 24c026 <MVM_running_threads_context@@Base+0x20bffe>
  7fb77f:	jmp    7ef4c8 <MVM_interp_run@@Base+0x5668>
  7fb784:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fb790:	mov    0x30(%rsp),%rax
  7fb795:	movzwl (%r12),%ecx
  7fb79a:	mov    (%rax,%rcx,8),%rsi
  7fb79e:	movzwl 0x2(%r12),%ecx
  7fb7a4:	mov    (%rax,%rcx,8),%rbx
  7fb7a8:	mov    %r15,%rdi
  7fb7ab:	vzeroupper
  7fb7ae:	call   859790 <MVM_6model_container_cas_i@@Base+0x30>
  7fb7b3:	xchg   %rbx,(%rax)
  7fb7b6:	mov    0x28(%rsp),%rax
  7fb7bb:	lea    0x4(%rax),%rcx
  7fb7bf:	add    $0x6,%rax
  7fb7c3:	mov    %rax,%r12
  7fb7c6:	movzwl (%rcx),%eax
  7fb7c9:	mov    %r12,0x28(%rsp)
  7fb7ce:	mov    %eax,%r13d
  7fb7d1:	jmp    *0x0(%rbp,%r13,8)
  7fb7d6:	cs nopw 0x0(%rax,%rax,1)
  7fb7e0:	lock orl $0x0,-0x40(%rsp)
  7fb7e6:	mov    0x28(%rsp),%rax
  7fb7eb:	lea    0x2(%rax),%r12
  7fb7ef:	movzwl (%rax),%eax
  7fb7f2:	mov    %r12,0x28(%rsp)
  7fb7f7:	mov    %eax,%r13d
  7fb7fa:	jmp    *0x0(%rbp,%r13,8)
  7fb7ff:	nop
  7fb800:	mov    0x10(%r15),%rax
  7fb804:	cmpl   $0x0,0xb28(%rax)
  7fb80b:	je     7fb827 <MVM_interp_run@@Base+0x119c7>
  7fb80d:	mov    0x30(%rsp),%rcx
  7fb812:	movzwl (%r12),%edx
  7fb817:	mov    (%rcx,%rdx,8),%ecx
  7fb81a:	cmp    $0x1,%ecx
  7fb81d:	ja     7fb827 <MVM_interp_run@@Base+0x119c7>
  7fb81f:	inc    %ecx
  7fb821:	mov    %ecx,0xb28(%rax)
  7fb827:	lea    0x2(%r12),%rax
  7fb82c:	add    $0x4,%r12
  7fb830:	movzwl (%rax),%eax
  7fb833:	mov    %r12,0x28(%rsp)
  7fb838:	mov    %eax,%r13d
  7fb83b:	jmp    *0x0(%rbp,%r13,8)
  7fb840:	lea    -0x5a6527(%rip),%rsi        # 255320 <MVM_running_threads_context@@Base+0x2152f8>
  7fb847:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7fb84c:	mov    0x30(%rsp),%rax
  7fb851:	movzwl 0x2(%r12),%ecx
  7fb857:	mov    (%rax,%rcx,8),%rsi
  7fb85b:	movzwl 0x4(%r12),%ecx
  7fb861:	mov    (%rax,%rcx,8),%rdx
  7fb865:	movzwl 0x6(%r12),%ecx
  7fb86b:	mov    (%rax,%rcx,8),%rcx
  7fb86f:	movzwl 0x8(%r12),%edi
  7fb875:	mov    (%rax,%rdi,8),%r9
  7fb879:	xor    %eax,%eax
  7fb87b:	mov    %eax,%r8d
  7fb87e:	mov    %r15,%rdi
  7fb881:	vzeroupper
  7fb884:	call   9d0d90 <MVM_string_encode_to_buf_config@plt>
  7fb889:	jmp    7f8e75 <MVM_interp_run@@Base+0xf015>
  7fb88e:	mov    0x30(%rsp),%rax
  7fb893:	movzwl 0x2(%r12),%ecx
  7fb899:	mov    (%rax,%rcx,8),%rsi
  7fb89d:	movzwl 0x4(%r12),%ecx
  7fb8a3:	mov    (%rax,%rcx,8),%rdx
  7fb8a7:	movzwl 0x6(%r12),%ecx
  7fb8ad:	mov    (%rax,%rcx,8),%r8
  7fb8b1:	xor    %eax,%eax
  7fb8b3:	mov    %eax,%ecx
  7fb8b5:	mov    %r15,%rdi
  7fb8b8:	vzeroupper
  7fb8bb:	call   9d0da0 <MVM_string_decode_from_buf_config@plt>
  7fb8c0:	jmp    7fc3f9 <MVM_interp_run@@Base+0x12599>
  7fb8c5:	mov    0x30(%rsp),%rax
  7fb8ca:	movzwl 0x2(%r12),%ecx
  7fb8d0:	mov    (%rax,%rcx,8),%rsi
  7fb8d4:	movzwl 0x4(%r12),%ecx
  7fb8da:	mov    (%rax,%rcx,8),%rdx
  7fb8de:	movzwl 0x6(%r12),%ecx
  7fb8e4:	mov    (%rax,%rcx,8),%rcx
  7fb8e8:	movzwl 0x8(%r12),%edi
  7fb8ee:	mov    (%rax,%rdi,8),%r8
  7fb8f2:	mov    %r15,%rdi
  7fb8f5:	vzeroupper
  7fb8f8:	call   9d0da0 <MVM_string_decode_from_buf_config@plt>
  7fb8fd:	jmp    7f8e75 <MVM_interp_run@@Base+0xf015>
  7fb902:	vzeroupper
  7fb905:	call   9cdef0 <uv_os_getppid@plt>
  7fb90a:	cltq
  7fb90c:	jmp    7ec773 <MVM_interp_run@@Base+0x2913>
  7fb911:	mov    %r15,%rdi
  7fb914:	vzeroupper
  7fb917:	call   9d0db0 <MVM_io_get_signals@plt>
  7fb91c:	jmp    7ec773 <MVM_interp_run@@Base+0x2913>
  7fb921:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fb930:	mov    0x30(%rsp),%rax
  7fb935:	movzwl 0x2(%r12),%ecx
  7fb93b:	mov    (%rax,%rcx,8),%rax
  7fb93f:	mov    0x10(%rax),%rsi
  7fb943:	mov    0x10(%rsi),%rax
  7fb947:	mov    %r15,%rdi
  7fb94a:	vzeroupper
  7fb94d:	call   *0x8(%rax)
  7fb950:	mov    %rax,0xa0(%rsp)
  7fb958:	mov    0x10(%rax),%rcx
  7fb95c:	mov    0x10(%rcx),%rdx
  7fb960:	mov    0x10(%rdx),%rdx
  7fb964:	test   %rdx,%rdx
  7fb967:	je     7fb9b0 <MVM_interp_run@@Base+0x11b50>
  7fb969:	mov    0x60(%r15),%esi
  7fb96d:	cmp    $0xf,%rsi
  7fb971:	ja     7fba23 <MVM_interp_run@@Base+0x11bc3>
  7fb977:	mov    0x70(%r15),%r8
  7fb97b:	lea    0xa0(%rsp),%r9
  7fb983:	mov    %r9,(%r8,%rsi,8)
  7fb987:	inc    %esi
  7fb989:	mov    %esi,0x60(%r15)
  7fb98d:	mov    %rdx,%rdi
  7fb990:	mov    %rcx,%rsi
  7fb993:	mov    %rax,%rdx
  7fb996:	mov    %rdi,%rax
  7fb999:	lea    0x18(%rdx),%rcx
  7fb99d:	mov    %r15,%rdi
  7fb9a0:	call   *%rax
  7fb9a2:	decl   0x60(%r15)
  7fb9a6:	mov    0xa0(%rsp),%r8
  7fb9ae:	jmp    7fb9b3 <MVM_interp_run@@Base+0x11b53>
  7fb9b0:	mov    %rax,%r8
  7fb9b3:	mov    0x30(%rsp),%rax
  7fb9b8:	mov    0x28(%rsp),%rcx
  7fb9bd:	movzwl 0x2(%rcx),%edx
  7fb9c1:	mov    (%rax,%rdx,8),%rdx
  7fb9c5:	movzwl (%rcx),%ecx
  7fb9c8:	mov    %r8,(%rax,%rcx,8)
  7fb9cc:	mov    0x10(%rdx),%rsi
  7fb9d0:	mov    0x10(%rsi),%rax
  7fb9d4:	lea    0x18(%rdx),%rcx
  7fb9d8:	mov    0x30(%rsp),%rdi
  7fb9dd:	mov    0x28(%rsp),%r10
  7fb9e2:	movzwl 0x4(%r10),%r9d
  7fb9e7:	mov    (%rdi,%r9,8),%r9
  7fb9eb:	movzwl 0x6(%r10),%r10d
  7fb9f0:	mov    (%rdi,%r10,8),%rdi
  7fb9f4:	mov    %rsp,%r10
  7fb9f7:	mov    %rdi,(%r10)
  7fb9fa:	mov    %r15,%rdi
  7fb9fd:	call   *0xc8(%rax)
  7fba03:	mov    0x28(%rsp),%rax
  7fba08:	lea    0x8(%rax),%rcx
  7fba0c:	add    $0xa,%rax
  7fba10:	mov    %rax,%r12
  7fba13:	movzwl (%rcx),%eax
  7fba16:	mov    %r12,0x28(%rsp)
  7fba1b:	mov    %eax,%r13d
  7fba1e:	jmp    *0x0(%rbp,%r13,8)
  7fba23:	lea    0xa0(%rsp),%rsi
  7fba2b:	mov    %r15,%rdi
  7fba2e:	call   7ab120 <MVMP6str_get_str@@Base+0x970>
  7fba33:	mov    0xa0(%rsp),%rdx
  7fba3b:	mov    0x10(%rdx),%rsi
  7fba3f:	mov    0x10(%rsi),%rax
  7fba43:	mov    0x10(%rax),%rdi
  7fba47:	jmp    7fb996 <MVM_interp_run@@Base+0x11b36>
  7fba4c:	mov    0x30(%rsp),%rax
  7fba51:	movzwl (%r12),%ecx
  7fba56:	mov    (%rax,%rcx,8),%r13
  7fba5a:	testb  $0x1,0xc(%r13)
  7fba5f:	mov    0x10(%r13),%rsi
  7fba63:	jne    7fbc2b <MVM_interp_run@@Base+0x11dcb>
  7fba69:	movzwl 0x6(%r12),%ecx
  7fba6f:	mov    (%rax,%rcx,8),%rbx
  7fba73:	movzwl 0x4(%r12),%ecx
  7fba79:	mov    (%rax,%rcx,8),%r8
  7fba7d:	movzwl 0x2(%r12),%ecx
  7fba83:	mov    (%rax,%rcx,8),%rcx
  7fba87:	mov    0x10(%rsi),%rax
  7fba8b:	lea    0x18(%r13),%rdx
  7fba8f:	mov    %r15,%rdi
  7fba92:	mov    $0x8,%r9d
  7fba98:	vzeroupper
  7fba9b:	call   *0x40(%rax)
  7fba9e:	mov    %rbx,%rcx
  7fbaa1:	xchg   %rcx,(%rax)
  7fbaa4:	test   %rbx,%rbx
  7fbaa7:	je     7fbad7 <MVM_interp_run@@Base+0x11c77>
  7fbaa9:	movzbl 0xd(%r13),%eax
  7fbaae:	mov    %eax,%ecx
  7fbab0:	and    $0x2,%cl
  7fbab3:	je     7fbad7 <MVM_interp_run@@Base+0x11c77>
  7fbab5:	movzbl 0xd(%rbx),%ecx
  7fbab9:	test   $0x2,%cl
  7fbabc:	jne    7fbad7 <MVM_interp_run@@Base+0x11c77>
  7fbabe:	test   $0x4,%al
  7fbac0:	jne    7fbad1 <MVM_interp_run@@Base+0x11c71>
  7fbac2:	mov    %r15,%rdi
  7fbac5:	mov    %r13,%rsi
  7fbac8:	call   7aaea0 <MVMP6str_get_str@@Base+0x6f0>
  7fbacd:	movzbl 0xd(%rbx),%ecx
  7fbad1:	or     $0x20,%cl
  7fbad4:	mov    %cl,0xd(%rbx)
  7fbad7:	cmpl   $0x0,0x0(%r13)
  7fbadc:	je     7fbb13 <MVM_interp_run@@Base+0x11cb3>
  7fbade:	mov    0x10(%r13),%rax
  7fbae2:	testb  $0x40,0x26(%rax)
  7fbae6:	jne    7fbb13 <MVM_interp_run@@Base+0x11cb3>
  7fbae8:	mov    %r15,%rdi
  7fbaeb:	mov    %r13,%rsi
  7fbaee:	call   9d19d0 <MVM_sc_wb_hit_obj@plt>
  7fbaf3:	mov    0x28(%rsp),%rax
  7fbaf8:	lea    0x8(%rax),%rcx
  7fbafc:	add    $0xa,%rax
  7fbb00:	mov    %rax,%r12
  7fbb03:	movzwl (%rcx),%eax
  7fbb06:	mov    %r12,0x28(%rsp)
  7fbb0b:	mov    %eax,%r13d
  7fbb0e:	jmp    *0x0(%rbp,%r13,8)
  7fbb13:	mov    0x28(%rsp),%rax
  7fbb18:	lea    0x8(%rax),%rcx
  7fbb1c:	add    $0xa,%rax
  7fbb20:	mov    %rax,%r12
  7fbb23:	movzwl (%rcx),%eax
  7fbb26:	mov    %r12,0x28(%rsp)
  7fbb2b:	mov    %eax,%r13d
  7fbb2e:	jmp    *0x0(%rbp,%r13,8)
  7fbb33:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fbb40:	mov    0x30(%rsp),%rax
  7fbb45:	movzwl 0x2(%r12),%ecx
  7fbb4b:	mov    (%rax,%rcx,8),%r13
  7fbb4f:	testb  $0x1,0xc(%r13)
  7fbb54:	mov    0x10(%r13),%rsi
  7fbb58:	jne    7fbc2b <MVM_interp_run@@Base+0x11dcb>
  7fbb5e:	movzwl 0xa(%r12),%ecx
  7fbb64:	mov    (%rax,%rcx,8),%rbx
  7fbb68:	movzwl 0x8(%r12),%ecx
  7fbb6e:	mov    (%rax,%rcx,8),%r14
  7fbb72:	movzwl 0x6(%r12),%ecx
  7fbb78:	mov    (%rax,%rcx,8),%r8
  7fbb7c:	movzwl 0x4(%r12),%ecx
  7fbb82:	mov    (%rax,%rcx,8),%rcx
  7fbb86:	mov    0x10(%rsi),%rax
  7fbb8a:	lea    0x18(%r13),%rdx
  7fbb8e:	mov    %r15,%rdi
  7fbb91:	mov    $0x8,%r9d
  7fbb97:	vzeroupper
  7fbb9a:	call   *0x40(%rax)
  7fbb9d:	mov    %rax,%rcx
  7fbba0:	mov    %r14,%rax
  7fbba3:	lock cmpxchg %rbx,(%rcx)
  7fbba8:	mov    %rax,%r12
  7fbbab:	test   %rbx,%rbx
  7fbbae:	je     7fbbde <MVM_interp_run@@Base+0x11d7e>
  7fbbb0:	movzbl 0xd(%r13),%eax
  7fbbb5:	mov    %eax,%ecx
  7fbbb7:	and    $0x2,%cl
  7fbbba:	je     7fbbde <MVM_interp_run@@Base+0x11d7e>
  7fbbbc:	movzbl 0xd(%rbx),%ecx
  7fbbc0:	test   $0x2,%cl
  7fbbc3:	jne    7fbbde <MVM_interp_run@@Base+0x11d7e>
  7fbbc5:	test   $0x4,%al
  7fbbc7:	jne    7fbbd8 <MVM_interp_run@@Base+0x11d78>
  7fbbc9:	mov    %r15,%rdi
  7fbbcc:	mov    %r13,%rsi
  7fbbcf:	call   7aaea0 <MVMP6str_get_str@@Base+0x6f0>
  7fbbd4:	movzbl 0xd(%rbx),%ecx
  7fbbd8:	or     $0x20,%cl
  7fbbdb:	mov    %cl,0xd(%rbx)
  7fbbde:	cmpl   $0x0,0x0(%r13)
  7fbbe3:	je     7fbbfa <MVM_interp_run@@Base+0x11d9a>
  7fbbe5:	mov    0x10(%r13),%rax
  7fbbe9:	testb  $0x40,0x26(%rax)
  7fbbed:	jne    7fbbfa <MVM_interp_run@@Base+0x11d9a>
  7fbbef:	mov    %r15,%rdi
  7fbbf2:	mov    %r13,%rsi
  7fbbf5:	call   9d19d0 <MVM_sc_wb_hit_obj@plt>
  7fbbfa:	mov    0x30(%rsp),%rax
  7fbbff:	mov    0x28(%rsp),%rcx
  7fbc04:	movzwl (%rcx),%ecx
  7fbc07:	mov    %r12,(%rax,%rcx,8)
  7fbc0b:	mov    0x28(%rsp),%rax
  7fbc10:	lea    0xc(%rax),%rcx
  7fbc14:	add    $0xe,%rax
  7fbc18:	mov    %rax,%r12
  7fbc1b:	movzwl (%rcx),%eax
  7fbc1e:	mov    %r12,0x28(%rsp)
  7fbc23:	mov    %eax,%r13d
  7fbc26:	jmp    *0x0(%rbp,%r13,8)
  7fbc2b:	mov    0x98(%rsi),%rax
  7fbc32:	test   %rax,%rax
  7fbc35:	lea    -0x42644e(%rip),%rdx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7fbc3c:	cmovne %rax,%rdx
  7fbc40:	lea    -0x470436(%rip),%rsi        # 38b811 <MVM_running_threads_context@@Base+0x34b7e9>
  7fbc47:	xor    %eax,%eax
  7fbc49:	mov    %r15,%rdi
  7fbc4c:	vzeroupper
  7fbc4f:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7fbc54:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fbc60:	mov    0x30(%rsp),%rax
  7fbc65:	movzwl 0x2(%r12),%ecx
  7fbc6b:	mov    (%rax,%rcx,8),%rdx
  7fbc6f:	testb  $0x1,0xc(%rdx)
  7fbc73:	jne    7fceca <MVM_interp_run@@Base+0x1306a>
  7fbc79:	mov    0x10(%rdx),%rsi
  7fbc7d:	mov    0x10(%rsi),%r10
  7fbc81:	lea    0x18(%rdx),%rcx
  7fbc85:	movzwl 0x4(%r12),%edi
  7fbc8b:	mov    (%rax,%rdi,8),%r8
  7fbc8f:	movzwl (%r12),%edi
  7fbc94:	lea    (%rax,%rdi,8),%r9
  7fbc98:	mov    %rsp,%rax
  7fbc9b:	movl   $0x14,(%rax)
  7fbca1:	mov    %r15,%rdi
  7fbca4:	vzeroupper
  7fbca7:	call   *0x120(%r10)
  7fbcae:	mov    0x28(%rsp),%rax
  7fbcb3:	lea    0x6(%rax),%rcx
  7fbcb7:	add    $0x8,%rax
  7fbcbb:	mov    %rax,%r12
  7fbcbe:	movzwl (%rcx),%eax
  7fbcc1:	mov    %r12,0x28(%rsp)
  7fbcc6:	mov    %eax,%r13d
  7fbcc9:	jmp    *0x0(%rbp,%r13,8)
  7fbcce:	mov    0x30(%rsp),%rax
  7fbcd3:	movzwl 0x2(%r12),%ecx
  7fbcd9:	mov    (%rax,%rcx,8),%rsi
  7fbcdd:	mov    %r15,%rdi
  7fbce0:	vzeroupper
  7fbce3:	call   9cff00 <MVM_coerce_u_s@plt>
  7fbce8:	jmp    7eaba2 <MVM_interp_run@@Base+0xd42>
  7fbced:	nopl   (%rax)
  7fbcf0:	mov    0x10(%r15),%rax
  7fbcf4:	mov    0x690(%rax),%rax
  7fbcfb:	mov    0x10(%rax),%rsi
  7fbcff:	mov    0x10(%rsi),%rax
  7fbd03:	mov    %r15,%rdi
  7fbd06:	vzeroupper
  7fbd09:	call   *0x8(%rax)
  7fbd0c:	mov    %rax,0xa0(%rsp)
  7fbd14:	mov    0x10(%rax),%rcx
  7fbd18:	mov    0x10(%rcx),%rdx
  7fbd1c:	mov    0x10(%rdx),%rdx
  7fbd20:	test   %rdx,%rdx
  7fbd23:	je     7fbd6a <MVM_interp_run@@Base+0x11f0a>
  7fbd25:	mov    0x60(%r15),%esi
  7fbd29:	cmp    $0xf,%rsi
  7fbd2d:	ja     7fc02b <MVM_interp_run@@Base+0x121cb>
  7fbd33:	mov    0x70(%r15),%r8
  7fbd37:	lea    0xa0(%rsp),%r9
  7fbd3f:	mov    %r9,(%r8,%rsi,8)
  7fbd43:	inc    %esi
  7fbd45:	mov    %esi,0x60(%r15)
  7fbd49:	mov    %rdx,%rdi
  7fbd4c:	mov    %rcx,%rsi
  7fbd4f:	mov    %rax,%rdx
  7fbd52:	mov    %rdi,%rax
  7fbd55:	lea    0x18(%rdx),%rcx
  7fbd59:	mov    %r15,%rdi
  7fbd5c:	call   *%rax
  7fbd5e:	decl   0x60(%r15)
  7fbd62:	mov    0xa0(%rsp),%rax
  7fbd6a:	mov    %rax,0x58(%rsp)
  7fbd6f:	mov    0x30(%rsp),%rcx
  7fbd74:	mov    0x28(%rsp),%rdx
  7fbd79:	movzwl (%rdx),%edx
  7fbd7c:	mov    %rax,(%rcx,%rdx,8)
  7fbd80:	mov    0x30(%rsp),%rax
  7fbd85:	mov    0x28(%rsp),%rcx
  7fbd8a:	movzwl 0x2(%rcx),%ecx
  7fbd8e:	mov    (%rax,%rcx,8),%rsi
  7fbd92:	lea    0x5e0(%rsp),%rdx
  7fbd9a:	mov    %r15,%rdi
  7fbd9d:	call   9ccde0 <MVM_platform_decodelocaltime@plt>
  7fbda2:	mov    0x60(%r15),%eax
  7fbda6:	cmp    $0xf,%rax
  7fbdaa:	ja     7fc019 <MVM_interp_run@@Base+0x121b9>
  7fbdb0:	mov    0x70(%r15),%rdx
  7fbdb4:	lea    0x58(%rsp),%rsi
  7fbdb9:	mov    %rsi,(%rdx,%rax,8)
  7fbdbd:	inc    %eax
  7fbdbf:	mov    %eax,0x60(%r15)
  7fbdc3:	mov    0x58(%rsp),%rdx
  7fbdc8:	mov    0x10(%rdx),%rsi
  7fbdcc:	mov    0x10(%rsi),%rax
  7fbdd0:	lea    0x18(%rdx),%rcx
  7fbdd4:	mov    $0x9,%r8d
  7fbdda:	mov    %r15,%rdi
  7fbddd:	call   *0xa0(%rax)
  7fbde3:	mov    0x58(%rsp),%rdx
  7fbde8:	testb  $0x1,0xc(%rdx)
  7fbdec:	jne    7fc054 <MVM_interp_run@@Base+0x121f4>
  7fbdf2:	mov    0x5e0(%rsp),%r9
  7fbdfa:	mov    0x10(%rdx),%rsi
  7fbdfe:	mov    0x10(%rsi),%rax
  7fbe02:	lea    0x18(%rdx),%rcx
  7fbe06:	mov    %rsp,%rdi
  7fbe09:	movl   $0x4,(%rdi)
  7fbe0f:	xor    %edi,%edi
  7fbe11:	mov    %edi,%r8d
  7fbe14:	mov    %r15,%rdi
  7fbe17:	call   *0x98(%rax)
  7fbe1d:	mov    0x58(%rsp),%rdx
  7fbe22:	testb  $0x1,0xc(%rdx)
  7fbe26:	jne    7fc054 <MVM_interp_run@@Base+0x121f4>
  7fbe2c:	mov    0x5e8(%rsp),%r9
  7fbe34:	mov    0x10(%rdx),%rsi
  7fbe38:	mov    0x10(%rsi),%rax
  7fbe3c:	lea    0x18(%rdx),%rcx
  7fbe40:	mov    %rsp,%rdi
  7fbe43:	movl   $0x4,(%rdi)
  7fbe49:	mov    $0x1,%r8d
  7fbe4f:	mov    %r15,%rdi
  7fbe52:	call   *0x98(%rax)
  7fbe58:	mov    0x58(%rsp),%rdx
  7fbe5d:	testb  $0x1,0xc(%rdx)
  7fbe61:	jne    7fc054 <MVM_interp_run@@Base+0x121f4>
  7fbe67:	mov    0x5f0(%rsp),%r9
  7fbe6f:	mov    0x10(%rdx),%rsi
  7fbe73:	mov    0x10(%rsi),%rax
  7fbe77:	lea    0x18(%rdx),%rcx
  7fbe7b:	mov    %rsp,%rdi
  7fbe7e:	movl   $0x4,(%rdi)
  7fbe84:	mov    $0x2,%r8d
  7fbe8a:	mov    %r15,%rdi
  7fbe8d:	call   *0x98(%rax)
  7fbe93:	mov    0x58(%rsp),%rdx
  7fbe98:	testb  $0x1,0xc(%rdx)
  7fbe9c:	jne    7fc054 <MVM_interp_run@@Base+0x121f4>
  7fbea2:	mov    0x5f8(%rsp),%r9
  7fbeaa:	mov    0x10(%rdx),%rsi
  7fbeae:	mov    0x10(%rsi),%rax
  7fbeb2:	lea    0x18(%rdx),%rcx
  7fbeb6:	mov    %rsp,%rdi
  7fbeb9:	movl   $0x4,(%rdi)
  7fbebf:	mov    $0x3,%r8d
  7fbec5:	mov    %r15,%rdi
  7fbec8:	call   *0x98(%rax)
  7fbece:	mov    0x58(%rsp),%rdx
  7fbed3:	testb  $0x1,0xc(%rdx)
  7fbed7:	jne    7fc054 <MVM_interp_run@@Base+0x121f4>
  7fbedd:	mov    0x600(%rsp),%r9
  7fbee5:	mov    0x10(%rdx),%rsi
  7fbee9:	mov    0x10(%rsi),%rax
  7fbeed:	lea    0x18(%rdx),%rcx
  7fbef1:	mov    %rsp,%rdi
  7fbef4:	movl   $0x4,(%rdi)
  7fbefa:	mov    $0x4,%r8d
  7fbf00:	mov    %r15,%rdi
  7fbf03:	call   *0x98(%rax)
  7fbf09:	mov    0x58(%rsp),%rdx
  7fbf0e:	testb  $0x1,0xc(%rdx)
  7fbf12:	jne    7fc054 <MVM_interp_run@@Base+0x121f4>
  7fbf18:	mov    0x608(%rsp),%r9
  7fbf20:	mov    0x10(%rdx),%rsi
  7fbf24:	mov    0x10(%rsi),%rax
  7fbf28:	lea    0x18(%rdx),%rcx
  7fbf2c:	mov    %rsp,%rdi
  7fbf2f:	movl   $0x4,(%rdi)
  7fbf35:	mov    $0x5,%r8d
  7fbf3b:	mov    %r15,%rdi
  7fbf3e:	call   *0x98(%rax)
  7fbf44:	mov    0x58(%rsp),%rdx
  7fbf49:	testb  $0x1,0xc(%rdx)
  7fbf4d:	jne    7fc054 <MVM_interp_run@@Base+0x121f4>
  7fbf53:	mov    0x610(%rsp),%r9
  7fbf5b:	mov    0x10(%rdx),%rsi
  7fbf5f:	mov    0x10(%rsi),%rax
  7fbf63:	lea    0x18(%rdx),%rcx
  7fbf67:	mov    %rsp,%rdi
  7fbf6a:	movl   $0x4,(%rdi)
  7fbf70:	mov    $0x6,%r8d
  7fbf76:	mov    %r15,%rdi
  7fbf79:	call   *0x98(%rax)
  7fbf7f:	mov    0x58(%rsp),%rdx
  7fbf84:	testb  $0x1,0xc(%rdx)
  7fbf88:	jne    7fc054 <MVM_interp_run@@Base+0x121f4>
  7fbf8e:	mov    0x618(%rsp),%r9
  7fbf96:	mov    0x10(%rdx),%rsi
  7fbf9a:	mov    0x10(%rsi),%rax
  7fbf9e:	lea    0x18(%rdx),%rcx
  7fbfa2:	mov    %rsp,%rdi
  7fbfa5:	movl   $0x4,(%rdi)
  7fbfab:	mov    $0x7,%r8d
  7fbfb1:	mov    %r15,%rdi
  7fbfb4:	call   *0x98(%rax)
  7fbfba:	mov    0x58(%rsp),%rdx
  7fbfbf:	testb  $0x1,0xc(%rdx)
  7fbfc3:	jne    7fc054 <MVM_interp_run@@Base+0x121f4>
  7fbfc9:	mov    0x620(%rsp),%r9
  7fbfd1:	mov    0x10(%rdx),%rsi
  7fbfd5:	mov    0x10(%rsi),%rax
  7fbfd9:	lea    0x18(%rdx),%rcx
  7fbfdd:	mov    %rsp,%rdi
  7fbfe0:	movl   $0x4,(%rdi)
  7fbfe6:	mov    $0x8,%r8d
  7fbfec:	mov    %r15,%rdi
  7fbfef:	call   *0x98(%rax)
  7fbff5:	decl   0x60(%r15)
  7fbff9:	mov    0x28(%rsp),%rax
  7fbffe:	lea    0x4(%rax),%rcx
  7fc002:	add    $0x6,%rax
  7fc006:	mov    %rax,%r12
  7fc009:	movzwl (%rcx),%eax
  7fc00c:	mov    %r12,0x28(%rsp)
  7fc011:	mov    %eax,%r13d
  7fc014:	jmp    *0x0(%rbp,%r13,8)
  7fc019:	lea    0x58(%rsp),%rsi
  7fc01e:	mov    %r15,%rdi
  7fc021:	call   7ab120 <MVMP6str_get_str@@Base+0x970>
  7fc026:	jmp    7fbdc3 <MVM_interp_run@@Base+0x11f63>
  7fc02b:	lea    0xa0(%rsp),%rsi
  7fc033:	mov    %r15,%rdi
  7fc036:	call   7ab120 <MVMP6str_get_str@@Base+0x970>
  7fc03b:	mov    0xa0(%rsp),%rdx
  7fc043:	mov    0x10(%rdx),%rsi
  7fc047:	mov    0x10(%rsi),%rax
  7fc04b:	mov    0x10(%rax),%rdi
  7fc04f:	jmp    7fbd52 <MVM_interp_run@@Base+0x11ef2>
  7fc054:	lea    -0x5a1bad(%rip),%rsi        # 25a4ae <MVM_running_threads_context@@Base+0x21a486>
  7fc05b:	mov    %r15,%rdi
  7fc05e:	call   9cfee0 <MVM_exception_throw_not_concrete@plt>
  7fc063:	lea    -0x59842d(%rip),%rsi        # 263c3d <MVM_running_threads_context@@Base+0x223c15>
  7fc06a:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7fc06f:	mov    0x30(%rsp),%rax
  7fc074:	movzwl 0x2(%r12),%ecx
  7fc07a:	xor    %edx,%edx
  7fc07c:	cmpq   $0x0,(%rax,%rcx,8)
  7fc081:	sete   %cl
  7fc084:	mov    0x38(%rsp),%rsi
  7fc089:	mov    0xc8(%rsi),%rsi
  7fc090:	mov    %cl,%dl
  7fc092:	mov    %edx,%ecx
  7fc094:	mov    0xf8(%rsi,%rcx,8),%rcx
  7fc09c:	test   %rcx,%rcx
  7fc09f:	je     7fc0ca <MVM_interp_run@@Base+0x1226a>
  7fc0a1:	movzwl (%r12),%edx
  7fc0a6:	mov    %rcx,(%rax,%rdx,8)
  7fc0aa:	mov    0x28(%rsp),%rax
  7fc0af:	lea    0x4(%rax),%rcx
  7fc0b3:	add    $0x6,%rax
  7fc0b7:	mov    %rax,%r12
  7fc0ba:	movzwl (%rcx),%eax
  7fc0bd:	mov    %r12,0x28(%rsp)
  7fc0c2:	mov    %eax,%r13d
  7fc0c5:	jmp    *0x0(%rbp,%r13,8)
  7fc0ca:	lea    -0x5b36ec(%rip),%rsi        # 2489e5 <MVM_running_threads_context@@Base+0x2089bd>
  7fc0d1:	xor    %eax,%eax
  7fc0d3:	mov    %r15,%rdi
  7fc0d6:	vzeroupper
  7fc0d9:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7fc0de:	mov    0x30(%rsp),%rax
  7fc0e3:	movzwl 0x4(%r12),%ecx
  7fc0e9:	mov    (%rax,%rcx,8),%r14
  7fc0ed:	mov    %r15,%rdi
  7fc0f0:	mov    %r14,%rsi
  7fc0f3:	vzeroupper
  7fc0f6:	call   9d0370 <MVM_hll_get_config_for@plt>
  7fc0fb:	mov    0x30(%rsp),%rcx
  7fc100:	mov    0x28(%rsp),%rdx
  7fc105:	movzwl 0x2(%rdx),%esi
  7fc109:	xor    %edi,%edi
  7fc10b:	cmpq   $0x0,(%rcx,%rsi,8)
  7fc110:	sete   %sil
  7fc114:	mov    %sil,%dil
  7fc117:	mov    %edi,%esi
  7fc119:	mov    0xf8(%rax,%rsi,8),%rax
  7fc121:	test   %rax,%rax
  7fc124:	je     7fc14d <MVM_interp_run@@Base+0x122ed>
  7fc126:	movzwl (%rdx),%edx
  7fc129:	mov    %rax,(%rcx,%rdx,8)
  7fc12d:	mov    0x28(%rsp),%rax
  7fc132:	lea    0x6(%rax),%rcx
  7fc136:	add    $0x8,%rax
  7fc13a:	mov    %rax,%r12
  7fc13d:	movzwl (%rcx),%eax
  7fc140:	mov    %r12,0x28(%rsp)
  7fc145:	mov    %eax,%r13d
  7fc148:	jmp    *0x0(%rbp,%r13,8)
  7fc14d:	mov    %r15,%rdi
  7fc150:	mov    %r14,%rsi
  7fc153:	call   9cd710 <MVM_string_utf8_encode_C_string@plt>
  7fc158:	mov    %rax,%rcx
  7fc15b:	mov    %rax,0x590(%rsp)
  7fc163:	movq   $0x0,0x598(%rsp)
  7fc16f:	lea    -0x5b374a(%rip),%rdx        # 248a2c <MVM_running_threads_context@@Base+0x208a04>
  7fc176:	xor    %eax,%eax
  7fc178:	lea    0x590(%rsp),%rsi
  7fc180:	mov    %r15,%rdi
  7fc183:	call   9cd720 <MVM_exception_throw_adhoc_free@plt>
  7fc188:	mov    %r15,%rdi
  7fc18b:	vzeroupper
  7fc18e:	call   9d0dc0 <MVM_proc_fork@plt>
  7fc193:	jmp    7ec773 <MVM_interp_run@@Base+0x2913>
  7fc198:	mov    0x30(%rsp),%rcx
  7fc19d:	movzwl (%r12),%eax
  7fc1a2:	mov    (%rcx,%rax,8),%r13
  7fc1a6:	movzwl 0x2(%r12),%eax
  7fc1ac:	mov    (%rcx,%rax,8),%r9
  7fc1b0:	movzwl 0x4(%r12),%eax
  7fc1b6:	mov    (%rcx,%rax,8),%rax
  7fc1ba:	mov    %rax,0x2d8(%rsp)
  7fc1c2:	movzwl 0x6(%r12),%edx
  7fc1c8:	mov    (%rcx,%rdx,8),%rdx
  7fc1cc:	mov    %edx,%ecx
  7fc1ce:	shr    $0x2,%ecx
  7fc1d1:	xor    %esi,%esi
  7fc1d3:	cmp    $0x20,%rdx
  7fc1d7:	mov    $0x1,%edi
  7fc1dc:	shlx   %ecx,%edi,%ecx
  7fc1e1:	cmovae %esi,%ecx
  7fc1e4:	testb  $0x1,0xc(%r13)
  7fc1e9:	jne    7fc379 <MVM_interp_run@@Base+0x12519>
  7fc1ef:	mov    %ecx,%edi
  7fc1f1:	mov    %edx,%ecx
  7fc1f3:	and    $0x3,%ecx
  7fc1f6:	mov    %ecx,%esi
  7fc1f8:	movzbl %dil,%ecx
  7fc1fc:	cmp    $0x3,%rsi
  7fc200:	je     7fc271 <MVM_interp_run@@Base+0x12411>
  7fc202:	add    $0xf7,%dil
  7fc206:	cmp    $0xf7,%dil
  7fc20a:	jbe    7fc271 <MVM_interp_run@@Base+0x12411>
  7fc20c:	cmp    $0x2,%esi
  7fc20f:	jne    7fc23f <MVM_interp_run@@Base+0x123df>
  7fc211:	xor    %edx,%edx
  7fc213:	tzcnt  %ecx,%edx
  7fc217:	lea    -0x41aa36(%rip),%rsi        # 3e17e8 <ltm_prime_tab@@Base+0x8d48>
  7fc21e:	movslq (%rsi,%rdx,4),%rdx
  7fc222:	add    %rsi,%rdx
  7fc225:	jmp    *%rdx
  7fc227:	rol    $0x8,%ax
  7fc22b:	movzwl %ax,%eax
  7fc22e:	jmp    7fc237 <MVM_interp_run@@Base+0x123d7>
  7fc230:	bswap  %eax
  7fc232:	jmp    7fc237 <MVM_interp_run@@Base+0x123d7>
  7fc234:	bswap  %rax
  7fc237:	mov    %rax,0x2d8(%rsp)
  7fc23f:	mov    0x10(%r13),%rsi
  7fc243:	mov    0x10(%rsi),%r10
  7fc247:	lea    0x18(%r13),%rax
  7fc24b:	mov    %rsp,%rdx
  7fc24e:	mov    %rcx,(%rdx)
  7fc251:	lea    0x2d8(%rsp),%r8
  7fc259:	mov    %r15,%rdi
  7fc25c:	mov    %r13,%rdx
  7fc25f:	mov    %rax,%rcx
  7fc262:	vzeroupper
  7fc265:	call   *0x110(%r10)
  7fc26c:	jmp    7fbad7 <MVM_interp_run@@Base+0x11c77>
  7fc271:	lea    -0x5b8b8a(%rip),%rsi        # 2436ee <MVM_running_threads_context@@Base+0x2036c6>
  7fc278:	xor    %eax,%eax
  7fc27a:	mov    %r15,%rdi
  7fc27d:	vzeroupper
  7fc280:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7fc285:	mov    0x30(%rsp),%rax
  7fc28a:	movzwl (%r12),%ecx
  7fc28f:	mov    (%rax,%rcx,8),%r13
  7fc293:	testb  $0x1,0xc(%r13)
  7fc298:	jne    7fc379 <MVM_interp_run@@Base+0x12519>
  7fc29e:	movzwl 0x2(%r12),%ecx
  7fc2a4:	mov    (%rax,%rcx,8),%r9
  7fc2a8:	movzwl 0x6(%r12),%ecx
  7fc2ae:	mov    (%rax,%rcx,8),%rcx
  7fc2b2:	mov    %ecx,%edx
  7fc2b4:	shr    $0x2,%edx
  7fc2b7:	xor    %esi,%esi
  7fc2b9:	cmp    $0x20,%rcx
  7fc2bd:	mov    $0x1,%edi
  7fc2c2:	shlx   %edx,%edi,%edx
  7fc2c7:	cmovae %esi,%edx
  7fc2ca:	cmp    $0x4,%dl
  7fc2cd:	je     7fc31d <MVM_interp_run@@Base+0x124bd>
  7fc2cf:	movzbl %dl,%edx
  7fc2d2:	cmp    $0x8,%edx
  7fc2d5:	jne    7fc3a6 <MVM_interp_run@@Base+0x12546>
  7fc2db:	movzwl 0x4(%r12),%edx
  7fc2e1:	mov    (%rax,%rdx,8),%rax
  7fc2e5:	and    $0x3,%ecx
  7fc2e8:	mov    %rax,%rdx
  7fc2eb:	bswap  %rdx
  7fc2ee:	cmp    $0x2,%ecx
  7fc2f1:	cmovne %rax,%rdx
  7fc2f5:	mov    %rdx,0x3c8(%rsp)
  7fc2fd:	mov    0x10(%r13),%rsi
  7fc301:	mov    0x10(%rsi),%rax
  7fc305:	lea    0x18(%r13),%rcx
  7fc309:	mov    %rsp,%rdx
  7fc30c:	movq   $0x8,(%rdx)
  7fc313:	lea    0x3c8(%rsp),%r8
  7fc31b:	jmp    7fc365 <MVM_interp_run@@Base+0x12505>
  7fc31d:	movzwl 0x4(%r12),%edx
  7fc323:	vmovsd (%rax,%rdx,8),%xmm0
  7fc328:	vcvtsd2ss %xmm0,%xmm0,%xmm0
  7fc32c:	vmovd  %xmm0,%eax
  7fc330:	and    $0x3,%ecx
  7fc333:	cmp    $0x2,%ecx
  7fc336:	mov    %eax,%ecx
  7fc338:	bswap  %ecx
  7fc33a:	cmovne %eax,%ecx
  7fc33d:	mov    %ecx,%eax
  7fc33f:	mov    %rax,0x3d0(%rsp)
  7fc347:	mov    0x10(%r13),%rsi
  7fc34b:	mov    0x10(%rsi),%rax
  7fc34f:	lea    0x18(%r13),%rcx
  7fc353:	mov    %rsp,%rdx
  7fc356:	movq   $0x4,(%rdx)
  7fc35d:	lea    0x3d0(%rsp),%r8
  7fc365:	mov    %r15,%rdi
  7fc368:	mov    %r13,%rdx
  7fc36b:	vzeroupper
  7fc36e:	call   *0x110(%rax)
  7fc374:	jmp    7fbad7 <MVM_interp_run@@Base+0x11c77>
  7fc379:	mov    0x10(%r13),%rax
  7fc37d:	mov    0x98(%rax),%rax
  7fc384:	test   %rax,%rax
  7fc387:	lea    -0x426ba0(%rip),%rdx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7fc38e:	cmovne %rax,%rdx
  7fc392:	lea    -0x5b5fd0(%rip),%rsi        # 2463c9 <MVM_running_threads_context@@Base+0x2063a1>
  7fc399:	xor    %eax,%eax
  7fc39b:	mov    %r15,%rdi
  7fc39e:	vzeroupper
  7fc3a1:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7fc3a6:	lea    -0x5b1c72(%rip),%rsi        # 24a73b <MVM_running_threads_context@@Base+0x20a713>
  7fc3ad:	xor    %eax,%eax
  7fc3af:	mov    %r15,%rdi
  7fc3b2:	vzeroupper
  7fc3b5:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7fc3ba:	mov    0x30(%rsp),%rax
  7fc3bf:	movzwl 0x2(%r12),%ecx
  7fc3c5:	mov    (%rax,%rcx,8),%rsi
  7fc3c9:	mov    0x10(%rsi),%rcx
  7fc3cd:	mov    0x10(%rcx),%rdx
  7fc3d1:	cmpl   $0x11,0x1c8(%rdx)
  7fc3d8:	jne    7fc42a <MVM_interp_run@@Base+0x125ca>
  7fc3da:	movzwl 0x6(%r12),%ecx
  7fc3e0:	mov    (%rax,%rcx,8),%rcx
  7fc3e4:	movzwl 0x4(%r12),%edx
  7fc3ea:	mov    (%rax,%rdx,8),%rdx
  7fc3ee:	mov    %r15,%rdi
  7fc3f1:	vzeroupper
  7fc3f4:	call   9d0400 <MVM_serialization_serialize@plt>
  7fc3f9:	mov    0x30(%rsp),%rcx
  7fc3fe:	mov    0x28(%rsp),%rdx
  7fc403:	movzwl (%rdx),%edx
  7fc406:	mov    %rax,(%rcx,%rdx,8)
  7fc40a:	mov    0x28(%rsp),%rax
  7fc40f:	lea    0x8(%rax),%rcx
  7fc413:	add    $0xa,%rax
  7fc417:	mov    %rax,%r12
  7fc41a:	movzwl (%rcx),%eax
  7fc41d:	mov    %r12,0x28(%rsp)
  7fc422:	mov    %eax,%r13d
  7fc425:	jmp    *0x0(%rbp,%r13,8)
  7fc42a:	mov    0x1c0(%rdx),%rdx
  7fc431:	mov    0x98(%rcx),%rax
  7fc438:	test   %rax,%rax
  7fc43b:	lea    -0x426c54(%rip),%rcx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7fc442:	cmovne %rax,%rcx
  7fc446:	lea    -0x42e7fa(%rip),%rsi        # 3cdc53 <MVM_running_threads_context@@Base+0x38dc2b>
  7fc44d:	xor    %eax,%eax
  7fc44f:	mov    %r15,%rdi
  7fc452:	vzeroupper
  7fc455:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7fc45a:	nopw   0x0(%rax,%rax,1)
  7fc460:	mov    0x30(%rsp),%rax
  7fc465:	movzwl 0x2(%r12),%ecx
  7fc46b:	mov    (%rax,%rcx,8),%rdx
  7fc46f:	movzwl 0x6(%r12),%ecx
  7fc475:	mov    (%rax,%rcx,8),%rcx
  7fc479:	mov    %ecx,%esi
  7fc47b:	shr    $0x2,%esi
  7fc47e:	xor    %edi,%edi
  7fc480:	cmp    $0x20,%rcx
  7fc484:	mov    $0x1,%r8d
  7fc48a:	shlx   %esi,%r8d,%esi
  7fc48f:	cmovae %edi,%esi
  7fc492:	testb  $0x1,0xc(%rdx)
  7fc496:	jne    7fc6f7 <MVM_interp_run@@Base+0x12897>
  7fc49c:	and    $0x3,%ecx
  7fc49f:	mov    %ecx,%r14d
  7fc4a2:	cmp    $0x3,%r14
  7fc4a6:	je     7fc59f <MVM_interp_run@@Base+0x1273f>
  7fc4ac:	mov    %sil,%cl
  7fc4af:	add    $0xfffffff7,%ecx
  7fc4b2:	cmp    $0xf7,%cl
  7fc4b5:	jbe    7fc59f <MVM_interp_run@@Base+0x1273f>
  7fc4bb:	mov    %esi,%ebx
  7fc4bd:	movzwl 0x4(%r12),%ecx
  7fc4c3:	mov    (%rax,%rcx,8),%r8
  7fc4c7:	mov    0x10(%rdx),%rsi
  7fc4cb:	mov    0x10(%rsi),%rax
  7fc4cf:	lea    0x18(%rdx),%rcx
  7fc4d3:	movzbl %bl,%ebp
  7fc4d6:	mov    %ebp,%r9d
  7fc4d9:	mov    %r15,%rdi
  7fc4dc:	vzeroupper
  7fc4df:	call   *0x118(%rax)
  7fc4e5:	mov    %rax,%rcx
  7fc4e8:	cmp    $0x2,%r14d
  7fc4ec:	jne    7fc520 <MVM_interp_run@@Base+0x126c0>
  7fc4ee:	xor    %edx,%edx
  7fc4f0:	tzcnt  %ebp,%edx
  7fc4f4:	lea    -0x41ad23(%rip),%rsi        # 3e17d8 <ltm_prime_tab@@Base+0x8d38>
  7fc4fb:	movslq (%rsi,%rdx,4),%rdx
  7fc4ff:	add    %rsi,%rdx
  7fc502:	jmp    *%rdx
  7fc504:	rol    $0x8,%ax
  7fc508:	movzwl %ax,%eax
  7fc50b:	mov    %eax,%ecx
  7fc50d:	jmp    7fc520 <MVM_interp_run@@Base+0x126c0>
  7fc50f:	bswap  %eax
  7fc511:	mov    %eax,%ecx
  7fc513:	jmp    7fc520 <MVM_interp_run@@Base+0x126c0>
  7fc515:	bswap  %rax
  7fc518:	mov    %rax,%rcx
  7fc51b:	nopl   0x0(%rax,%rax,1)
  7fc520:	mov    0x30(%rsp),%rax
  7fc525:	mov    0x28(%rsp),%rdx
  7fc52a:	movzwl (%rdx),%edx
  7fc52d:	mov    %rcx,(%rax,%rdx,8)
  7fc531:	cmp    $0x330,%r13d
  7fc538:	jne    7fc578 <MVM_interp_run@@Base+0x12718>
  7fc53a:	cmp    $0x1,%bl
  7fc53d:	je     7fc557 <MVM_interp_run@@Base+0x126f7>
  7fc53f:	cmp    $0x4,%ebp
  7fc542:	je     7fc550 <MVM_interp_run@@Base+0x126f0>
  7fc544:	cmp    $0x2,%ebp
  7fc547:	jne    7fc578 <MVM_interp_run@@Base+0x12718>
  7fc549:	mov    $0x30,%eax
  7fc54e:	jmp    7fc55c <MVM_interp_run@@Base+0x126fc>
  7fc550:	mov    $0x20,%eax
  7fc555:	jmp    7fc55c <MVM_interp_run@@Base+0x126fc>
  7fc557:	mov    $0x38,%eax
  7fc55c:	mov    0x30(%rsp),%rcx
  7fc561:	mov    0x28(%rsp),%rdx
  7fc566:	movzwl (%rdx),%edx
  7fc569:	shlx   %rax,(%rcx,%rdx,8),%rsi
  7fc56f:	sarx   %rax,%rsi,%rax
  7fc574:	mov    %rax,(%rcx,%rdx,8)
  7fc578:	mov    0x28(%rsp),%rax
  7fc57d:	lea    0x8(%rax),%rcx
  7fc581:	add    $0xa,%rax
  7fc585:	mov    %rax,%r12
  7fc588:	lea    0x1d8681(%rip),%rbp        # 9d4c10 <MVM_zig_repr_ops@@Base+0xc48>
  7fc58f:	movzwl (%rcx),%eax
  7fc592:	mov    %r12,0x28(%rsp)
  7fc597:	mov    %eax,%r13d
  7fc59a:	jmp    *0x0(%rbp,%r13,8)
  7fc59f:	cmp    $0x330,%r13d
  7fc5a6:	lea    -0x5b8e89(%rip),%rax        # 243724 <MVM_running_threads_context@@Base+0x2036fc>
  7fc5ad:	lea    -0x5b919d(%rip),%rdx        # 243417 <MVM_running_threads_context@@Base+0x2033ef>
  7fc5b4:	cmove  %rax,%rdx
  7fc5b8:	lea    -0x5b0b11(%rip),%rsi        # 24baae <MVM_running_threads_context@@Base+0x20ba86>
  7fc5bf:	xor    %eax,%eax
  7fc5c1:	mov    %r15,%rdi
  7fc5c4:	vzeroupper
  7fc5c7:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7fc5cc:	nopl   0x0(%rax)
  7fc5d0:	mov    0x30(%rsp),%rax
  7fc5d5:	movzwl 0x2(%r12),%ecx
  7fc5db:	mov    (%rax,%rcx,8),%rdx
  7fc5df:	testb  $0x1,0xc(%rdx)
  7fc5e3:	jne    7fc6f7 <MVM_interp_run@@Base+0x12897>
  7fc5e9:	movzwl 0x4(%r12),%ecx
  7fc5ef:	mov    (%rax,%rcx,8),%r8
  7fc5f3:	movzwl 0x6(%r12),%ecx
  7fc5f9:	mov    (%rax,%rcx,8),%rbx
  7fc5fd:	mov    %ebx,%eax
  7fc5ff:	shr    $0x2,%eax
  7fc602:	xor    %ecx,%ecx
  7fc604:	cmp    $0x20,%rbx
  7fc608:	mov    $0x1,%esi
  7fc60d:	shlx   %eax,%esi,%eax
  7fc612:	cmovae %ecx,%eax
  7fc615:	cmp    $0x4,%al
  7fc617:	je     7fc690 <MVM_interp_run@@Base+0x12830>
  7fc619:	movzbl %al,%ecx
  7fc61c:	cmp    $0x8,%ecx
  7fc61f:	jne    7fc724 <MVM_interp_run@@Base+0x128c4>
  7fc625:	mov    0x10(%rdx),%rsi
  7fc629:	mov    0x10(%rsi),%rax
  7fc62d:	lea    0x18(%rdx),%rcx
  7fc631:	mov    $0x8,%r9d
  7fc637:	mov    %r15,%rdi
  7fc63a:	vzeroupper
  7fc63d:	call   *0x118(%rax)
  7fc643:	mov    %ebx,%ecx
  7fc645:	and    $0x3,%ecx
  7fc648:	mov    %rax,%rdx
  7fc64b:	bswap  %rdx
  7fc64e:	cmp    $0x2,%ecx
  7fc651:	cmovne %rax,%rdx
  7fc655:	mov    0x30(%rsp),%rax
  7fc65a:	mov    0x28(%rsp),%rcx
  7fc65f:	movzwl (%rcx),%ecx
  7fc662:	mov    %rdx,(%rax,%rcx,8)
  7fc666:	mov    0x28(%rsp),%rax
  7fc66b:	lea    0x8(%rax),%rcx
  7fc66f:	add    $0xa,%rax
  7fc673:	mov    %rax,%r12
  7fc676:	movzwl (%rcx),%eax
  7fc679:	mov    %r12,0x28(%rsp)
  7fc67e:	mov    %eax,%r13d
  7fc681:	jmp    *0x0(%rbp,%r13,8)
  7fc686:	cs nopw 0x0(%rax,%rax,1)
  7fc690:	mov    0x10(%rdx),%rsi
  7fc694:	mov    0x10(%rsi),%rax
  7fc698:	lea    0x18(%rdx),%rcx
  7fc69c:	mov    $0x4,%r9d
  7fc6a2:	mov    %r15,%rdi
  7fc6a5:	vzeroupper
  7fc6a8:	call   *0x118(%rax)
  7fc6ae:	mov    %ebx,%ecx
  7fc6b0:	and    $0x3,%ecx
  7fc6b3:	cmp    $0x2,%ecx
  7fc6b6:	mov    %eax,%ecx
  7fc6b8:	bswap  %ecx
  7fc6ba:	cmovne %eax,%ecx
  7fc6bd:	vmovd  %ecx,%xmm0
  7fc6c1:	vcvtss2sd %xmm0,%xmm0,%xmm0
  7fc6c5:	mov    0x30(%rsp),%rax
  7fc6ca:	mov    0x28(%rsp),%rcx
  7fc6cf:	movzwl (%rcx),%ecx
  7fc6d2:	vmovsd %xmm0,(%rax,%rcx,8)
  7fc6d7:	mov    0x28(%rsp),%rax
  7fc6dc:	lea    0x8(%rax),%rcx
  7fc6e0:	add    $0xa,%rax
  7fc6e4:	mov    %rax,%r12
  7fc6e7:	movzwl (%rcx),%eax
  7fc6ea:	mov    %r12,0x28(%rsp)
  7fc6ef:	mov    %eax,%r13d
  7fc6f2:	jmp    *0x0(%rbp,%r13,8)
  7fc6f7:	mov    0x10(%rdx),%rax
  7fc6fb:	mov    0x98(%rax),%rax
  7fc702:	test   %rax,%rax
  7fc705:	lea    -0x426f1e(%rip),%rdx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7fc70c:	cmovne %rax,%rdx
  7fc710:	lea    -0x5b632d(%rip),%rsi        # 2463ea <MVM_running_threads_context@@Base+0x2063c2>
  7fc717:	xor    %eax,%eax
  7fc719:	mov    %r15,%rdi
  7fc71c:	vzeroupper
  7fc71f:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7fc724:	lea    -0x5b1fd1(%rip),%rsi        # 24a75a <MVM_running_threads_context@@Base+0x20a732>
  7fc72b:	xor    %eax,%eax
  7fc72d:	mov    %r15,%rdi
  7fc730:	mov    %ecx,%edx
  7fc732:	vzeroupper
  7fc735:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7fc73a:	mov    %r15,%rdi
  7fc73d:	vzeroupper
  7fc740:	call   9d0dd0 <MVM_platform_uname@plt>
  7fc745:	jmp    7ec773 <MVM_interp_run@@Base+0x2913>
  7fc74a:	vzeroupper
  7fc74d:	call   9cef10 <uv_get_free_memory@plt>
  7fc752:	jmp    7ec773 <MVM_interp_run@@Base+0x2913>
  7fc757:	vzeroupper
  7fc75a:	call   9cef30 <uv_get_total_memory@plt>
  7fc75f:	jmp    7ec773 <MVM_interp_run@@Base+0x2913>
  7fc764:	lea    -0x5a74cf(%rip),%rsi        # 25529c <MVM_running_threads_context@@Base+0x215274>
  7fc76b:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7fc770:	vzeroupper
  7fc773:	call   9cce10 <MVM_platform_now@plt>
  7fc778:	jmp    7ec773 <MVM_interp_run@@Base+0x2913>
  7fc77d:	mov    0x48(%rsp),%rdx
  7fc782:	mov    0x1a8(%r15),%rax
  7fc789:	mov    0x30(%rax),%rcx
  7fc78d:	mov    %r12,%rsi
  7fc790:	sub    %rdx,%rsi
  7fc793:	add    $0xfffffffffffffffe,%rsi
  7fc797:	movzbl 0x34(%rcx),%r8d
  7fc79c:	sarx   %r8,%rsi,%rsi
  7fc7a1:	mov    0x28(%rcx),%r8
  7fc7a5:	mov    %esi,%esi
  7fc7a7:	lea    (%r8,%rsi,8),%rbp
  7fc7ab:	mov    (%r8,%rsi,8),%r13
  7fc7af:	mov    0x38(%rsp),%rsi
  7fc7b4:	mov    (%r12),%r8d
  7fc7b8:	mov    0x70(%rsi),%r9
  7fc7bc:	mov    (%r9,%r8,8),%r9
  7fc7c0:	test   %r9,%r9
  7fc7c3:	je     7fc7d0 <MVM_interp_run@@Base+0x12970>
  7fc7c5:	mov    %r12,%rdi
  7fc7c8:	mov    %rcx,%r8
  7fc7cb:	mov    %r9,%rcx
  7fc7ce:	jmp    7fc804 <MVM_interp_run@@Base+0x129a4>
  7fc7d0:	mov    %r8d,%edx
  7fc7d3:	mov    %r15,%rdi
  7fc7d6:	vzeroupper
  7fc7d9:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7fc7de:	mov    %rax,%rcx
  7fc7e1:	mov    0x38(%rsp),%rsi
  7fc7e6:	mov    0x28(%rsp),%rax
  7fc7eb:	mov    0x48(%rsp),%rdx
  7fc7f0:	mov    0x1a8(%r15),%r9
  7fc7f7:	mov    0x30(%r9),%r8
  7fc7fb:	mov    %rax,%r12
  7fc7fe:	mov    %rax,%rdi
  7fc801:	mov    %r9,%rax
  7fc804:	mov    %r12,%r9
  7fc807:	mov    %r8,%r10
  7fc80a:	mov    0x58(%rsi),%rsi
  7fc80e:	movzwl 0x4(%r12),%r8d
  7fc814:	mov    (%rsi,%r8,8),%r8
  7fc818:	mov    %edi,%esi
  7fc81a:	sub    %edx,%esi
  7fc81c:	add    $0xfffffffe,%esi
  7fc81f:	movq   $0x0,0x80(%rax)
  7fc82a:	movb   $0x0,0x88(%rax)
  7fc831:	movzwl 0x8(%r8),%edx
  7fc836:	lea    (%r12,%rdx,2),%rdx
  7fc83a:	add    $0x6,%rdx
  7fc83e:	add    $0x6,%r9
  7fc842:	mov    %rdx,0x28(%rsp)
  7fc847:	mov    %rdx,0x78(%rax)
  7fc84b:	mov    0x18(%rax),%rax
  7fc84f:	mov    %rsp,%rdx
  7fc852:	mov    %esi,0x10(%rdx)
  7fc855:	mov    %r10,0x8(%rdx)
  7fc859:	mov    %rax,(%rdx)
  7fc85c:	jmp    7fc94c <MVM_interp_run@@Base+0x12aec>
  7fc861:	mov    0x48(%rsp),%rdx
  7fc866:	mov    0x1a8(%r15),%rax
  7fc86d:	mov    0x30(%rax),%rcx
  7fc871:	mov    %r12,%rsi
  7fc874:	sub    %rdx,%rsi
  7fc877:	add    $0xfffffffffffffffe,%rsi
  7fc87b:	movzbl 0x34(%rcx),%r8d
  7fc880:	sarx   %r8,%rsi,%rsi
  7fc885:	mov    0x28(%rcx),%r8
  7fc889:	mov    %esi,%esi
  7fc88b:	lea    (%r8,%rsi,8),%rbp
  7fc88f:	mov    (%r8,%rsi,8),%r13
  7fc893:	mov    0x38(%rsp),%rsi
  7fc898:	mov    0x2(%r12),%r8d
  7fc89d:	mov    0x70(%rsi),%r9
  7fc8a1:	mov    (%r9,%r8,8),%r9
  7fc8a5:	test   %r9,%r9
  7fc8a8:	je     7fc8b5 <MVM_interp_run@@Base+0x12a55>
  7fc8aa:	mov    %r12,%rdi
  7fc8ad:	mov    %rcx,%r8
  7fc8b0:	mov    %r9,%rcx
  7fc8b3:	jmp    7fc8e9 <MVM_interp_run@@Base+0x12a89>
  7fc8b5:	mov    %r8d,%edx
  7fc8b8:	mov    %r15,%rdi
  7fc8bb:	vzeroupper
  7fc8be:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7fc8c3:	mov    %rax,%rcx
  7fc8c6:	mov    0x38(%rsp),%rsi
  7fc8cb:	mov    0x28(%rsp),%rax
  7fc8d0:	mov    0x48(%rsp),%rdx
  7fc8d5:	mov    0x1a8(%r15),%r9
  7fc8dc:	mov    0x30(%r9),%r8
  7fc8e0:	mov    %rax,%r12
  7fc8e3:	mov    %rax,%rdi
  7fc8e6:	mov    %r9,%rax
  7fc8e9:	mov    %rax,%r10
  7fc8ec:	mov    %r8,%rax
  7fc8ef:	mov    0x58(%rsi),%rsi
  7fc8f3:	movzwl 0x6(%r12),%r8d
  7fc8f9:	mov    (%rsi,%r8,8),%r8
  7fc8fd:	lea    0x8(%r12),%r9
  7fc902:	mov    %edi,%esi
  7fc904:	sub    %edx,%esi
  7fc906:	movzwl (%r12),%edx
  7fc90b:	shl    $0x3,%edx
  7fc90e:	add    0x30(%rsp),%rdx
  7fc913:	add    $0xfffffffe,%esi
  7fc916:	mov    %rdx,0x80(%r10)
  7fc91d:	movb   $0x2,0x88(%r10)
  7fc925:	movzwl 0x8(%r8),%edx
  7fc92a:	lea    (%r12,%rdx,2),%rdx
  7fc92e:	add    $0x8,%rdx
  7fc932:	mov    %rdx,0x28(%rsp)
  7fc937:	mov    %rdx,0x78(%r10)
  7fc93b:	mov    0x18(%r10),%rdx
  7fc93f:	mov    %rsp,%rdi
  7fc942:	mov    %esi,0x10(%rdi)
  7fc945:	mov    %rax,0x8(%rdi)
  7fc949:	mov    %rdx,(%rdi)
  7fc94c:	mov    %r15,%rdi
  7fc94f:	mov    %rbp,%rsi
  7fc952:	mov    %r13,%rdx
  7fc955:	vzeroupper
  7fc958:	call   *0x0(%r13)
  7fc95c:	mov    0x28(%rsp),%rax
  7fc961:	lea    0x2(%rax),%r12
  7fc965:	lea    0x1d82a4(%rip),%rbp        # 9d4c10 <MVM_zig_repr_ops@@Base+0xc48>
  7fc96c:	movzwl (%rax),%eax
  7fc96f:	mov    %r12,0x28(%rsp)
  7fc974:	mov    %eax,%r13d
  7fc977:	jmp    *0x0(%rbp,%r13,8)
  7fc97c:	nopl   0x0(%rax)
  7fc980:	mov    0x48(%rsp),%rdi
  7fc985:	mov    0x1a8(%r15),%rcx
  7fc98c:	mov    0x30(%rcx),%rdx
  7fc990:	mov    %r12,%rax
  7fc993:	sub    %rdi,%rax
  7fc996:	add    $0xfffffffffffffffe,%rax
  7fc99a:	movzbl 0x34(%rdx),%esi
  7fc99e:	sarx   %rsi,%rax,%rax
  7fc9a3:	mov    0x28(%rdx),%r9
  7fc9a7:	mov    %eax,%eax
  7fc9a9:	lea    (%r9,%rax,8),%rsi
  7fc9ad:	mov    (%r9,%rax,8),%r13
  7fc9b1:	mov    0x38(%rsp),%rax
  7fc9b6:	mov    0x2(%r12),%r9d
  7fc9bb:	mov    0x70(%rax),%r10
  7fc9bf:	mov    (%r10,%r9,8),%r10
  7fc9c3:	test   %r10,%r10
  7fc9c6:	je     7fc9e0 <MVM_interp_run@@Base+0x12b80>
  7fc9c8:	mov    %r12,%r8
  7fc9cb:	mov    %rcx,%r9
  7fc9ce:	mov    %r10,%rcx
  7fc9d1:	jmp    7fca1d <MVM_interp_run@@Base+0x12bbd>
  7fc9d3:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fc9e0:	mov    %r9d,%edx
  7fc9e3:	mov    %r15,%rdi
  7fc9e6:	mov    %rsi,%rbx
  7fc9e9:	mov    %rax,%rsi
  7fc9ec:	vzeroupper
  7fc9ef:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7fc9f4:	mov    %rbx,%rsi
  7fc9f7:	mov    %rax,%rcx
  7fc9fa:	mov    0x38(%rsp),%rax
  7fc9ff:	mov    0x28(%rsp),%rdx
  7fca04:	mov    0x48(%rsp),%rdi
  7fca09:	mov    0x1a8(%r15),%r9
  7fca10:	mov    0x30(%r9),%r10
  7fca14:	mov    %rdx,%r12
  7fca17:	mov    %rdx,%r8
  7fca1a:	mov    %r10,%rdx
  7fca1d:	mov    %rax,%r10
  7fca20:	mov    %r9,%r11
  7fca23:	mov    %rdx,%rax
  7fca26:	mov    %r8,%rdx
  7fca29:	mov    0x58(%r10),%r8
  7fca2d:	movzwl 0x6(%r12),%r9d
  7fca33:	mov    (%r8,%r9,8),%r8
  7fca37:	lea    0x8(%r12),%r9
  7fca3c:	sub    %edi,%edx
  7fca3e:	movzwl (%r12),%edi
  7fca43:	shl    $0x3,%edi
  7fca46:	add    0x30(%rsp),%rdi
  7fca4b:	add    $0xfffffffe,%edx
  7fca4e:	mov    %rdi,0x80(%r11)
  7fca55:	movb   $0x20,0x88(%r11)
  7fca5d:	movzwl 0x8(%r8),%edi
  7fca62:	lea    0x8(%r12,%rdi,2),%rdi
  7fca67:	mov    %rdi,0x28(%rsp)
  7fca6c:	mov    %rdi,0x78(%r11)
  7fca70:	mov    0x18(%r11),%rdi
  7fca74:	mov    %rsp,%r10
  7fca77:	mov    %edx,0x10(%r10)
  7fca7b:	mov    %rax,0x8(%r10)
  7fca7f:	mov    %rdi,(%r10)
  7fca82:	mov    %r15,%rdi
  7fca85:	mov    %r13,%rdx
  7fca88:	vzeroupper
  7fca8b:	call   *0x0(%r13)
  7fca8f:	mov    0x28(%rsp),%rax
  7fca94:	lea    0x2(%rax),%r12
  7fca98:	movzwl (%rax),%eax
  7fca9b:	mov    %r12,0x28(%rsp)
  7fcaa0:	mov    %eax,%r13d
  7fcaa3:	jmp    *0x0(%rbp,%r13,8)
  7fcaa8:	mov    0x48(%rsp),%rdx
  7fcaad:	mov    0x1a8(%r15),%rax
  7fcab4:	mov    0x30(%rax),%rcx
  7fcab8:	mov    %r12,%rsi
  7fcabb:	sub    %rdx,%rsi
  7fcabe:	add    $0xfffffffffffffffe,%rsi
  7fcac2:	movzbl 0x34(%rcx),%r8d
  7fcac7:	sarx   %r8,%rsi,%rsi
  7fcacc:	mov    0x28(%rcx),%r8
  7fcad0:	mov    %esi,%esi
  7fcad2:	lea    (%r8,%rsi,8),%rbp
  7fcad6:	mov    (%r8,%rsi,8),%r13
  7fcada:	mov    0x38(%rsp),%rsi
  7fcadf:	mov    0x2(%r12),%r8d
  7fcae4:	mov    0x70(%rsi),%r9
  7fcae8:	mov    (%r9,%r8,8),%r9
  7fcaec:	test   %r9,%r9
  7fcaef:	je     7fcafc <MVM_interp_run@@Base+0x12c9c>
  7fcaf1:	mov    %r12,%rdi
  7fcaf4:	mov    %rcx,%r8
  7fcaf7:	mov    %r9,%rcx
  7fcafa:	jmp    7fcb30 <MVM_interp_run@@Base+0x12cd0>
  7fcafc:	mov    %r8d,%edx
  7fcaff:	mov    %r15,%rdi
  7fcb02:	vzeroupper
  7fcb05:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7fcb0a:	mov    %rax,%rcx
  7fcb0d:	mov    0x38(%rsp),%rsi
  7fcb12:	mov    0x28(%rsp),%rax
  7fcb17:	mov    0x48(%rsp),%rdx
  7fcb1c:	mov    0x1a8(%r15),%r9
  7fcb23:	mov    0x30(%r9),%r8
  7fcb27:	mov    %rax,%r12
  7fcb2a:	mov    %rax,%rdi
  7fcb2d:	mov    %r9,%rax
  7fcb30:	mov    %rax,%r10
  7fcb33:	mov    %r8,%rax
  7fcb36:	mov    0x58(%rsi),%rsi
  7fcb3a:	movzwl 0x6(%r12),%r8d
  7fcb40:	mov    (%rsi,%r8,8),%r8
  7fcb44:	lea    0x8(%r12),%r9
  7fcb49:	mov    %edi,%esi
  7fcb4b:	sub    %edx,%esi
  7fcb4d:	movzwl (%r12),%edx
  7fcb52:	shl    $0x3,%edx
  7fcb55:	add    0x30(%rsp),%rdx
  7fcb5a:	add    $0xfffffffe,%esi
  7fcb5d:	mov    %rdx,0x80(%r10)
  7fcb64:	movb   $0x4,0x88(%r10)
  7fcb6c:	jmp    7fc925 <MVM_interp_run@@Base+0x12ac5>
  7fcb71:	mov    0x48(%rsp),%rdx
  7fcb76:	mov    0x1a8(%r15),%rax
  7fcb7d:	mov    0x30(%rax),%rcx
  7fcb81:	mov    %r12,%rsi
  7fcb84:	sub    %rdx,%rsi
  7fcb87:	add    $0xfffffffffffffffe,%rsi
  7fcb8b:	movzbl 0x34(%rcx),%r8d
  7fcb90:	sarx   %r8,%rsi,%rsi
  7fcb95:	mov    0x28(%rcx),%r8
  7fcb99:	mov    %esi,%esi
  7fcb9b:	lea    (%r8,%rsi,8),%rbp
  7fcb9f:	mov    (%r8,%rsi,8),%r13
  7fcba3:	mov    0x38(%rsp),%rsi
  7fcba8:	mov    0x2(%r12),%r8d
  7fcbad:	mov    0x70(%rsi),%r9
  7fcbb1:	mov    (%r9,%r8,8),%r9
  7fcbb5:	test   %r9,%r9
  7fcbb8:	je     7fcbc5 <MVM_interp_run@@Base+0x12d65>
  7fcbba:	mov    %r12,%rdi
  7fcbbd:	mov    %rcx,%r8
  7fcbc0:	mov    %r9,%rcx
  7fcbc3:	jmp    7fcbf9 <MVM_interp_run@@Base+0x12d99>
  7fcbc5:	mov    %r8d,%edx
  7fcbc8:	mov    %r15,%rdi
  7fcbcb:	vzeroupper
  7fcbce:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7fcbd3:	mov    %rax,%rcx
  7fcbd6:	mov    0x38(%rsp),%rsi
  7fcbdb:	mov    0x28(%rsp),%rax
  7fcbe0:	mov    0x48(%rsp),%rdx
  7fcbe5:	mov    0x1a8(%r15),%r9
  7fcbec:	mov    0x30(%r9),%r8
  7fcbf0:	mov    %rax,%r12
  7fcbf3:	mov    %rax,%rdi
  7fcbf6:	mov    %r9,%rax
  7fcbf9:	mov    %rax,%r10
  7fcbfc:	mov    %r8,%rax
  7fcbff:	mov    0x58(%rsi),%rsi
  7fcc03:	movzwl 0x6(%r12),%r8d
  7fcc09:	mov    (%rsi,%r8,8),%r8
  7fcc0d:	lea    0x8(%r12),%r9
  7fcc12:	mov    %edi,%esi
  7fcc14:	sub    %edx,%esi
  7fcc16:	movzwl (%r12),%edx
  7fcc1b:	shl    $0x3,%edx
  7fcc1e:	add    0x30(%rsp),%rdx
  7fcc23:	add    $0xfffffffe,%esi
  7fcc26:	mov    %rdx,0x80(%r10)
  7fcc2d:	movb   $0x8,0x88(%r10)
  7fcc35:	jmp    7fc925 <MVM_interp_run@@Base+0x12ac5>
  7fcc3a:	nopw   0x0(%rax,%rax,1)
  7fcc40:	mov    0x48(%rsp),%rdi
  7fcc45:	mov    0x1a8(%r15),%rcx
  7fcc4c:	mov    0x30(%rcx),%rdx
  7fcc50:	mov    %r12,%rax
  7fcc53:	sub    %rdi,%rax
  7fcc56:	add    $0xfffffffffffffffe,%rax
  7fcc5a:	movzbl 0x34(%rdx),%esi
  7fcc5e:	sarx   %rsi,%rax,%rax
  7fcc63:	mov    0x28(%rdx),%r9
  7fcc67:	mov    %eax,%eax
  7fcc69:	lea    (%r9,%rax,8),%rsi
  7fcc6d:	mov    (%r9,%rax,8),%r13
  7fcc71:	mov    0x38(%rsp),%rax
  7fcc76:	mov    0x2(%r12),%r9d
  7fcc7b:	mov    0x70(%rax),%r10
  7fcc7f:	mov    (%r10,%r9,8),%r10
  7fcc83:	test   %r10,%r10
  7fcc86:	je     7fcca0 <MVM_interp_run@@Base+0x12e40>
  7fcc88:	mov    %r12,%r8
  7fcc8b:	mov    %rcx,%r9
  7fcc8e:	mov    %r10,%rcx
  7fcc91:	jmp    7fccdd <MVM_interp_run@@Base+0x12e7d>
  7fcc93:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fcca0:	mov    %r9d,%edx
  7fcca3:	mov    %r15,%rdi
  7fcca6:	mov    %rsi,%rbx
  7fcca9:	mov    %rax,%rsi
  7fccac:	vzeroupper
  7fccaf:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7fccb4:	mov    %rbx,%rsi
  7fccb7:	mov    %rax,%rcx
  7fccba:	mov    0x38(%rsp),%rax
  7fccbf:	mov    0x28(%rsp),%rdx
  7fccc4:	mov    0x48(%rsp),%rdi
  7fccc9:	mov    0x1a8(%r15),%r9
  7fccd0:	mov    0x30(%r9),%r10
  7fccd4:	mov    %rdx,%r12
  7fccd7:	mov    %rdx,%r8
  7fccda:	mov    %r10,%rdx
  7fccdd:	mov    %rax,%r10
  7fcce0:	mov    %r9,%r11
  7fcce3:	mov    %rdx,%rax
  7fcce6:	mov    %r8,%rdx
  7fcce9:	mov    0x58(%r10),%r8
  7fcced:	movzwl 0x6(%r12),%r9d
  7fccf3:	mov    (%r8,%r9,8),%r8
  7fccf7:	lea    0x8(%r12),%r9
  7fccfc:	sub    %edi,%edx
  7fccfe:	movzwl (%r12),%edi
  7fcd03:	shl    $0x3,%edi
  7fcd06:	add    0x30(%rsp),%rdi
  7fcd0b:	add    $0xfffffffe,%edx
  7fcd0e:	mov    %rdi,0x80(%r11)
  7fcd15:	movb   $0x1,0x88(%r11)
  7fcd1d:	movzwl 0x8(%r8),%edi
  7fcd22:	lea    0x8(%r12,%rdi,2),%rdi
  7fcd27:	mov    %rdi,0x28(%rsp)
  7fcd2c:	mov    %rdi,0x78(%r11)
  7fcd30:	mov    0x18(%r11),%rdi
  7fcd34:	mov    %rsp,%r10
  7fcd37:	mov    %edx,0x10(%r10)
  7fcd3b:	mov    %rax,0x8(%r10)
  7fcd3f:	mov    %rdi,(%r10)
  7fcd42:	mov    %r15,%rdi
  7fcd45:	mov    %r13,%rdx
  7fcd48:	vzeroupper
  7fcd4b:	call   *0x0(%r13)
  7fcd4f:	mov    0x28(%rsp),%rax
  7fcd54:	lea    0x2(%rax),%r12
  7fcd58:	movzwl (%rax),%eax
  7fcd5b:	mov    %r12,0x28(%rsp)
  7fcd60:	mov    %eax,%r13d
  7fcd63:	jmp    *0x0(%rbp,%r13,8)
  7fcd68:	mov    0x30(%rsp),%rax
  7fcd6d:	movzwl 0x2(%r12),%ecx
  7fcd73:	mov    (%rax,%rcx,8),%rcx
  7fcd77:	mov    0x10(%rcx),%rcx
  7fcd7b:	mov    0x58(%rcx),%rcx
  7fcd7f:	movzwl (%r12),%edx
  7fcd84:	mov    %rcx,(%rax,%rdx,8)
  7fcd88:	mov    0x28(%rsp),%rax
  7fcd8d:	lea    0x4(%rax),%rcx
  7fcd91:	add    $0x6,%rax
  7fcd95:	mov    %rax,%r12
  7fcd98:	movzwl (%rcx),%eax
  7fcd9b:	mov    %r12,0x28(%rsp)
  7fcda0:	mov    %eax,%r13d
  7fcda3:	jmp    *0x0(%rbp,%r13,8)
  7fcda8:	nopl   0x0(%rax,%rax,1)
  7fcdb0:	mov    0x30(%rsp),%rax
  7fcdb5:	movzwl (%r12),%ecx
  7fcdba:	mov    (%rax,%rcx,8),%r14
  7fcdbe:	testb  $0x1,0xc(%r14)
  7fcdc3:	jne    7fce39 <MVM_interp_run@@Base+0x12fd9>
  7fcdc5:	mov    0x10(%r14),%rsi
  7fcdc9:	mov    0x10(%rsi),%r10
  7fcdcd:	lea    0x18(%r14),%rcx
  7fcdd1:	movzwl 0x2(%r12),%edx
  7fcdd7:	mov    (%rax,%rdx,8),%r8
  7fcddb:	movzwl 0x4(%r12),%edx
  7fcde1:	mov    (%rax,%rdx,8),%r9
  7fcde5:	mov    %rsp,%rax
  7fcde8:	movl   $0x14,(%rax)
  7fcdee:	mov    %r15,%rdi
  7fcdf1:	mov    %r14,%rdx
  7fcdf4:	vzeroupper
  7fcdf7:	call   *0x98(%r10)
  7fcdfe:	cmpl   $0x0,(%r14)
  7fce02:	je     7fce19 <MVM_interp_run@@Base+0x12fb9>
  7fce04:	mov    0x10(%r14),%rax
  7fce08:	testb  $0x40,0x26(%rax)
  7fce0c:	jne    7fce19 <MVM_interp_run@@Base+0x12fb9>
  7fce0e:	mov    %r15,%rdi
  7fce11:	mov    %r14,%rsi
  7fce14:	call   9d19d0 <MVM_sc_wb_hit_obj@plt>
  7fce19:	mov    0x28(%rsp),%rax
  7fce1e:	lea    0x6(%rax),%rcx
  7fce22:	add    $0x8,%rax
  7fce26:	mov    %rax,%r12
  7fce29:	movzwl (%rcx),%eax
  7fce2c:	mov    %r12,0x28(%rsp)
  7fce31:	mov    %eax,%r13d
  7fce34:	jmp    *0x0(%rbp,%r13,8)
  7fce39:	mov    %r13d,%eax
  7fce3c:	shl    $0x5,%eax
  7fce3f:	lea    0x1dbe6a(%rip),%rcx        # 9d8cb0 <MVM_zig_repr_ops@@Base+0x4ce8>
  7fce46:	mov    0x8(%rax,%rcx,1),%rsi
  7fce4b:	mov    %r15,%rdi
  7fce4e:	mov    %r14,%rdx
  7fce51:	vzeroupper
  7fce54:	call   9cfee0 <MVM_exception_throw_not_concrete@plt>
  7fce59:	nopl   0x0(%rax)
  7fce60:	mov    0x30(%rsp),%rax
  7fce65:	movzwl 0x2(%r12),%ecx
  7fce6b:	mov    (%rax,%rcx,8),%rdx
  7fce6f:	testb  $0x1,0xc(%rdx)
  7fce73:	jne    7fceca <MVM_interp_run@@Base+0x1306a>
  7fce75:	mov    0x10(%rdx),%rsi
  7fce79:	mov    0x10(%rsi),%r10
  7fce7d:	lea    0x18(%rdx),%rcx
  7fce81:	movzwl 0x4(%r12),%edi
  7fce87:	mov    (%rax,%rdi,8),%r8
  7fce8b:	movzwl (%r12),%edi
  7fce90:	lea    (%rax,%rdi,8),%r9
  7fce94:	mov    %rsp,%rax
  7fce97:	movl   $0x14,(%rax)
  7fce9d:	mov    %r15,%rdi
  7fcea0:	vzeroupper
  7fcea3:	call   *0x90(%r10)
  7fceaa:	mov    0x28(%rsp),%rax
  7fceaf:	lea    0x6(%rax),%rcx
  7fceb3:	add    $0x8,%rax
  7fceb7:	mov    %rax,%r12
  7fceba:	movzwl (%rcx),%eax
  7fcebd:	mov    %r12,0x28(%rsp)
  7fcec2:	mov    %eax,%r13d
  7fcec5:	jmp    *0x0(%rbp,%r13,8)
  7fceca:	mov    %r13d,%eax
  7fcecd:	shl    $0x5,%eax
  7fced0:	lea    0x1dbdd9(%rip),%rcx        # 9d8cb0 <MVM_zig_repr_ops@@Base+0x4ce8>
  7fced7:	mov    0x8(%rax,%rcx,1),%rsi
  7fcedc:	mov    %r15,%rdi
  7fcedf:	vzeroupper
  7fcee2:	call   9cfee0 <MVM_exception_throw_not_concrete@plt>
  7fcee7:	mov    0x30(%rsp),%rax
  7fceec:	movzwl 0x2(%r12),%ecx
  7fcef2:	mov    (%rax,%rcx,8),%rsi
  7fcef6:	movzwl 0x4(%r12),%ecx
  7fcefc:	mov    (%rax,%rcx,8),%rdx
  7fcf00:	mov    %r15,%rdi
  7fcf03:	vzeroupper
  7fcf06:	call   9d0de0 <MVM_nativeref_pos_u@plt>
  7fcf0b:	jmp    7fd9e3 <MVM_interp_run@@Base+0x13b83>
  7fcf10:	mov    0x30(%rsp),%rax
  7fcf15:	movzwl 0x2(%r12),%ecx
  7fcf1b:	mov    (%rax,%rcx,8),%rcx
  7fcf1f:	test   %rcx,%rcx
  7fcf22:	je     7fcf88 <MVM_interp_run@@Base+0x13128>
  7fcf24:	testb  $0x1,0xc(%rcx)
  7fcf28:	jne    7fcf88 <MVM_interp_run@@Base+0x13128>
  7fcf2a:	mov    0x10(%rcx),%rcx
  7fcf2e:	lea    0x1e3f63(%rip),%rdx        # 9e0e98 <MVM_zig_repr_ops@@Base+0xced0>
  7fcf35:	cmp    %rdx,0x38(%rcx)
  7fcf39:	jne    7fcf88 <MVM_interp_run@@Base+0x13128>
  7fcf3b:	mov    0x10(%rcx),%rdx
  7fcf3f:	cmpl   $0x25,0x1c8(%rdx)
  7fcf46:	jne    7fcf88 <MVM_interp_run@@Base+0x13128>
  7fcf48:	mov    0x18(%rcx),%rcx
  7fcf4c:	cmpw   $0xa,(%rcx)
  7fcf50:	jne    7fcf88 <MVM_interp_run@@Base+0x13128>
  7fcf52:	xor    %edx,%edx
  7fcf54:	cmpb   $0x0,0x4(%rcx)
  7fcf58:	setne  %cl
  7fcf5b:	mov    %cl,%dl
  7fcf5d:	mov    %edx,%ecx
  7fcf5f:	movzwl (%r12),%edx
  7fcf64:	mov    %rcx,(%rax,%rdx,8)
  7fcf68:	mov    0x28(%rsp),%rax
  7fcf6d:	lea    0x4(%rax),%rcx
  7fcf71:	add    $0x6,%rax
  7fcf75:	mov    %rax,%r12
  7fcf78:	movzwl (%rcx),%eax
  7fcf7b:	mov    %r12,0x28(%rsp)
  7fcf80:	mov    %eax,%r13d
  7fcf83:	jmp    *0x0(%rbp,%r13,8)
  7fcf88:	xor    %ecx,%ecx
  7fcf8a:	movzwl (%r12),%edx
  7fcf8f:	mov    %rcx,(%rax,%rdx,8)
  7fcf93:	mov    0x28(%rsp),%rax
  7fcf98:	lea    0x4(%rax),%rcx
  7fcf9c:	add    $0x6,%rax
  7fcfa0:	mov    %rax,%r12
  7fcfa3:	movzwl (%rcx),%eax
  7fcfa6:	mov    %r12,0x28(%rsp)
  7fcfab:	mov    %eax,%r13d
  7fcfae:	jmp    *0x0(%rbp,%r13,8)
  7fcfb3:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fcfc0:	mov    0x30(%rsp),%rax
  7fcfc5:	movzwl (%r12),%ecx
  7fcfca:	mov    (%rax,%rcx,8),%rsi
  7fcfce:	movzwl 0x2(%r12),%ecx
  7fcfd4:	mov    (%rax,%rcx,8),%rdx
  7fcfd8:	add    $0x4,%r12
  7fcfdc:	mov    %r12,0x28(%rsp)
  7fcfe1:	mov    0x10(%rsi),%rax
  7fcfe5:	mov    0x38(%rax),%rax
  7fcfe9:	test   %rax,%rax
  7fcfec:	je     7fd016 <MVM_interp_run@@Base+0x131b6>
  7fcfee:	testb  $0x1,0xc(%rsi)
  7fcff2:	jne    7fd016 <MVM_interp_run@@Base+0x131b6>
  7fcff4:	mov    %r15,%rdi
  7fcff7:	vzeroupper
  7fcffa:	call   *0x40(%rax)
  7fcffd:	mov    0x28(%rsp),%rax
  7fd002:	lea    0x2(%rax),%r12
  7fd006:	movzwl (%rax),%eax
  7fd009:	mov    %r12,0x28(%rsp)
  7fd00e:	mov    %eax,%r13d
  7fd011:	jmp    *0x0(%rbp,%r13,8)
  7fd016:	lea    -0x59f04c(%rip),%rsi        # 25dfd1 <MVM_running_threads_context@@Base+0x21dfa9>
  7fd01d:	xor    %eax,%eax
  7fd01f:	mov    %r15,%rdi
  7fd022:	vzeroupper
  7fd025:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7fd02a:	mov    0x30(%rsp),%rax
  7fd02f:	movzwl 0x2(%r12),%ecx
  7fd035:	mov    (%rax,%rcx,8),%rsi
  7fd039:	mov    0x10(%rsi),%rcx
  7fd03d:	mov    0x10(%rcx),%rcx
  7fd041:	cmpl   $0x2c,0x1c8(%rcx)
  7fd048:	jne    7fd0a6 <MVM_interp_run@@Base+0x13246>
  7fd04a:	testb  $0x1,0xc(%rsi)
  7fd04e:	jne    7fd0ba <MVM_interp_run@@Base+0x1325a>
  7fd050:	movzwl 0x4(%r12),%ecx
  7fd056:	mov    (%rax,%rcx,8),%rcx
  7fd05a:	mov    %ecx,%edx
  7fd05c:	mov    0x18(%rsi),%rdi
  7fd060:	movzwl 0xc(%rdi),%ecx
  7fd064:	cmp    %ecx,%edx
  7fd066:	jae    7fd0ce <MVM_interp_run@@Base+0x1326e>
  7fd068:	mov    %edx,%edx
  7fd06a:	mov    %edx,%ecx
  7fd06c:	mov    (%rdi),%rdx
  7fd06f:	testb  $0x82,(%rdx,%rcx,1)
  7fd073:	je     7fd0e2 <MVM_interp_run@@Base+0x13282>
  7fd075:	mov    0x20(%rsi),%rdx
  7fd079:	mov    (%rdx,%rcx,8),%rcx
  7fd07d:	movzwl (%r12),%edx
  7fd082:	mov    %rcx,(%rax,%rdx,8)
  7fd086:	mov    0x28(%rsp),%rax
  7fd08b:	lea    0x6(%rax),%rcx
  7fd08f:	add    $0x8,%rax
  7fd093:	mov    %rax,%r12
  7fd096:	movzwl (%rcx),%eax
  7fd099:	mov    %r12,0x28(%rsp)
  7fd09e:	mov    %eax,%r13d
  7fd0a1:	jmp    *0x0(%rbp,%r13,8)
  7fd0a6:	lea    -0x59dc48(%rip),%rsi        # 25f465 <MVM_running_threads_context@@Base+0x21f43d>
  7fd0ad:	xor    %eax,%eax
  7fd0af:	mov    %r15,%rdi
  7fd0b2:	vzeroupper
  7fd0b5:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7fd0ba:	lea    -0x5b6de7(%rip),%rsi        # 2462da <MVM_running_threads_context@@Base+0x2062b2>
  7fd0c1:	xor    %eax,%eax
  7fd0c3:	mov    %r15,%rdi
  7fd0c6:	vzeroupper
  7fd0c9:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7fd0ce:	lea    -0x5bb52f(%rip),%rsi        # 241ba6 <MVM_running_threads_context@@Base+0x201b7e>
  7fd0d5:	xor    %eax,%eax
  7fd0d7:	mov    %r15,%rdi
  7fd0da:	vzeroupper
  7fd0dd:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7fd0e2:	lea    -0x5bb583(%rip),%rsi        # 241b66 <MVM_running_threads_context@@Base+0x201b3e>
  7fd0e9:	xor    %eax,%eax
  7fd0eb:	mov    %r15,%rdi
  7fd0ee:	vzeroupper
  7fd0f1:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7fd0f6:	mov    0x30(%rsp),%rax
  7fd0fb:	movzwl 0x2(%r12),%ecx
  7fd101:	mov    (%rax,%rcx,8),%rbx
  7fd105:	test   %rbx,%rbx
  7fd108:	je     7fd1f8 <MVM_interp_run@@Base+0x13398>
  7fd10e:	testb  $0x1,0xc(%rbx)
  7fd112:	jne    7fd1f8 <MVM_interp_run@@Base+0x13398>
  7fd118:	mov    0x10(%rbx),%rcx
  7fd11c:	mov    0x10(%rcx),%rcx
  7fd120:	cmpl   $0x2,0x1c8(%rcx)
  7fd127:	jne    7fd1f8 <MVM_interp_run@@Base+0x13398>
  7fd12d:	movzwl 0x4(%r12),%ecx
  7fd133:	mov    (%rax,%rcx,8),%r15
  7fd137:	movzwl 0x6(%r12),%ecx
  7fd13d:	mov    (%rax,%rcx,8),%r12
  7fd141:	lea    0x18(%rbx),%r14
  7fd145:	mov    0x18(%rbx),%rax
  7fd149:	test   %rax,%rax
  7fd14c:	je     7fd182 <MVM_interp_run@@Base+0x13322>
  7fd14e:	cmpb   $0x0,0x3(%rax)
  7fd152:	jne    7fd20e <MVM_interp_run@@Base+0x133ae>
  7fd158:	cmpb   $0x0,0x2(%rax)
  7fd15c:	je     7fd182 <MVM_interp_run@@Base+0x13322>
  7fd15e:	cmpb   $0x0,0x3(%rax)
  7fd162:	jne    7fd224 <MVM_interp_run@@Base+0x133c4>
  7fd168:	cmpl   $0x0,0x4(%rax)
  7fd16c:	jne    7fd23a <MVM_interp_run@@Base+0x133da>
  7fd172:	mov    0x40(%rsp),%rdi
  7fd177:	mov    %r14,%rsi
  7fd17a:	vzeroupper
  7fd17d:	call   7dcd40 <MVM_str_hash_demolish@@Base>
  7fd182:	cmp    $0xff,%r15
  7fd189:	mov    $0xff,%eax
  7fd18e:	cmovb  %r15,%rax
  7fd192:	mov    %r12,%rcx
  7fd195:	sar    $0x3f,%rcx
  7fd199:	andn   %r12,%rcx,%rcx
  7fd19e:	mov    $0xffffffff,%edx
  7fd1a3:	cmp    %rdx,%rcx
  7fd1a6:	cmovl  %rcx,%rdx
  7fd1aa:	mov    %edx,%ecx
  7fd1ac:	mov    %eax,%r8d
  7fd1af:	mov    0x40(%rsp),%r15
  7fd1b4:	mov    %r15,%rdi
  7fd1b7:	mov    %r14,%rsi
  7fd1ba:	mov    $0x10,%edx
  7fd1bf:	vzeroupper
  7fd1c2:	call   7dce80 <MVM_str_hash_build_strategy@@Base>
  7fd1c7:	mov    0x30(%rsp),%rax
  7fd1cc:	mov    0x28(%rsp),%rcx
  7fd1d1:	movzwl (%rcx),%ecx
  7fd1d4:	mov    %rbx,(%rax,%rcx,8)
  7fd1d8:	mov    0x28(%rsp),%rax
  7fd1dd:	lea    0x8(%rax),%rcx
  7fd1e1:	add    $0xa,%rax
  7fd1e5:	mov    %rax,%r12
  7fd1e8:	movzwl (%rcx),%eax
  7fd1eb:	mov    %r12,0x28(%rsp)
  7fd1f0:	mov    %eax,%r13d
  7fd1f3:	jmp    *0x0(%rbp,%r13,8)
  7fd1f8:	lea    -0x5a2320(%rip),%rsi        # 25aedf <MVM_running_threads_context@@Base+0x21aeb7>
  7fd1ff:	xor    %eax,%eax
  7fd201:	mov    0x40(%rsp),%rdi
  7fd206:	vzeroupper
  7fd209:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7fd20e:	lea    -0x5ae01f(%rip),%rsi        # 24f1f6 <MVM_running_threads_context@@Base+0x20f1ce>
  7fd215:	xor    %eax,%eax
  7fd217:	mov    0x40(%rsp),%rdi
  7fd21c:	vzeroupper
  7fd21f:	call   9cd6b0 <MVM_oops@plt>
  7fd224:	lea    -0x5ae1de(%rip),%rsi        # 24f04d <MVM_running_threads_context@@Base+0x20f025>
  7fd22b:	xor    %eax,%eax
  7fd22d:	mov    0x40(%rsp),%rdi
  7fd232:	vzeroupper
  7fd235:	call   9cd6b0 <MVM_oops@plt>
  7fd23a:	lea    -0x5a23fe(%rip),%rsi        # 25ae43 <MVM_running_threads_context@@Base+0x21ae1b>
  7fd241:	xor    %eax,%eax
  7fd243:	mov    0x40(%rsp),%rdi
  7fd248:	vzeroupper
  7fd24b:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7fd250:	mov    0x30(%rsp),%rax
  7fd255:	movzwl (%r12),%ecx
  7fd25a:	movzwl 0x2(%r12),%edx
  7fd260:	mov    (%rax,%rdx,8),%rdx
  7fd264:	mov    0x1a8(%r15),%rsi
  7fd26b:	mov    0x68(%rsi),%rsi
  7fd26f:	movzwl 0x4(%r12),%edi
  7fd275:	mov    (%rsi,%rdi,8),%rsi
  7fd279:	lea    0xa(%r12),%rdi
  7fd27e:	mov    %rdi,0x28(%rsp)
  7fd283:	test   %rdx,%rdx
  7fd286:	je     7fd28e <MVM_interp_run@@Base+0x1342e>
  7fd288:	cmp    %rsi,0x10(%rdx)
  7fd28c:	je     7fd2ec <MVM_interp_run@@Base+0x1348c>
  7fd28e:	mov    0x6(%r12),%esi
  7fd293:	mov    %r15,%rdi
  7fd296:	vzeroupper
  7fd299:	call   9d0df0 <MVM_spesh_deopt_one@plt>
  7fd29e:	mov    0x28(%rsp),%rax
  7fd2a3:	lea    0x2(%rax),%r12
  7fd2a7:	movzwl (%rax),%eax
  7fd2aa:	mov    %r12,0x28(%rsp)
  7fd2af:	mov    %eax,%r13d
  7fd2b2:	jmp    *0x0(%rbp,%r13,8)
  7fd2b7:	mov    0x30(%rsp),%rax
  7fd2bc:	movzwl (%r12),%ecx
  7fd2c1:	movzwl 0x2(%r12),%edx
  7fd2c7:	mov    (%rax,%rdx,8),%rdx
  7fd2cb:	mov    0x1a8(%r15),%rsi
  7fd2d2:	mov    0x68(%rsi),%rsi
  7fd2d6:	movzwl 0x4(%r12),%edi
  7fd2dc:	lea    0xa(%r12),%r8
  7fd2e1:	cmp    (%rsi,%rdi,8),%rdx
  7fd2e5:	mov    %r8,0x28(%rsp)
  7fd2ea:	jne    7fd28e <MVM_interp_run@@Base+0x1342e>
  7fd2ec:	mov    %rdx,(%rax,%rcx,8)
  7fd2f0:	mov    0x28(%rsp),%rax
  7fd2f5:	lea    0x2(%rax),%r12
  7fd2f9:	movzwl (%rax),%eax
  7fd2fc:	mov    %r12,0x28(%rsp)
  7fd301:	mov    %eax,%r13d
  7fd304:	jmp    *0x0(%rbp,%r13,8)
  7fd309:	mov    0x30(%rsp),%rax
  7fd30e:	movzwl (%r12),%ecx
  7fd313:	movzwl 0x2(%r12),%edx
  7fd319:	mov    (%rax,%rdx,8),%rdx
  7fd31d:	mov    0x1a8(%r15),%rsi
  7fd324:	mov    0x68(%rsi),%rsi
  7fd328:	movzwl 0x4(%r12),%edi
  7fd32e:	mov    (%rsi,%rdi,8),%rsi
  7fd332:	lea    0xa(%r12),%rdi
  7fd337:	mov    %rdi,0x28(%rsp)
  7fd33c:	test   %rdx,%rdx
  7fd33f:	je     7fd28e <MVM_interp_run@@Base+0x1342e>
  7fd345:	testb  $0x1,0xc(%rdx)
  7fd349:	je     7fd288 <MVM_interp_run@@Base+0x13428>
  7fd34f:	jmp    7fd28e <MVM_interp_run@@Base+0x1342e>
  7fd354:	mov    0x30(%rsp),%rax
  7fd359:	movzwl (%r12),%ecx
  7fd35e:	movzwl 0x2(%r12),%edx
  7fd364:	mov    (%rax,%rdx,8),%rdx
  7fd368:	mov    0x1a8(%r15),%rsi
  7fd36f:	mov    0x68(%rsi),%rsi
  7fd373:	movzwl 0x4(%r12),%edi
  7fd379:	mov    (%rsi,%rdi,8),%rsi
  7fd37d:	lea    0xa(%r12),%rdi
  7fd382:	mov    %rdi,0x28(%rsp)
  7fd387:	test   %rdx,%rdx
  7fd38a:	je     7fd28e <MVM_interp_run@@Base+0x1342e>
  7fd390:	testb  $0x1,0xc(%rdx)
  7fd394:	jne    7fd288 <MVM_interp_run@@Base+0x13428>
  7fd39a:	jmp    7fd28e <MVM_interp_run@@Base+0x1342e>
  7fd39f:	nop
  7fd3a0:	mov    0x30(%rsp),%rax
  7fd3a5:	movzwl (%r12),%ecx
  7fd3aa:	movzwl 0x2(%r12),%edx
  7fd3b0:	mov    (%rax,%rdx,8),%rdx
  7fd3b4:	mov    0x4(%r12),%rsi
  7fd3b9:	lea    0x10(%r12),%rdi
  7fd3be:	mov    %rdi,0x28(%rsp)
  7fd3c3:	mov    0x10(%rdx),%rdi
  7fd3c7:	cmp    %rsi,0x50(%rdi)
  7fd3cb:	je     7fd2ec <MVM_interp_run@@Base+0x1348c>
  7fd3d1:	mov    0xc(%r12),%esi
  7fd3d6:	mov    %r15,%rdi
  7fd3d9:	vzeroupper
  7fd3dc:	call   9d0df0 <MVM_spesh_deopt_one@plt>
  7fd3e1:	mov    0x28(%rsp),%rax
  7fd3e6:	lea    0x2(%rax),%r12
  7fd3ea:	movzwl (%rax),%eax
  7fd3ed:	mov    %r12,0x28(%rsp)
  7fd3f2:	mov    %eax,%r13d
  7fd3f5:	jmp    *0x0(%rbp,%r13,8)
  7fd3fa:	nopw   0x0(%rax,%rax,1)
  7fd400:	mov    0x30(%rsp),%rax
  7fd405:	movzwl (%r12),%ecx
  7fd40a:	mov    (%rax,%rcx,8),%rcx
  7fd40e:	mov    0x1a8(%r15),%rax
  7fd415:	mov    0x68(%rax),%rax
  7fd419:	movzwl 0x2(%r12),%edx
  7fd41f:	mov    (%rax,%rdx,8),%rdx
  7fd423:	lea    0x8(%r12),%rax
  7fd428:	mov    %rax,0x28(%rsp)
  7fd42d:	cmp    %rdx,0x18(%rcx)
  7fd431:	je     7fd448 <MVM_interp_run@@Base+0x135e8>
  7fd433:	mov    0x4(%r12),%esi
  7fd438:	mov    %r15,%rdi
  7fd43b:	vzeroupper
  7fd43e:	call   9d0df0 <MVM_spesh_deopt_one@plt>
  7fd443:	mov    0x28(%rsp),%rax
  7fd448:	lea    0x2(%rax),%r12
  7fd44c:	movzwl (%rax),%eax
  7fd44f:	mov    %r12,0x28(%rsp)
  7fd454:	mov    %eax,%r13d
  7fd457:	jmp    *0x0(%rbp,%r13,8)
  7fd45c:	nopl   0x0(%rax)
  7fd460:	mov    0x30(%rsp),%rax
  7fd465:	movzwl (%r12),%ecx
  7fd46a:	mov    (%rax,%rcx,8),%rax
  7fd46e:	mov    0x1a8(%r15),%rcx
  7fd475:	mov    0x68(%rcx),%rdx
  7fd479:	movzwl 0x2(%r12),%esi
  7fd47f:	mov    (%rdx,%rsi,8),%rsi
  7fd483:	lea    0x8(%r12),%rdx
  7fd488:	mov    %rdx,0x28(%rsp)
  7fd48d:	cmp    %rsi,0x18(%rax)
  7fd491:	jne    7fd499 <MVM_interp_run@@Base+0x13639>
  7fd493:	cmp    %rcx,0x20(%rax)
  7fd497:	je     7fd4ae <MVM_interp_run@@Base+0x1364e>
  7fd499:	mov    0x4(%r12),%esi
  7fd49e:	mov    %r15,%rdi
  7fd4a1:	vzeroupper
  7fd4a4:	call   9d0df0 <MVM_spesh_deopt_one@plt>
  7fd4a9:	mov    0x28(%rsp),%rdx
  7fd4ae:	lea    0x2(%rdx),%r12
  7fd4b2:	movzwl (%rdx),%eax
  7fd4b5:	mov    %r12,0x28(%rsp)
  7fd4ba:	mov    %eax,%r13d
  7fd4bd:	jmp    *0x0(%rbp,%r13,8)
  7fd4c2:	mov    0x30(%rsp),%rax
  7fd4c7:	movzwl (%r12),%ecx
  7fd4cc:	movzwl 0x2(%r12),%edx
  7fd4d2:	mov    (%rax,%rdx,8),%rdx
  7fd4d6:	mov    0x1a8(%r15),%rsi
  7fd4dd:	mov    0x68(%rsi),%rsi
  7fd4e1:	movzwl 0x4(%r12),%edi
  7fd4e7:	lea    0xa(%r12),%r8
  7fd4ec:	cmp    (%rsi,%rdi,8),%rdx
  7fd4f0:	mov    %r8,0x28(%rsp)
  7fd4f5:	jne    7fd2ec <MVM_interp_run@@Base+0x1348c>
  7fd4fb:	jmp    7fd28e <MVM_interp_run@@Base+0x1342e>
  7fd500:	mov    0x30(%rsp),%rax
  7fd505:	movzwl (%r12),%ecx
  7fd50a:	movzwl 0x2(%r12),%edx
  7fd510:	mov    (%rax,%rdx,8),%rdx
  7fd514:	lea    0x8(%r12),%rsi
  7fd519:	mov    %rsi,0x28(%rsp)
  7fd51e:	testb  $0x1,0xc(%rdx)
  7fd522:	je     7fd2ec <MVM_interp_run@@Base+0x1348c>
  7fd528:	mov    0x4(%r12),%esi
  7fd52d:	mov    %r15,%rdi
  7fd530:	vzeroupper
  7fd533:	call   9d0df0 <MVM_spesh_deopt_one@plt>
  7fd538:	mov    0x28(%rsp),%rax
  7fd53d:	lea    0x2(%rax),%r12
  7fd541:	movzwl (%rax),%eax
  7fd544:	mov    %r12,0x28(%rsp)
  7fd549:	mov    %eax,%r13d
  7fd54c:	jmp    *0x0(%rbp,%r13,8)
  7fd551:	mov    0x30(%rsp),%rax
  7fd556:	movzwl (%r12),%ecx
  7fd55b:	movzwl 0x2(%r12),%edx
  7fd561:	mov    (%rax,%rdx,8),%rdx
  7fd565:	lea    0x8(%r12),%rsi
  7fd56a:	mov    %rsi,0x28(%rsp)
  7fd56f:	testb  $0x1,0xc(%rdx)
  7fd573:	jne    7fd2ec <MVM_interp_run@@Base+0x1348c>
  7fd579:	jmp    7fd528 <MVM_interp_run@@Base+0x136c8>
  7fd57b:	mov    0x30(%rsp),%rax
  7fd580:	movzwl (%r12),%ecx
  7fd585:	movzwl 0x2(%r12),%edx
  7fd58b:	mov    (%rax,%rdx,8),%rdx
  7fd58f:	lea    0x8(%r12),%rsi
  7fd594:	mov    %rsi,0x28(%rsp)
  7fd599:	test   %rdx,%rdx
  7fd59c:	jne    7fd2ec <MVM_interp_run@@Base+0x1348c>
  7fd5a2:	jmp    7fd528 <MVM_interp_run@@Base+0x136c8>
  7fd5a4:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fd5b0:	mov    0x30(%rsp),%rax
  7fd5b5:	movzwl 0x2(%r12),%ecx
  7fd5bb:	mov    (%rax,%rcx,8),%r14
  7fd5bf:	mov    0x10(%r14),%rsi
  7fd5c3:	mov    0x10(%rsi),%rdx
  7fd5c7:	mov    0x158(%rdx),%rcx
  7fd5ce:	test   %rcx,%rcx
  7fd5d1:	je     7fd70c <MVM_interp_run@@Base+0x138ac>
  7fd5d7:	movzwl 0x4(%r12),%edx
  7fd5dd:	mov    (%rax,%rdx,8),%rdx
  7fd5e1:	mov    %r15,%rdi
  7fd5e4:	mov    %r14,%rsi
  7fd5e7:	vzeroupper
  7fd5ea:	call   *%rcx
  7fd5ec:	mov    0x30(%rsp),%rax
  7fd5f1:	mov    0x28(%rsp),%rcx
  7fd5f6:	movzwl (%rcx),%ecx
  7fd5f9:	mov    %r14,(%rax,%rcx,8)
  7fd5fd:	mov    0x30(%rsp),%rcx
  7fd602:	mov    0x28(%rsp),%rax
  7fd607:	movzwl (%rax),%edx
  7fd60a:	mov    (%rcx,%rdx,8),%rsi
  7fd60e:	cmpl   $0x0,(%rsi)
  7fd611:	je     7fd62a <MVM_interp_run@@Base+0x137ca>
  7fd613:	mov    0x10(%rsi),%rcx
  7fd617:	testb  $0x40,0x26(%rcx)
  7fd61b:	jne    7fd62a <MVM_interp_run@@Base+0x137ca>
  7fd61d:	mov    %r15,%rdi
  7fd620:	call   9d19d0 <MVM_sc_wb_hit_obj@plt>
  7fd625:	mov    0x28(%rsp),%rax
  7fd62a:	add    $0xa,%rax
  7fd62e:	mov    %rax,0x28(%rsp)
  7fd633:	mov    0x10(%r15),%rax
  7fd637:	cmpl   $0x0,0xadc(%rax)
  7fd63e:	je     7fd648 <MVM_interp_run@@Base+0x137e8>
  7fd640:	mov    %r15,%rdi
  7fd643:	call   9d1eb0 <MVM_profiler_log_deopt_all@plt>
  7fd648:	mov    0x298(%rsp),%rcx
  7fd650:	mov    (%rcx),%rax
  7fd653:	test   %rax,%rax
  7fd656:	je     7fd6d0 <MVM_interp_run@@Base+0x13870>
  7fd658:	mov    0x8(%rax),%ecx
  7fd65b:	mov    $0x3c,%edx
  7fd660:	bt     %ecx,%edx
  7fd663:	mov    %rax,%rcx
  7fd666:	jae    7fd650 <MVM_interp_run@@Base+0x137f0>
  7fd668:	jmp    7fd6cb <MVM_interp_run@@Base+0x1386b>
  7fd66a:	nopw   0x0(%rax,%rax,1)
  7fd670:	mov    (%rdx),%rax
  7fd673:	test   %rax,%rax
  7fd676:	je     7fd6d0 <MVM_interp_run@@Base+0x13870>
  7fd678:	movzbl 0x8(%rax),%ecx
  7fd67c:	mov    $0x3c,%edx
  7fd681:	bt     %ecx,%edx
  7fd684:	mov    %rax,%rdx
  7fd687:	jae    7fd670 <MVM_interp_run@@Base+0x13810>
  7fd689:	mov    %ecx,%edx
  7fd68b:	add    $0xfffffffe,%edx
  7fd68e:	cmp    $0x3,%edx
  7fd691:	ja     7fd6f9 <MVM_interp_run@@Base+0x13899>
  7fd693:	lea    -0x41bed2(%rip),%rsi        # 3e17c8 <ltm_prime_tab@@Base+0x8d28>
  7fd69a:	movslq (%rsi,%rdx,4),%rdi
  7fd69e:	add    %rsi,%rdi
  7fd6a1:	mov    %rax,%rdx
  7fd6a4:	jmp    *%rdi
  7fd6a6:	mov    0x10(%rax),%rdx
  7fd6aa:	cmpq   $0x0,0x70(%rdx)
  7fd6af:	mov    %rax,%rdx
  7fd6b2:	jne    7fd6c4 <MVM_interp_run@@Base+0x13864>
  7fd6b4:	jmp    7fd670 <MVM_interp_run@@Base+0x13810>
  7fd6b6:	lea    0x10(%rax),%rdx
  7fd6ba:	cmpq   $0x0,0x70(%rdx)
  7fd6bf:	mov    %rax,%rdx
  7fd6c2:	je     7fd670 <MVM_interp_run@@Base+0x13810>
  7fd6c4:	mov    %cl,0x9(%rax)
  7fd6c7:	movb   $0x5,0x8(%rax)
  7fd6cb:	mov    %rax,%rdx
  7fd6ce:	jmp    7fd670 <MVM_interp_run@@Base+0x13810>
  7fd6d0:	mov    0x28(%rsp),%rax
  7fd6d5:	mov    -0x4(%rax),%esi
  7fd6d8:	mov    %r15,%rdi
  7fd6db:	call   9d0df0 <MVM_spesh_deopt_one@plt>
  7fd6e0:	mov    0x28(%rsp),%rax
  7fd6e5:	lea    0x2(%rax),%r12
  7fd6e9:	movzwl (%rax),%eax
  7fd6ec:	mov    %r12,0x28(%rsp)
  7fd6f1:	mov    %eax,%r13d
  7fd6f4:	jmp    *0x0(%rbp,%r13,8)
  7fd6f9:	lea    -0x5a472b(%rip),%rsi        # 258fd5 <MVM_running_threads_context@@Base+0x218fad>
  7fd700:	xor    %eax,%eax
  7fd702:	mov    $0x1,%edi
  7fd707:	call   9cd010 <MVM_panic@plt>
  7fd70c:	mov    0x1c0(%rdx),%rdx
  7fd713:	mov    0x98(%rsi),%rax
  7fd71a:	test   %rax,%rax
  7fd71d:	lea    -0x427f36(%rip),%rcx        # 3d57ee <MVM_running_threads_context@@Base+0x3957c6>
  7fd724:	cmovne %rax,%rcx
  7fd728:	lea    -0x59d864(%rip),%rsi        # 25fecb <MVM_running_threads_context@@Base+0x21fea3>
  7fd72f:	xor    %eax,%eax
  7fd731:	mov    %r15,%rdi
  7fd734:	vzeroupper
  7fd737:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7fd73c:	nopl   0x0(%rax)
  7fd740:	mov    0x30(%rsp),%rax
  7fd745:	movzwl 0x2(%r12),%ecx
  7fd74b:	mov    (%rax,%rcx,8),%rsi
  7fd74f:	movzwl (%r12),%ecx
  7fd754:	lea    (%rax,%rcx,8),%rdx
  7fd758:	add    $0x4,%r12
  7fd75c:	mov    %r12,0x28(%rsp)
  7fd761:	testb  $0x1,0xc(%rsi)
  7fd765:	jne    7fd7a0 <MVM_interp_run@@Base+0x13940>
  7fd767:	mov    0x10(%rsi),%rax
  7fd76b:	mov    0x38(%rax),%rax
  7fd76f:	test   %rax,%rax
  7fd772:	je     7fd7a0 <MVM_interp_run@@Base+0x13940>
  7fd774:	mov    %r15,%rdi
  7fd777:	vzeroupper
  7fd77a:	call   *0x8(%rax)
  7fd77d:	mov    0x28(%rsp),%rax
  7fd782:	lea    0x2(%rax),%r12
  7fd786:	movzwl (%rax),%eax
  7fd789:	mov    %r12,0x28(%rsp)
  7fd78e:	mov    %eax,%r13d
  7fd791:	jmp    *0x0(%rbp,%r13,8)
  7fd796:	cs nopw 0x0(%rax,%rax,1)
  7fd7a0:	mov    %rsi,(%rdx)
  7fd7a3:	mov    0x28(%rsp),%rax
  7fd7a8:	lea    0x2(%rax),%r12
  7fd7ac:	movzwl (%rax),%eax
  7fd7af:	mov    %r12,0x28(%rsp)
  7fd7b4:	mov    %eax,%r13d
  7fd7b7:	jmp    *0x0(%rbp,%r13,8)
  7fd7bc:	nopl   0x0(%rax)
  7fd7c0:	mov    0x20(%rsi),%rsi
  7fd7c4:	test   %rsi,%rsi
  7fd7c7:	je     7ffb7e <MVM_interp_run@@Base+0x15d1e>
  7fd7cd:	dec    %cx
  7fd7d0:	jne    7fd7c0 <MVM_interp_run@@Base+0x13960>
  7fd7d2:	jmp    7fd7ec <MVM_interp_run@@Base+0x1398c>
  7fd7d4:	mov    0x1a8(%r15),%rsi
  7fd7db:	movzwl 0x2(%r12),%eax
  7fd7e1:	movzwl 0x4(%r12),%ecx
  7fd7e7:	test   %cx,%cx
  7fd7ea:	jne    7fd7c0 <MVM_interp_run@@Base+0x13960>
  7fd7ec:	mov    0x10(%rsi),%rcx
  7fd7f0:	mov    (%rcx,%rax,8),%rcx
  7fd7f4:	test   %rcx,%rcx
  7fd7f7:	jne    7fd80e <MVM_interp_run@@Base+0x139ae>
  7fd7f9:	mov    %eax,%edx
  7fd7fb:	mov    %r15,%rdi
  7fd7fe:	vzeroupper
  7fd801:	call   9d0020 <MVM_frame_vivify_lexical@plt>
  7fd806:	mov    0x28(%rsp),%r12
  7fd80b:	mov    %rax,%rcx
  7fd80e:	mov    0x30(%rsp),%rax
  7fd813:	movzwl (%r12),%edx
  7fd818:	mov    %rcx,(%rax,%rdx,8)
  7fd81c:	mov    0x28(%rsp),%rax
  7fd821:	lea    0x6(%rax),%rcx
  7fd825:	add    $0x8,%rax
  7fd829:	mov    %rax,%r12
  7fd82c:	movzwl (%rcx),%eax
  7fd82f:	mov    %r12,0x28(%rsp)
  7fd834:	mov    %eax,%r13d
  7fd837:	jmp    *0x0(%rbp,%r13,8)
  7fd83c:	nopl   0x0(%rax)
  7fd840:	mov    0x1a8(%r15),%rax
  7fd847:	movzwl 0x4(%r12),%ecx
  7fd84d:	test   %cx,%cx
  7fd850:	je     7fd872 <MVM_interp_run@@Base+0x13a12>
  7fd852:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fd860:	mov    0x20(%rax),%rax
  7fd864:	test   %rax,%rax
  7fd867:	je     7ffb7e <MVM_interp_run@@Base+0x15d1e>
  7fd86d:	dec    %cx
  7fd870:	jne    7fd860 <MVM_interp_run@@Base+0x13a00>
  7fd872:	mov    0x30(%rsp),%rcx
  7fd877:	movzwl (%r12),%edx
  7fd87c:	mov    0x10(%rax),%rax
  7fd880:	movzwl 0x2(%r12),%esi
  7fd886:	mov    (%rax,%rsi,8),%rax
  7fd88a:	mov    %rax,(%rcx,%rdx,8)
  7fd88e:	mov    0x28(%rsp),%rax
  7fd893:	lea    0x6(%rax),%rcx
  7fd897:	add    $0x8,%rax
  7fd89b:	mov    %rax,%r12
  7fd89e:	movzwl (%rcx),%eax
  7fd8a1:	mov    %r12,0x28(%rsp)
  7fd8a6:	mov    %eax,%r13d
  7fd8a9:	jmp    *0x0(%rbp,%r13,8)
  7fd8ae:	mov    0x38(%rsp),%rsi
  7fd8b3:	mov    0x2(%r12),%eax
  7fd8b8:	mov    0x70(%rsi),%rcx
  7fd8bc:	mov    (%rcx,%rax,8),%rcx
  7fd8c0:	test   %rcx,%rcx
  7fd8c3:	jne    7fd8d5 <MVM_interp_run@@Base+0x13a75>
  7fd8c5:	mov    %eax,%edx
  7fd8c7:	mov    %r15,%rdi
  7fd8ca:	vzeroupper
  7fd8cd:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7fd8d2:	mov    %rax,%rcx
  7fd8d5:	mov    %rcx,%rdx
  7fd8d8:	mov    0x1a8(%r15),%rax
  7fd8df:	mov    %rax,0xa0(%rsp)
  7fd8e7:	movq   $0x0,0xb8(%rsp)
  7fd8f3:	movw   $0x0,0xc2(%rsp)
  7fd8fd:	movb   $0x0,0xc4(%rsp)
  7fd905:	movl   $0xfffffffe,0xb4(%rsp)
  7fd910:	mov    0x60(%r15),%eax
  7fd914:	cmp    $0xf,%rax
  7fd918:	ja     7fd982 <MVM_interp_run@@Base+0x13b22>
  7fd91a:	lea    0xa0(%rsp),%rcx
  7fd922:	mov    0x70(%r15),%rdi
  7fd926:	mov    %rcx,(%rdi,%rax,8)
  7fd92a:	inc    %eax
  7fd92c:	mov    %eax,0x60(%r15)
  7fd930:	cmp    $0xf,%eax
  7fd933:	ja     7fd9a4 <MVM_interp_run@@Base+0x13b44>
  7fd935:	mov    0x70(%r15),%rcx
  7fd939:	mov    %eax,%esi
  7fd93b:	lea    0xb8(%rsp),%rdi
  7fd943:	mov    %rdi,(%rcx,%rsi,8)
  7fd947:	inc    %eax
  7fd949:	mov    %eax,0x60(%r15)
  7fd94d:	movw   $0x1,0xc0(%rsp)
  7fd957:	lea    0xa0(%rsp),%rsi
  7fd95f:	mov    %r15,%rdi
  7fd962:	mov    $0x8,%ecx
  7fd967:	vzeroupper
  7fd96a:	call   9d0fa0 <MVM_frame_lexical_lookup_using_frame_walker@plt>
  7fd96f:	test   %rax,%rax
  7fd972:	jne    7fd97d <MVM_interp_run@@Base+0x13b1d>
  7fd974:	mov    $0x708,%eax
  7fd979:	add    0x10(%r15),%rax
  7fd97d:	mov    (%rax),%rax
  7fd980:	jmp    7fd9e3 <MVM_interp_run@@Base+0x13b83>
  7fd982:	lea    0xa0(%rsp),%rsi
  7fd98a:	mov    %r15,%rdi
  7fd98d:	mov    %rdx,%rbx
  7fd990:	vzeroupper
  7fd993:	call   7ab120 <MVMP6str_get_str@@Base+0x970>
  7fd998:	mov    %rbx,%rdx
  7fd99b:	mov    0x60(%r15),%eax
  7fd99f:	cmp    $0xf,%eax
  7fd9a2:	jbe    7fd935 <MVM_interp_run@@Base+0x13ad5>
  7fd9a4:	mov    %r15,%rdi
  7fd9a7:	lea    0xb8(%rsp),%rsi
  7fd9af:	mov    %rdx,%rbx
  7fd9b2:	vzeroupper
  7fd9b5:	call   7ab120 <MVMP6str_get_str@@Base+0x970>
  7fd9ba:	mov    %rbx,%rdx
  7fd9bd:	jmp    7fd94d <MVM_interp_run@@Base+0x13aed>
  7fd9bf:	mov    0x30(%rsp),%rax
  7fd9c4:	movzwl 0x4(%r12),%ecx
  7fd9ca:	mov    (%rax,%rcx,8),%rsi
  7fd9ce:	movzwl 0x2(%r12),%ecx
  7fd9d4:	mov    (%rax,%rcx,8),%rdx
  7fd9d8:	mov    %r15,%rdi
  7fd9db:	vzeroupper
  7fd9de:	call   9d0d80 <MVM_bigint_from_bigint@plt>
  7fd9e3:	mov    0x30(%rsp),%rcx
  7fd9e8:	mov    0x28(%rsp),%rdx
  7fd9ed:	movzwl (%rdx),%edx
  7fd9f0:	mov    %rax,(%rcx,%rdx,8)
  7fd9f4:	mov    0x28(%rsp),%rax
  7fd9f9:	lea    0x6(%rax),%rcx
  7fd9fd:	add    $0x8,%rax
  7fda01:	mov    %rax,%r12
  7fda04:	movzwl (%rcx),%eax
  7fda07:	mov    %r12,0x28(%rsp)
  7fda0c:	mov    %eax,%r13d
  7fda0f:	jmp    *0x0(%rbp,%r13,8)
  7fda14:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fda20:	mov    0x1a8(%r15),%rax
  7fda27:	movzwl 0x2(%r12),%ecx
  7fda2d:	test   %cx,%cx
  7fda30:	je     7fda4e <MVM_interp_run@@Base+0x13bee>
  7fda32:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fda40:	mov    0x20(%rax),%rax
  7fda44:	test   %rax,%rax
  7fda47:	je     7fda8a <MVM_interp_run@@Base+0x13c2a>
  7fda49:	dec    %cx
  7fda4c:	jne    7fda40 <MVM_interp_run@@Base+0x13be0>
  7fda4e:	mov    0x10(%rax),%rax
  7fda52:	movzwl (%r12),%ecx
  7fda57:	mov    0x30(%rsp),%rdx
  7fda5c:	movzwl 0x4(%r12),%esi
  7fda62:	mov    (%rdx,%rsi,8),%rdx
  7fda66:	mov    %rdx,(%rax,%rcx,8)
  7fda6a:	mov    0x28(%rsp),%rax
  7fda6f:	lea    0x6(%rax),%rcx
  7fda73:	add    $0x8,%rax
  7fda77:	mov    %rax,%r12
  7fda7a:	movzwl (%rcx),%eax
  7fda7d:	mov    %r12,0x28(%rsp)
  7fda82:	mov    %eax,%r13d
  7fda85:	jmp    *0x0(%rbp,%r13,8)
  7fda8a:	lea    -0x59bf3c(%rip),%rsi        # 261b55 <MVM_running_threads_context@@Base+0x221b2d>
  7fda91:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7fda96:	cs nopw 0x0(%rax,%rax,1)
  7fdaa0:	mov    0x1a8(%r15),%r13
  7fdaa7:	movzwl 0x2(%r12),%eax
  7fdaad:	test   %ax,%ax
  7fdab0:	je     7fdace <MVM_interp_run@@Base+0x13c6e>
  7fdab2:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fdac0:	mov    0x20(%r13),%r13
  7fdac4:	test   %r13,%r13
  7fdac7:	je     7fda8a <MVM_interp_run@@Base+0x13c2a>
  7fdac9:	dec    %ax
  7fdacc:	jne    7fdac0 <MVM_interp_run@@Base+0x13c60>
  7fdace:	mov    0x30(%rsp),%rax
  7fdad3:	movzwl 0x4(%r12),%ecx
  7fdad9:	mov    (%rax,%rcx,8),%rbx
  7fdadd:	test   %rbx,%rbx
  7fdae0:	je     7fdb18 <MVM_interp_run@@Base+0x13cb8>
  7fdae2:	movzbl 0xd(%r13),%eax
  7fdae7:	mov    %eax,%ecx
  7fdae9:	and    $0x2,%cl
  7fdaec:	je     7fdb18 <MVM_interp_run@@Base+0x13cb8>
  7fdaee:	movzbl 0xd(%rbx),%ecx
  7fdaf2:	test   $0x2,%cl
  7fdaf5:	jne    7fdb18 <MVM_interp_run@@Base+0x13cb8>
  7fdaf7:	test   $0x4,%al
  7fdaf9:	jne    7fdb12 <MVM_interp_run@@Base+0x13cb2>
  7fdafb:	mov    %r15,%rdi
  7fdafe:	mov    %r13,%rsi
  7fdb01:	vzeroupper
  7fdb04:	call   7aaea0 <MVMP6str_get_str@@Base+0x6f0>
  7fdb09:	movzbl 0xd(%rbx),%ecx
  7fdb0d:	mov    0x28(%rsp),%r12
  7fdb12:	or     $0x20,%cl
  7fdb15:	mov    %cl,0xd(%rbx)
  7fdb18:	mov    0x10(%r13),%rax
  7fdb1c:	movzwl (%r12),%ecx
  7fdb21:	mov    %rbx,(%rax,%rcx,8)
  7fdb25:	mov    0x28(%rsp),%rax
  7fdb2a:	lea    0x6(%rax),%rcx
  7fdb2e:	add    $0x8,%rax
  7fdb32:	mov    %rax,%r12
  7fdb35:	movzwl (%rcx),%eax
  7fdb38:	mov    %r12,0x28(%rsp)
  7fdb3d:	mov    %eax,%r13d
  7fdb40:	jmp    *0x0(%rbp,%r13,8)
  7fdb45:	mov    0x1a8(%r15),%rax
  7fdb4c:	mov    0x68(%rax),%rax
  7fdb50:	movzwl 0x4(%r12),%ecx
  7fdb56:	mov    (%rax,%rcx,8),%rax
  7fdb5a:	mov    0x6(%r12),%ecx
  7fdb5f:	mov    0x28(%rax),%rax
  7fdb63:	lea    (%rax,%rcx,8),%rsi
  7fdb67:	mov    (%rax,%rcx,8),%rax
  7fdb6b:	mov    0x30(%rsp),%rcx
  7fdb70:	movzwl 0x2(%r12),%edx
  7fdb76:	mov    (%rcx,%rdx,8),%rdx
  7fdb7a:	mov    %r15,%rdi
  7fdb7d:	vzeroupper
  7fdb80:	call   *(%rax)
  7fdb82:	jmp    7f8e75 <MVM_interp_run@@Base+0xf015>
  7fdb87:	nopw   0x0(%rax,%rax,1)
  7fdb90:	mov    0x30(%rsp),%rax
  7fdb95:	movzwl (%r12),%ecx
  7fdb9a:	cmpq   $0x0,(%rax,%rcx,8)
  7fdb9f:	je     7fdbc0 <MVM_interp_run@@Base+0x13d60>
  7fdba1:	add    $0x8,%r12
  7fdba5:	lea    0x2(%r12),%rax
  7fdbaa:	mov    %r12,%rcx
  7fdbad:	mov    %rax,%r12
  7fdbb0:	movzwl (%rcx),%eax
  7fdbb3:	mov    %r12,0x28(%rsp)
  7fdbb8:	mov    %eax,%r13d
  7fdbbb:	jmp    *0x0(%rbp,%r13,8)
  7fdbc0:	mov    0x1a8(%r15),%rax
  7fdbc7:	mov    0x68(%rax),%rax
  7fdbcb:	movzwl 0x2(%r12),%ecx
  7fdbd1:	mov    (%rax,%rcx,8),%rax
  7fdbd5:	mov    0x4(%r12),%ecx
  7fdbda:	shl    $0x3,%rcx
  7fdbde:	mov    %rcx,%rsi
  7fdbe1:	add    0x28(%rax),%rsi
  7fdbe5:	add    $0x8,%r12
  7fdbe9:	mov    %r12,0x28(%rsp)
  7fdbee:	mov    %r15,%rdi
  7fdbf1:	vzeroupper
  7fdbf4:	call   9cfd40 <MVM_args_bind_failed@plt>
  7fdbf9:	mov    0x28(%rsp),%rax
  7fdbfe:	lea    0x2(%rax),%r12
  7fdc02:	movzwl (%rax),%eax
  7fdc05:	mov    %r12,0x28(%rsp)
  7fdc0a:	mov    %eax,%r13d
  7fdc0d:	jmp    *0x0(%rbp,%r13,8)
  7fdc12:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fdc20:	mov    0x1a8(%r15),%rax
  7fdc27:	mov    0x68(%rax),%rcx
  7fdc2b:	movzwl (%r12),%edx
  7fdc30:	mov    (%rcx,%rdx,8),%rdx
  7fdc34:	mov    0x2(%r12),%ecx
  7fdc39:	shl    $0x3,%rcx
  7fdc3d:	add    0x28(%rdx),%rcx
  7fdc41:	add    $0x6,%r12
  7fdc45:	mov    %r12,0x28(%rsp)
  7fdc4a:	mov    0x1c8(%r15),%rdi
  7fdc51:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fdc60:	mov    (%rdi),%rdx
  7fdc63:	movzbl 0x8(%rdx),%esi
  7fdc67:	mov    %rdx,%rdi
  7fdc6a:	cmp    $0x1,%esi
  7fdc6d:	je     7fdc60 <MVM_interp_run@@Base+0x13e00>
  7fdc6f:	cmp    $0xb,%esi
  7fdc72:	jne    7fdc9f <MVM_interp_run@@Base+0x13e3f>
  7fdc74:	cmpl   $0x1,0x10(%rdx)
  7fdc78:	jne    7fdc9f <MVM_interp_run@@Base+0x13e3f>
  7fdc7a:	movl   $0x3,0x10(%rdx)
  7fdc81:	mov    %rcx,0x28(%rdx)
  7fdc85:	mov    0x30(%rax),%rax
  7fdc89:	mov    %rax,0x30(%rdx)
  7fdc8d:	mov    %r15,%rdi
  7fdc90:	xor    %esi,%esi
  7fdc92:	vzeroupper
  7fdc95:	call   9d1020 <MVM_callstack_unwind_frame@plt>
  7fdc9a:	mov    0x28(%rsp),%r12
  7fdc9f:	mov    %r12,%rax
  7fdca2:	add    $0x2,%r12
  7fdca6:	movzwl (%rax),%eax
  7fdca9:	mov    %r12,0x28(%rsp)
  7fdcae:	mov    %eax,%r13d
  7fdcb1:	jmp    *0x0(%rbp,%r13,8)
  7fdcb6:	cs nopw 0x0(%rax,%rax,1)
  7fdcc0:	mov    0x30(%rsp),%rsi
  7fdcc5:	movzwl 0x2(%r12),%eax
  7fdccb:	mov    (%rsi,%rax,8),%rcx
  7fdccf:	movzwl (%r12),%eax
  7fdcd4:	lea    (%rsi,%rax,8),%rax
  7fdcd8:	test   %rcx,%rcx
  7fdcdb:	je     7fdd40 <MVM_interp_run@@Base+0x13ee0>
  7fdcdd:	mov    0x10(%r15),%rdx
  7fdce1:	cmp    0x708(%rdx),%rcx
  7fdce8:	je     7fdd40 <MVM_interp_run@@Base+0x13ee0>
  7fdcea:	mov    0x10(%rcx),%rcx
  7fdcee:	mov    0x28(%rcx),%rdx
  7fdcf2:	test   %rdx,%rdx
  7fdcf5:	je     7fdd70 <MVM_interp_run@@Base+0x13f10>
  7fdcf7:	movzwl 0x4(%r12),%edi
  7fdcfd:	mov    (%rsi,%rdi,8),%rsi
  7fdd01:	movzwl 0x24(%rcx),%edi
  7fdd05:	test   %rdi,%rdi
  7fdd08:	je     7fdd22 <MVM_interp_run@@Base+0x13ec2>
  7fdd0a:	xor    %r8d,%r8d
  7fdd0d:	nopl   (%rax)
  7fdd10:	cmp    %rsi,(%rdx,%r8,8)
  7fdd14:	je     7fde3b <MVM_interp_run@@Base+0x13fdb>
  7fdd1a:	inc    %r8
  7fdd1d:	cmp    %r8,%rdi
  7fdd20:	jne    7fdd10 <MVM_interp_run@@Base+0x13eb0>
  7fdd22:	testb  $0x1,0x26(%rcx)
  7fdd26:	jne    7fdd70 <MVM_interp_run@@Base+0x13f10>
  7fdd28:	mov    0x10(%rsi),%rcx
  7fdd2c:	testb  $0x2,0x26(%rcx)
  7fdd30:	jne    7fdd70 <MVM_interp_run@@Base+0x13f10>
  7fdd32:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fdd40:	xor    %ecx,%ecx
  7fdd42:	mov    %rcx,(%rax)
  7fdd45:	add    $0xc,%r12
  7fdd49:	lea    0x2(%r12),%rax
  7fdd4e:	mov    %r12,%rcx
  7fdd51:	mov    %rax,%r12
  7fdd54:	movzwl (%rcx),%eax
  7fdd57:	mov    %r12,0x28(%rsp)
  7fdd5c:	mov    %eax,%r13d
  7fdd5f:	jmp    *0x0(%rbp,%r13,8)
  7fdd64:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fdd70:	mov    0x1a8(%r15),%rdi
  7fdd77:	mov    0x30(%rdi),%rcx
  7fdd7b:	mov    0x20(%rcx),%rcx
  7fdd7f:	mov    0xc8(%rcx),%rcx
  7fdd86:	test   %rcx,%rcx
  7fdd89:	je     7fde17 <MVM_interp_run@@Base+0x13fb7>
  7fdd8f:	mov    0x130(%rcx),%rcx
  7fdd96:	test   %rcx,%rcx
  7fdd99:	je     7fde17 <MVM_interp_run@@Base+0x13fb7>
  7fdd9b:	lea    0x2(%r12),%r9
  7fdda0:	mov    0x68(%rdi),%rdx
  7fdda4:	movzwl 0x6(%r12),%esi
  7fddaa:	mov    (%rdx,%rsi,8),%r8
  7fddae:	mov    0x8(%r12),%edx
  7fddb3:	mov    0x28(%r8),%r10
  7fddb7:	lea    (%r10,%rdx,8),%rsi
  7fddbb:	mov    (%r10,%rdx,8),%rdx
  7fddbf:	mov    %rax,0x80(%rdi)
  7fddc6:	movb   $0x2,0x88(%rdi)
  7fddcd:	add    $0xc,%r12
  7fddd1:	mov    %r12,0x28(%rsp)
  7fddd6:	mov    %r12,0x78(%rdi)
  7fddda:	mov    0x18(%rdi),%rax
  7fddde:	mov    %rsp,%rdi
  7fdde1:	mov    %r8,0x8(%rdi)
  7fdde5:	mov    %rax,(%rdi)
  7fdde8:	movl   $0xffffffff,0x10(%rdi)
  7fddef:	lea    0x2c6dca(%rip),%r8        # ac4bc0 <s_mp_rand_source@@Base+0x4bb0>
  7fddf6:	mov    %r15,%rdi
  7fddf9:	vzeroupper
  7fddfc:	call   *(%rdx)
  7fddfe:	mov    0x28(%rsp),%rax
  7fde03:	lea    0x2(%rax),%r12
  7fde07:	movzwl (%rax),%eax
  7fde0a:	mov    %r12,0x28(%rsp)
  7fde0f:	mov    %eax,%r13d
  7fde12:	jmp    *0x0(%rbp,%r13,8)
  7fde17:	movq   $0x0,(%rax)
  7fde1e:	mov    0x28(%rsp),%rax
  7fde23:	add    $0xc,%rax
  7fde27:	lea    0x2(%rax),%r12
  7fde2b:	movzwl (%rax),%eax
  7fde2e:	mov    %r12,0x28(%rsp)
  7fde33:	mov    %eax,%r13d
  7fde36:	jmp    *0x0(%rbp,%r13,8)
  7fde3b:	mov    $0x1,%ecx
  7fde40:	mov    %rcx,(%rax)
  7fde43:	add    $0xc,%r12
  7fde47:	lea    0x2(%r12),%rax
  7fde4c:	mov    %r12,%rcx
  7fde4f:	mov    %rax,%r12
  7fde52:	movzwl (%rcx),%eax
  7fde55:	mov    %r12,0x28(%rsp)
  7fde5a:	mov    %eax,%r13d
  7fde5d:	jmp    *0x0(%rbp,%r13,8)
  7fde62:	mov    0x38(%rsp),%rsi
  7fde67:	mov    (%r12),%eax
  7fde6b:	mov    %eax,%ecx
  7fde6d:	mov    0x70(%rsi),%rax
  7fde71:	mov    (%rax,%rcx,8),%rax
  7fde75:	test   %rax,%rax
  7fde78:	jne    7fde91 <MVM_interp_run@@Base+0x14031>
  7fde7a:	mov    %ecx,%edx
  7fde7c:	mov    %r15,%rdi
  7fde7f:	vzeroupper
  7fde82:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7fde87:	mov    0x38(%rsp),%rsi
  7fde8c:	mov    0x28(%rsp),%r12
  7fde91:	mov    %rax,%rcx
  7fde94:	mov    %r12,%r9
  7fde97:	mov    0x58(%rsi),%rax
  7fde9b:	movzwl 0x4(%r12),%edx
  7fdea1:	mov    (%rax,%rdx,8),%r8
  7fdea5:	mov    0x1a8(%r15),%rax
  7fdeac:	mov    0x68(%rax),%rdx
  7fdeb0:	movzwl 0x6(%r12),%esi
  7fdeb6:	mov    (%rdx,%rsi,8),%rdi
  7fdeba:	mov    0x8(%r12),%edx
  7fdebf:	mov    0x28(%rdi),%r10
  7fdec3:	lea    (%r10,%rdx,8),%rsi
  7fdec7:	mov    (%r10,%rdx,8),%rdx
  7fdecb:	movq   $0x0,0x80(%rax)
  7fded6:	movb   $0x0,0x88(%rax)
  7fdedd:	movzwl 0x8(%r8),%r10d
  7fdee2:	lea    (%r12,%r10,2),%r10
  7fdee6:	add    $0xc,%r10
  7fdeea:	add    $0xc,%r9
  7fdeee:	jmp    7fdf8b <MVM_interp_run@@Base+0x1412b>
  7fdef3:	mov    0x38(%rsp),%rsi
  7fdef8:	mov    0x2(%r12),%eax
  7fdefd:	mov    %eax,%ecx
  7fdeff:	mov    0x70(%rsi),%rax
  7fdf03:	mov    (%rax,%rcx,8),%rax
  7fdf07:	test   %rax,%rax
  7fdf0a:	jne    7fdf23 <MVM_interp_run@@Base+0x140c3>
  7fdf0c:	mov    %ecx,%edx
  7fdf0e:	mov    %r15,%rdi
  7fdf11:	vzeroupper
  7fdf14:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7fdf19:	mov    0x38(%rsp),%rsi
  7fdf1e:	mov    0x28(%rsp),%r12
  7fdf23:	mov    %rax,%rcx
  7fdf26:	mov    0x58(%rsi),%rax
  7fdf2a:	movzwl 0x6(%r12),%edx
  7fdf30:	mov    (%rax,%rdx,8),%r8
  7fdf34:	mov    0x1a8(%r15),%rax
  7fdf3b:	mov    0x68(%rax),%rdx
  7fdf3f:	movzwl 0x8(%r12),%esi
  7fdf45:	mov    (%rdx,%rsi,8),%rdi
  7fdf49:	mov    0xa(%r12),%edx
  7fdf4e:	mov    0x28(%rdi),%r9
  7fdf52:	lea    (%r9,%rdx,8),%rsi
  7fdf56:	mov    (%r9,%rdx,8),%rdx
  7fdf5a:	movzwl (%r12),%r9d
  7fdf5f:	shl    $0x3,%r9d
  7fdf63:	mov    %r9,%r10
  7fdf66:	add    0x30(%rsp),%r10
  7fdf6b:	lea    0xe(%r12),%r9
  7fdf70:	mov    %r10,0x80(%rax)
  7fdf77:	movb   $0x2,0x88(%rax)
  7fdf7e:	movzwl 0x8(%r8),%r10d
  7fdf83:	lea    (%r12,%r10,2),%r10
  7fdf87:	add    $0xe,%r10
  7fdf8b:	mov    %r10,0x28(%rsp)
  7fdf90:	mov    %r10,0x78(%rax)
  7fdf94:	mov    0x18(%rax),%rax
  7fdf98:	mov    %rsp,%r10
  7fdf9b:	mov    %rdi,0x8(%r10)
  7fdf9f:	mov    %rax,(%r10)
  7fdfa2:	movl   $0xffffffff,0x10(%r10)
  7fdfaa:	mov    %r15,%rdi
  7fdfad:	vzeroupper
  7fdfb0:	call   *(%rdx)
  7fdfb2:	mov    0x28(%rsp),%rax
  7fdfb7:	lea    0x2(%rax),%r12
  7fdfbb:	movzwl (%rax),%eax
  7fdfbe:	mov    %r12,0x28(%rsp)
  7fdfc3:	mov    %eax,%r13d
  7fdfc6:	jmp    *0x0(%rbp,%r13,8)
  7fdfcb:	mov    0x38(%rsp),%rsi
  7fdfd0:	mov    0x2(%r12),%eax
  7fdfd5:	mov    %eax,%ecx
  7fdfd7:	mov    0x70(%rsi),%rax
  7fdfdb:	mov    (%rax,%rcx,8),%rax
  7fdfdf:	test   %rax,%rax
  7fdfe2:	jne    7fdffb <MVM_interp_run@@Base+0x1419b>
  7fdfe4:	mov    %ecx,%edx
  7fdfe6:	mov    %r15,%rdi
  7fdfe9:	vzeroupper
  7fdfec:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7fdff1:	mov    0x38(%rsp),%rsi
  7fdff6:	mov    0x28(%rsp),%r12
  7fdffb:	mov    %rax,%rcx
  7fdffe:	mov    0x58(%rsi),%rax
  7fe002:	movzwl 0x6(%r12),%edx
  7fe008:	mov    (%rax,%rdx,8),%r8
  7fe00c:	mov    0x1a8(%r15),%rax
  7fe013:	mov    0x68(%rax),%rdx
  7fe017:	movzwl 0x8(%r12),%esi
  7fe01d:	mov    (%rdx,%rsi,8),%rdi
  7fe021:	mov    0xa(%r12),%edx
  7fe026:	mov    0x28(%rdi),%r9
  7fe02a:	lea    (%r9,%rdx,8),%rsi
  7fe02e:	mov    (%r9,%rdx,8),%rdx
  7fe032:	movzwl (%r12),%r9d
  7fe037:	shl    $0x3,%r9d
  7fe03b:	mov    %r9,%r10
  7fe03e:	add    0x30(%rsp),%r10
  7fe043:	lea    0xe(%r12),%r9
  7fe048:	mov    %r10,0x80(%rax)
  7fe04f:	movb   $0x20,0x88(%rax)
  7fe056:	jmp    7fdf7e <MVM_interp_run@@Base+0x1411e>
  7fe05b:	mov    0x38(%rsp),%rsi
  7fe060:	mov    0x2(%r12),%eax
  7fe065:	mov    %eax,%ecx
  7fe067:	mov    0x70(%rsi),%rax
  7fe06b:	mov    (%rax,%rcx,8),%rax
  7fe06f:	test   %rax,%rax
  7fe072:	jne    7fe08b <MVM_interp_run@@Base+0x1422b>
  7fe074:	mov    %ecx,%edx
  7fe076:	mov    %r15,%rdi
  7fe079:	vzeroupper
  7fe07c:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7fe081:	mov    0x38(%rsp),%rsi
  7fe086:	mov    0x28(%rsp),%r12
  7fe08b:	mov    %rax,%rcx
  7fe08e:	mov    0x58(%rsi),%rax
  7fe092:	movzwl 0x6(%r12),%edx
  7fe098:	mov    (%rax,%rdx,8),%r8
  7fe09c:	mov    0x1a8(%r15),%rax
  7fe0a3:	mov    0x68(%rax),%rdx
  7fe0a7:	movzwl 0x8(%r12),%esi
  7fe0ad:	mov    (%rdx,%rsi,8),%rdi
  7fe0b1:	mov    0xa(%r12),%edx
  7fe0b6:	mov    0x28(%rdi),%r9
  7fe0ba:	lea    (%r9,%rdx,8),%rsi
  7fe0be:	mov    (%r9,%rdx,8),%rdx
  7fe0c2:	movzwl (%r12),%r9d
  7fe0c7:	shl    $0x3,%r9d
  7fe0cb:	mov    %r9,%r10
  7fe0ce:	add    0x30(%rsp),%r10
  7fe0d3:	lea    0xe(%r12),%r9
  7fe0d8:	mov    %r10,0x80(%rax)
  7fe0df:	movb   $0x4,0x88(%rax)
  7fe0e6:	jmp    7fdf7e <MVM_interp_run@@Base+0x1411e>
  7fe0eb:	mov    0x38(%rsp),%rsi
  7fe0f0:	mov    0x2(%r12),%eax
  7fe0f5:	mov    %eax,%ecx
  7fe0f7:	mov    0x70(%rsi),%rax
  7fe0fb:	mov    (%rax,%rcx,8),%rax
  7fe0ff:	test   %rax,%rax
  7fe102:	jne    7fe11b <MVM_interp_run@@Base+0x142bb>
  7fe104:	mov    %ecx,%edx
  7fe106:	mov    %r15,%rdi
  7fe109:	vzeroupper
  7fe10c:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7fe111:	mov    0x38(%rsp),%rsi
  7fe116:	mov    0x28(%rsp),%r12
  7fe11b:	mov    %rax,%rcx
  7fe11e:	mov    0x58(%rsi),%rax
  7fe122:	movzwl 0x6(%r12),%edx
  7fe128:	mov    (%rax,%rdx,8),%r8
  7fe12c:	mov    0x1a8(%r15),%rax
  7fe133:	mov    0x68(%rax),%rdx
  7fe137:	movzwl 0x8(%r12),%esi
  7fe13d:	mov    (%rdx,%rsi,8),%rdi
  7fe141:	mov    0xa(%r12),%edx
  7fe146:	mov    0x28(%rdi),%r9
  7fe14a:	lea    (%r9,%rdx,8),%rsi
  7fe14e:	mov    (%r9,%rdx,8),%rdx
  7fe152:	movzwl (%r12),%r9d
  7fe157:	shl    $0x3,%r9d
  7fe15b:	mov    %r9,%r10
  7fe15e:	add    0x30(%rsp),%r10
  7fe163:	lea    0xe(%r12),%r9
  7fe168:	mov    %r10,0x80(%rax)
  7fe16f:	movb   $0x8,0x88(%rax)
  7fe176:	jmp    7fdf7e <MVM_interp_run@@Base+0x1411e>
  7fe17b:	mov    0x38(%rsp),%rsi
  7fe180:	mov    0x2(%r12),%eax
  7fe185:	mov    %eax,%ecx
  7fe187:	mov    0x70(%rsi),%rax
  7fe18b:	mov    (%rax,%rcx,8),%rax
  7fe18f:	test   %rax,%rax
  7fe192:	jne    7fe1ab <MVM_interp_run@@Base+0x1434b>
  7fe194:	mov    %ecx,%edx
  7fe196:	mov    %r15,%rdi
  7fe199:	vzeroupper
  7fe19c:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7fe1a1:	mov    0x38(%rsp),%rsi
  7fe1a6:	mov    0x28(%rsp),%r12
  7fe1ab:	mov    %rax,%rcx
  7fe1ae:	mov    0x58(%rsi),%rax
  7fe1b2:	movzwl 0x6(%r12),%edx
  7fe1b8:	mov    (%rax,%rdx,8),%r8
  7fe1bc:	mov    0x1a8(%r15),%rax
  7fe1c3:	mov    0x68(%rax),%rdx
  7fe1c7:	movzwl 0x8(%r12),%esi
  7fe1cd:	mov    (%rdx,%rsi,8),%rdi
  7fe1d1:	mov    0xa(%r12),%edx
  7fe1d6:	mov    0x28(%rdi),%r9
  7fe1da:	lea    (%r9,%rdx,8),%rsi
  7fe1de:	mov    (%r9,%rdx,8),%rdx
  7fe1e2:	movzwl (%r12),%r9d
  7fe1e7:	shl    $0x3,%r9d
  7fe1eb:	mov    %r9,%r10
  7fe1ee:	add    0x30(%rsp),%r10
  7fe1f3:	lea    0xe(%r12),%r9
  7fe1f8:	mov    %r10,0x80(%rax)
  7fe1ff:	movb   $0x1,0x88(%rax)
  7fe206:	jmp    7fdf7e <MVM_interp_run@@Base+0x1411e>
  7fe20b:	jmp    7fe25d <MVM_interp_run@@Base+0x143fd>
  7fe20d:	jmp    7fe25d <MVM_interp_run@@Base+0x143fd>
  7fe20f:	nop
  7fe210:	mov    0x1a8(%r15),%rax
  7fe217:	mov    0x48(%rax),%rcx
  7fe21b:	mov    0x50(%rax),%rax
  7fe21f:	movzwl 0x2(%r12),%edx
  7fe225:	movzwl (%rax,%rdx,2),%eax
  7fe229:	vmovsd (%rcx,%rax,8),%xmm0
  7fe22e:	mov    0x30(%rsp),%rax
  7fe233:	movzwl (%r12),%ecx
  7fe238:	vmovsd %xmm0,(%rax,%rcx,8)
  7fe23d:	mov    0x28(%rsp),%rax
  7fe242:	lea    0x4(%rax),%rcx
  7fe246:	add    $0x6,%rax
  7fe24a:	mov    %rax,%r12
  7fe24d:	movzwl (%rcx),%eax
  7fe250:	mov    %r12,0x28(%rsp)
  7fe255:	mov    %eax,%r13d
  7fe258:	jmp    *0x0(%rbp,%r13,8)
  7fe25d:	mov    0x1a8(%r15),%rax
  7fe264:	mov    0x48(%rax),%rcx
  7fe268:	mov    0x50(%rax),%rax
  7fe26c:	movzwl 0x2(%r12),%edx
  7fe272:	movzwl (%rax,%rdx,2),%eax
  7fe276:	mov    (%rcx,%rax,8),%rax
  7fe27a:	mov    0x30(%rsp),%rcx
  7fe27f:	movzwl (%r12),%edx
  7fe284:	mov    %rax,(%rcx,%rdx,8)
  7fe288:	mov    0x28(%rsp),%rax
  7fe28d:	lea    0x4(%rax),%rcx
  7fe291:	add    $0x6,%rax
  7fe295:	mov    %rax,%r12
  7fe298:	movzwl (%rcx),%eax
  7fe29b:	mov    %r12,0x28(%rsp)
  7fe2a0:	mov    %eax,%r13d
  7fe2a3:	jmp    *0x0(%rbp,%r13,8)
  7fe2a8:	mov    0x1a8(%r15),%rax
  7fe2af:	mov    0x68(%rax),%rax
  7fe2b3:	movzwl (%r12),%ecx
  7fe2b8:	mov    (%rax,%rcx,8),%rsi
  7fe2bc:	mov    %r15,%rdi
  7fe2bf:	vzeroupper
  7fe2c2:	call   9cfc60 <MVM_args_throw_named_unused_error@plt>
  7fe2c7:	mov    0x1a8(%r15),%rax
  7fe2ce:	mov    0x68(%rax),%rax
  7fe2d2:	movzwl 0x2(%r12),%ecx
  7fe2d8:	mov    (%rax,%rcx,8),%rax
  7fe2dc:	jmp    7fe27a <MVM_interp_run@@Base+0x1441a>
  7fe2de:	movzwl 0x2(%r12),%ebx
  7fe2e4:	cmpq   $0x0,0x40(%r15)
  7fe2e9:	je     7fe2f6 <MVM_interp_run@@Base+0x14496>
  7fe2eb:	mov    %r15,%rdi
  7fe2ee:	vzeroupper
  7fe2f1:	call   7ab6b0 <MVMP6str_get_str@@Base+0xf00>
  7fe2f6:	test   %bx,%bx
  7fe2f9:	je     800653 <MVM_interp_run@@Base+0x167f3>
  7fe2ff:	movzwl %bx,%eax
  7fe302:	mov    %eax,%r14d
  7fe305:	mov    0x30(%r15),%rax
  7fe309:	lea    (%r14,%rax,1),%rcx
  7fe30d:	cmp    0x38(%r15),%rcx
  7fe311:	jb     7fe339 <MVM_interp_run@@Base+0x144d9>
  7fe313:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fe320:	mov    %r15,%rdi
  7fe323:	vzeroupper
  7fe326:	call   7abab0 <MVMP6str_get_str@@Base+0x1300>
  7fe32b:	mov    0x30(%r15),%rax
  7fe32f:	lea    (%r14,%rax,1),%rcx
  7fe333:	cmp    0x38(%r15),%rcx
  7fe337:	jae    7fe320 <MVM_interp_run@@Base+0x144c0>
  7fe339:	mov    %rcx,0x30(%r15)
  7fe33d:	mov    0x1a8(%r15),%rcx
  7fe344:	mov    0x68(%rcx),%rcx
  7fe348:	movzwl 0x4(%r12),%edx
  7fe34e:	mov    (%rcx,%rdx,8),%rcx
  7fe352:	mov    %rcx,0x10(%rax)
  7fe356:	mov    %bx,0xe(%rax)
  7fe35a:	mov    (%r15),%ecx
  7fe35d:	mov    %ecx,0x8(%rax)
  7fe360:	jmp    7fd9e3 <MVM_interp_run@@Base+0x13b83>
  7fe365:	mov    0x30(%rsp),%rax
  7fe36a:	movzwl 0x2(%r12),%ecx
  7fe370:	mov    (%rax,%rcx,8),%rcx
  7fe374:	movzwl 0x4(%r12),%edx
  7fe37a:	mov    (%rcx,%rdx,1),%rcx
  7fe37e:	test   %rcx,%rcx
  7fe381:	je     7fe411 <MVM_interp_run@@Base+0x145b1>
  7fe387:	movzwl (%r12),%edx
  7fe38c:	mov    %rcx,(%rax,%rdx,8)
  7fe390:	mov    0x28(%rsp),%rax
  7fe395:	lea    0x6(%rax),%rcx
  7fe399:	add    $0x8,%rax
  7fe39d:	mov    %rax,%r12
  7fe3a0:	movzwl (%rcx),%eax
  7fe3a3:	mov    %r12,0x28(%rsp)
  7fe3a8:	mov    %eax,%r13d
  7fe3ab:	jmp    *0x0(%rbp,%r13,8)
  7fe3b0:	mov    0x38(%rsp),%rax
  7fe3b5:	mov    0x68(%rax),%rbx
  7fe3b9:	imul   $0x38,%r13,%r14
  7fe3bd:	mov    %r15,%rdi
  7fe3c0:	mov    %r12,%rsi
  7fe3c3:	vzeroupper
  7fe3c6:	call   *-0xdff0(%rbx,%r14,1)
  7fe3ce:	mov    0x28(%rsp),%rax
  7fe3d3:	cmp    %rax,%r12
  7fe3d6:	je     7fe3f0 <MVM_interp_run@@Base+0x14590>
  7fe3d8:	lea    0x2(%rax),%r12
  7fe3dc:	movzwl (%rax),%eax
  7fe3df:	mov    %r12,0x28(%rsp)
  7fe3e4:	mov    %eax,%r13d
  7fe3e7:	jmp    *0x0(%rbp,%r13,8)
  7fe3ec:	nopl   0x0(%rax)
  7fe3f0:	add    %r14,%rbx
  7fe3f3:	movzwl -0xdfe8(%rbx),%ecx
  7fe3fa:	add    %rcx,%rax
  7fe3fd:	lea    0x2(%rax),%r12
  7fe401:	movzwl (%rax),%eax
  7fe404:	mov    %r12,0x28(%rsp)
  7fe409:	mov    %eax,%r13d
  7fe40c:	jmp    *0x0(%rbp,%r13,8)
  7fe411:	mov    0x10(%r15),%rcx
  7fe415:	mov    0x708(%rcx),%rcx
  7fe41c:	movzwl (%r12),%edx
  7fe421:	mov    %rcx,(%rax,%rdx,8)
  7fe425:	mov    0x28(%rsp),%rax
  7fe42a:	lea    0x6(%rax),%rcx
  7fe42e:	add    $0x8,%rax
  7fe432:	mov    %rax,%r12
  7fe435:	movzwl (%rcx),%eax
  7fe438:	mov    %r12,0x28(%rsp)
  7fe43d:	mov    %eax,%r13d
  7fe440:	jmp    *0x0(%rbp,%r13,8)
  7fe445:	mov    0x30(%rsp),%rax
  7fe44a:	movzwl 0x2(%r12),%ecx
  7fe450:	mov    (%rax,%rcx,8),%rcx
  7fe454:	movzwl 0x4(%r12),%edx
  7fe45a:	mov    (%rcx,%rdx,1),%rcx
  7fe45e:	movzwl (%r12),%edx
  7fe463:	mov    %rcx,(%rax,%rdx,8)
  7fe467:	mov    0x28(%rsp),%rax
  7fe46c:	lea    0x6(%rax),%rcx
  7fe470:	add    $0x8,%rax
  7fe474:	mov    %rax,%r12
  7fe477:	movzwl (%rcx),%eax
  7fe47a:	mov    %r12,0x28(%rsp)
  7fe47f:	mov    %eax,%r13d
  7fe482:	jmp    *0x0(%rbp,%r13,8)
  7fe487:	mov    0x30(%rsp),%rax
  7fe48c:	movzwl 0x2(%r12),%ecx
  7fe492:	mov    (%rax,%rcx,8),%rcx
  7fe496:	movzwl 0x4(%r12),%edx
  7fe49c:	movslq (%rcx,%rdx,1),%rcx
  7fe4a0:	movzwl (%r12),%edx
  7fe4a5:	mov    %rcx,(%rax,%rdx,8)
  7fe4a9:	mov    0x28(%rsp),%rax
  7fe4ae:	lea    0x6(%rax),%rcx
  7fe4b2:	add    $0x8,%rax
  7fe4b6:	mov    %rax,%r12
  7fe4b9:	movzwl (%rcx),%eax
  7fe4bc:	mov    %r12,0x28(%rsp)
  7fe4c1:	mov    %eax,%r13d
  7fe4c4:	jmp    *0x0(%rbp,%r13,8)
  7fe4c9:	mov    0x30(%rsp),%rax
  7fe4ce:	movzwl 0x2(%r12),%ecx
  7fe4d4:	mov    (%rax,%rcx,8),%rcx
  7fe4d8:	movzwl 0x4(%r12),%edx
  7fe4de:	movswq (%rcx,%rdx,1),%rcx
  7fe4e3:	movzwl (%r12),%edx
  7fe4e8:	mov    %rcx,(%rax,%rdx,8)
  7fe4ec:	mov    0x28(%rsp),%rax
  7fe4f1:	lea    0x6(%rax),%rcx
  7fe4f5:	add    $0x8,%rax
  7fe4f9:	mov    %rax,%r12
  7fe4fc:	movzwl (%rcx),%eax
  7fe4ff:	mov    %r12,0x28(%rsp)
  7fe504:	mov    %eax,%r13d
  7fe507:	jmp    *0x0(%rbp,%r13,8)
  7fe50c:	mov    0x30(%rsp),%rax
  7fe511:	movzwl 0x2(%r12),%ecx
  7fe517:	mov    (%rax,%rcx,8),%rcx
  7fe51b:	movzwl 0x4(%r12),%edx
  7fe521:	movsbq (%rcx,%rdx,1),%rcx
  7fe526:	movzwl (%r12),%edx
  7fe52b:	mov    %rcx,(%rax,%rdx,8)
  7fe52f:	mov    0x28(%rsp),%rax
  7fe534:	lea    0x6(%rax),%rcx
  7fe538:	add    $0x8,%rax
  7fe53c:	mov    %rax,%r12
  7fe53f:	movzwl (%rcx),%eax
  7fe542:	mov    %r12,0x28(%rsp)
  7fe547:	mov    %eax,%r13d
  7fe54a:	jmp    *0x0(%rbp,%r13,8)
  7fe54f:	mov    0x30(%rsp),%rax
  7fe554:	movzwl 0x2(%r12),%ecx
  7fe55a:	mov    (%rax,%rcx,8),%rcx
  7fe55e:	movzwl 0x4(%r12),%edx
  7fe564:	mov    (%rcx,%rdx,1),%ecx
  7fe567:	movzwl (%r12),%edx
  7fe56c:	mov    %rcx,(%rax,%rdx,8)
  7fe570:	mov    0x28(%rsp),%rax
  7fe575:	lea    0x6(%rax),%rcx
  7fe579:	add    $0x8,%rax
  7fe57d:	mov    %rax,%r12
  7fe580:	movzwl (%rcx),%eax
  7fe583:	mov    %r12,0x28(%rsp)
  7fe588:	mov    %eax,%r13d
  7fe58b:	jmp    *0x0(%rbp,%r13,8)
  7fe590:	mov    0x30(%rsp),%rax
  7fe595:	movzwl 0x2(%r12),%ecx
  7fe59b:	mov    (%rax,%rcx,8),%rcx
  7fe59f:	movzwl 0x4(%r12),%edx
  7fe5a5:	movzwl (%rcx,%rdx,1),%ecx
  7fe5a9:	movzwl (%r12),%edx
  7fe5ae:	mov    %rcx,(%rax,%rdx,8)
  7fe5b2:	mov    0x28(%rsp),%rax
  7fe5b7:	lea    0x6(%rax),%rcx
  7fe5bb:	add    $0x8,%rax
  7fe5bf:	mov    %rax,%r12
  7fe5c2:	movzwl (%rcx),%eax
  7fe5c5:	mov    %r12,0x28(%rsp)
  7fe5ca:	mov    %eax,%r13d
  7fe5cd:	jmp    *0x0(%rbp,%r13,8)
  7fe5d2:	mov    0x30(%rsp),%rax
  7fe5d7:	movzwl 0x2(%r12),%ecx
  7fe5dd:	mov    (%rax,%rcx,8),%rcx
  7fe5e1:	movzwl 0x4(%r12),%edx
  7fe5e7:	movzbl (%rcx,%rdx,1),%ecx
  7fe5eb:	movzwl (%r12),%edx
  7fe5f0:	mov    %rcx,(%rax,%rdx,8)
  7fe5f4:	mov    0x28(%rsp),%rax
  7fe5f9:	lea    0x6(%rax),%rcx
  7fe5fd:	add    $0x8,%rax
  7fe601:	mov    %rax,%r12
  7fe604:	movzwl (%rcx),%eax
  7fe607:	mov    %r12,0x28(%rsp)
  7fe60c:	mov    %eax,%r13d
  7fe60f:	jmp    *0x0(%rbp,%r13,8)
  7fe614:	mov    0x30(%rsp),%rax
  7fe619:	movzwl 0x2(%r12),%ecx
  7fe61f:	mov    (%rax,%rcx,8),%rcx
  7fe623:	movzwl 0x4(%r12),%edx
  7fe629:	vmovsd (%rcx,%rdx,1),%xmm0
  7fe62e:	movzwl (%r12),%ecx
  7fe633:	vmovsd %xmm0,(%rax,%rcx,8)
  7fe638:	mov    0x28(%rsp),%rax
  7fe63d:	lea    0x6(%rax),%rcx
  7fe641:	add    $0x8,%rax
  7fe645:	mov    %rax,%r12
  7fe648:	movzwl (%rcx),%eax
  7fe64b:	mov    %r12,0x28(%rsp)
  7fe650:	mov    %eax,%r13d
  7fe653:	jmp    *0x0(%rbp,%r13,8)
  7fe658:	jmp    7fe445 <MVM_interp_run@@Base+0x145e5>
  7fe65d:	mov    0x30(%rsp),%rax
  7fe662:	movzwl (%r12),%ecx
  7fe667:	mov    (%rax,%rcx,8),%r13
  7fe66b:	movzwl 0x4(%r12),%ecx
  7fe671:	mov    (%rax,%rcx,8),%rbx
  7fe675:	test   %rbx,%rbx
  7fe678:	je     7fe6b0 <MVM_interp_run@@Base+0x14850>
  7fe67a:	movzbl 0xd(%r13),%eax
  7fe67f:	mov    %eax,%ecx
  7fe681:	and    $0x2,%cl
  7fe684:	je     7fe6b0 <MVM_interp_run@@Base+0x14850>
  7fe686:	movzbl 0xd(%rbx),%ecx
  7fe68a:	test   $0x2,%cl
  7fe68d:	jne    7fe6b0 <MVM_interp_run@@Base+0x14850>
  7fe68f:	test   $0x4,%al
  7fe691:	jne    7fe6aa <MVM_interp_run@@Base+0x1484a>
  7fe693:	mov    %r15,%rdi
  7fe696:	mov    %r13,%rsi
  7fe699:	vzeroupper
  7fe69c:	call   7aaea0 <MVMP6str_get_str@@Base+0x6f0>
  7fe6a1:	movzbl 0xd(%rbx),%ecx
  7fe6a5:	mov    0x28(%rsp),%r12
  7fe6aa:	or     $0x20,%cl
  7fe6ad:	mov    %cl,0xd(%rbx)
  7fe6b0:	movzwl 0x2(%r12),%eax
  7fe6b6:	mov    %rbx,0x0(%r13,%rax,1)
  7fe6bb:	lea    0x6(%r12),%rax
  7fe6c0:	add    $0x8,%r12
  7fe6c4:	movzwl (%rax),%eax
  7fe6c7:	mov    %r12,0x28(%rsp)
  7fe6cc:	mov    %eax,%r13d
  7fe6cf:	jmp    *0x0(%rbp,%r13,8)
  7fe6d4:	mov    0x30(%rsp),%rax
  7fe6d9:	movzwl (%r12),%ecx
  7fe6de:	mov    (%rax,%rcx,8),%rcx
  7fe6e2:	movzwl 0x4(%r12),%edx
  7fe6e8:	mov    (%rax,%rdx,8),%rax
  7fe6ec:	movzwl 0x2(%r12),%edx
  7fe6f2:	mov    %rax,(%rcx,%rdx,1)
  7fe6f6:	lea    0x6(%r12),%rax
  7fe6fb:	add    $0x8,%r12
  7fe6ff:	movzwl (%rax),%eax
  7fe702:	mov    %r12,0x28(%rsp)
  7fe707:	mov    %eax,%r13d
  7fe70a:	jmp    *0x0(%rbp,%r13,8)
  7fe70f:	mov    0x30(%rsp),%rax
  7fe714:	movzwl (%r12),%ecx
  7fe719:	mov    (%rax,%rcx,8),%rcx
  7fe71d:	movzwl 0x4(%r12),%edx
  7fe723:	mov    (%rax,%rdx,8),%eax
  7fe726:	movzwl 0x2(%r12),%edx
  7fe72c:	mov    %eax,(%rcx,%rdx,1)
  7fe72f:	lea    0x6(%r12),%rax
  7fe734:	add    $0x8,%r12
  7fe738:	movzwl (%rax),%eax
  7fe73b:	mov    %r12,0x28(%rsp)
  7fe740:	mov    %eax,%r13d
  7fe743:	jmp    *0x0(%rbp,%r13,8)
  7fe748:	mov    0x30(%rsp),%rax
  7fe74d:	movzwl (%r12),%ecx
  7fe752:	mov    (%rax,%rcx,8),%rcx
  7fe756:	movzwl 0x4(%r12),%edx
  7fe75c:	movzwl (%rax,%rdx,8),%eax
  7fe760:	movzwl 0x2(%r12),%edx
  7fe766:	mov    %ax,(%rcx,%rdx,1)
  7fe76a:	lea    0x6(%r12),%rax
  7fe76f:	add    $0x8,%r12
  7fe773:	movzwl (%rax),%eax
  7fe776:	mov    %r12,0x28(%rsp)
  7fe77b:	mov    %eax,%r13d
  7fe77e:	jmp    *0x0(%rbp,%r13,8)
  7fe783:	mov    0x30(%rsp),%rax
  7fe788:	movzwl (%r12),%ecx
  7fe78d:	mov    (%rax,%rcx,8),%rcx
  7fe791:	movzwl 0x4(%r12),%edx
  7fe797:	movzbl (%rax,%rdx,8),%eax
  7fe79b:	movzwl 0x2(%r12),%edx
  7fe7a1:	mov    %al,(%rcx,%rdx,1)
  7fe7a4:	mov    0x28(%rsp),%rax
  7fe7a9:	lea    0x6(%rax),%rcx
  7fe7ad:	add    $0x8,%rax
  7fe7b1:	mov    %rax,%r12
  7fe7b4:	movzwl (%rcx),%eax
  7fe7b7:	mov    %r12,0x28(%rsp)
  7fe7bc:	mov    %eax,%r13d
  7fe7bf:	jmp    *0x0(%rbp,%r13,8)
  7fe7c4:	mov    0x30(%rsp),%rax
  7fe7c9:	movzwl (%r12),%ecx
  7fe7ce:	mov    (%rax,%rcx,8),%rcx
  7fe7d2:	movzwl 0x4(%r12),%edx
  7fe7d8:	vmovsd (%rax,%rdx,8),%xmm0
  7fe7dd:	movzwl 0x2(%r12),%eax
  7fe7e3:	vmovsd %xmm0,(%rcx,%rax,1)
  7fe7e8:	lea    0x6(%r12),%rax
  7fe7ed:	add    $0x8,%r12
  7fe7f1:	movzwl (%rax),%eax
  7fe7f4:	mov    %r12,0x28(%rsp)
  7fe7f9:	mov    %eax,%r13d
  7fe7fc:	jmp    *0x0(%rbp,%r13,8)
  7fe801:	jmp    7fe6d4 <MVM_interp_run@@Base+0x14874>
  7fe806:	mov    0x30(%rsp),%rax
  7fe80b:	movzwl 0x2(%r12),%ecx
  7fe811:	mov    (%rax,%rcx,8),%rcx
  7fe815:	mov    0x18(%rcx),%rdx
  7fe819:	add    $0x18,%rcx
  7fe81d:	test   %rdx,%rdx
  7fe820:	cmovne %rdx,%rcx
  7fe824:	movzwl 0x4(%r12),%edx
  7fe82a:	mov    (%rcx,%rdx,1),%rcx
  7fe82e:	test   %rcx,%rcx
  7fe831:	jne    7fe387 <MVM_interp_run@@Base+0x14527>
  7fe837:	jmp    7fe411 <MVM_interp_run@@Base+0x145b1>
  7fe83c:	mov    0x30(%rsp),%rax
  7fe841:	movzwl 0x2(%r12),%ecx
  7fe847:	mov    (%rax,%rcx,8),%rsi
  7fe84b:	lea    0x18(%rsi),%rbx
  7fe84f:	mov    0x18(%rsi),%rcx
  7fe853:	test   %rcx,%rcx
  7fe856:	cmovne %rcx,%rbx
  7fe85a:	movzwl 0x4(%r12),%ecx
  7fe860:	mov    (%rbx,%rcx,1),%rdx
  7fe864:	test   %rdx,%rdx
  7fe867:	jne    7fe8ce <MVM_interp_run@@Base+0x14a6e>
  7fe869:	mov    0x1a8(%r15),%rdx
  7fe870:	mov    0x68(%rdx),%rdx
  7fe874:	movzwl 0x6(%r12),%edi
  7fe87a:	mov    (%rdx,%rdi,8),%r14
  7fe87e:	test   %r14,%r14
  7fe881:	je     7fe8c7 <MVM_interp_run@@Base+0x14a67>
  7fe883:	movzbl 0xd(%rsi),%edx
  7fe887:	mov    %edx,%edi
  7fe889:	and    $0x2,%dil
  7fe88d:	je     7fe8c7 <MVM_interp_run@@Base+0x14a67>
  7fe88f:	movzbl 0xd(%r14),%edi
  7fe894:	test   $0x2,%dil
  7fe898:	jne    7fe8c7 <MVM_interp_run@@Base+0x14a67>
  7fe89a:	test   $0x4,%dl
  7fe89d:	jne    7fe8b9 <MVM_interp_run@@Base+0x14a59>
  7fe89f:	mov    %r15,%rdi
  7fe8a2:	vzeroupper
  7fe8a5:	call   7aaea0 <MVMP6str_get_str@@Base+0x6f0>
  7fe8aa:	movzbl 0xd(%r14),%edi
  7fe8af:	mov    0x28(%rsp),%r12
  7fe8b4:	mov    0x30(%rsp),%rax
  7fe8b9:	or     $0x20,%dil
  7fe8bd:	mov    %dil,0xd(%r14)
  7fe8c1:	movzwl 0x4(%r12),%ecx
  7fe8c7:	mov    %r14,(%rbx,%rcx,1)
  7fe8cb:	mov    %r14,%rdx
  7fe8ce:	movzwl (%r12),%ecx
  7fe8d3:	mov    %rdx,(%rax,%rcx,8)
  7fe8d7:	mov    0x28(%rsp),%rax
  7fe8dc:	lea    0x8(%rax),%rcx
  7fe8e0:	add    $0xa,%rax
  7fe8e4:	mov    %rax,%r12
  7fe8e7:	movzwl (%rcx),%eax
  7fe8ea:	mov    %r12,0x28(%rsp)
  7fe8ef:	mov    %eax,%r13d
  7fe8f2:	jmp    *0x0(%rbp,%r13,8)
  7fe8f7:	mov    0x30(%rsp),%rax
  7fe8fc:	movzwl 0x2(%r12),%ecx
  7fe902:	mov    (%rax,%rcx,8),%rcx
  7fe906:	mov    0x18(%rcx),%rdx
  7fe90a:	add    $0x18,%rcx
  7fe90e:	test   %rdx,%rdx
  7fe911:	cmovne %rdx,%rcx
  7fe915:	movzwl 0x4(%r12),%edx
  7fe91b:	mov    (%rcx,%rdx,1),%rcx
  7fe91f:	test   %rcx,%rcx
  7fe922:	jne    7fe9ba <MVM_interp_run@@Base+0x14b5a>
  7fe928:	mov    0x1a8(%r15),%rax
  7fe92f:	mov    0x68(%rax),%rax
  7fe933:	movzwl 0x6(%r12),%ecx
  7fe939:	mov    (%rax,%rcx,8),%rsi
  7fe93d:	mov    %r15,%rdi
  7fe940:	vzeroupper
  7fe943:	call   9d03c0 <MVM_repr_clone@plt>
  7fe948:	mov    0x30(%rsp),%rdx
  7fe94d:	mov    0x28(%rsp),%rcx
  7fe952:	movzwl 0x2(%rcx),%esi
  7fe956:	mov    (%rdx,%rsi,8),%rsi
  7fe95a:	lea    0x18(%rsi),%r14
  7fe95e:	mov    0x18(%rsi),%rdi
  7fe962:	test   %rdi,%rdi
  7fe965:	cmovne %rdi,%r14
  7fe969:	test   %rax,%rax
  7fe96c:	mov    %rax,%rbx
  7fe96f:	je     7fe9a9 <MVM_interp_run@@Base+0x14b49>
  7fe971:	movzbl 0xd(%rsi),%eax
  7fe975:	mov    %eax,%edi
  7fe977:	and    $0x2,%dil
  7fe97b:	je     7fe9a9 <MVM_interp_run@@Base+0x14b49>
  7fe97d:	movzbl 0xd(%rbx),%edi
  7fe981:	test   $0x2,%dil
  7fe985:	jne    7fe9a9 <MVM_interp_run@@Base+0x14b49>
  7fe987:	test   $0x4,%al
  7fe989:	jne    7fe9a1 <MVM_interp_run@@Base+0x14b41>
  7fe98b:	mov    %r15,%rdi
  7fe98e:	call   7aaea0 <MVMP6str_get_str@@Base+0x6f0>
  7fe993:	movzbl 0xd(%rbx),%edi
  7fe997:	mov    0x28(%rsp),%rcx
  7fe99c:	mov    0x30(%rsp),%rdx
  7fe9a1:	or     $0x20,%dil
  7fe9a5:	mov    %dil,0xd(%rbx)
  7fe9a9:	movzwl 0x4(%rcx),%eax
  7fe9ad:	mov    %rbx,(%r14,%rax,1)
  7fe9b1:	mov    %rcx,%r12
  7fe9b4:	mov    %rdx,%rax
  7fe9b7:	mov    %rbx,%rcx
  7fe9ba:	movzwl (%r12),%edx
  7fe9bf:	mov    %rcx,(%rax,%rdx,8)
  7fe9c3:	mov    0x28(%rsp),%rax
  7fe9c8:	lea    0x8(%rax),%rcx
  7fe9cc:	add    $0xa,%rax
  7fe9d0:	mov    %rax,%r12
  7fe9d3:	movzwl (%rcx),%eax
  7fe9d6:	mov    %r12,0x28(%rsp)
  7fe9db:	mov    %eax,%r13d
  7fe9de:	jmp    *0x0(%rbp,%r13,8)
  7fe9e3:	jmp    7fea08 <MVM_interp_run@@Base+0x14ba8>
  7fe9e5:	mov    0x30(%rsp),%rax
  7fe9ea:	movzwl 0x2(%r12),%ecx
  7fe9f0:	mov    (%rax,%rcx,8),%rcx
  7fe9f4:	mov    0x18(%rcx),%rdx
  7fe9f8:	add    $0x18,%rcx
  7fe9fc:	test   %rdx,%rdx
  7fe9ff:	cmovne %rdx,%rcx
  7fea03:	jmp    7fe623 <MVM_interp_run@@Base+0x147c3>
  7fea08:	mov    0x30(%rsp),%rax
  7fea0d:	movzwl 0x2(%r12),%ecx
  7fea13:	mov    (%rax,%rcx,8),%rcx
  7fea17:	mov    0x18(%rcx),%rdx
  7fea1b:	add    $0x18,%rcx
  7fea1f:	test   %rdx,%rdx
  7fea22:	cmovne %rdx,%rcx
  7fea26:	jmp    7fe454 <MVM_interp_run@@Base+0x145f4>
  7fea2b:	mov    0x30(%rsp),%rax
  7fea30:	movzwl 0x2(%r12),%ecx
  7fea36:	mov    (%rax,%rcx,8),%rcx
  7fea3a:	mov    0x18(%rcx),%rdx
  7fea3e:	add    $0x18,%rcx
  7fea42:	test   %rdx,%rdx
  7fea45:	cmovne %rdx,%rcx
  7fea49:	movzwl 0x4(%r12),%edx
  7fea4f:	mov    (%rcx,%rdx,1),%rcx
  7fea53:	mov    %rcx,0x3c0(%rsp)
  7fea5b:	cmp    $0xffffffff,%ecx
  7fea5e:	jne    7fea8d <MVM_interp_run@@Base+0x14c2d>
  7fea60:	sar    $0x20,%rcx
  7fea64:	movzwl (%r12),%edx
  7fea69:	mov    %rcx,(%rax,%rdx,8)
  7fea6d:	mov    0x28(%rsp),%rax
  7fea72:	lea    0x6(%rax),%rcx
  7fea76:	add    $0x8,%rax
  7fea7a:	mov    %rax,%r12
  7fea7d:	movzwl (%rcx),%eax
  7fea80:	mov    %r12,0x28(%rsp)
  7fea85:	mov    %eax,%r13d
  7fea88:	jmp    *0x0(%rbp,%r13,8)
  7fea8d:	lea    0x3c0(%rsp),%rsi
  7fea95:	mov    %r15,%rdi
  7fea98:	vzeroupper
  7fea9b:	call   9d0e00 <MVM_p6bigint_get_int64@plt>
  7feaa0:	mov    %rax,%rcx
  7feaa3:	mov    0x30(%rsp),%rax
  7feaa8:	mov    0x28(%rsp),%r12
  7feaad:	movzwl (%r12),%edx
  7feab2:	mov    %rcx,(%rax,%rdx,8)
  7feab6:	mov    0x28(%rsp),%rax
  7feabb:	lea    0x6(%rax),%rcx
  7feabf:	add    $0x8,%rax
  7feac3:	mov    %rax,%r12
  7feac6:	movzwl (%rcx),%eax
  7feac9:	mov    %r12,0x28(%rsp)
  7feace:	mov    %eax,%r13d
  7fead1:	jmp    *0x0(%rbp,%r13,8)
  7fead6:	mov    0x30(%rsp),%rax
  7feadb:	movzwl 0x2(%r12),%ecx
  7feae1:	mov    (%rax,%rcx,8),%rcx
  7feae5:	mov    0x18(%rcx),%rdx
  7feae9:	add    $0x18,%rcx
  7feaed:	test   %rdx,%rdx
  7feaf0:	cmovne %rdx,%rcx
  7feaf4:	movzwl 0x4(%r12),%edx
  7feafa:	mov    (%rcx,%rdx,1),%rcx
  7feafe:	mov    %rcx,0x3b8(%rsp)
  7feb06:	cmp    $0xffffffff,%ecx
  7feb09:	jne    7feb38 <MVM_interp_run@@Base+0x14cd8>
  7feb0b:	sar    $0x20,%rcx
  7feb0f:	movzwl (%r12),%edx
  7feb14:	mov    %rcx,(%rax,%rdx,8)
  7feb18:	mov    0x28(%rsp),%rax
  7feb1d:	lea    0x6(%rax),%rcx
  7feb21:	add    $0x8,%rax
  7feb25:	mov    %rax,%r12
  7feb28:	movzwl (%rcx),%eax
  7feb2b:	mov    %r12,0x28(%rsp)
  7feb30:	mov    %eax,%r13d
  7feb33:	jmp    *0x0(%rbp,%r13,8)
  7feb38:	mov    0x3b8(%rsp),%r14
  7feb40:	cmp    $0xffffffff,%r14d
  7feb44:	jne    7feb76 <MVM_interp_run@@Base+0x14d16>
  7feb46:	sar    $0x20,%r14
  7feb4a:	mov    %r14,%rcx
  7feb4d:	movzwl (%r12),%edx
  7feb52:	mov    %rcx,(%rax,%rdx,8)
  7feb56:	mov    0x28(%rsp),%rax
  7feb5b:	lea    0x6(%rax),%rcx
  7feb5f:	add    $0x8,%rax
  7feb63:	mov    %rax,%r12
  7feb66:	movzwl (%rcx),%eax
  7feb69:	mov    %r12,0x28(%rsp)
  7feb6e:	mov    %eax,%r13d
  7feb71:	jmp    *0x0(%rbp,%r13,8)
  7feb76:	cmpl   $0x1,0x8(%r14)
  7feb7b:	je     7febde <MVM_interp_run@@Base+0x14d7e>
  7feb7d:	mov    %r14,%rdi
  7feb80:	vzeroupper
  7feb83:	call   9cf060 <mp_count_bits@plt>
  7feb88:	cmp    $0x41,%eax
  7feb8b:	jge    7febcb <MVM_interp_run@@Base+0x14d6b>
  7feb8d:	mov    %r14,%rdi
  7feb90:	call   9cf150 <mp_get_mag_u64@plt>
  7feb95:	mov    %rax,%rcx
  7feb98:	mov    0x30(%rsp),%rax
  7feb9d:	mov    0x28(%rsp),%r12
  7feba2:	movzwl (%r12),%edx
  7feba7:	mov    %rcx,(%rax,%rdx,8)
  7febab:	mov    0x28(%rsp),%rax
  7febb0:	lea    0x6(%rax),%rcx
  7febb4:	add    $0x8,%rax
  7febb8:	mov    %rax,%r12
  7febbb:	movzwl (%rcx),%eax
  7febbe:	mov    %r12,0x28(%rsp)
  7febc3:	mov    %eax,%r13d
  7febc6:	jmp    *0x0(%rbp,%r13,8)
  7febcb:	mov    %eax,%edx
  7febcd:	lea    -0x473469(%rip),%rsi        # 38b76b <MVM_running_threads_context@@Base+0x34b743>
  7febd4:	xor    %eax,%eax
  7febd6:	mov    %r15,%rdi
  7febd9:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7febde:	lea    -0x5aee8a(%rip),%rsi        # 24fd5b <MVM_running_threads_context@@Base+0x20fd33>
  7febe5:	xor    %eax,%eax
  7febe7:	mov    %r15,%rdi
  7febea:	vzeroupper
  7febed:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7febf2:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7fec00:	mov    0x30(%rsp),%rax
  7fec05:	movzwl (%r12),%ecx
  7fec0a:	mov    (%rax,%rcx,8),%rsi
  7fec0e:	movzwl 0x4(%r12),%ecx
  7fec14:	mov    (%rax,%rcx,8),%rbx
  7fec18:	lea    0x18(%rsi),%r14
  7fec1c:	mov    0x18(%rsi),%rax
  7fec20:	test   %rax,%rax
  7fec23:	cmovne %rax,%r14
  7fec27:	test   %rbx,%rbx
  7fec2a:	je     7fec5e <MVM_interp_run@@Base+0x14dfe>
  7fec2c:	movzbl 0xd(%rsi),%eax
  7fec30:	mov    %eax,%ecx
  7fec32:	and    $0x2,%cl
  7fec35:	je     7fec5e <MVM_interp_run@@Base+0x14dfe>
  7fec37:	movzbl 0xd(%rbx),%ecx
  7fec3b:	test   $0x2,%cl
  7fec3e:	jne    7fec5e <MVM_interp_run@@Base+0x14dfe>
  7fec40:	test   $0x4,%al
  7fec42:	jne    7fec58 <MVM_interp_run@@Base+0x14df8>
  7fec44:	mov    %r15,%rdi
  7fec47:	vzeroupper
  7fec4a:	call   7aaea0 <MVMP6str_get_str@@Base+0x6f0>
  7fec4f:	movzbl 0xd(%rbx),%ecx
  7fec53:	mov    0x28(%rsp),%r12
  7fec58:	or     $0x20,%cl
  7fec5b:	mov    %cl,0xd(%rbx)
  7fec5e:	movzwl 0x2(%r12),%eax
  7fec64:	mov    %rbx,(%r14,%rax,1)
  7fec68:	lea    0x6(%r12),%rax
  7fec6d:	add    $0x8,%r12
  7fec71:	movzwl (%rax),%eax
  7fec74:	mov    %r12,0x28(%rsp)
  7fec79:	mov    %eax,%r13d
  7fec7c:	jmp    *0x0(%rbp,%r13,8)
  7fec81:	mov    0x30(%rsp),%rax
  7fec86:	movzwl (%r12),%ecx
  7fec8b:	mov    (%rax,%rcx,8),%rcx
  7fec8f:	mov    0x18(%rcx),%rdx
  7fec93:	add    $0x18,%rcx
  7fec97:	test   %rdx,%rdx
  7fec9a:	cmovne %rdx,%rcx
  7fec9e:	movzwl 0x4(%r12),%edx
  7feca4:	mov    (%rax,%rdx,8),%rax
  7feca8:	movzwl 0x2(%r12),%edx
  7fecae:	mov    %rax,(%rcx,%rdx,1)
  7fecb2:	lea    0x6(%r12),%rax
  7fecb7:	add    $0x8,%r12
  7fecbb:	movzwl (%rax),%eax
  7fecbe:	mov    %r12,0x28(%rsp)
  7fecc3:	mov    %eax,%r13d
  7fecc6:	jmp    *0x0(%rbp,%r13,8)
  7feccb:	mov    0x30(%rsp),%rax
  7fecd0:	movzwl (%r12),%ecx
  7fecd5:	mov    (%rax,%rcx,8),%rcx
  7fecd9:	mov    0x18(%rcx),%rdx
  7fecdd:	add    $0x18,%rcx
  7fece1:	test   %rdx,%rdx
  7fece4:	cmovne %rdx,%rcx
  7fece8:	movzwl 0x4(%r12),%edx
  7fecee:	vmovsd (%rax,%rdx,8),%xmm0
  7fecf3:	movzwl 0x2(%r12),%eax
  7fecf9:	vmovsd %xmm0,(%rcx,%rax,1)
  7fecfe:	lea    0x6(%r12),%rax
  7fed03:	add    $0x8,%r12
  7fed07:	movzwl (%rax),%eax
  7fed0a:	mov    %r12,0x28(%rsp)
  7fed0f:	mov    %eax,%r13d
  7fed12:	jmp    *0x0(%rbp,%r13,8)
  7fed17:	nopw   0x0(%rax,%rax,1)
  7fed20:	mov    0x30(%rsp),%rax
  7fed25:	movzwl (%r12),%ecx
  7fed2a:	mov    (%rax,%rcx,8),%rsi
  7fed2e:	lea    0x18(%rsi),%rbx
  7fed32:	mov    0x18(%rsi),%rcx
  7fed36:	test   %rcx,%rcx
  7fed39:	cmovne %rcx,%rbx
  7fed3d:	movzwl 0x4(%r12),%ecx
  7fed43:	mov    (%rax,%rcx,8),%r14
  7fed47:	test   %r14,%r14
  7fed4a:	je     7fed81 <MVM_interp_run@@Base+0x14f21>
  7fed4c:	movzbl 0xd(%rsi),%eax
  7fed50:	mov    %eax,%ecx
  7fed52:	and    $0x2,%cl
  7fed55:	je     7fed81 <MVM_interp_run@@Base+0x14f21>
  7fed57:	movzbl 0xd(%r14),%ecx
  7fed5c:	test   $0x2,%cl
  7fed5f:	jne    7fed81 <MVM_interp_run@@Base+0x14f21>
  7fed61:	test   $0x4,%al
  7fed63:	jne    7fed7a <MVM_interp_run@@Base+0x14f1a>
  7fed65:	mov    %r15,%rdi
  7fed68:	vzeroupper
  7fed6b:	call   7aaea0 <MVMP6str_get_str@@Base+0x6f0>
  7fed70:	movzbl 0xd(%r14),%ecx
  7fed75:	mov    0x28(%rsp),%r12
  7fed7a:	or     $0x20,%cl
  7fed7d:	mov    %cl,0xd(%r14)
  7fed81:	movzwl 0x2(%r12),%eax
  7fed87:	mov    %r14,(%rbx,%rax,1)
  7fed8b:	lea    0x6(%r12),%rax
  7fed90:	add    $0x8,%r12
  7fed94:	movzwl (%rax),%eax
  7fed97:	mov    %r12,0x28(%rsp)
  7fed9c:	mov    %eax,%r13d
  7fed9f:	jmp    *0x0(%rbp,%r13,8)
  7feda4:	mov    0x30(%rsp),%rax
  7feda9:	movzwl 0x2(%r12),%ecx
  7fedaf:	mov    (%rax,%rcx,8),%rcx
  7fedb3:	mov    0x18(%rcx),%rdx
  7fedb7:	add    $0x18,%rcx
  7fedbb:	test   %rdx,%rdx
  7fedbe:	cmovne %rdx,%rcx
  7fedc2:	jmp    7fe496 <MVM_interp_run@@Base+0x14636>
  7fedc7:	mov    0x30(%rsp),%rax
  7fedcc:	movzwl 0x2(%r12),%ecx
  7fedd2:	mov    (%rax,%rcx,8),%rcx
  7fedd6:	mov    0x18(%rcx),%rdx
  7fedda:	add    $0x18,%rcx
  7fedde:	test   %rdx,%rdx
  7fede1:	cmovne %rdx,%rcx
  7fede5:	jmp    7fe55e <MVM_interp_run@@Base+0x146fe>
  7fedea:	mov    0x30(%rsp),%rax
  7fedef:	movzwl (%r12),%ecx
  7fedf4:	mov    (%rax,%rcx,8),%rcx
  7fedf8:	mov    0x18(%rcx),%rdx
  7fedfc:	add    $0x18,%rcx
  7fee00:	test   %rdx,%rdx
  7fee03:	cmovne %rdx,%rcx
  7fee07:	movzwl 0x4(%r12),%edx
  7fee0d:	mov    (%rax,%rdx,8),%eax
  7fee10:	movzwl 0x2(%r12),%edx
  7fee16:	mov    %eax,(%rcx,%rdx,1)
  7fee19:	lea    0x6(%r12),%rax
  7fee1e:	add    $0x8,%r12
  7fee22:	movzwl (%rax),%eax
  7fee25:	mov    %r12,0x28(%rsp)
  7fee2a:	mov    %eax,%r13d
  7fee2d:	jmp    *0x0(%rbp,%r13,8)
  7fee32:	mov    0x30(%rsp),%rax
  7fee37:	movzwl 0x2(%r12),%ecx
  7fee3d:	mov    (%rax,%rcx,8),%r13
  7fee41:	movzwl 0x4(%r12),%ecx
  7fee47:	mov    0x0(%r13,%rcx,1),%rdx
  7fee4c:	test   %rdx,%rdx
  7fee4f:	jne    7fe8ce <MVM_interp_run@@Base+0x14a6e>
  7fee55:	mov    0x1a8(%r15),%rdx
  7fee5c:	mov    0x68(%rdx),%rdx
  7fee60:	movzwl 0x6(%r12),%esi
  7fee66:	mov    (%rdx,%rsi,8),%rbx
  7fee6a:	test   %rbx,%rbx
  7fee6d:	je     7feeb5 <MVM_interp_run@@Base+0x15055>
  7fee6f:	movzbl 0xd(%r13),%edx
  7fee74:	mov    %edx,%esi
  7fee76:	and    $0x2,%sil
  7fee7a:	je     7feeb5 <MVM_interp_run@@Base+0x15055>
  7fee7c:	movzbl 0xd(%rbx),%esi
  7fee80:	test   $0x2,%sil
  7fee84:	jne    7feeb5 <MVM_interp_run@@Base+0x15055>
  7fee86:	test   $0x4,%dl
  7fee89:	jne    7feea7 <MVM_interp_run@@Base+0x15047>
  7fee8b:	mov    %r15,%rdi
  7fee8e:	mov    %r13,%rsi
  7fee91:	vzeroupper
  7fee94:	call   7aaea0 <MVMP6str_get_str@@Base+0x6f0>
  7fee99:	movzbl 0xd(%rbx),%esi
  7fee9d:	mov    0x28(%rsp),%r12
  7feea2:	mov    0x30(%rsp),%rax
  7feea7:	or     $0x20,%sil
  7feeab:	mov    %sil,0xd(%rbx)
  7feeaf:	movzwl 0x4(%r12),%ecx
  7feeb5:	mov    %rbx,0x0(%r13,%rcx,1)
  7feeba:	mov    %rbx,%rdx
  7feebd:	jmp    7fe8ce <MVM_interp_run@@Base+0x14a6e>
  7feec2:	mov    0x30(%rsp),%rax
  7feec7:	movzwl 0x2(%r12),%ecx
  7feecd:	mov    (%rax,%rcx,8),%rcx
  7feed1:	movzwl 0x4(%r12),%edx
  7feed7:	mov    (%rcx,%rdx,1),%rcx
  7feedb:	test   %rcx,%rcx
  7feede:	jne    7fe9ba <MVM_interp_run@@Base+0x14b5a>
  7feee4:	mov    0x1a8(%r15),%rax
  7feeeb:	mov    0x68(%rax),%rax
  7feeef:	movzwl 0x6(%r12),%ecx
  7feef5:	mov    (%rax,%rcx,8),%rsi
  7feef9:	mov    %r15,%rdi
  7feefc:	vzeroupper
  7feeff:	call   9d03c0 <MVM_repr_clone@plt>
  7fef04:	mov    0x30(%rsp),%rdx
  7fef09:	mov    0x28(%rsp),%rcx
  7fef0e:	movzwl 0x2(%rcx),%esi
  7fef12:	mov    (%rdx,%rsi,8),%r12
  7fef16:	test   %rax,%rax
  7fef19:	mov    %rax,%rbx
  7fef1c:	je     7fef5b <MVM_interp_run@@Base+0x150fb>
  7fef1e:	movzbl 0xd(%r12),%eax
  7fef24:	mov    %eax,%esi
  7fef26:	and    $0x2,%sil
  7fef2a:	je     7fef5b <MVM_interp_run@@Base+0x150fb>
  7fef2c:	movzbl 0xd(%rbx),%esi
  7fef30:	test   $0x2,%sil
  7fef34:	jne    7fef5b <MVM_interp_run@@Base+0x150fb>
  7fef36:	test   $0x4,%al
  7fef38:	jne    7fef53 <MVM_interp_run@@Base+0x150f3>
  7fef3a:	mov    %r15,%rdi
  7fef3d:	mov    %r12,%rsi
  7fef40:	call   7aaea0 <MVMP6str_get_str@@Base+0x6f0>
  7fef45:	movzbl 0xd(%rbx),%esi
  7fef49:	mov    0x28(%rsp),%rcx
  7fef4e:	mov    0x30(%rsp),%rdx
  7fef53:	or     $0x20,%sil
  7fef57:	mov    %sil,0xd(%rbx)
  7fef5b:	movzwl 0x4(%rcx),%eax
  7fef5f:	mov    %rbx,(%r12,%rax,1)
  7fef63:	jmp    7fe9b1 <MVM_interp_run@@Base+0x14b51>
  7fef68:	movzwl 0x2(%r12),%ebx
  7fef6e:	cmpq   $0x0,0x40(%r15)
  7fef73:	je     7fef80 <MVM_interp_run@@Base+0x15120>
  7fef75:	mov    %r15,%rdi
  7fef78:	vzeroupper
  7fef7b:	call   7ab6b0 <MVMP6str_get_str@@Base+0xf00>
  7fef80:	test   %bx,%bx
  7fef83:	je     800653 <MVM_interp_run@@Base+0x167f3>
  7fef89:	movzwl %bx,%eax
  7fef8c:	mov    %eax,%r14d
  7fef8f:	mov    0x30(%r15),%rax
  7fef93:	lea    (%r14,%rax,1),%rcx
  7fef97:	cmp    0x38(%r15),%rcx
  7fef9b:	jb     7fefb9 <MVM_interp_run@@Base+0x15159>
  7fef9d:	nopl   (%rax)
  7fefa0:	mov    %r15,%rdi
  7fefa3:	vzeroupper
  7fefa6:	call   7abab0 <MVMP6str_get_str@@Base+0x1300>
  7fefab:	mov    0x30(%r15),%rax
  7fefaf:	lea    (%r14,%rax,1),%rcx
  7fefb3:	cmp    0x38(%r15),%rcx
  7fefb7:	jae    7fefa0 <MVM_interp_run@@Base+0x15140>
  7fefb9:	mov    %rcx,0x30(%r15)
  7fefbd:	mov    0x1a8(%r15),%rcx
  7fefc4:	mov    0x68(%rcx),%rcx
  7fefc8:	movzwl 0x4(%r12),%edx
  7fefce:	mov    (%rcx,%rdx,8),%rcx
  7fefd2:	mov    %rcx,0x10(%rax)
  7fefd6:	mov    %bx,0xe(%rax)
  7fefda:	mov    (%r15),%ecx
  7fefdd:	mov    %ecx,0x8(%rax)
  7fefe0:	mov    0x30(%rsp),%rcx
  7fefe5:	mov    0x28(%rsp),%rdx
  7fefea:	movzwl 0x8(%rdx),%esi
  7fefee:	mov    (%rcx,%rsi,8),%rsi
  7feff2:	movzwl 0x6(%rdx),%edi
  7feff6:	mov    %rsi,(%rax,%rdi,1)
  7feffa:	movzwl (%rdx),%edx
  7feffd:	mov    %rax,(%rcx,%rdx,8)
  7ff001:	mov    0x28(%rsp),%rax
  7ff006:	lea    0xa(%rax),%rcx
  7ff00a:	add    $0xc,%rax
  7ff00e:	mov    %rax,%r12
  7ff011:	movzwl (%rcx),%eax
  7ff014:	mov    %r12,0x28(%rsp)
  7ff019:	mov    %eax,%r13d
  7ff01c:	jmp    *0x0(%rbp,%r13,8)
  7ff021:	movzwl 0x2(%r12),%ebx
  7ff027:	cmpq   $0x0,0x40(%r15)
  7ff02c:	je     7ff039 <MVM_interp_run@@Base+0x151d9>
  7ff02e:	mov    %r15,%rdi
  7ff031:	vzeroupper
  7ff034:	call   7ab6b0 <MVMP6str_get_str@@Base+0xf00>
  7ff039:	test   %bx,%bx
  7ff03c:	je     800653 <MVM_interp_run@@Base+0x167f3>
  7ff042:	movzwl %bx,%eax
  7ff045:	mov    %eax,%r14d
  7ff048:	mov    0x30(%r15),%rax
  7ff04c:	lea    (%r14,%rax,1),%rcx
  7ff050:	cmp    0x38(%r15),%rcx
  7ff054:	jb     7fefb9 <MVM_interp_run@@Base+0x15159>
  7ff05a:	nopw   0x0(%rax,%rax,1)
  7ff060:	mov    %r15,%rdi
  7ff063:	vzeroupper
  7ff066:	call   7abab0 <MVMP6str_get_str@@Base+0x1300>
  7ff06b:	mov    0x30(%r15),%rax
  7ff06f:	lea    (%r14,%rax,1),%rcx
  7ff073:	cmp    0x38(%r15),%rcx
  7ff077:	jae    7ff060 <MVM_interp_run@@Base+0x15200>
  7ff079:	jmp    7fefb9 <MVM_interp_run@@Base+0x15159>
  7ff07e:	xchg   %ax,%ax
  7ff080:	movzwl 0x2(%r12),%ebp
  7ff086:	cmpq   $0x0,0x40(%r15)
  7ff08b:	je     7ff098 <MVM_interp_run@@Base+0x15238>
  7ff08d:	mov    %r15,%rdi
  7ff090:	vzeroupper
  7ff093:	call   7ab6b0 <MVMP6str_get_str@@Base+0xf00>
  7ff098:	test   %bp,%bp
  7ff09b:	je     800653 <MVM_interp_run@@Base+0x167f3>
  7ff0a1:	movzwl %bp,%eax
  7ff0a4:	mov    %eax,%ebx
  7ff0a6:	mov    0x30(%r15),%rax
  7ff0aa:	lea    (%rbx,%rax,1),%rcx
  7ff0ae:	cmp    0x38(%r15),%rcx
  7ff0b2:	jb     7ff0d9 <MVM_interp_run@@Base+0x15279>
  7ff0b4:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ff0c0:	mov    %r15,%rdi
  7ff0c3:	vzeroupper
  7ff0c6:	call   7abab0 <MVMP6str_get_str@@Base+0x1300>
  7ff0cb:	mov    0x30(%r15),%rax
  7ff0cf:	lea    (%rbx,%rax,1),%rcx
  7ff0d3:	cmp    0x38(%r15),%rcx
  7ff0d7:	jae    7ff0c0 <MVM_interp_run@@Base+0x15260>
  7ff0d9:	mov    %rax,%rbx
  7ff0dc:	mov    %rcx,0x30(%r15)
  7ff0e0:	mov    0x1a8(%r15),%rax
  7ff0e7:	mov    0x68(%rax),%rax
  7ff0eb:	movzwl 0x4(%r12),%ecx
  7ff0f1:	mov    (%rax,%rcx,8),%rax
  7ff0f5:	mov    %rax,0x10(%rbx)
  7ff0f9:	mov    %bp,0xe(%rbx)
  7ff0fd:	mov    (%r15),%eax
  7ff100:	mov    %eax,0x8(%rbx)
  7ff103:	mov    0x28(%rsp),%rax
  7ff108:	movzwl 0x6(%rax),%ebp
  7ff10c:	mov    0x30(%rsp),%rcx
  7ff111:	movzwl 0x8(%rax),%eax
  7ff115:	mov    (%rcx,%rax,8),%r12
  7ff119:	movslq %r12d,%rax
  7ff11c:	cmp    %r12,%rax
  7ff11f:	jne    7ff140 <MVM_interp_run@@Base+0x152e0>
  7ff121:	shl    $0x20,%r12
  7ff125:	mov    $0xffffffff,%eax
  7ff12a:	or     %rax,%r12
  7ff12d:	mov    %r12,%rax
  7ff130:	jmp    7ff180 <MVM_interp_run@@Base+0x15320>
  7ff132:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ff140:	mov    0x70(%rsp),%rax
  7ff145:	mov    (%rax),%rdi
  7ff148:	mov    0x18(%rdi),%rax
  7ff14c:	mov    0x10(%rax),%r14
  7ff150:	mov    0x28(%rax),%rdx
  7ff154:	test   %r14,%r14
  7ff157:	je     7ff1be <MVM_interp_run@@Base+0x1535e>
  7ff159:	add    $0x10001,%rdx
  7ff160:	mov    (%r14),%rsi
  7ff163:	mov    %rsi,0x10(%rax)
  7ff167:	mov    %rdx,0x28(%rax)
  7ff16b:	mov    %r14,%rdi
  7ff16e:	mov    %r12,%rsi
  7ff171:	vzeroupper
  7ff174:	call   9cf190 <mp_init_i64@plt>
  7ff179:	test   %eax,%eax
  7ff17b:	jne    7ff1e9 <MVM_interp_run@@Base+0x15389>
  7ff17d:	mov    %r14,%rax
  7ff180:	mov    %ebp,%ecx
  7ff182:	mov    %rax,(%rbx,%rcx,1)
  7ff186:	mov    0x30(%rsp),%rax
  7ff18b:	mov    0x28(%rsp),%rcx
  7ff190:	movzwl (%rcx),%ecx
  7ff193:	mov    %rbx,(%rax,%rcx,8)
  7ff197:	mov    0x28(%rsp),%rax
  7ff19c:	lea    0xa(%rax),%rcx
  7ff1a0:	add    $0xc,%rax
  7ff1a4:	mov    %rax,%r12
  7ff1a7:	lea    0x1d5a62(%rip),%rbp        # 9d4c10 <MVM_zig_repr_ops@@Base+0xc48>
  7ff1ae:	movzwl (%rcx),%eax
  7ff1b1:	mov    %r12,0x28(%rsp)
  7ff1b6:	mov    %eax,%r13d
  7ff1b9:	jmp    *0x0(%rbp,%r13,8)
  7ff1be:	xor    %eax,%eax
  7ff1c0:	mov    %eax,%ecx
  7ff1c2:	mov    $0x18,%esi
  7ff1c7:	mov    %rcx,%rdx
  7ff1ca:	vzeroupper
  7ff1cd:	call   9d2be0 <_mi_malloc_generic@plt>
  7ff1d2:	mov    %rax,%r14
  7ff1d5:	test   %rax,%rax
  7ff1d8:	jne    7ff16b <MVM_interp_run@@Base+0x1530b>
  7ff1da:	mov    $0x18,%edi
  7ff1df:	call   9ccf40 <MVM_malloc_after_null@plt>
  7ff1e4:	mov    %rax,%r14
  7ff1e7:	jmp    7ff16b <MVM_interp_run@@Base+0x1530b>
  7ff1e9:	mov    %eax,%ebp
  7ff1eb:	mov    %r14,%rdi
  7ff1ee:	call   9ccf10 <mi_free@plt>
  7ff1f3:	mov    %ebp,%edi
  7ff1f5:	call   9cf0d0 <mp_error_to_string@plt>
  7ff1fa:	mov    %rax,%rcx
  7ff1fd:	lea    -0x5b203e(%rip),%rsi        # 24d1c6 <MVM_running_threads_context@@Base+0x20d19e>
  7ff204:	xor    %eax,%eax
  7ff206:	mov    %r15,%rdi
  7ff209:	mov    %r12,%rdx
  7ff20c:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7ff211:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ff220:	movzwl 0x2(%r12),%ebp
  7ff226:	cmpq   $0x0,0x40(%r15)
  7ff22b:	je     7ff238 <MVM_interp_run@@Base+0x153d8>
  7ff22d:	mov    %r15,%rdi
  7ff230:	vzeroupper
  7ff233:	call   7ab6b0 <MVMP6str_get_str@@Base+0xf00>
  7ff238:	test   %bp,%bp
  7ff23b:	je     800653 <MVM_interp_run@@Base+0x167f3>
  7ff241:	movzwl %bp,%eax
  7ff244:	mov    %eax,%ebx
  7ff246:	mov    0x30(%r15),%rax
  7ff24a:	lea    (%rbx,%rax,1),%rcx
  7ff24e:	cmp    0x38(%r15),%rcx
  7ff252:	jb     7ff279 <MVM_interp_run@@Base+0x15419>
  7ff254:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ff260:	mov    %r15,%rdi
  7ff263:	vzeroupper
  7ff266:	call   7abab0 <MVMP6str_get_str@@Base+0x1300>
  7ff26b:	mov    0x30(%r15),%rax
  7ff26f:	lea    (%rbx,%rax,1),%rcx
  7ff273:	cmp    0x38(%r15),%rcx
  7ff277:	jae    7ff260 <MVM_interp_run@@Base+0x15400>
  7ff279:	mov    %rax,%rbx
  7ff27c:	mov    %rcx,0x30(%r15)
  7ff280:	mov    0x1a8(%r15),%rax
  7ff287:	mov    0x68(%rax),%rax
  7ff28b:	movzwl 0x4(%r12),%ecx
  7ff291:	mov    (%rax,%rcx,8),%rax
  7ff295:	mov    %rax,0x10(%rbx)
  7ff299:	mov    %bp,0xe(%rbx)
  7ff29d:	mov    (%r15),%eax
  7ff2a0:	mov    %eax,0x8(%rbx)
  7ff2a3:	mov    0x28(%rsp),%rax
  7ff2a8:	movzwl 0x6(%rax),%ebp
  7ff2ac:	mov    0x30(%rsp),%rcx
  7ff2b1:	movzwl 0x8(%rax),%eax
  7ff2b5:	mov    (%rcx,%rax,8),%r12
  7ff2b9:	mov    $0xffffffff,%ecx
  7ff2be:	lea    -0x7fffffff(%rcx),%rax
  7ff2c5:	cmp    %rax,%r12
  7ff2c8:	jae    7ff2e0 <MVM_interp_run@@Base+0x15480>
  7ff2ca:	shl    $0x20,%r12
  7ff2ce:	or     %rcx,%r12
  7ff2d1:	mov    %r12,%rax
  7ff2d4:	jmp    7ff320 <MVM_interp_run@@Base+0x154c0>
  7ff2d6:	cs nopw 0x0(%rax,%rax,1)
  7ff2e0:	mov    0x70(%rsp),%rax
  7ff2e5:	mov    (%rax),%rdi
  7ff2e8:	mov    0x18(%rdi),%rax
  7ff2ec:	mov    0x10(%rax),%r14
  7ff2f0:	mov    0x28(%rax),%rdx
  7ff2f4:	test   %r14,%r14
  7ff2f7:	je     7ff35e <MVM_interp_run@@Base+0x154fe>
  7ff2f9:	add    $0x10001,%rdx
  7ff300:	mov    (%r14),%rsi
  7ff303:	mov    %rsi,0x10(%rax)
  7ff307:	mov    %rdx,0x28(%rax)
  7ff30b:	mov    %r14,%rdi
  7ff30e:	mov    %r12,%rsi
  7ff311:	vzeroupper
  7ff314:	call   9cf1e0 <mp_init_u64@plt>
  7ff319:	test   %eax,%eax
  7ff31b:	jne    7ff389 <MVM_interp_run@@Base+0x15529>
  7ff31d:	mov    %r14,%rax
  7ff320:	mov    %ebp,%ecx
  7ff322:	mov    %rax,(%rbx,%rcx,1)
  7ff326:	mov    0x30(%rsp),%rax
  7ff32b:	mov    0x28(%rsp),%rcx
  7ff330:	movzwl (%rcx),%ecx
  7ff333:	mov    %rbx,(%rax,%rcx,8)
  7ff337:	mov    0x28(%rsp),%rax
  7ff33c:	lea    0xa(%rax),%rcx
  7ff340:	add    $0xc,%rax
  7ff344:	mov    %rax,%r12
  7ff347:	lea    0x1d58c2(%rip),%rbp        # 9d4c10 <MVM_zig_repr_ops@@Base+0xc48>
  7ff34e:	movzwl (%rcx),%eax
  7ff351:	mov    %r12,0x28(%rsp)
  7ff356:	mov    %eax,%r13d
  7ff359:	jmp    *0x0(%rbp,%r13,8)
  7ff35e:	xor    %eax,%eax
  7ff360:	mov    %eax,%ecx
  7ff362:	mov    $0x18,%esi
  7ff367:	mov    %rcx,%rdx
  7ff36a:	vzeroupper
  7ff36d:	call   9d2be0 <_mi_malloc_generic@plt>
  7ff372:	mov    %rax,%r14
  7ff375:	test   %rax,%rax
  7ff378:	jne    7ff30b <MVM_interp_run@@Base+0x154ab>
  7ff37a:	mov    $0x18,%edi
  7ff37f:	call   9ccf40 <MVM_malloc_after_null@plt>
  7ff384:	mov    %rax,%r14
  7ff387:	jmp    7ff30b <MVM_interp_run@@Base+0x154ab>
  7ff389:	mov    %eax,%ebp
  7ff38b:	mov    %r14,%rdi
  7ff38e:	call   9ccf10 <mi_free@plt>
  7ff393:	mov    %ebp,%edi
  7ff395:	call   9cf0d0 <mp_error_to_string@plt>
  7ff39a:	mov    %rax,%rcx
  7ff39d:	lea    -0x5b2259(%rip),%rsi        # 24d14b <MVM_running_threads_context@@Base+0x20d123>
  7ff3a4:	jmp    7ff204 <MVM_interp_run@@Base+0x153a4>
  7ff3a9:	mov    0x30(%rsp),%rax
  7ff3ae:	movzwl 0x8(%r12),%ecx
  7ff3b4:	mov    (%rax,%rcx,8),%rbx
  7ff3b8:	lea    0x1(%rbx),%rcx
  7ff3bc:	cmp    $0xf,%rcx
  7ff3c0:	jbe    7ff48a <MVM_interp_run@@Base+0x1562a>
  7ff3c6:	movzwl 0x2(%r12),%ebp
  7ff3cc:	cmpq   $0x0,0x40(%r15)
  7ff3d1:	je     7ff3de <MVM_interp_run@@Base+0x1557e>
  7ff3d3:	mov    %r15,%rdi
  7ff3d6:	vzeroupper
  7ff3d9:	call   7ab6b0 <MVMP6str_get_str@@Base+0xf00>
  7ff3de:	test   %bp,%bp
  7ff3e1:	je     800653 <MVM_interp_run@@Base+0x167f3>
  7ff3e7:	movzwl %bp,%eax
  7ff3ea:	mov    %eax,%r14d
  7ff3ed:	mov    0x30(%r15),%rax
  7ff3f1:	lea    (%r14,%rax,1),%rcx
  7ff3f5:	cmp    0x38(%r15),%rcx
  7ff3f9:	jb     7ff419 <MVM_interp_run@@Base+0x155b9>
  7ff3fb:	nopl   0x0(%rax,%rax,1)
  7ff400:	mov    %r15,%rdi
  7ff403:	vzeroupper
  7ff406:	call   7abab0 <MVMP6str_get_str@@Base+0x1300>
  7ff40b:	mov    0x30(%r15),%rax
  7ff40f:	lea    (%r14,%rax,1),%rcx
  7ff413:	cmp    0x38(%r15),%rcx
  7ff417:	jae    7ff400 <MVM_interp_run@@Base+0x155a0>
  7ff419:	mov    %rax,%rdx
  7ff41c:	mov    %rcx,0x30(%r15)
  7ff420:	mov    0x1a8(%r15),%rax
  7ff427:	mov    0x68(%rax),%rax
  7ff42b:	movzwl 0x4(%r12),%ecx
  7ff431:	mov    (%rax,%rcx,8),%rax
  7ff435:	mov    %rax,0x10(%rdx)
  7ff439:	mov    %bp,0xe(%rdx)
  7ff43d:	mov    (%r15),%eax
  7ff440:	mov    %eax,0x8(%rdx)
  7ff443:	mov    0x28(%rsp),%r12
  7ff448:	movzwl 0x6(%r12),%eax
  7ff44e:	mov    %rbx,(%rdx,%rax,1)
  7ff452:	mov    0x30(%rsp),%rax
  7ff457:	mov    %rdx,%rcx
  7ff45a:	lea    0x1d57af(%rip),%rbp        # 9d4c10 <MVM_zig_repr_ops@@Base+0xc48>
  7ff461:	movzwl (%r12),%edx
  7ff466:	mov    %rcx,(%rax,%rdx,8)
  7ff46a:	mov    0x28(%rsp),%rax
  7ff46f:	lea    0xc(%rax),%rcx
  7ff473:	add    $0xe,%rax
  7ff477:	mov    %rax,%r12
  7ff47a:	movzwl (%rcx),%eax
  7ff47d:	mov    %r12,0x28(%rsp)
  7ff482:	mov    %eax,%r13d
  7ff485:	jmp    *0x0(%rbp,%r13,8)
  7ff48a:	movswq 0xa(%r12),%rcx
  7ff490:	mov    0x10(%r15),%rdx
  7ff494:	shl    $0x7,%rcx
  7ff498:	add    0x538(%rdx),%rcx
  7ff49f:	mov    0x28(%rcx,%rbx,8),%rcx
  7ff4a4:	movzwl (%r12),%edx
  7ff4a9:	mov    %rcx,(%rax,%rdx,8)
  7ff4ad:	mov    0x28(%rsp),%rax
  7ff4b2:	lea    0xc(%rax),%rcx
  7ff4b6:	add    $0xe,%rax
  7ff4ba:	mov    %rax,%r12
  7ff4bd:	movzwl (%rcx),%eax
  7ff4c0:	mov    %r12,0x28(%rsp)
  7ff4c5:	mov    %eax,%r13d
  7ff4c8:	jmp    *0x0(%rbp,%r13,8)
  7ff4cd:	mov    0x30(%rsp),%rax
  7ff4d2:	movzwl 0x8(%r12),%ecx
  7ff4d8:	mov    (%rax,%rcx,8),%rbx
  7ff4dc:	cmp    $0xe,%rbx
  7ff4e0:	jbe    7ff48a <MVM_interp_run@@Base+0x1562a>
  7ff4e2:	movzwl 0x2(%r12),%ebp
  7ff4e8:	cmpq   $0x0,0x40(%r15)
  7ff4ed:	je     7ff4fa <MVM_interp_run@@Base+0x1569a>
  7ff4ef:	mov    %r15,%rdi
  7ff4f2:	vzeroupper
  7ff4f5:	call   7ab6b0 <MVMP6str_get_str@@Base+0xf00>
  7ff4fa:	test   %bp,%bp
  7ff4fd:	je     800653 <MVM_interp_run@@Base+0x167f3>
  7ff503:	movzwl %bp,%eax
  7ff506:	mov    %eax,%r14d
  7ff509:	mov    0x30(%r15),%rax
  7ff50d:	lea    (%r14,%rax,1),%rcx
  7ff511:	cmp    0x38(%r15),%rcx
  7ff515:	jb     7ff419 <MVM_interp_run@@Base+0x155b9>
  7ff51b:	nopl   0x0(%rax,%rax,1)
  7ff520:	mov    %r15,%rdi
  7ff523:	vzeroupper
  7ff526:	call   7abab0 <MVMP6str_get_str@@Base+0x1300>
  7ff52b:	mov    0x30(%r15),%rax
  7ff52f:	lea    (%r14,%rax,1),%rcx
  7ff533:	cmp    0x38(%r15),%rcx
  7ff537:	jae    7ff520 <MVM_interp_run@@Base+0x156c0>
  7ff539:	jmp    7ff419 <MVM_interp_run@@Base+0x155b9>
  7ff53e:	xchg   %ax,%ax
  7ff540:	mov    0x30(%rsp),%rax
  7ff545:	movzwl 0x8(%r12),%ecx
  7ff54b:	mov    (%rax,%rcx,8),%r13
  7ff54f:	lea    0x1(%r13),%rcx
  7ff553:	cmp    $0xf,%rcx
  7ff557:	ja     7ff5a0 <MVM_interp_run@@Base+0x15740>
  7ff559:	movswq 0xa(%r12),%rcx
  7ff55f:	mov    0x10(%r15),%rdx
  7ff563:	shl    $0x7,%rcx
  7ff567:	add    0x538(%rdx),%rcx
  7ff56e:	mov    0x28(%rcx,%r13,8),%rbx
  7ff573:	movzwl (%r12),%ecx
  7ff578:	mov    %rbx,(%rax,%rcx,8)
  7ff57c:	mov    0x28(%rsp),%rax
  7ff581:	lea    0xc(%rax),%rcx
  7ff585:	add    $0xe,%rax
  7ff589:	mov    %rax,%r12
  7ff58c:	movzwl (%rcx),%eax
  7ff58f:	mov    %r12,0x28(%rsp)
  7ff594:	mov    %eax,%r13d
  7ff597:	jmp    *0x0(%rbp,%r13,8)
  7ff59c:	nopl   0x0(%rax)
  7ff5a0:	movzwl 0x2(%r12),%ebp
  7ff5a6:	cmpq   $0x0,0x40(%r15)
  7ff5ab:	je     7ff5b8 <MVM_interp_run@@Base+0x15758>
  7ff5ad:	mov    %r15,%rdi
  7ff5b0:	vzeroupper
  7ff5b3:	call   7ab6b0 <MVMP6str_get_str@@Base+0xf00>
  7ff5b8:	test   %bp,%bp
  7ff5bb:	je     800653 <MVM_interp_run@@Base+0x167f3>
  7ff5c1:	movzwl %bp,%eax
  7ff5c4:	mov    %eax,%ebx
  7ff5c6:	mov    0x30(%r15),%rax
  7ff5ca:	lea    (%rbx,%rax,1),%rcx
  7ff5ce:	cmp    0x38(%r15),%rcx
  7ff5d2:	jb     7ff5f9 <MVM_interp_run@@Base+0x15799>
  7ff5d4:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ff5e0:	mov    %r15,%rdi
  7ff5e3:	vzeroupper
  7ff5e6:	call   7abab0 <MVMP6str_get_str@@Base+0x1300>
  7ff5eb:	mov    0x30(%r15),%rax
  7ff5ef:	lea    (%rbx,%rax,1),%rcx
  7ff5f3:	cmp    0x38(%r15),%rcx
  7ff5f7:	jae    7ff5e0 <MVM_interp_run@@Base+0x15780>
  7ff5f9:	mov    %rax,%rbx
  7ff5fc:	mov    %rcx,0x30(%r15)
  7ff600:	mov    0x1a8(%r15),%rax
  7ff607:	mov    0x68(%rax),%rax
  7ff60b:	movzwl 0x4(%r12),%ecx
  7ff611:	mov    (%rax,%rcx,8),%rax
  7ff615:	mov    %rax,0x10(%rbx)
  7ff619:	mov    %bp,0xe(%rbx)
  7ff61d:	mov    (%r15),%eax
  7ff620:	mov    %eax,0x8(%rbx)
  7ff623:	mov    0x28(%rsp),%rax
  7ff628:	movzwl 0x6(%rax),%ebp
  7ff62c:	movslq %r13d,%rax
  7ff62f:	cmp    %r13,%rax
  7ff632:	jne    7ff650 <MVM_interp_run@@Base+0x157f0>
  7ff634:	shl    $0x20,%r13
  7ff638:	mov    $0xffffffff,%eax
  7ff63d:	or     %rax,%r13
  7ff640:	mov    %r13,%rax
  7ff643:	jmp    7ff690 <MVM_interp_run@@Base+0x15830>
  7ff645:	data16 cs nopw 0x0(%rax,%rax,1)
  7ff650:	mov    0x70(%rsp),%rax
  7ff655:	mov    (%rax),%rdi
  7ff658:	mov    0x18(%rdi),%rax
  7ff65c:	mov    0x10(%rax),%r14
  7ff660:	mov    0x28(%rax),%rdx
  7ff664:	test   %r14,%r14
  7ff667:	je     7ff6d0 <MVM_interp_run@@Base+0x15870>
  7ff669:	add    $0x10001,%rdx
  7ff670:	mov    (%r14),%rsi
  7ff673:	mov    %rsi,0x10(%rax)
  7ff677:	mov    %rdx,0x28(%rax)
  7ff67b:	mov    %r14,%rdi
  7ff67e:	mov    %r13,%rsi
  7ff681:	vzeroupper
  7ff684:	call   9cf190 <mp_init_i64@plt>
  7ff689:	test   %eax,%eax
  7ff68b:	jne    7ff6fb <MVM_interp_run@@Base+0x1589b>
  7ff68d:	mov    %r14,%rax
  7ff690:	mov    %ebp,%ecx
  7ff692:	mov    %rax,(%rbx,%rcx,1)
  7ff696:	mov    0x30(%rsp),%rax
  7ff69b:	mov    0x28(%rsp),%r12
  7ff6a0:	lea    0x1d5569(%rip),%rbp        # 9d4c10 <MVM_zig_repr_ops@@Base+0xc48>
  7ff6a7:	movzwl (%r12),%ecx
  7ff6ac:	mov    %rbx,(%rax,%rcx,8)
  7ff6b0:	mov    0x28(%rsp),%rax
  7ff6b5:	lea    0xc(%rax),%rcx
  7ff6b9:	add    $0xe,%rax
  7ff6bd:	mov    %rax,%r12
  7ff6c0:	movzwl (%rcx),%eax
  7ff6c3:	mov    %r12,0x28(%rsp)
  7ff6c8:	mov    %eax,%r13d
  7ff6cb:	jmp    *0x0(%rbp,%r13,8)
  7ff6d0:	xor    %eax,%eax
  7ff6d2:	mov    %eax,%ecx
  7ff6d4:	mov    $0x18,%esi
  7ff6d9:	mov    %rcx,%rdx
  7ff6dc:	vzeroupper
  7ff6df:	call   9d2be0 <_mi_malloc_generic@plt>
  7ff6e4:	mov    %rax,%r14
  7ff6e7:	test   %rax,%rax
  7ff6ea:	jne    7ff67b <MVM_interp_run@@Base+0x1581b>
  7ff6ec:	mov    $0x18,%edi
  7ff6f1:	call   9ccf40 <MVM_malloc_after_null@plt>
  7ff6f6:	mov    %rax,%r14
  7ff6f9:	jmp    7ff67b <MVM_interp_run@@Base+0x1581b>
  7ff6fb:	mov    %eax,%ebp
  7ff6fd:	mov    %r14,%rdi
  7ff700:	call   9ccf10 <mi_free@plt>
  7ff705:	mov    %ebp,%edi
  7ff707:	call   9cf0d0 <mp_error_to_string@plt>
  7ff70c:	mov    %rax,%rcx
  7ff70f:	lea    -0x5b2550(%rip),%rsi        # 24d1c6 <MVM_running_threads_context@@Base+0x20d19e>
  7ff716:	xor    %eax,%eax
  7ff718:	mov    %r15,%rdi
  7ff71b:	mov    %r13,%rdx
  7ff71e:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7ff723:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ff730:	mov    0x30(%rsp),%rax
  7ff735:	movzwl 0x8(%r12),%ecx
  7ff73b:	mov    (%rax,%rcx,8),%r13
  7ff73f:	cmp    $0xe,%r13
  7ff743:	ja     7ff790 <MVM_interp_run@@Base+0x15930>
  7ff745:	movswq 0xa(%r12),%rcx
  7ff74b:	mov    0x10(%r15),%rdx
  7ff74f:	shl    $0x7,%rcx
  7ff753:	add    0x538(%rdx),%rcx
  7ff75a:	mov    0x28(%rcx,%r13,8),%rbx
  7ff75f:	movzwl (%r12),%ecx
  7ff764:	mov    %rbx,(%rax,%rcx,8)
  7ff768:	mov    0x28(%rsp),%rax
  7ff76d:	lea    0xc(%rax),%rcx
  7ff771:	add    $0xe,%rax
  7ff775:	mov    %rax,%r12
  7ff778:	movzwl (%rcx),%eax
  7ff77b:	mov    %r12,0x28(%rsp)
  7ff780:	mov    %eax,%r13d
  7ff783:	jmp    *0x0(%rbp,%r13,8)
  7ff788:	nopl   0x0(%rax,%rax,1)
  7ff790:	movzwl 0x2(%r12),%ebp
  7ff796:	cmpq   $0x0,0x40(%r15)
  7ff79b:	je     7ff7a8 <MVM_interp_run@@Base+0x15948>
  7ff79d:	mov    %r15,%rdi
  7ff7a0:	vzeroupper
  7ff7a3:	call   7ab6b0 <MVMP6str_get_str@@Base+0xf00>
  7ff7a8:	test   %bp,%bp
  7ff7ab:	je     800653 <MVM_interp_run@@Base+0x167f3>
  7ff7b1:	movzwl %bp,%eax
  7ff7b4:	mov    %eax,%ebx
  7ff7b6:	mov    0x30(%r15),%rax
  7ff7ba:	lea    (%rbx,%rax,1),%rcx
  7ff7be:	cmp    0x38(%r15),%rcx
  7ff7c2:	jb     7ff7e9 <MVM_interp_run@@Base+0x15989>
  7ff7c4:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ff7d0:	mov    %r15,%rdi
  7ff7d3:	vzeroupper
  7ff7d6:	call   7abab0 <MVMP6str_get_str@@Base+0x1300>
  7ff7db:	mov    0x30(%r15),%rax
  7ff7df:	lea    (%rbx,%rax,1),%rcx
  7ff7e3:	cmp    0x38(%r15),%rcx
  7ff7e7:	jae    7ff7d0 <MVM_interp_run@@Base+0x15970>
  7ff7e9:	mov    %rax,%rbx
  7ff7ec:	mov    %rcx,0x30(%r15)
  7ff7f0:	mov    0x1a8(%r15),%rax
  7ff7f7:	mov    0x68(%rax),%rax
  7ff7fb:	movzwl 0x4(%r12),%ecx
  7ff801:	mov    (%rax,%rcx,8),%rax
  7ff805:	mov    %rax,0x10(%rbx)
  7ff809:	mov    %bp,0xe(%rbx)
  7ff80d:	mov    (%r15),%eax
  7ff810:	mov    %eax,0x8(%rbx)
  7ff813:	mov    0x28(%rsp),%rax
  7ff818:	movzwl 0x6(%rax),%ebp
  7ff81c:	mov    $0xffffffff,%ecx
  7ff821:	lea    -0x7fffffff(%rcx),%rax
  7ff828:	cmp    %rax,%r13
  7ff82b:	jae    7ff840 <MVM_interp_run@@Base+0x159e0>
  7ff82d:	shl    $0x20,%r13
  7ff831:	or     %rcx,%r13
  7ff834:	mov    %r13,%rax
  7ff837:	jmp    7ff880 <MVM_interp_run@@Base+0x15a20>
  7ff839:	nopl   0x0(%rax)
  7ff840:	mov    0x70(%rsp),%rax
  7ff845:	mov    (%rax),%rdi
  7ff848:	mov    0x18(%rdi),%rax
  7ff84c:	mov    0x10(%rax),%r14
  7ff850:	mov    0x28(%rax),%rdx
  7ff854:	test   %r14,%r14
  7ff857:	je     7ff8c0 <MVM_interp_run@@Base+0x15a60>
  7ff859:	add    $0x10001,%rdx
  7ff860:	mov    (%r14),%rsi
  7ff863:	mov    %rsi,0x10(%rax)
  7ff867:	mov    %rdx,0x28(%rax)
  7ff86b:	mov    %r14,%rdi
  7ff86e:	mov    %r13,%rsi
  7ff871:	vzeroupper
  7ff874:	call   9cf1e0 <mp_init_u64@plt>
  7ff879:	test   %eax,%eax
  7ff87b:	jne    7ff8eb <MVM_interp_run@@Base+0x15a8b>
  7ff87d:	mov    %r14,%rax
  7ff880:	mov    %ebp,%ecx
  7ff882:	mov    %rax,(%rbx,%rcx,1)
  7ff886:	mov    0x30(%rsp),%rax
  7ff88b:	mov    0x28(%rsp),%r12
  7ff890:	lea    0x1d5379(%rip),%rbp        # 9d4c10 <MVM_zig_repr_ops@@Base+0xc48>
  7ff897:	movzwl (%r12),%ecx
  7ff89c:	mov    %rbx,(%rax,%rcx,8)
  7ff8a0:	mov    0x28(%rsp),%rax
  7ff8a5:	lea    0xc(%rax),%rcx
  7ff8a9:	add    $0xe,%rax
  7ff8ad:	mov    %rax,%r12
  7ff8b0:	movzwl (%rcx),%eax
  7ff8b3:	mov    %r12,0x28(%rsp)
  7ff8b8:	mov    %eax,%r13d
  7ff8bb:	jmp    *0x0(%rbp,%r13,8)
  7ff8c0:	xor    %eax,%eax
  7ff8c2:	mov    %eax,%ecx
  7ff8c4:	mov    $0x18,%esi
  7ff8c9:	mov    %rcx,%rdx
  7ff8cc:	vzeroupper
  7ff8cf:	call   9d2be0 <_mi_malloc_generic@plt>
  7ff8d4:	mov    %rax,%r14
  7ff8d7:	test   %rax,%rax
  7ff8da:	jne    7ff86b <MVM_interp_run@@Base+0x15a0b>
  7ff8dc:	mov    $0x18,%edi
  7ff8e1:	call   9ccf40 <MVM_malloc_after_null@plt>
  7ff8e6:	mov    %rax,%r14
  7ff8e9:	jmp    7ff86b <MVM_interp_run@@Base+0x15a0b>
  7ff8eb:	mov    %eax,%ebp
  7ff8ed:	mov    %r14,%rdi
  7ff8f0:	call   9ccf10 <mi_free@plt>
  7ff8f5:	mov    %ebp,%edi
  7ff8f7:	call   9cf0d0 <mp_error_to_string@plt>
  7ff8fc:	mov    %rax,%rcx
  7ff8ff:	lea    -0x5b27bb(%rip),%rsi        # 24d14b <MVM_running_threads_context@@Base+0x20d123>
  7ff906:	jmp    7ff716 <MVM_interp_run@@Base+0x158b6>
  7ff90b:	mov    0x30(%rsp),%rax
  7ff910:	movzwl 0x2(%r12),%ecx
  7ff916:	mov    (%rax,%rcx,8),%rcx
  7ff91a:	movzwl 0x4(%r12),%edx
  7ff920:	mov    (%rcx,%rdx,1),%rcx
  7ff924:	mov    (%rcx),%rcx
  7ff927:	movzwl (%r12),%edx
  7ff92c:	mov    %rcx,(%rax,%rdx,8)
  7ff930:	mov    0x28(%rsp),%rax
  7ff935:	lea    0x6(%rax),%rcx
  7ff939:	add    $0x8,%rax
  7ff93d:	mov    %rax,%r12
  7ff940:	movzwl (%rcx),%eax
  7ff943:	mov    %r12,0x28(%rsp)
  7ff948:	mov    %eax,%r13d
  7ff94b:	jmp    *0x0(%rbp,%r13,8)
  7ff950:	mov    0x30(%rsp),%rax
  7ff955:	movzwl 0x2(%r12),%ecx
  7ff95b:	mov    (%rax,%rcx,8),%rcx
  7ff95f:	movzwl 0x4(%r12),%edx
  7ff965:	mov    (%rcx,%rdx,1),%rcx
  7ff969:	vmovsd (%rcx),%xmm0
  7ff96d:	movzwl (%r12),%ecx
  7ff972:	vmovsd %xmm0,(%rax,%rcx,8)
  7ff977:	mov    0x28(%rsp),%rax
  7ff97c:	lea    0x6(%rax),%rcx
  7ff980:	add    $0x8,%rax
  7ff984:	mov    %rax,%r12
  7ff987:	movzwl (%rcx),%eax
  7ff98a:	mov    %r12,0x28(%rsp)
  7ff98f:	mov    %eax,%r13d
  7ff992:	jmp    *0x0(%rbp,%r13,8)
  7ff997:	nopw   0x0(%rax,%rax,1)
  7ff9a0:	mov    0x30(%rsp),%rax
  7ff9a5:	movzwl (%r12),%ecx
  7ff9aa:	mov    (%rax,%rcx,8),%rcx
  7ff9ae:	movzwl 0x4(%r12),%edx
  7ff9b4:	movzwl 0x2(%r12),%esi
  7ff9ba:	mov    (%rax,%rsi,8),%rax
  7ff9be:	mov    (%rcx,%rdx,1),%rcx
  7ff9c2:	mov    %rax,(%rcx)
  7ff9c5:	lea    0x6(%r12),%rax
  7ff9ca:	add    $0x8,%r12
  7ff9ce:	movzwl (%rax),%eax
  7ff9d1:	mov    %r12,0x28(%rsp)
  7ff9d6:	mov    %eax,%r13d
  7ff9d9:	jmp    *0x0(%rbp,%r13,8)
  7ff9de:	xchg   %ax,%ax
  7ff9e0:	mov    0x30(%rsp),%rax
  7ff9e5:	movzwl (%r12),%ecx
  7ff9ea:	mov    (%rax,%rcx,8),%rcx
  7ff9ee:	movzwl 0x4(%r12),%edx
  7ff9f4:	movzwl 0x2(%r12),%esi
  7ff9fa:	vmovsd (%rax,%rsi,8),%xmm0
  7ff9ff:	mov    (%rcx,%rdx,1),%rax
  7ffa03:	vmovsd %xmm0,(%rax)
  7ffa07:	lea    0x6(%r12),%rax
  7ffa0c:	add    $0x8,%r12
  7ffa10:	movzwl (%rax),%eax
  7ffa13:	mov    %r12,0x28(%rsp)
  7ffa18:	mov    %eax,%r13d
  7ffa1b:	jmp    *0x0(%rbp,%r13,8)
  7ffa20:	mov    0x30(%rsp),%rcx
  7ffa25:	movzwl 0x6(%r12),%eax
  7ffa2b:	mov    (%rcx,%rax,8),%rax
  7ffa2f:	mov    0x20(%rax),%rsi
  7ffa33:	movzwl 0x2(%r12),%eax
  7ffa39:	movzwl 0x4(%r12),%edx
  7ffa3f:	nop
  7ffa40:	dec    %dx
  7ffa43:	je     7ffa60 <MVM_interp_run@@Base+0x15c00>
  7ffa45:	mov    0x20(%rsi),%rsi
  7ffa49:	test   %rsi,%rsi
  7ffa4c:	jne    7ffa40 <MVM_interp_run@@Base+0x15be0>
  7ffa4e:	jmp    7ffb7e <MVM_interp_run@@Base+0x15d1e>
  7ffa53:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ffa60:	mov    0x10(%rsi),%rdx
  7ffa64:	mov    (%rdx,%rax,8),%rdx
  7ffa68:	test   %rdx,%rdx
  7ffa6b:	je     7ffaa0 <MVM_interp_run@@Base+0x15c40>
  7ffa6d:	movzwl (%r12),%eax
  7ffa72:	mov    %rdx,(%rcx,%rax,8)
  7ffa76:	mov    0x28(%rsp),%rax
  7ffa7b:	lea    0x8(%rax),%rcx
  7ffa7f:	add    $0xa,%rax
  7ffa83:	mov    %rax,%r12
  7ffa86:	movzwl (%rcx),%eax
  7ffa89:	mov    %r12,0x28(%rsp)
  7ffa8e:	mov    %eax,%r13d
  7ffa91:	jmp    *0x0(%rbp,%r13,8)
  7ffa96:	cs nopw 0x0(%rax,%rax,1)
  7ffaa0:	mov    %eax,%edx
  7ffaa2:	mov    %r15,%rdi
  7ffaa5:	vzeroupper
  7ffaa8:	call   9d0020 <MVM_frame_vivify_lexical@plt>
  7ffaad:	mov    0x30(%rsp),%rcx
  7ffab2:	mov    0x28(%rsp),%r12
  7ffab7:	mov    %rax,%rdx
  7ffaba:	movzwl (%r12),%eax
  7ffabf:	mov    %rdx,(%rcx,%rax,8)
  7ffac3:	mov    0x28(%rsp),%rax
  7ffac8:	lea    0x8(%rax),%rcx
  7ffacc:	add    $0xa,%rax
  7ffad0:	mov    %rax,%r12
  7ffad3:	movzwl (%rcx),%eax
  7ffad6:	mov    %r12,0x28(%rsp)
  7ffadb:	mov    %eax,%r13d
  7ffade:	jmp    *0x0(%rbp,%r13,8)
  7ffae3:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ffaf0:	mov    0x30(%rsp),%rax
  7ffaf5:	movzwl 0x6(%r12),%ecx
  7ffafb:	mov    (%rax,%rcx,8),%rcx
  7ffaff:	mov    0x20(%rcx),%rcx
  7ffb03:	movzwl 0x4(%r12),%edx
  7ffb09:	nopl   0x0(%rax)
  7ffb10:	dec    %dx
  7ffb13:	je     7ffb20 <MVM_interp_run@@Base+0x15cc0>
  7ffb15:	mov    0x20(%rcx),%rcx
  7ffb19:	test   %rcx,%rcx
  7ffb1c:	jne    7ffb10 <MVM_interp_run@@Base+0x15cb0>
  7ffb1e:	jmp    7ffb7e <MVM_interp_run@@Base+0x15d1e>
  7ffb20:	movzwl (%r12),%edx
  7ffb25:	mov    0x10(%rcx),%rcx
  7ffb29:	movzwl 0x2(%r12),%esi
  7ffb2f:	mov    (%rcx,%rsi,8),%rcx
  7ffb33:	mov    %rcx,(%rax,%rdx,8)
  7ffb37:	mov    0x28(%rsp),%rax
  7ffb3c:	lea    0x8(%rax),%rcx
  7ffb40:	add    $0xa,%rax
  7ffb44:	mov    %rax,%r12
  7ffb47:	movzwl (%rcx),%eax
  7ffb4a:	mov    %r12,0x28(%rsp)
  7ffb4f:	mov    %eax,%r13d
  7ffb52:	jmp    *0x0(%rbp,%r13,8)
  7ffb57:	mov    0x30(%rsp),%rax
  7ffb5c:	movzwl 0x4(%r12),%ecx
  7ffb62:	mov    (%rax,%rcx,8),%rcx
  7ffb66:	mov    0x20(%rcx),%r13
  7ffb6a:	movzwl 0x2(%r12),%ecx
  7ffb70:	dec    %cx
  7ffb73:	je     7ffb8a <MVM_interp_run@@Base+0x15d2a>
  7ffb75:	mov    0x20(%r13),%r13
  7ffb79:	test   %r13,%r13
  7ffb7c:	jne    7ffb70 <MVM_interp_run@@Base+0x15d10>
  7ffb7e:	lea    -0x59e051(%rip),%rsi        # 261b34 <MVM_running_threads_context@@Base+0x221b0c>
  7ffb85:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7ffb8a:	movzwl 0x6(%r12),%ecx
  7ffb90:	mov    (%rax,%rcx,8),%rbx
  7ffb94:	test   %rbx,%rbx
  7ffb97:	je     7ffbcf <MVM_interp_run@@Base+0x15d6f>
  7ffb99:	movzbl 0xd(%r13),%eax
  7ffb9e:	mov    %eax,%ecx
  7ffba0:	and    $0x2,%cl
  7ffba3:	je     7ffbcf <MVM_interp_run@@Base+0x15d6f>
  7ffba5:	movzbl 0xd(%rbx),%ecx
  7ffba9:	test   $0x2,%cl
  7ffbac:	jne    7ffbcf <MVM_interp_run@@Base+0x15d6f>
  7ffbae:	test   $0x4,%al
  7ffbb0:	jne    7ffbc9 <MVM_interp_run@@Base+0x15d69>
  7ffbb2:	mov    %r15,%rdi
  7ffbb5:	mov    %r13,%rsi
  7ffbb8:	vzeroupper
  7ffbbb:	call   7aaea0 <MVMP6str_get_str@@Base+0x6f0>
  7ffbc0:	movzbl 0xd(%rbx),%ecx
  7ffbc4:	mov    0x28(%rsp),%r12
  7ffbc9:	or     $0x20,%cl
  7ffbcc:	mov    %cl,0xd(%rbx)
  7ffbcf:	mov    0x10(%r13),%rax
  7ffbd3:	movzwl (%r12),%ecx
  7ffbd8:	mov    %rbx,(%rax,%rcx,8)
  7ffbdc:	mov    0x28(%rsp),%rax
  7ffbe1:	lea    0x8(%rax),%rcx
  7ffbe5:	add    $0xa,%rax
  7ffbe9:	mov    %rax,%r12
  7ffbec:	movzwl (%rcx),%eax
  7ffbef:	mov    %r12,0x28(%rsp)
  7ffbf4:	mov    %eax,%r13d
  7ffbf7:	jmp    *0x0(%rbp,%r13,8)
  7ffbfc:	nopl   0x0(%rax)
  7ffc00:	mov    0x30(%rsp),%rax
  7ffc05:	movzwl 0x4(%r12),%ecx
  7ffc0b:	mov    (%rax,%rcx,8),%rcx
  7ffc0f:	mov    0x20(%rcx),%rdx
  7ffc13:	movzwl 0x2(%r12),%ecx
  7ffc19:	nopl   0x0(%rax)
  7ffc20:	dec    %cx
  7ffc23:	je     7ffc40 <MVM_interp_run@@Base+0x15de0>
  7ffc25:	mov    0x20(%rdx),%rdx
  7ffc29:	test   %rdx,%rdx
  7ffc2c:	jne    7ffc20 <MVM_interp_run@@Base+0x15dc0>
  7ffc2e:	jmp    7ffb7e <MVM_interp_run@@Base+0x15d1e>
  7ffc33:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ffc40:	mov    0x10(%rdx),%rcx
  7ffc44:	movzwl (%r12),%edx
  7ffc49:	movzwl 0x6(%r12),%esi
  7ffc4f:	mov    (%rax,%rsi,8),%rax
  7ffc53:	mov    %rax,(%rcx,%rdx,8)
  7ffc57:	mov    0x28(%rsp),%rax
  7ffc5c:	lea    0x8(%rax),%rcx
  7ffc60:	add    $0xa,%rax
  7ffc64:	mov    %rax,%r12
  7ffc67:	movzwl (%rcx),%eax
  7ffc6a:	mov    %r12,0x28(%rsp)
  7ffc6f:	mov    %eax,%r13d
  7ffc72:	jmp    *0x0(%rbp,%r13,8)
  7ffc77:	mov    0x1a8(%r15),%rax
  7ffc7e:	mov    0x68(%rax),%rax
  7ffc82:	movzwl 0x2(%r12),%ecx
  7ffc88:	mov    (%rax,%rcx,8),%rsi
  7ffc8c:	mov    0x4(%r12),%eax
  7ffc91:	mov    0x70(%rsi),%rcx
  7ffc95:	mov    (%rcx,%rax,8),%rcx
  7ffc99:	test   %rcx,%rcx
  7ffc9c:	jne    7ffcb3 <MVM_interp_run@@Base+0x15e53>
  7ffc9e:	mov    %eax,%edx
  7ffca0:	mov    %r15,%rdi
  7ffca3:	vzeroupper
  7ffca6:	call   9cffb0 <MVM_cu_obtain_string@plt>
  7ffcab:	mov    0x28(%rsp),%r12
  7ffcb0:	mov    %rax,%rcx
  7ffcb3:	mov    0x30(%rsp),%rax
  7ffcb8:	jmp    7fe9ba <MVM_interp_run@@Base+0x14b5a>
  7ffcbd:	mov    0x1a8(%r15),%rax
  7ffcc4:	mov    0x68(%rax),%rax
  7ffcc8:	movzwl 0x2(%r12),%ecx
  7ffcce:	mov    (%rax,%rcx,8),%rsi
  7ffcd2:	mov    0x4(%r12),%rdx
  7ffcd7:	mov    0x18(%rsi),%rax
  7ffcdb:	cmp    0x10(%rax),%rdx
  7ffcdf:	setl   %cl
  7ffce2:	test   %rdx,%rdx
  7ffce5:	js     7ffd2a <MVM_interp_run@@Base+0x15eca>
  7ffce7:	test   %cl,%cl
  7ffce9:	je     7f30b1 <MVM_interp_run@@Base+0x9251>
  7ffcef:	mov    0x20(%rax),%rcx
  7ffcf3:	mov    (%rcx,%rdx,8),%rdi
  7ffcf7:	test   %rdi,%rdi
  7ffcfa:	je     7ffd17 <MVM_interp_run@@Base+0x15eb7>
  7ffcfc:	mov    0x90(%rax),%r8
  7ffd03:	mov    %rdi,%rax
  7ffd06:	test   %r8,%r8
  7ffd09:	je     7ffd77 <MVM_interp_run@@Base+0x15f17>
  7ffd0b:	mov    0xf0(%r8),%rax
  7ffd12:	test   %rax,%rax
  7ffd15:	je     7ffd24 <MVM_interp_run@@Base+0x15ec4>
  7ffd17:	mov    %r15,%rdi
  7ffd1a:	vzeroupper
  7ffd1d:	call   9d19e0 <MVM_serialization_demand_object@plt>
  7ffd22:	jmp    7ffd77 <MVM_interp_run@@Base+0x15f17>
  7ffd24:	mov    (%rcx,%rdx,8),%rax
  7ffd28:	jmp    7ffd77 <MVM_interp_run@@Base+0x15f17>
  7ffd2a:	xor    %ecx,%ecx
  7ffd2c:	test   %cl,%cl
  7ffd2e:	jne    7ffcef <MVM_interp_run@@Base+0x15e8f>
  7ffd30:	jmp    7f30b1 <MVM_interp_run@@Base+0x9251>
  7ffd35:	mov    0x30(%rsp),%rax
  7ffd3a:	movzwl 0x2(%r12),%ecx
  7ffd40:	mov    (%rax,%rcx,8),%rsi
  7ffd44:	movzwl 0x4(%r12),%ecx
  7ffd4a:	mov    (%rax,%rcx,8),%rdx
  7ffd4e:	movzwl 0x8(%r12),%ecx
  7ffd54:	mov    (%rax,%rcx,8),%rcx
  7ffd58:	movzwl 0x6(%r12),%edi
  7ffd5e:	mov    (%rax,%rdi,8),%r8
  7ffd62:	movzwl 0xa(%r12),%edi
  7ffd68:	mov    (%rax,%rdi,8),%r9
  7ffd6c:	mov    %r15,%rdi
  7ffd6f:	vzeroupper
  7ffd72:	call   9d0d90 <MVM_string_encode_to_buf_config@plt>
  7ffd77:	mov    0x30(%rsp),%rcx
  7ffd7c:	mov    0x28(%rsp),%rdx
  7ffd81:	movzwl (%rdx),%edx
  7ffd84:	mov    %rax,(%rcx,%rdx,8)
  7ffd88:	mov    0x28(%rsp),%rax
  7ffd8d:	lea    0xc(%rax),%rcx
  7ffd91:	add    $0xe,%rax
  7ffd95:	mov    %rax,%r12
  7ffd98:	movzwl (%rcx),%eax
  7ffd9b:	mov    %r12,0x28(%rsp)
  7ffda0:	mov    %eax,%r13d
  7ffda3:	jmp    *0x0(%rbp,%r13,8)
  7ffda8:	mov    0x1a8(%r15),%rcx
  7ffdaf:	mov    0x70(%rcx),%rax
  7ffdb3:	mov    0xd0(%rax),%rax
  7ffdba:	test   %rax,%rax
  7ffdbd:	je     7ffe04 <MVM_interp_run@@Base+0x15fa4>
  7ffdbf:	add    $0xfffffffffffffffe,%r12
  7ffdc3:	mov    %r12,0x28(%rsp)
  7ffdc8:	mov    0x38(%rsp),%rsi
  7ffdcd:	mov    0x98(%rcx),%rdx
  7ffdd4:	mov    %r15,%rdi
  7ffdd7:	vzeroupper
  7ffdda:	call   *(%rax)
  7ffddc:	cmpq   $0x0,0x1a8(%r15)
  7ffde4:	je     7eb01e <MVM_interp_run@@Base+0x11be>
  7ffdea:	mov    0x298(%rsp),%rax
  7ffdf2:	mov    (%rax),%rax
  7ffdf5:	cmpb   $0xe,0x8(%rax)
  7ffdf9:	jne    7fd2f0 <MVM_interp_run@@Base+0x13490>
  7ffdff:	jmp    7eb01e <MVM_interp_run@@Base+0x11be>
  7ffe04:	lea    -0x59ddc2(%rip),%rsi        # 262049 <MVM_running_threads_context@@Base+0x222021>
  7ffe0b:	xor    %eax,%eax
  7ffe0d:	mov    %r15,%rdi
  7ffe10:	vzeroupper
  7ffe13:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  7ffe18:	mov    0x30(%rsp),%rax
  7ffe1d:	movzwl 0x2(%r12),%ecx
  7ffe23:	vxorpd %xmm0,%xmm0,%xmm0
  7ffe27:	vcmpneqsd (%rax,%rcx,8),%xmm0,%xmm0
  7ffe2d:	vmovq  %xmm0,%rcx
  7ffe32:	and    $0x1,%ecx
  7ffe35:	movzwl (%r12),%edx
  7ffe3a:	mov    %rcx,(%rax,%rdx,8)
  7ffe3e:	mov    0x28(%rsp),%rax
  7ffe43:	lea    0x4(%rax),%rcx
  7ffe47:	add    $0x6,%rax
  7ffe4b:	mov    %rax,%r12
  7ffe4e:	movzwl (%rcx),%eax
  7ffe51:	mov    %r12,0x28(%rsp)
  7ffe56:	mov    %eax,%r13d
  7ffe59:	jmp    *0x0(%rbp,%r13,8)
  7ffe5e:	mov    0x30(%rsp),%rax
  7ffe63:	movzwl 0x2(%r12),%ecx
  7ffe69:	mov    (%rax,%rcx,8),%rcx
  7ffe6d:	cmpl   $0x4,0x18(%rcx)
  7ffe71:	jae    7ffead <MVM_interp_run@@Base+0x1604d>
  7ffe73:	mov    0x28(%rcx),%rdx
  7ffe77:	inc    %rdx
  7ffe7a:	cmp    0x30(%rcx),%rdx
  7ffe7e:	setl   %cl
  7ffe81:	movzbl %cl,%ecx
  7ffe84:	movzwl (%r12),%edx
  7ffe89:	mov    %rcx,(%rax,%rdx,8)
  7ffe8d:	mov    0x28(%rsp),%rax
  7ffe92:	lea    0x4(%rax),%rcx
  7ffe96:	add    $0x6,%rax
  7ffe9a:	mov    %rax,%r12
  7ffe9d:	movzwl (%rcx),%eax
  7ffea0:	mov    %r12,0x28(%rsp)
  7ffea5:	mov    %eax,%r13d
  7ffea8:	jmp    *0x0(%rbp,%r13,8)
  7ffead:	jne    7ffeb8 <MVM_interp_run@@Base+0x16058>
  7ffeaf:	cmpl   $0x0,0x2c(%rcx)
  7ffeb3:	setne  %cl
  7ffeb6:	jmp    7ffe81 <MVM_interp_run@@Base+0x16021>
  7ffeb8:	lea    -0x59bc48(%rip),%rsi        # 264277 <MVM_running_threads_context@@Base+0x22424f>
  7ffebf:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  7ffec4:	mov    0x30(%rsp),%rax
  7ffec9:	movzwl 0x2(%r12),%ecx
  7ffecf:	mov    (%rax,%rcx,8),%rcx
  7ffed3:	mov    0x28(%rcx),%rdx
  7ffed7:	inc    %rdx
  7ffeda:	xor    %esi,%esi
  7ffedc:	cmp    0x30(%rcx),%rdx
  7ffee0:	setl   %cl
  7ffee3:	mov    %cl,%sil
  7ffee6:	mov    %esi,%ecx
  7ffee8:	movzwl (%r12),%edx
  7ffeed:	mov    %rcx,(%rax,%rdx,8)
  7ffef1:	mov    0x28(%rsp),%rax
  7ffef6:	lea    0x4(%rax),%rcx
  7ffefa:	add    $0x6,%rax
  7ffefe:	mov    %rax,%r12
  7fff01:	movzwl (%rcx),%eax
  7fff04:	mov    %r12,0x28(%rsp)
  7fff09:	mov    %eax,%r13d
  7fff0c:	jmp    *0x0(%rbp,%r13,8)
  7fff11:	mov    0x30(%rsp),%rax
  7fff16:	movzwl 0x2(%r12),%ecx
  7fff1c:	mov    (%rax,%rcx,8),%rcx
  7fff20:	xor    %edx,%edx
  7fff22:	cmpl   $0x0,0x2c(%rcx)
  7fff26:	setne  %cl
  7fff29:	mov    %cl,%dl
  7fff2b:	mov    %edx,%ecx
  7fff2d:	movzwl (%r12),%edx
  7fff32:	mov    %rcx,(%rax,%rdx,8)
  7fff36:	mov    0x28(%rsp),%rax
  7fff3b:	lea    0x4(%rax),%rcx
  7fff3f:	add    $0x6,%rax
  7fff43:	mov    %rax,%r12
  7fff46:	movzwl (%rcx),%eax
  7fff49:	mov    %r12,0x28(%rsp)
  7fff4e:	mov    %eax,%r13d
  7fff51:	jmp    *0x0(%rbp,%r13,8)
  7fff56:	cs nopw 0x0(%rax,%rax,1)
  7fff60:	mov    0x30(%rsp),%rax
  7fff65:	movzwl (%r12),%ecx
  7fff6a:	lea    (%rax,%rcx,8),%r8
  7fff6e:	movzwl 0x2(%r12),%ecx
  7fff74:	mov    (%rax,%rcx,8),%rsi
  7fff78:	movzwl 0x4(%r12),%ecx
  7fff7e:	mov    (%rax,%rcx,8),%rdx
  7fff82:	movzwl 0x6(%r12),%ecx
  7fff88:	mov    (%rax,%rcx,8),%rcx
  7fff8c:	add    $0x8,%r12
  7fff90:	mov    %r12,0x28(%rsp)
  7fff95:	mov    0x10(%rsi),%rax
  7fff99:	mov    0x38(%rax),%rax
  7fff9d:	mov    %r15,%rdi
  7fffa0:	vzeroupper
  7fffa3:	call   *0x98(%rax)
  7fffa9:	mov    0x28(%rsp),%rax
  7fffae:	lea    0x2(%rax),%r12
  7fffb2:	movzwl (%rax),%eax
  7fffb5:	mov    %r12,0x28(%rsp)
  7fffba:	mov    %eax,%r13d
  7fffbd:	jmp    *0x0(%rbp,%r13,8)
  7fffc2:	mov    0x30(%rsp),%rax
  7fffc7:	movzwl 0x2(%r12),%ecx
  7fffcd:	mov    (%rax,%rcx,8),%rsi
  7fffd1:	mov    0x10(%rsi),%rax
  7fffd5:	mov    0x38(%rax),%rax
  7fffd9:	mov    %r15,%rdi
  7fffdc:	vzeroupper
  7fffdf:	call   *0xa0(%rax)
  7fffe5:	jmp    7eaba2 <MVM_interp_run@@Base+0xd42>
  7fffea:	nopw   0x0(%rax,%rax,1)
  7ffff0:	mov    0x30(%rsp),%rax
  7ffff5:	movzwl (%r12),%ecx
  7ffffa:	mov    (%rax,%rcx,8),%rsi
  7ffffe:	movzwl 0x2(%r12),%ecx
  800004:	mov    (%rax,%rcx,8),%rdx
  800008:	add    $0x4,%r12
  80000c:	mov    %r12,0x28(%rsp)
  800011:	mov    0x10(%rsi),%rax
  800015:	mov    0x38(%rax),%rax
  800019:	mov    %r15,%rdi
  80001c:	vzeroupper
  80001f:	call   *0xa8(%rax)
  800025:	mov    0x28(%rsp),%rax
  80002a:	lea    0x2(%rax),%r12
  80002e:	movzwl (%rax),%eax
  800031:	mov    %r12,0x28(%rsp)
  800036:	mov    %eax,%r13d
  800039:	jmp    *0x0(%rbp,%r13,8)
  80003e:	mov    0x30(%rsp),%rcx
  800043:	movzwl 0x6(%r12),%eax
  800049:	mov    (%rcx,%rax,8),%rax
  80004d:	mov    0x18(%rax),%rdx
  800051:	add    $0x18,%rax
  800055:	test   %rdx,%rdx
  800058:	cmovne %rdx,%rax
  80005c:	movzwl 0xa(%r12),%edx
  800062:	mov    %edx,%ebx
  800064:	movzwl 0x8(%r12),%edx
  80006a:	mov    (%rcx,%rdx,8),%rcx
  80006e:	mov    0x18(%rcx),%rdx
  800072:	add    $0x18,%rcx
  800076:	test   %rdx,%rdx
  800079:	cmovne %rdx,%rcx
  80007d:	cmpl   $0xffffffff,-0x18(%rax,%rbx,1)
  800082:	jne    80017e <MVM_interp_run@@Base+0x1631e>
  800088:	cmpl   $0xffffffff,-0x18(%rcx,%rbx,1)
  80008d:	jne    80017e <MVM_interp_run@@Base+0x1631e>
  800093:	movslq -0x14(%rax,%rbx,1),%rax
  800098:	movslq -0x14(%rcx,%rbx,1),%r14
  80009d:	add    %rax,%r14
  8000a0:	movslq %r14d,%rax
  8000a3:	cmp    %r14,%rax
  8000a6:	jne    80017e <MVM_interp_run@@Base+0x1631e>
  8000ac:	lea    -0xf(%r14),%rax
  8000b0:	cmp    $0xffffffffffffffef,%rax
  8000b4:	ja     80015c <MVM_interp_run@@Base+0x162fc>
  8000ba:	movzwl 0x2(%r12),%ebp
  8000c0:	cmpq   $0x0,0x40(%r15)
  8000c5:	je     8000d2 <MVM_interp_run@@Base+0x16272>
  8000c7:	mov    %r15,%rdi
  8000ca:	vzeroupper
  8000cd:	call   7ab6b0 <MVMP6str_get_str@@Base+0xf00>
  8000d2:	test   %bp,%bp
  8000d5:	je     800653 <MVM_interp_run@@Base+0x167f3>
  8000db:	movzwl %bp,%eax
  8000de:	mov    %eax,%r15d
  8000e1:	mov    0x40(%rsp),%r13
  8000e6:	mov    0x30(%r13),%rax
  8000ea:	lea    (%r15,%rax,1),%rcx
  8000ee:	cmp    0x38(%r13),%rcx
  8000f2:	jb     800119 <MVM_interp_run@@Base+0x162b9>
  8000f4:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  800100:	mov    %r13,%rdi
  800103:	vzeroupper
  800106:	call   7abab0 <MVMP6str_get_str@@Base+0x1300>
  80010b:	mov    0x30(%r13),%rax
  80010f:	lea    (%r15,%rax,1),%rcx
  800113:	cmp    0x38(%r13),%rcx
  800117:	jae    800100 <MVM_interp_run@@Base+0x162a0>
  800119:	mov    %rcx,0x30(%r13)
  80011d:	mov    0x1a8(%r13),%rcx
  800124:	mov    0x68(%rcx),%rcx
  800128:	movzwl 0x4(%r12),%edx
  80012e:	mov    (%rcx,%rdx,8),%rcx
  800132:	mov    %rcx,0x10(%rax)
  800136:	mov    %bp,0xe(%rax)
  80013a:	mov    0x0(%r13),%ecx
  80013e:	mov    %ecx,0x8(%rax)
  800141:	shl    $0x20,%r14
  800145:	mov    $0xffffffff,%ecx
  80014a:	or     %rcx,%r14
  80014d:	mov    %r14,(%rax,%rbx,1)
  800151:	mov    %rax,%r14
  800154:	mov    %r13,%r15
  800157:	jmp    80025e <MVM_interp_run@@Base+0x163fe>
  80015c:	mov    0x10(%r15),%rax
  800160:	movzwl 0xc(%r12),%ecx
  800166:	shl    $0x7,%ecx
  800169:	add    0x538(%rax),%rcx
  800170:	mov    0x28(%rcx,%r14,8),%r14
  800175:	test   %r14,%r14
  800178:	jne    800265 <MVM_interp_run@@Base+0x16405>
  80017e:	movzwl 0x2(%r12),%ebp
  800184:	cmpq   $0x0,0x40(%r15)
  800189:	je     800196 <MVM_interp_run@@Base+0x16336>
  80018b:	mov    %r15,%rdi
  80018e:	vzeroupper
  800191:	call   7ab6b0 <MVMP6str_get_str@@Base+0xf00>
  800196:	test   %bp,%bp
  800199:	je     800653 <MVM_interp_run@@Base+0x167f3>
  80019f:	movzwl %bp,%eax
  8001a2:	mov    %eax,%r14d
  8001a5:	mov    0x30(%r15),%rax
  8001a9:	lea    (%r14,%rax,1),%rcx
  8001ad:	cmp    0x38(%r15),%rcx
  8001b1:	jb     8001d9 <MVM_interp_run@@Base+0x16379>
  8001b3:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  8001c0:	mov    %r15,%rdi
  8001c3:	vzeroupper
  8001c6:	call   7abab0 <MVMP6str_get_str@@Base+0x1300>
  8001cb:	mov    0x30(%r15),%rax
  8001cf:	lea    (%r14,%rax,1),%rcx
  8001d3:	cmp    0x38(%r15),%rcx
  8001d7:	jae    8001c0 <MVM_interp_run@@Base+0x16360>
  8001d9:	mov    %rax,%r14
  8001dc:	mov    %rcx,0x30(%r15)
  8001e0:	mov    0x1a8(%r15),%rax
  8001e7:	mov    0x68(%rax),%rax
  8001eb:	movzwl 0x4(%r12),%ecx
  8001f1:	mov    (%rax,%rcx,8),%rax
  8001f5:	mov    %rax,0x10(%r14)
  8001f9:	mov    %bp,0xe(%r14)
  8001fe:	mov    (%r15),%eax
  800201:	mov    %eax,0x8(%r14)
  800205:	mov    0x30(%rsp),%rax
  80020a:	mov    0x28(%rsp),%rcx
  80020f:	movzwl 0x6(%rcx),%edx
  800213:	mov    (%rax,%rdx,8),%rdx
  800217:	mov    0x18(%rdx),%rsi
  80021b:	add    $0x18,%rdx
  80021f:	test   %rsi,%rsi
  800222:	cmovne %rsi,%rdx
  800226:	movzwl 0x8(%rcx),%ecx
  80022a:	mov    (%rax,%rcx,8),%rax
  80022e:	mov    0x18(%rax),%rcx
  800232:	add    $0x18,%rax
  800236:	test   %rcx,%rcx
  800239:	cmovne %rcx,%rax
  80023d:	lea    (%rdx,%rbx,1),%rsi
  800241:	add    $0xffffffffffffffe8,%rsi
  800245:	lea    (%rax,%rbx,1),%rdx
  800249:	add    $0xffffffffffffffe8,%rdx
  80024d:	mov    %rbx,%rcx
  800250:	add    %r14,%rcx
  800253:	mov    %r15,%rdi
  800256:	vzeroupper
  800259:	call   9d0e10 <MVM_bigint_fallback_add@plt>
  80025e:	lea    0x1d49ab(%rip),%rbp        # 9d4c10 <MVM_zig_repr_ops@@Base+0xc48>
  800265:	mov    0x30(%rsp),%rax
  80026a:	mov    0x28(%rsp),%rcx
  80026f:	movzwl (%rcx),%ecx
  800272:	mov    %r14,(%rax,%rcx,8)
  800276:	mov    0x28(%rsp),%rax
  80027b:	lea    0xe(%rax),%rcx
  80027f:	add    $0x10,%rax
  800283:	mov    %rax,%r12
  800286:	movzwl (%rcx),%eax
  800289:	mov    %r12,0x28(%rsp)
  80028e:	mov    %eax,%r13d
  800291:	jmp    *0x0(%rbp,%r13,8)
  800296:	mov    0x30(%rsp),%rcx
  80029b:	movzwl 0x6(%r12),%eax
  8002a1:	mov    (%rcx,%rax,8),%rax
  8002a5:	mov    0x18(%rax),%rdx
  8002a9:	add    $0x18,%rax
  8002ad:	test   %rdx,%rdx
  8002b0:	cmovne %rdx,%rax
  8002b4:	movzwl 0xa(%r12),%edx
  8002ba:	mov    %edx,%ebx
  8002bc:	movzwl 0x8(%r12),%edx
  8002c2:	mov    (%rcx,%rdx,8),%rcx
  8002c6:	mov    0x18(%rcx),%rdx
  8002ca:	add    $0x18,%rcx
  8002ce:	test   %rdx,%rdx
  8002d1:	cmovne %rdx,%rcx
  8002d5:	cmpl   $0xffffffff,-0x18(%rax,%rbx,1)
  8002da:	jne    800390 <MVM_interp_run@@Base+0x16530>
  8002e0:	cmpl   $0xffffffff,-0x18(%rcx,%rbx,1)
  8002e5:	jne    800390 <MVM_interp_run@@Base+0x16530>
  8002eb:	movslq -0x14(%rax,%rbx,1),%r14
  8002f0:	movslq -0x14(%rcx,%rbx,1),%rax
  8002f5:	sub    %rax,%r14
  8002f8:	movslq %r14d,%rax
  8002fb:	cmp    %r14,%rax
  8002fe:	jne    800390 <MVM_interp_run@@Base+0x16530>
  800304:	lea    -0xf(%r14),%rax
  800308:	cmp    $0xffffffffffffffef,%rax
  80030c:	ja     80036e <MVM_interp_run@@Base+0x1650e>
  80030e:	movzwl 0x2(%r12),%ebp
  800314:	cmpq   $0x0,0x40(%r15)
  800319:	je     800326 <MVM_interp_run@@Base+0x164c6>
  80031b:	mov    %r15,%rdi
  80031e:	vzeroupper
  800321:	call   7ab6b0 <MVMP6str_get_str@@Base+0xf00>
  800326:	test   %bp,%bp
  800329:	je     800653 <MVM_interp_run@@Base+0x167f3>
  80032f:	movzwl %bp,%eax
  800332:	mov    %eax,%r15d
  800335:	mov    0x40(%rsp),%r13
  80033a:	mov    0x30(%r13),%rax
  80033e:	lea    (%r15,%rax,1),%rcx
  800342:	cmp    0x38(%r13),%rcx
  800346:	jb     800119 <MVM_interp_run@@Base+0x162b9>
  80034c:	nopl   0x0(%rax)
  800350:	mov    %r13,%rdi
  800353:	vzeroupper
  800356:	call   7abab0 <MVMP6str_get_str@@Base+0x1300>
  80035b:	mov    0x30(%r13),%rax
  80035f:	lea    (%r15,%rax,1),%rcx
  800363:	cmp    0x38(%r13),%rcx
  800367:	jae    800350 <MVM_interp_run@@Base+0x164f0>
  800369:	jmp    800119 <MVM_interp_run@@Base+0x162b9>
  80036e:	mov    0x10(%r15),%rax
  800372:	movzwl 0xc(%r12),%ecx
  800378:	shl    $0x7,%ecx
  80037b:	add    0x538(%rax),%rcx
  800382:	mov    0x28(%rcx,%r14,8),%r14
  800387:	test   %r14,%r14
  80038a:	jne    800265 <MVM_interp_run@@Base+0x16405>
  800390:	movzwl 0x2(%r12),%ebp
  800396:	cmpq   $0x0,0x40(%r15)
  80039b:	je     8003a8 <MVM_interp_run@@Base+0x16548>
  80039d:	mov    %r15,%rdi
  8003a0:	vzeroupper
  8003a3:	call   7ab6b0 <MVMP6str_get_str@@Base+0xf00>
  8003a8:	test   %bp,%bp
  8003ab:	je     800653 <MVM_interp_run@@Base+0x167f3>
  8003b1:	movzwl %bp,%eax
  8003b4:	mov    %eax,%r14d
  8003b7:	mov    0x30(%r15),%rax
  8003bb:	lea    (%r14,%rax,1),%rcx
  8003bf:	cmp    0x38(%r15),%rcx
  8003c3:	jb     8003e9 <MVM_interp_run@@Base+0x16589>
  8003c5:	data16 cs nopw 0x0(%rax,%rax,1)
  8003d0:	mov    %r15,%rdi
  8003d3:	vzeroupper
  8003d6:	call   7abab0 <MVMP6str_get_str@@Base+0x1300>
  8003db:	mov    0x30(%r15),%rax
  8003df:	lea    (%r14,%rax,1),%rcx
  8003e3:	cmp    0x38(%r15),%rcx
  8003e7:	jae    8003d0 <MVM_interp_run@@Base+0x16570>
  8003e9:	mov    %rax,%r14
  8003ec:	mov    %rcx,0x30(%r15)
  8003f0:	mov    0x1a8(%r15),%rax
  8003f7:	mov    0x68(%rax),%rax
  8003fb:	movzwl 0x4(%r12),%ecx
  800401:	mov    (%rax,%rcx,8),%rax
  800405:	mov    %rax,0x10(%r14)
  800409:	mov    %bp,0xe(%r14)
  80040e:	mov    (%r15),%eax
  800411:	mov    %eax,0x8(%r14)
  800415:	mov    0x30(%rsp),%rax
  80041a:	mov    0x28(%rsp),%rcx
  80041f:	movzwl 0x6(%rcx),%edx
  800423:	mov    (%rax,%rdx,8),%rdx
  800427:	mov    0x18(%rdx),%rsi
  80042b:	add    $0x18,%rdx
  80042f:	test   %rsi,%rsi
  800432:	cmovne %rsi,%rdx
  800436:	movzwl 0x8(%rcx),%ecx
  80043a:	mov    (%rax,%rcx,8),%rax
  80043e:	mov    0x18(%rax),%rcx
  800442:	add    $0x18,%rax
  800446:	test   %rcx,%rcx
  800449:	cmovne %rcx,%rax
  80044d:	lea    (%rdx,%rbx,1),%rsi
  800451:	add    $0xffffffffffffffe8,%rsi
  800455:	lea    (%rax,%rbx,1),%rdx
  800459:	add    $0xffffffffffffffe8,%rdx
  80045d:	mov    %rbx,%rcx
  800460:	add    %r14,%rcx
  800463:	mov    %r15,%rdi
  800466:	vzeroupper
  800469:	call   9d0e20 <MVM_bigint_fallback_sub@plt>
  80046e:	jmp    80025e <MVM_interp_run@@Base+0x163fe>
  800473:	mov    0x30(%rsp),%rcx
  800478:	movzwl 0x6(%r12),%eax
  80047e:	mov    (%rcx,%rax,8),%rax
  800482:	mov    0x18(%rax),%rdx
  800486:	add    $0x18,%rax
  80048a:	test   %rdx,%rdx
  80048d:	cmovne %rdx,%rax
  800491:	movzwl 0xa(%r12),%edx
  800497:	mov    %edx,%ebx
  800499:	movzwl 0x8(%r12),%edx
  80049f:	mov    (%rcx,%rdx,8),%rcx
  8004a3:	mov    0x18(%rcx),%rdx
  8004a7:	add    $0x18,%rcx
  8004ab:	test   %rdx,%rdx
  8004ae:	cmovne %rdx,%rcx
  8004b2:	cmpl   $0xffffffff,-0x18(%rax,%rbx,1)
  8004b7:	jne    800570 <MVM_interp_run@@Base+0x16710>
  8004bd:	cmpl   $0xffffffff,-0x18(%rcx,%rbx,1)
  8004c2:	jne    800570 <MVM_interp_run@@Base+0x16710>
  8004c8:	movslq -0x14(%rax,%rbx,1),%rax
  8004cd:	movslq -0x14(%rcx,%rbx,1),%r14
  8004d2:	imul   %rax,%r14
  8004d6:	movslq %r14d,%rax
  8004d9:	cmp    %r14,%rax
  8004dc:	jne    800570 <MVM_interp_run@@Base+0x16710>
  8004e2:	lea    -0xf(%r14),%rax
  8004e6:	cmp    $0xffffffffffffffef,%rax
  8004ea:	ja     80054e <MVM_interp_run@@Base+0x166ee>
  8004ec:	movzwl 0x2(%r12),%ebp
  8004f2:	cmpq   $0x0,0x40(%r15)
  8004f7:	je     800504 <MVM_interp_run@@Base+0x166a4>
  8004f9:	mov    %r15,%rdi
  8004fc:	vzeroupper
  8004ff:	call   7ab6b0 <MVMP6str_get_str@@Base+0xf00>
  800504:	test   %bp,%bp
  800507:	je     800653 <MVM_interp_run@@Base+0x167f3>
  80050d:	movzwl %bp,%eax
  800510:	mov    %eax,%r15d
  800513:	mov    0x40(%rsp),%r13
  800518:	mov    0x30(%r13),%rax
  80051c:	lea    (%r15,%rax,1),%rcx
  800520:	cmp    0x38(%r13),%rcx
  800524:	jb     800119 <MVM_interp_run@@Base+0x162b9>
  80052a:	nopw   0x0(%rax,%rax,1)
  800530:	mov    %r13,%rdi
  800533:	vzeroupper
  800536:	call   7abab0 <MVMP6str_get_str@@Base+0x1300>
  80053b:	mov    0x30(%r13),%rax
  80053f:	lea    (%r15,%rax,1),%rcx
  800543:	cmp    0x38(%r13),%rcx
  800547:	jae    800530 <MVM_interp_run@@Base+0x166d0>
  800549:	jmp    800119 <MVM_interp_run@@Base+0x162b9>
  80054e:	mov    0x10(%r15),%rax
  800552:	movzwl 0xc(%r12),%ecx
  800558:	shl    $0x7,%ecx
  80055b:	add    0x538(%rax),%rcx
  800562:	mov    0x28(%rcx,%r14,8),%r14
  800567:	test   %r14,%r14
  80056a:	jne    800265 <MVM_interp_run@@Base+0x16405>
  800570:	movzwl 0x2(%r12),%ebp
  800576:	cmpq   $0x0,0x40(%r15)
  80057b:	je     800588 <MVM_interp_run@@Base+0x16728>
  80057d:	mov    %r15,%rdi
  800580:	vzeroupper
  800583:	call   7ab6b0 <MVMP6str_get_str@@Base+0xf00>
  800588:	test   %bp,%bp
  80058b:	je     800653 <MVM_interp_run@@Base+0x167f3>
  800591:	movzwl %bp,%eax
  800594:	mov    %eax,%r14d
  800597:	mov    0x30(%r15),%rax
  80059b:	lea    (%r14,%rax,1),%rcx
  80059f:	cmp    0x38(%r15),%rcx
  8005a3:	jb     8005c9 <MVM_interp_run@@Base+0x16769>
  8005a5:	data16 cs nopw 0x0(%rax,%rax,1)
  8005b0:	mov    %r15,%rdi
  8005b3:	vzeroupper
  8005b6:	call   7abab0 <MVMP6str_get_str@@Base+0x1300>
  8005bb:	mov    0x30(%r15),%rax
  8005bf:	lea    (%r14,%rax,1),%rcx
  8005c3:	cmp    0x38(%r15),%rcx
  8005c7:	jae    8005b0 <MVM_interp_run@@Base+0x16750>
  8005c9:	mov    %rax,%r14
  8005cc:	mov    %rcx,0x30(%r15)
  8005d0:	mov    0x1a8(%r15),%rax
  8005d7:	mov    0x68(%rax),%rax
  8005db:	movzwl 0x4(%r12),%ecx
  8005e1:	mov    (%rax,%rcx,8),%rax
  8005e5:	mov    %rax,0x10(%r14)
  8005e9:	mov    %bp,0xe(%r14)
  8005ee:	mov    (%r15),%eax
  8005f1:	mov    %eax,0x8(%r14)
  8005f5:	mov    0x30(%rsp),%rax
  8005fa:	mov    0x28(%rsp),%rcx
  8005ff:	movzwl 0x6(%rcx),%edx
  800603:	mov    (%rax,%rdx,8),%rdx
  800607:	mov    0x18(%rdx),%rsi
  80060b:	add    $0x18,%rdx
  80060f:	test   %rsi,%rsi
  800612:	cmovne %rsi,%rdx
  800616:	movzwl 0x8(%rcx),%ecx
  80061a:	mov    (%rax,%rcx,8),%rax
  80061e:	mov    0x18(%rax),%rcx
  800622:	add    $0x18,%rax
  800626:	test   %rcx,%rcx
  800629:	cmovne %rcx,%rax
  80062d:	lea    (%rdx,%rbx,1),%rsi
  800631:	add    $0xffffffffffffffe8,%rsi
  800635:	lea    (%rax,%rbx,1),%rdx
  800639:	add    $0xffffffffffffffe8,%rdx
  80063d:	mov    %rbx,%rcx
  800640:	add    %r14,%rcx
  800643:	mov    %r15,%rdi
  800646:	vzeroupper
  800649:	call   9d0e30 <MVM_bigint_fallback_mul@plt>
  80064e:	jmp    80025e <MVM_interp_run@@Base+0x163fe>
  800653:	lea    -0x5c0416(%rip),%rsi        # 240244 <MVM_running_threads_context@@Base+0x20021c>
  80065a:	xor    %eax,%eax
  80065c:	mov    $0xf,%edi
  800661:	vzeroupper
  800664:	call   9cd010 <MVM_panic@plt>
  800669:	mov    0x30(%rsp),%rax
  80066e:	movzwl 0x2(%r12),%ecx
  800674:	mov    (%rax,%rcx,8),%rcx
  800678:	mov    0x18(%rcx),%rdx
  80067c:	add    $0x18,%rcx
  800680:	test   %rdx,%rdx
  800683:	cmovne %rdx,%rcx
  800687:	movzwl 0x4(%r12),%edx
  80068d:	mov    -0x18(%rcx,%rdx,1),%rcx
  800692:	cmp    $0xffffffff,%ecx
  800695:	jne    80069d <MVM_interp_run@@Base+0x1683d>
  800697:	shr    $0x20,%rcx
  80069b:	jmp    8006a0 <MVM_interp_run@@Base+0x16840>
  80069d:	cmpl   $0x0,(%rcx)
  8006a0:	setne  %cl
  8006a3:	movzbl %cl,%ecx
  8006a6:	movzwl (%r12),%edx
  8006ab:	mov    %rcx,(%rax,%rdx,8)
  8006af:	mov    0x28(%rsp),%rax
  8006b4:	lea    0x6(%rax),%rcx
  8006b8:	add    $0x8,%rax
  8006bc:	mov    %rax,%r12
  8006bf:	movzwl (%rcx),%eax
  8006c2:	mov    %r12,0x28(%rsp)
  8006c7:	mov    %eax,%r13d
  8006ca:	jmp    *0x0(%rbp,%r13,8)
  8006cf:	nop
  8006d0:	mov    0x30(%rsp),%rax
  8006d5:	movzwl (%r12),%ecx
  8006da:	mov    (%rax,%rcx,8),%rsi
  8006de:	movswl 0xa(%r12),%edx
  8006e4:	mov    0x2(%r12),%rcx
  8006e9:	mov    %rcx,0x578(%rsp)
  8006f1:	mov    %rax,0x580(%rsp)
  8006f9:	lea    0xc(%r12),%rax
  8006fe:	mov    %rax,0x588(%rsp)
  800706:	mov    0x1a8(%r15),%rax
  80070d:	movb   $0x0,0x88(%rax)
  800714:	movzwl 0x8(%rcx),%ecx
  800718:	lea    0xc(%r12,%rcx,2),%rcx
  80071d:	mov    %rcx,0x28(%rsp)
  800722:	mov    %rcx,0x78(%rax)
  800726:	mov    %rsp,%rax
  800729:	mov    0x588(%rsp),%rcx
  800731:	mov    %rcx,0x10(%rax)
  800735:	vmovups 0x578(%rsp),%xmm0
  80073e:	vmovups %xmm0,(%rax)
  800742:	mov    %r15,%rdi
  800745:	vzeroupper
  800748:	call   9cd050 <MVM_frame_dispatch@plt>
  80074d:	mov    0x28(%rsp),%rax
  800752:	lea    0x2(%rax),%r12
  800756:	movzwl (%rax),%eax
  800759:	mov    %r12,0x28(%rsp)
  80075e:	mov    %eax,%r13d
  800761:	jmp    *0x0(%rbp,%r13,8)
  800766:	cs nopw 0x0(%rax,%rax,1)
  800770:	mov    0x30(%rsp),%rax
  800775:	movzwl 0x2(%r12),%ecx
  80077b:	mov    (%rax,%rcx,8),%rsi
  80077f:	movswl 0xc(%r12),%edx
  800785:	mov    0x4(%r12),%rcx
  80078a:	mov    %rcx,0x560(%rsp)
  800792:	mov    %rax,0x568(%rsp)
  80079a:	lea    0xe(%r12),%rdi
  80079f:	mov    %rdi,0x570(%rsp)
  8007a7:	movzwl (%r12),%edi
  8007ac:	lea    (%rax,%rdi,8),%rax
  8007b0:	mov    0x1a8(%r15),%rdi
  8007b7:	mov    %rax,0x80(%rdi)
  8007be:	movb   $0x2,0x88(%rdi)
  8007c5:	movzwl 0x8(%rcx),%eax
  8007c9:	lea    0xe(%r12,%rax,2),%rax
  8007ce:	mov    %rax,0x28(%rsp)
  8007d3:	mov    %rax,0x78(%rdi)
  8007d7:	mov    %rsp,%rax
  8007da:	mov    0x570(%rsp),%rcx
  8007e2:	mov    %rcx,0x10(%rax)
  8007e6:	vmovups 0x560(%rsp),%xmm0
  8007ef:	vmovups %xmm0,(%rax)
  8007f3:	mov    %r15,%rdi
  8007f6:	vzeroupper
  8007f9:	call   9cd050 <MVM_frame_dispatch@plt>
  8007fe:	mov    0x28(%rsp),%rax
  800803:	lea    0x2(%rax),%r12
  800807:	movzwl (%rax),%eax
  80080a:	mov    %r12,0x28(%rsp)
  80080f:	mov    %eax,%r13d
  800812:	jmp    *0x0(%rbp,%r13,8)
  800817:	nopw   0x0(%rax,%rax,1)
  800820:	mov    0x30(%rsp),%rax
  800825:	movzwl 0x2(%r12),%ecx
  80082b:	mov    (%rax,%rcx,8),%rsi
  80082f:	movswl 0xc(%r12),%edx
  800835:	mov    0x4(%r12),%rcx
  80083a:	mov    %rcx,0x548(%rsp)
  800842:	mov    %rax,0x550(%rsp)
  80084a:	lea    0xe(%r12),%rdi
  80084f:	mov    %rdi,0x558(%rsp)
  800857:	movzwl (%r12),%edi
  80085c:	lea    (%rax,%rdi,8),%rax
  800860:	mov    0x1a8(%r15),%rdi
  800867:	mov    %rax,0x80(%rdi)
  80086e:	movb   $0x20,0x88(%rdi)
  800875:	movzwl 0x8(%rcx),%eax
  800879:	lea    0xe(%r12,%rax,2),%rax
  80087e:	mov    %rax,0x28(%rsp)
  800883:	mov    %rax,0x78(%rdi)
  800887:	mov    %rsp,%rax
  80088a:	mov    0x558(%rsp),%rcx
  800892:	mov    %rcx,0x10(%rax)
  800896:	vmovups 0x548(%rsp),%xmm0
  80089f:	vmovups %xmm0,(%rax)
  8008a3:	mov    %r15,%rdi
  8008a6:	vzeroupper
  8008a9:	call   9cd050 <MVM_frame_dispatch@plt>
  8008ae:	mov    0x28(%rsp),%rax
  8008b3:	lea    0x2(%rax),%r12
  8008b7:	movzwl (%rax),%eax
  8008ba:	mov    %r12,0x28(%rsp)
  8008bf:	mov    %eax,%r13d
  8008c2:	jmp    *0x0(%rbp,%r13,8)
  8008c7:	nopw   0x0(%rax,%rax,1)
  8008d0:	mov    0x30(%rsp),%rax
  8008d5:	movzwl 0x2(%r12),%ecx
  8008db:	mov    (%rax,%rcx,8),%rsi
  8008df:	movswl 0xc(%r12),%edx
  8008e5:	mov    0x4(%r12),%rcx
  8008ea:	mov    %rcx,0x530(%rsp)
  8008f2:	mov    %rax,0x538(%rsp)
  8008fa:	lea    0xe(%r12),%rdi
  8008ff:	mov    %rdi,0x540(%rsp)
  800907:	movzwl (%r12),%edi
  80090c:	lea    (%rax,%rdi,8),%rax
  800910:	mov    0x1a8(%r15),%rdi
  800917:	mov    %rax,0x80(%rdi)
  80091e:	movb   $0x4,0x88(%rdi)
  800925:	movzwl 0x8(%rcx),%eax
  800929:	lea    0xe(%r12,%rax,2),%rax
  80092e:	mov    %rax,0x28(%rsp)
  800933:	mov    %rax,0x78(%rdi)
  800937:	mov    %rsp,%rax
  80093a:	mov    0x540(%rsp),%rcx
  800942:	mov    %rcx,0x10(%rax)
  800946:	vmovups 0x530(%rsp),%xmm0
  80094f:	vmovups %xmm0,(%rax)
  800953:	mov    %r15,%rdi
  800956:	vzeroupper
  800959:	call   9cd050 <MVM_frame_dispatch@plt>
  80095e:	mov    0x28(%rsp),%rax
  800963:	lea    0x2(%rax),%r12
  800967:	movzwl (%rax),%eax
  80096a:	mov    %r12,0x28(%rsp)
  80096f:	mov    %eax,%r13d
  800972:	jmp    *0x0(%rbp,%r13,8)
  800977:	nopw   0x0(%rax,%rax,1)
  800980:	mov    0x30(%rsp),%rax
  800985:	movzwl 0x2(%r12),%ecx
  80098b:	mov    (%rax,%rcx,8),%rsi
  80098f:	movswl 0xc(%r12),%edx
  800995:	mov    0x4(%r12),%rcx
  80099a:	mov    %rcx,0x518(%rsp)
  8009a2:	mov    %rax,0x520(%rsp)
  8009aa:	lea    0xe(%r12),%rdi
  8009af:	mov    %rdi,0x528(%rsp)
  8009b7:	movzwl (%r12),%edi
  8009bc:	lea    (%rax,%rdi,8),%rax
  8009c0:	mov    0x1a8(%r15),%rdi
  8009c7:	mov    %rax,0x80(%rdi)
  8009ce:	movb   $0x8,0x88(%rdi)
  8009d5:	movzwl 0x8(%rcx),%eax
  8009d9:	lea    0xe(%r12,%rax,2),%rax
  8009de:	mov    %rax,0x28(%rsp)
  8009e3:	mov    %rax,0x78(%rdi)
  8009e7:	mov    %rsp,%rax
  8009ea:	mov    0x528(%rsp),%rcx
  8009f2:	mov    %rcx,0x10(%rax)
  8009f6:	vmovups 0x518(%rsp),%xmm0
  8009ff:	vmovups %xmm0,(%rax)
  800a03:	mov    %r15,%rdi
  800a06:	vzeroupper
  800a09:	call   9cd050 <MVM_frame_dispatch@plt>
  800a0e:	mov    0x28(%rsp),%rax
  800a13:	lea    0x2(%rax),%r12
  800a17:	movzwl (%rax),%eax
  800a1a:	mov    %r12,0x28(%rsp)
  800a1f:	mov    %eax,%r13d
  800a22:	jmp    *0x0(%rbp,%r13,8)
  800a27:	nopw   0x0(%rax,%rax,1)
  800a30:	mov    0x30(%rsp),%rax
  800a35:	movzwl 0x2(%r12),%ecx
  800a3b:	mov    (%rax,%rcx,8),%rsi
  800a3f:	movswl 0xc(%r12),%edx
  800a45:	mov    0x4(%r12),%rcx
  800a4a:	mov    %rcx,0x500(%rsp)
  800a52:	mov    %rax,0x508(%rsp)
  800a5a:	lea    0xe(%r12),%rdi
  800a5f:	mov    %rdi,0x510(%rsp)
  800a67:	movzwl (%r12),%edi
  800a6c:	lea    (%rax,%rdi,8),%rax
  800a70:	mov    0x1a8(%r15),%rdi
  800a77:	mov    %rax,0x80(%rdi)
  800a7e:	movb   $0x1,0x88(%rdi)
  800a85:	movzwl 0x8(%rcx),%eax
  800a89:	lea    0xe(%r12,%rax,2),%rax
  800a8e:	mov    %rax,0x28(%rsp)
  800a93:	mov    %rax,0x78(%rdi)
  800a97:	mov    %rsp,%rax
  800a9a:	mov    0x510(%rsp),%rcx
  800aa2:	mov    %rcx,0x10(%rax)
  800aa6:	vmovups 0x500(%rsp),%xmm0
  800aaf:	vmovups %xmm0,(%rax)
  800ab3:	mov    %r15,%rdi
  800ab6:	vzeroupper
  800ab9:	call   9cd050 <MVM_frame_dispatch@plt>
  800abe:	mov    0x28(%rsp),%rax
  800ac3:	lea    0x2(%rax),%r12
  800ac7:	movzwl (%rax),%eax
  800aca:	mov    %r12,0x28(%rsp)
  800acf:	mov    %eax,%r13d
  800ad2:	jmp    *0x0(%rbp,%r13,8)
  800ad7:	nopw   0x0(%rax,%rax,1)
  800ae0:	mov    0x30(%rsp),%rax
  800ae5:	movzwl (%r12),%ecx
  800aea:	mov    (%rax,%rcx,8),%rcx
  800aee:	mov    0x2(%r12),%rdx
  800af3:	mov    %rdx,0x4e8(%rsp)
  800afb:	mov    %rax,0x4f0(%rsp)
  800b03:	lea    0xa(%r12),%rax
  800b08:	mov    %rax,0x4f8(%rsp)
  800b10:	mov    0x1a8(%r15),%rax
  800b17:	movb   $0x0,0x88(%rax)
  800b1e:	movzwl 0x8(%rdx),%edx
  800b22:	lea    0xa(%r12,%rdx,2),%rdx
  800b27:	mov    %rdx,0x28(%rsp)
  800b2c:	mov    %rdx,0x78(%rax)
  800b30:	mov    %rsp,%rax
  800b33:	mov    0x4f8(%rsp),%rdx
  800b3b:	mov    %rdx,0x10(%rax)
  800b3f:	vmovups 0x4e8(%rsp),%xmm0
  800b48:	vmovups %xmm0,(%rax)
  800b4c:	mov    %r15,%rdi
  800b4f:	vzeroupper
  800b52:	call   *0x18(%rcx)
  800b55:	mov    0x28(%rsp),%rax
  800b5a:	lea    0x2(%rax),%r12
  800b5e:	movzwl (%rax),%eax
  800b61:	mov    %r12,0x28(%rsp)
  800b66:	mov    %eax,%r13d
  800b69:	jmp    *0x0(%rbp,%r13,8)
  800b6e:	xchg   %ax,%ax
  800b70:	mov    0x30(%rsp),%rax
  800b75:	movzwl 0x2(%r12),%ecx
  800b7b:	mov    (%rax,%rcx,8),%rcx
  800b7f:	mov    0x4(%r12),%rdx
  800b84:	mov    %rdx,0x4d0(%rsp)
  800b8c:	mov    %rax,0x4d8(%rsp)
  800b94:	lea    0xc(%r12),%rsi
  800b99:	mov    %rsi,0x4e0(%rsp)
  800ba1:	movzwl (%r12),%esi
  800ba6:	lea    (%rax,%rsi,8),%rax
  800baa:	mov    0x1a8(%r15),%rsi
  800bb1:	mov    %rax,0x80(%rsi)
  800bb8:	movb   $0x2,0x88(%rsi)
  800bbf:	movzwl 0x8(%rdx),%eax
  800bc3:	lea    0xc(%r12,%rax,2),%rax
  800bc8:	mov    %rax,0x28(%rsp)
  800bcd:	mov    %rax,0x78(%rsi)
  800bd1:	mov    %rsp,%rax
  800bd4:	mov    0x4e0(%rsp),%rdx
  800bdc:	mov    %rdx,0x10(%rax)
  800be0:	vmovups 0x4d0(%rsp),%xmm0
  800be9:	vmovups %xmm0,(%rax)
  800bed:	mov    %r15,%rdi
  800bf0:	vzeroupper
  800bf3:	call   *0x18(%rcx)
  800bf6:	mov    0x28(%rsp),%rax
  800bfb:	lea    0x2(%rax),%r12
  800bff:	movzwl (%rax),%eax
  800c02:	mov    %r12,0x28(%rsp)
  800c07:	mov    %eax,%r13d
  800c0a:	jmp    *0x0(%rbp,%r13,8)
  800c0f:	nop
  800c10:	mov    0x30(%rsp),%rax
  800c15:	movzwl 0x2(%r12),%ecx
  800c1b:	mov    (%rax,%rcx,8),%rcx
  800c1f:	mov    0x4(%r12),%rdx
  800c24:	mov    %rdx,0x4b8(%rsp)
  800c2c:	mov    %rax,0x4c0(%rsp)
  800c34:	lea    0xc(%r12),%rsi
  800c39:	mov    %rsi,0x4c8(%rsp)
  800c41:	movzwl (%r12),%esi
  800c46:	lea    (%rax,%rsi,8),%rax
  800c4a:	mov    0x1a8(%r15),%rsi
  800c51:	mov    %rax,0x80(%rsi)
  800c58:	movb   $0x20,0x88(%rsi)
  800c5f:	movzwl 0x8(%rdx),%eax
  800c63:	lea    0xc(%r12,%rax,2),%rax
  800c68:	mov    %rax,0x28(%rsp)
  800c6d:	mov    %rax,0x78(%rsi)
  800c71:	mov    %rsp,%rax
  800c74:	mov    0x4c8(%rsp),%rdx
  800c7c:	mov    %rdx,0x10(%rax)
  800c80:	vmovups 0x4b8(%rsp),%xmm0
  800c89:	vmovups %xmm0,(%rax)
  800c8d:	mov    %r15,%rdi
  800c90:	vzeroupper
  800c93:	call   *0x18(%rcx)
  800c96:	mov    0x28(%rsp),%rax
  800c9b:	lea    0x2(%rax),%r12
  800c9f:	movzwl (%rax),%eax
  800ca2:	mov    %r12,0x28(%rsp)
  800ca7:	mov    %eax,%r13d
  800caa:	jmp    *0x0(%rbp,%r13,8)
  800caf:	nop
  800cb0:	mov    0x30(%rsp),%rax
  800cb5:	movzwl 0x2(%r12),%ecx
  800cbb:	mov    (%rax,%rcx,8),%rcx
  800cbf:	mov    0x4(%r12),%rdx
  800cc4:	mov    %rdx,0x4a0(%rsp)
  800ccc:	mov    %rax,0x4a8(%rsp)
  800cd4:	lea    0xc(%r12),%rsi
  800cd9:	mov    %rsi,0x4b0(%rsp)
  800ce1:	movzwl (%r12),%esi
  800ce6:	lea    (%rax,%rsi,8),%rax
  800cea:	mov    0x1a8(%r15),%rsi
  800cf1:	mov    %rax,0x80(%rsi)
  800cf8:	movb   $0x4,0x88(%rsi)
  800cff:	movzwl 0x8(%rdx),%eax
  800d03:	lea    0xc(%r12,%rax,2),%rax
  800d08:	mov    %rax,0x28(%rsp)
  800d0d:	mov    %rax,0x78(%rsi)
  800d11:	mov    %rsp,%rax
  800d14:	mov    0x4b0(%rsp),%rdx
  800d1c:	mov    %rdx,0x10(%rax)
  800d20:	vmovups 0x4a0(%rsp),%xmm0
  800d29:	vmovups %xmm0,(%rax)
  800d2d:	mov    %r15,%rdi
  800d30:	vzeroupper
  800d33:	call   *0x18(%rcx)
  800d36:	mov    0x28(%rsp),%rax
  800d3b:	lea    0x2(%rax),%r12
  800d3f:	movzwl (%rax),%eax
  800d42:	mov    %r12,0x28(%rsp)
  800d47:	mov    %eax,%r13d
  800d4a:	jmp    *0x0(%rbp,%r13,8)
  800d4f:	nop
  800d50:	mov    0x30(%rsp),%rax
  800d55:	movzwl 0x2(%r12),%ecx
  800d5b:	mov    (%rax,%rcx,8),%rcx
  800d5f:	mov    0x4(%r12),%rdx
  800d64:	mov    %rdx,0x488(%rsp)
  800d6c:	mov    %rax,0x490(%rsp)
  800d74:	lea    0xc(%r12),%rsi
  800d79:	mov    %rsi,0x498(%rsp)
  800d81:	movzwl (%r12),%esi
  800d86:	lea    (%rax,%rsi,8),%rax
  800d8a:	mov    0x1a8(%r15),%rsi
  800d91:	mov    %rax,0x80(%rsi)
  800d98:	movb   $0x8,0x88(%rsi)
  800d9f:	movzwl 0x8(%rdx),%eax
  800da3:	lea    0xc(%r12,%rax,2),%rax
  800da8:	mov    %rax,0x28(%rsp)
  800dad:	mov    %rax,0x78(%rsi)
  800db1:	mov    %rsp,%rax
  800db4:	mov    0x498(%rsp),%rdx
  800dbc:	mov    %rdx,0x10(%rax)
  800dc0:	vmovups 0x488(%rsp),%xmm0
  800dc9:	vmovups %xmm0,(%rax)
  800dcd:	mov    %r15,%rdi
  800dd0:	vzeroupper
  800dd3:	call   *0x18(%rcx)
  800dd6:	mov    0x28(%rsp),%rax
  800ddb:	lea    0x2(%rax),%r12
  800ddf:	movzwl (%rax),%eax
  800de2:	mov    %r12,0x28(%rsp)
  800de7:	mov    %eax,%r13d
  800dea:	jmp    *0x0(%rbp,%r13,8)
  800def:	nop
  800df0:	mov    0x30(%rsp),%rax
  800df5:	movzwl 0x2(%r12),%ecx
  800dfb:	mov    (%rax,%rcx,8),%rcx
  800dff:	mov    0x4(%r12),%rdx
  800e04:	mov    %rdx,0x470(%rsp)
  800e0c:	mov    %rax,0x478(%rsp)
  800e14:	lea    0xc(%r12),%rsi
  800e19:	mov    %rsi,0x480(%rsp)
  800e21:	movzwl (%r12),%esi
  800e26:	lea    (%rax,%rsi,8),%rax
  800e2a:	mov    0x1a8(%r15),%rsi
  800e31:	mov    %rax,0x80(%rsi)
  800e38:	movb   $0x1,0x88(%rsi)
  800e3f:	movzwl 0x8(%rdx),%eax
  800e43:	lea    0xc(%r12,%rax,2),%rax
  800e48:	mov    %rax,0x28(%rsp)
  800e4d:	mov    %rax,0x78(%rsi)
  800e51:	mov    %rsp,%rax
  800e54:	mov    0x480(%rsp),%rdx
  800e5c:	mov    %rdx,0x10(%rax)
  800e60:	vmovups 0x470(%rsp),%xmm0
  800e69:	vmovups %xmm0,(%rax)
  800e6d:	mov    %r15,%rdi
  800e70:	vzeroupper
  800e73:	call   *0x18(%rcx)
  800e76:	mov    0x28(%rsp),%rax
  800e7b:	lea    0x2(%rax),%r12
  800e7f:	movzwl (%rax),%eax
  800e82:	mov    %r12,0x28(%rsp)
  800e87:	mov    %eax,%r13d
  800e8a:	jmp    *0x0(%rbp,%r13,8)
  800e8f:	nop
  800e90:	mov    0x30(%rsp),%rax
  800e95:	movzwl (%r12),%ecx
  800e9a:	mov    (%rax,%rcx,8),%rdx
  800e9e:	mov    0x2(%r12),%rcx
  800ea3:	mov    %rcx,0x458(%rsp)
  800eab:	mov    %rax,0x460(%rsp)
  800eb3:	lea    0xa(%r12),%rsi
  800eb8:	mov    %rsi,0x468(%rsp)
  800ec0:	movzwl 0xa(%r12),%esi
  800ec6:	mov    (%rax,%rsi,8),%rsi
  800eca:	mov    0x1a8(%r15),%rax
  800ed1:	movb   $0x0,0x88(%rax)
  800ed8:	movzwl 0x8(%rcx),%ecx
  800edc:	lea    0xa(%r12,%rcx,2),%rcx
  800ee1:	mov    %rcx,0x28(%rsp)
  800ee6:	mov    %rcx,0x78(%rax)
  800eea:	mov    %rsp,%rax
  800eed:	mov    0x468(%rsp),%rcx
  800ef5:	mov    %rcx,0x10(%rax)
  800ef9:	vmovups 0x458(%rsp),%xmm0
  800f02:	vmovups %xmm0,(%rax)
  800f06:	mov    %r15,%rdi
  800f09:	vzeroupper
  800f0c:	call   9d0e40 <MVM_nativecall_dispatch@plt>
  800f11:	mov    0x28(%rsp),%rax
  800f16:	lea    0x2(%rax),%r12
  800f1a:	movzwl (%rax),%eax
  800f1d:	mov    %r12,0x28(%rsp)
  800f22:	mov    %eax,%r13d
  800f25:	jmp    *0x0(%rbp,%r13,8)
  800f2a:	nopw   0x0(%rax,%rax,1)
  800f30:	mov    0x30(%rsp),%rax
  800f35:	movzwl 0x2(%r12),%ecx
  800f3b:	mov    (%rax,%rcx,8),%rdx
  800f3f:	mov    0x4(%r12),%rcx
  800f44:	mov    %rcx,0x440(%rsp)
  800f4c:	mov    %rax,0x448(%rsp)
  800f54:	lea    0xc(%r12),%rsi
  800f59:	mov    %rsi,0x450(%rsp)
  800f61:	movzwl 0xc(%r12),%esi
  800f67:	mov    (%rax,%rsi,8),%rsi
  800f6b:	movzwl (%r12),%edi
  800f70:	lea    (%rax,%rdi,8),%rax
  800f74:	mov    0x1a8(%r15),%rdi
  800f7b:	mov    %rax,0x80(%rdi)
  800f82:	movb   $0x2,0x88(%rdi)
  800f89:	movzwl 0x8(%rcx),%eax
  800f8d:	lea    0xc(%r12,%rax,2),%rax
  800f92:	mov    %rax,0x28(%rsp)
  800f97:	mov    %rax,0x78(%rdi)
  800f9b:	mov    %rsp,%rax
  800f9e:	mov    0x450(%rsp),%rcx
  800fa6:	mov    %rcx,0x10(%rax)
  800faa:	vmovups 0x440(%rsp),%xmm0
  800fb3:	vmovups %xmm0,(%rax)
  800fb7:	mov    %r15,%rdi
  800fba:	vzeroupper
  800fbd:	call   9d0e40 <MVM_nativecall_dispatch@plt>
  800fc2:	mov    0x28(%rsp),%rax
  800fc7:	lea    0x2(%rax),%r12
  800fcb:	movzwl (%rax),%eax
  800fce:	mov    %r12,0x28(%rsp)
  800fd3:	mov    %eax,%r13d
  800fd6:	jmp    *0x0(%rbp,%r13,8)
  800fdb:	nopl   0x0(%rax,%rax,1)
  800fe0:	mov    0x30(%rsp),%rax
  800fe5:	movzwl 0x2(%r12),%ecx
  800feb:	mov    (%rax,%rcx,8),%rdx
  800fef:	mov    0x4(%r12),%rcx
  800ff4:	mov    %rcx,0x428(%rsp)
  800ffc:	mov    %rax,0x430(%rsp)
  801004:	lea    0xc(%r12),%rsi
  801009:	mov    %rsi,0x438(%rsp)
  801011:	movzwl 0xc(%r12),%esi
  801017:	mov    (%rax,%rsi,8),%rsi
  80101b:	movzwl (%r12),%edi
  801020:	lea    (%rax,%rdi,8),%rax
  801024:	mov    0x1a8(%r15),%rdi
  80102b:	mov    %rax,0x80(%rdi)
  801032:	movb   $0x20,0x88(%rdi)
  801039:	movzwl 0x8(%rcx),%eax
  80103d:	lea    0xc(%r12,%rax,2),%rax
  801042:	mov    %rax,0x28(%rsp)
  801047:	mov    %rax,0x78(%rdi)
  80104b:	mov    %rsp,%rax
  80104e:	mov    0x438(%rsp),%rcx
  801056:	mov    %rcx,0x10(%rax)
  80105a:	vmovups 0x428(%rsp),%xmm0
  801063:	vmovups %xmm0,(%rax)
  801067:	mov    %r15,%rdi
  80106a:	vzeroupper
  80106d:	call   9d0e40 <MVM_nativecall_dispatch@plt>
  801072:	mov    0x28(%rsp),%rax
  801077:	lea    0x2(%rax),%r12
  80107b:	movzwl (%rax),%eax
  80107e:	mov    %r12,0x28(%rsp)
  801083:	mov    %eax,%r13d
  801086:	jmp    *0x0(%rbp,%r13,8)
  80108b:	nopl   0x0(%rax,%rax,1)
  801090:	mov    0x30(%rsp),%rax
  801095:	movzwl 0x2(%r12),%ecx
  80109b:	mov    (%rax,%rcx,8),%rdx
  80109f:	mov    0x4(%r12),%rcx
  8010a4:	mov    %rcx,0x410(%rsp)
  8010ac:	mov    %rax,0x418(%rsp)
  8010b4:	lea    0xc(%r12),%rsi
  8010b9:	mov    %rsi,0x420(%rsp)
  8010c1:	movzwl 0xc(%r12),%esi
  8010c7:	mov    (%rax,%rsi,8),%rsi
  8010cb:	movzwl (%r12),%edi
  8010d0:	lea    (%rax,%rdi,8),%rax
  8010d4:	mov    0x1a8(%r15),%rdi
  8010db:	mov    %rax,0x80(%rdi)
  8010e2:	movb   $0x4,0x88(%rdi)
  8010e9:	movzwl 0x8(%rcx),%eax
  8010ed:	lea    0xc(%r12,%rax,2),%rax
  8010f2:	mov    %rax,0x28(%rsp)
  8010f7:	mov    %rax,0x78(%rdi)
  8010fb:	mov    %rsp,%rax
  8010fe:	mov    0x420(%rsp),%rcx
  801106:	mov    %rcx,0x10(%rax)
  80110a:	vmovups 0x410(%rsp),%xmm0
  801113:	vmovups %xmm0,(%rax)
  801117:	mov    %r15,%rdi
  80111a:	vzeroupper
  80111d:	call   9d0e40 <MVM_nativecall_dispatch@plt>
  801122:	mov    0x28(%rsp),%rax
  801127:	lea    0x2(%rax),%r12
  80112b:	movzwl (%rax),%eax
  80112e:	mov    %r12,0x28(%rsp)
  801133:	mov    %eax,%r13d
  801136:	jmp    *0x0(%rbp,%r13,8)
  80113b:	nopl   0x0(%rax,%rax,1)
  801140:	mov    0x30(%rsp),%rax
  801145:	movzwl 0x2(%r12),%ecx
  80114b:	mov    (%rax,%rcx,8),%rdx
  80114f:	mov    0x4(%r12),%rcx
  801154:	mov    %rcx,0x3f8(%rsp)
  80115c:	mov    %rax,0x400(%rsp)
  801164:	lea    0xc(%r12),%rsi
  801169:	mov    %rsi,0x408(%rsp)
  801171:	movzwl 0xc(%r12),%esi
  801177:	mov    (%rax,%rsi,8),%rsi
  80117b:	movzwl (%r12),%edi
  801180:	lea    (%rax,%rdi,8),%rax
  801184:	mov    0x1a8(%r15),%rdi
  80118b:	mov    %rax,0x80(%rdi)
  801192:	movb   $0x8,0x88(%rdi)
  801199:	movzwl 0x8(%rcx),%eax
  80119d:	lea    0xc(%r12,%rax,2),%rax
  8011a2:	mov    %rax,0x28(%rsp)
  8011a7:	mov    %rax,0x78(%rdi)
  8011ab:	mov    %rsp,%rax
  8011ae:	mov    0x408(%rsp),%rcx
  8011b6:	mov    %rcx,0x10(%rax)
  8011ba:	vmovups 0x3f8(%rsp),%xmm0
  8011c3:	vmovups %xmm0,(%rax)
  8011c7:	mov    %r15,%rdi
  8011ca:	vzeroupper
  8011cd:	call   9d0e40 <MVM_nativecall_dispatch@plt>
  8011d2:	mov    0x28(%rsp),%rax
  8011d7:	lea    0x2(%rax),%r12
  8011db:	movzwl (%rax),%eax
  8011de:	mov    %r12,0x28(%rsp)
  8011e3:	mov    %eax,%r13d
  8011e6:	jmp    *0x0(%rbp,%r13,8)
  8011eb:	nopl   0x0(%rax,%rax,1)
  8011f0:	mov    0x30(%rsp),%rax
  8011f5:	movzwl 0x2(%r12),%ecx
  8011fb:	mov    (%rax,%rcx,8),%rdx
  8011ff:	mov    0x4(%r12),%rcx
  801204:	mov    %rcx,0x3e0(%rsp)
  80120c:	mov    %rax,0x3e8(%rsp)
  801214:	lea    0xc(%r12),%rsi
  801219:	mov    %rsi,0x3f0(%rsp)
  801221:	movzwl 0xc(%r12),%esi
  801227:	mov    (%rax,%rsi,8),%rsi
  80122b:	movzwl (%r12),%edi
  801230:	lea    (%rax,%rdi,8),%rax
  801234:	mov    0x1a8(%r15),%rdi
  80123b:	mov    %rax,0x80(%rdi)
  801242:	movb   $0x1,0x88(%rdi)
  801249:	movzwl 0x8(%rcx),%eax
  80124d:	lea    0xc(%r12,%rax,2),%rax
  801252:	mov    %rax,0x28(%rsp)
  801257:	mov    %rax,0x78(%rdi)
  80125b:	mov    %rsp,%rax
  80125e:	mov    0x3f0(%rsp),%rcx
  801266:	mov    %rcx,0x10(%rax)
  80126a:	vmovups 0x3e0(%rsp),%xmm0
  801273:	vmovups %xmm0,(%rax)
  801277:	mov    %r15,%rdi
  80127a:	vzeroupper
  80127d:	call   9d0e40 <MVM_nativecall_dispatch@plt>
  801282:	mov    0x28(%rsp),%rax
  801287:	lea    0x2(%rax),%r12
  80128b:	movzwl (%rax),%eax
  80128e:	mov    %r12,0x28(%rsp)
  801293:	mov    %eax,%r13d
  801296:	jmp    *0x0(%rbp,%r13,8)
  80129b:	nopl   0x0(%rax,%rax,1)
  8012a0:	mov    0x10(%r15),%rax
  8012a4:	mov    0x708(%rax),%rax
  8012ab:	mov    0x30(%rsp),%rcx
  8012b0:	movzwl (%r12),%edx
  8012b5:	mov    %rax,(%rcx,%rdx,8)
  8012b9:	mov    0x28(%rsp),%rax
  8012be:	movzwl 0x4(%rax),%ecx
  8012c2:	lea    0x6(%rax,%rcx,2),%rdx
  8012c7:	lea    0x8(%rax,%rcx,2),%r12
  8012cc:	movzwl (%rdx),%eax
  8012cf:	mov    %r12,0x28(%rsp)
  8012d4:	mov    %eax,%r13d
  8012d7:	jmp    *0x0(%rbp,%r13,8)
  8012dc:	nopl   0x0(%rax)
  8012e0:	mov    0x1a8(%r15),%rax
  8012e7:	mov    0x30(%rax),%rsi
  8012eb:	xor    %eax,%eax
  8012ed:	mov    %eax,%edx
  8012ef:	mov    %r15,%rdi
  8012f2:	vzeroupper
  8012f5:	call   9d0e50 <MVM_profile_log_enter@plt>
  8012fa:	mov    0x28(%rsp),%rax
  8012ff:	lea    0x2(%rax),%r12
  801303:	movzwl (%rax),%eax
  801306:	mov    %r12,0x28(%rsp)
  80130b:	mov    %eax,%r13d
  80130e:	jmp    *0x0(%rbp,%r13,8)
  801313:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  801320:	mov    0x1a8(%r15),%rax
  801327:	mov    0x30(%rax),%rsi
  80132b:	mov    $0x1,%edx
  801330:	mov    %r15,%rdi
  801333:	vzeroupper
  801336:	call   9d0e50 <MVM_profile_log_enter@plt>
  80133b:	mov    0x28(%rsp),%rax
  801340:	lea    0x2(%rax),%r12
  801344:	movzwl (%rax),%eax
  801347:	mov    %r12,0x28(%rsp)
  80134c:	mov    %eax,%r13d
  80134f:	jmp    *0x0(%rbp,%r13,8)
  801354:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  801360:	mov    0x1a8(%r15),%rax
  801367:	mov    0x68(%rax),%rax
  80136b:	movzwl (%r12),%ecx
  801370:	mov    (%rax,%rcx,8),%rsi
  801374:	mov    $0x2,%edx
  801379:	mov    %r15,%rdi
  80137c:	vzeroupper
  80137f:	call   9d0e50 <MVM_profile_log_enter@plt>
  801384:	mov    0x28(%rsp),%rax
  801389:	lea    0x2(%rax),%rcx
  80138d:	add    $0x4,%rax
  801391:	mov    %rax,%r12
  801394:	movzwl (%rcx),%eax
  801397:	mov    %r12,0x28(%rsp)
  80139c:	mov    %eax,%r13d
  80139f:	jmp    *0x0(%rbp,%r13,8)
  8013a4:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  8013b0:	mov    0x30(%rsp),%rax
  8013b5:	movzwl (%r12),%ecx
  8013ba:	mov    (%rax,%rcx,8),%rsi
  8013be:	mov    %r15,%rdi
  8013c1:	vzeroupper
  8013c4:	call   9d0e60 <MVM_profile_log_enter_native@plt>
  8013c9:	mov    0x28(%rsp),%rax
  8013ce:	lea    0x2(%rax),%rcx
  8013d2:	add    $0x4,%rax
  8013d6:	mov    %rax,%r12
  8013d9:	movzwl (%rcx),%eax
  8013dc:	mov    %r12,0x28(%rsp)
  8013e1:	mov    %eax,%r13d
  8013e4:	jmp    *0x0(%rbp,%r13,8)
  8013e9:	nopl   0x0(%rax)
  8013f0:	mov    %r15,%rdi
  8013f3:	vzeroupper
  8013f6:	call   953bf0 <MVM_profile_log_exit@@Base+0x10>
  8013fb:	mov    0x28(%rsp),%rax
  801400:	lea    0x2(%rax),%r12
  801404:	movzwl (%rax),%eax
  801407:	mov    %r12,0x28(%rsp)
  80140c:	mov    %eax,%r13d
  80140f:	jmp    *0x0(%rbp,%r13,8)
  801414:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  801420:	mov    0x30(%rsp),%rax
  801425:	movzwl (%r12),%ecx
  80142a:	mov    (%rax,%rcx,8),%rsi
  80142e:	mov    %r15,%rdi
  801431:	vzeroupper
  801434:	call   9d0e70 <MVM_profile_log_allocated@plt>
  801439:	mov    0x28(%rsp),%rax
  80143e:	lea    0x2(%rax),%rcx
  801442:	add    $0x4,%rax
  801446:	mov    %rax,%r12
  801449:	movzwl (%rcx),%eax
  80144c:	mov    %r12,0x28(%rsp)
  801451:	mov    %eax,%r13d
  801454:	jmp    *0x0(%rbp,%r13,8)
  801459:	nopl   0x0(%rax)
  801460:	mov    0x1a8(%r15),%rax
  801467:	mov    0x68(%rax),%rax
  80146b:	movzwl (%r12),%ecx
  801470:	mov    (%rax,%rcx,8),%rsi
  801474:	mov    %r15,%rdi
  801477:	vzeroupper
  80147a:	call   9d0e80 <MVM_profile_log_scalar_replaced@plt>
  80147f:	mov    0x28(%rsp),%rax
  801484:	lea    0x2(%rax),%rcx
  801488:	add    $0x4,%rax
  80148c:	mov    %rax,%r12
  80148f:	movzwl (%rcx),%eax
  801492:	mov    %r12,0x28(%rsp)
  801497:	mov    %eax,%r13d
  80149a:	jmp    *0x0(%rbp,%r13,8)
  80149f:	nop
  8014a0:	mov    0x30(%rsp),%rax
  8014a5:	movzwl (%r12),%ecx
  8014aa:	mov    (%rax,%rcx,8),%rsi
  8014ae:	movswl 0x2(%r12),%edx
  8014b4:	add    $0x4,%r12
  8014b8:	mov    %r12,0x28(%rsp)
  8014bd:	mov    %r15,%rdi
  8014c0:	vzeroupper
  8014c3:	call   9d0e90 <MVM_cross_thread_write_check@plt>
  8014c8:	mov    0x28(%rsp),%rax
  8014cd:	lea    0x2(%rax),%r12
  8014d1:	movzwl (%rax),%eax
  8014d4:	mov    %r12,0x28(%rsp)
  8014d9:	mov    %eax,%r13d
  8014dc:	jmp    *0x0(%rbp,%r13,8)
  8014e1:	mov    0x1a8(%r15),%rsi
  8014e8:	mov    %r15,%rdi
  8014eb:	vzeroupper
  8014ee:	call   9d0ea0 <MVM_context_from_frame_non_traversable@plt>
  8014f3:	jmp    7ec773 <MVM_interp_run@@Base+0x2913>
  8014f8:	lea    -0x43c5ce(%rip),%rsi        # 3c4f31 <MVM_running_threads_context@@Base+0x384f09>
  8014ff:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  801504:	lea    -0x43c662(%rip),%rsi        # 3c4ea9 <MVM_running_threads_context@@Base+0x384e81>
  80150b:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  801510:	lea    -0x43c642(%rip),%rsi        # 3c4ed5 <MVM_running_threads_context@@Base+0x384ead>
  801517:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  80151c:	lea    -0x43c622(%rip),%rsi        # 3c4f01 <MVM_running_threads_context@@Base+0x384ed9>
  801523:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  801528:	lea    -0x43c6b7(%rip),%rsi        # 3c4e78 <MVM_running_threads_context@@Base+0x384e50>
  80152f:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  801534:	lea    -0x43c6f7(%rip),%rsi        # 3c4e44 <MVM_running_threads_context@@Base+0x384e1c>
  80153b:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  801540:	lea    -0x43c58f(%rip),%rsi        # 3c4fb8 <MVM_running_threads_context@@Base+0x384f90>
  801547:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  80154c:	lea    -0x43c5c8(%rip),%rsi        # 3c4f8b <MVM_running_threads_context@@Base+0x384f63>
  801553:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  801558:	lea    -0x43c603(%rip),%rsi        # 3c4f5c <MVM_running_threads_context@@Base+0x384f34>
  80155f:	jmp    7e9f52 <MVM_interp_run@@Base+0xf2>
  801564:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  801570:	mov    0x38(%rsp),%rsi
  801575:	mov    (%r12),%eax
  801579:	mov    0x70(%rsi),%rcx
  80157d:	mov    (%rcx,%rax,8),%rcx
  801581:	mov    %r12,%rdx
  801584:	test   %rcx,%rcx
  801587:	jne    80159e <MVM_interp_run@@Base+0x1773e>
  801589:	mov    %eax,%edx
  80158b:	mov    %r15,%rdi
  80158e:	vzeroupper
  801591:	call   9cffb0 <MVM_cu_obtain_string@plt>
  801596:	mov    0x28(%rsp),%rdx
  80159b:	mov    %rax,%rcx
  80159e:	mov    %rcx,%rsi
  8015a1:	mov    0x4(%rdx),%ebp
  8015a4:	movzwl 0x8(%rdx),%eax
  8015a8:	mov    0xc(%rdx),%rcx
  8015ac:	mov    0x10(%r15),%rdi
  8015b0:	mov    0xb28(%rdi),%edi
  8015b6:	test   %edi,%edi
  8015b8:	je     8016a0 <MVM_interp_run@@Base+0x17840>
  8015be:	cmp    $0x2,%edi
  8015c1:	jne    8016aa <MVM_interp_run@@Base+0x1784a>
  8015c7:	movb   $0x1,(%rcx,%rax,1)
  8015cb:	mov    %rsp,%rax
  8015ce:	movl   $0x0,(%rax)
  8015d4:	xor    %eax,%eax
  8015d6:	mov    %eax,%ecx
  8015d8:	lea    0xa0(%rsp),%rdx
  8015e0:	mov    $0xffffffffffffffff,%r8
  8015e7:	mov    %r15,%rdi
  8015ea:	mov    %rcx,%r9
  8015ed:	vzeroupper
  8015f0:	call   9d20d0 <MVM_string_utf8_encode_substr@plt>
  8015f5:	mov    0xa0(%rsp),%rbx
  8015fd:	lea    0x1(%rbx),%rcx
  801601:	cmp    $0x1,%rcx
  801605:	mov    %rbx,%r14
  801608:	adc    $0x1,%r14
  80160c:	mov    0x70(%rsp),%rcx
  801611:	mov    (%rcx),%rdi
  801614:	mov    %rax,%rsi
  801617:	mov    %r14,%rdx
  80161a:	xor    %ecx,%ecx
  80161c:	call   9d2b80 <_mi_theap_realloc_zero@plt>
  801621:	test   %rax,%rax
  801624:	je     801706 <MVM_interp_run@@Base+0x178a6>
  80162a:	mov    %rax,%r14
  80162d:	movb   $0x0,(%rax,%rbx,1)
  801631:	lea    -0x42de0f(%rip),%rdx        # 3d3829 <MVM_running_threads_context@@Base+0x393801>
  801638:	xor    %eax,%eax
  80163a:	lea    0xa0(%rsp),%rdi
  801642:	mov    $0xff,%esi
  801647:	mov    %r14,%rcx
  80164a:	mov    %ebp,%r8d
  80164d:	call   9cdfc0 <snprintf@plt>
  801652:	test   %eax,%eax
  801654:	jle    80166e <MVM_interp_run@@Base+0x1780e>
  801656:	mov    0x10(%r15),%rax
  80165a:	mov    0xb20(%rax),%rsi
  801661:	lea    0xa0(%rsp),%rdi
  801669:	call   9d2400 <fputs@plt>
  80166e:	mov    %r14,%rdi
  801671:	call   9ccf10 <mi_free@plt>
  801676:	mov    0x28(%rsp),%rdx
  80167b:	lea    0x14(%rdx),%rax
  80167f:	add    $0x16,%rdx
  801683:	mov    %rdx,%r12
  801686:	lea    0x1d3583(%rip),%rbp        # 9d4c10 <MVM_zig_repr_ops@@Base+0xc48>
  80168d:	movzwl (%rax),%eax
  801690:	mov    %rdx,0x28(%rsp)
  801695:	mov    %eax,%r13d
  801698:	jmp    *0x0(%rbp,%r13,8)
  80169d:	nopl   (%rax)
  8016a0:	cmpb   $0x0,(%rcx,%rax,1)
  8016a4:	je     8015c7 <MVM_interp_run@@Base+0x17767>
  8016aa:	lea    0x14(%rdx),%rax
  8016ae:	add    $0x16,%rdx
  8016b2:	mov    %rdx,%r12
  8016b5:	lea    0x1d3554(%rip),%rbp        # 9d4c10 <MVM_zig_repr_ops@@Base+0xc48>
  8016bc:	movzwl (%rax),%eax
  8016bf:	mov    %rdx,0x28(%rsp)
  8016c4:	mov    %eax,%r13d
  8016c7:	jmp    *0x0(%rbp,%r13,8)
  8016cc:	nopl   0x0(%rax)
  8016d0:	mov    (%r12),%esi
  8016d4:	mov    0x4(%r12),%edx
  8016d9:	add    $0x8,%r12
  8016dd:	mov    %r12,0x28(%rsp)
  8016e2:	mov    %r15,%rdi
  8016e5:	vzeroupper
  8016e8:	call   9d0eb0 <MVM_debugserver_breakpoint_check@plt>
  8016ed:	mov    0x28(%rsp),%rax
  8016f2:	lea    0x2(%rax),%r12
  8016f6:	movzwl (%rax),%eax
  8016f9:	mov    %r12,0x28(%rsp)
  8016fe:	mov    %eax,%r13d
  801701:	jmp    *0x0(%rbp,%r13,8)
  801706:	mov    %r14,%rdi
  801709:	call   9cced0 <MVM_panic_allocation_failed@plt>
  80170e:	int3
  80170f:	int3
