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
