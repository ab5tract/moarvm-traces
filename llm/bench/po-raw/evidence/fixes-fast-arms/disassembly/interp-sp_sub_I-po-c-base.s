  7fff92:	mov    %rax,%r12
  7fff95:	movzwl (%rcx),%eax
  7fff98:	mov    %r12,0x20(%rsp)
  7fff9d:	mov    %eax,%r13d
  7fffa0:	jmp    *0x0(%rbp,%r13,8)
  7fffa5:	data16 cs nopw 0x0(%rax,%rax,1)
  7fffb0:	mov    (%r12),%esi
  7fffb4:	mov    0x4(%r12),%edx
  7fffb9:	add    $0x8,%r12
  7fffbd:	mov    %r12,0x20(%rsp)
  7fffc2:	mov    %r15,%rdi
  7fffc5:	vzeroupper
  7fffc8:	call   9d0a60 <MVM_debugserver_breakpoint_check@plt>
  7fffcd:	mov    0x20(%rsp),%rax
  7fffd2:	lea    0x2(%rax),%r12
  7fffd6:	movzwl (%rax),%eax
  7fffd9:	mov    %r12,0x20(%rsp)
  7fffde:	mov    %eax,%r13d
  7fffe1:	jmp    *0x0(%rbp,%r13,8)
  7fffe6:	movzwl 0xa(%r12),%eax
  7fffec:	mov    %eax,%r14d
  7fffef:	mov    0x28(%rsp),%rax
  7ffff4:	movzwl 0x6(%r12),%ecx
  7ffffa:	mov    (%rax,%rcx,8),%rcx
  7ffffe:	mov    0x18(%rcx),%rdx
  800002:	add    $0x18,%rcx
  800006:	test   %rdx,%rdx
  800009:	cmovne %rdx,%rcx
  80000d:	movzwl 0x8(%r12),%edx
  800013:	mov    (%rax,%rdx,8),%rax
  800017:	mov    0x18(%rax),%rdx
  80001b:	add    $0x18,%rax
  80001f:	test   %rdx,%rdx
  800022:	cmovne %rdx,%rax
  800026:	mov    -0x18(%rcx,%r14,1),%rcx
  80002b:	mov    -0x18(%rax,%r14,1),%rax
  800030:	cmp    $0xffffffff,%ecx
  800033:	jne    8000f3 <MVM_interp_run@@Base+0x16493>
  800039:	mov    %eax,%edx
  80003b:	cmp    $0xffffffff,%edx
  80003e:	jne    8000f3 <MVM_interp_run@@Base+0x16493>
  800044:	sar    $0x20,%rcx
  800048:	sar    $0x20,%rax
  80004c:	mov    %rcx,%rbx
  80004f:	sub    %rax,%rbx
  800052:	movslq %ebx,%rax
  800055:	cmp    %rbx,%rax
  800058:	jne    8000f3 <MVM_interp_run@@Base+0x16493>
  80005e:	lea    -0xf(%rbx),%rax
  800062:	cmp    $0xffffffffffffffef,%rax
  800066:	ja     8000ce <MVM_interp_run@@Base+0x1646e>
  800068:	mov    %r15,%rdi
  80006b:	mov    0x20(%rsp),%r15
  800070:	movzwl 0x2(%r15),%ebp
  800075:	cmpq   $0x0,0x40(%rdi)
  80007a:	je     800084 <MVM_interp_run@@Base+0x16424>
  80007c:	vzeroupper
  80007f:	call   7ab4b0 <MVMP6str_get_str@@Base+0xf00>
  800084:	test   %bp,%bp
  800087:	je     8003e6 <MVM_interp_run@@Base+0x16786>
  80008d:	movzwl %bp,%eax
  800090:	mov    %eax,%r12d
  800093:	mov    0x38(%rsp),%r13
  800098:	mov    0x30(%r13),%rax
  80009c:	lea    (%r12,%rax,1),%rcx
  8000a0:	cmp    0x38(%r13),%rcx
  8000a4:	jb     7ffe19 <MVM_interp_run@@Base+0x161b9>
  8000aa:	nopw   0x0(%rax,%rax,1)
  8000b0:	mov    %r13,%rdi
  8000b3:	vzeroupper
  8000b6:	call   7ab8b0 <MVMP6str_get_str@@Base+0x1300>
  8000bb:	mov    0x30(%r13),%rax
  8000bf:	lea    (%r12,%rax,1),%rcx
  8000c3:	cmp    0x38(%r13),%rcx
  8000c7:	jae    8000b0 <MVM_interp_run@@Base+0x16450>
  8000c9:	jmp    7ffe19 <MVM_interp_run@@Base+0x161b9>
  8000ce:	mov    0x10(%r15),%rax
  8000d2:	mov    0x20(%rsp),%rcx
  8000d7:	movzwl 0xc(%rcx),%ecx
  8000db:	shl    $0x7,%ecx
  8000de:	add    0x538(%rax),%rcx
  8000e5:	mov    0x28(%rcx,%rbx,8),%r12
  8000ea:	test   %r12,%r12
  8000ed:	jne    7fff74 <MVM_interp_run@@Base+0x16314>
  8000f3:	mov    %r15,%rdi
  8000f6:	mov    0x20(%rsp),%r15
  8000fb:	movzwl 0x2(%r15),%ebx
  800100:	cmpq   $0x0,0x40(%rdi)
  800105:	je     80010f <MVM_interp_run@@Base+0x164af>
  800107:	vzeroupper
  80010a:	call   7ab4b0 <MVMP6str_get_str@@Base+0xf00>
  80010f:	test   %bx,%bx
  800112:	je     8003e6 <MVM_interp_run@@Base+0x16786>
  800118:	movzwl %bx,%eax
  80011b:	mov    %eax,%r12d
  80011e:	mov    0x38(%rsp),%r13
  800123:	mov    0x30(%r13),%rax
  800127:	lea    (%r12,%rax,1),%rcx
  80012b:	cmp    0x38(%r13),%rcx
  80012f:	jb     800159 <MVM_interp_run@@Base+0x164f9>
  800131:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  800140:	mov    %r13,%rdi
  800143:	vzeroupper
  800146:	call   7ab8b0 <MVMP6str_get_str@@Base+0x1300>
  80014b:	mov    0x30(%r13),%rax
  80014f:	lea    (%r12,%rax,1),%rcx
  800153:	cmp    0x38(%r13),%rcx
  800157:	jae    800140 <MVM_interp_run@@Base+0x164e0>
  800159:	mov    %rax,%r12
  80015c:	mov    %rcx,0x30(%r13)
  800160:	mov    0x1a8(%r13),%rax
  800167:	mov    0x68(%rax),%rax
  80016b:	movzwl 0x4(%r15),%ecx
  800170:	mov    (%rax,%rcx,8),%rax
  800174:	mov    %rax,0x10(%r12)
  800179:	mov    %bx,0xe(%r12)
  80017f:	mov    0x0(%r13),%eax
  800183:	mov    %eax,0x8(%r12)
  800188:	mov    0x28(%rsp),%rax
  80018d:	mov    0x20(%rsp),%rcx
  800192:	movzwl 0x6(%rcx),%edx
  800196:	mov    (%rax,%rdx,8),%rdx
  80019a:	mov    0x18(%rdx),%rsi
  80019e:	add    $0x18,%rdx
  8001a2:	test   %rsi,%rsi
  8001a5:	cmovne %rsi,%rdx
  8001a9:	movzwl 0x8(%rcx),%ecx
  8001ad:	mov    (%rax,%rcx,8),%rax
  8001b1:	mov    0x18(%rax),%rcx
  8001b5:	add    $0x18,%rax
  8001b9:	test   %rcx,%rcx
  8001bc:	cmovne %rcx,%rax
  8001c0:	lea    (%rdx,%r14,1),%rsi
  8001c4:	add    $0xffffffffffffffe8,%rsi
  8001c8:	lea    (%rax,%r14,1),%rdx
  8001cc:	add    $0xffffffffffffffe8,%rdx
  8001d0:	mov    %r14,%rcx
  8001d3:	add    %r12,%rcx
  8001d6:	mov    %r13,%rdi
  8001d9:	vzeroupper
  8001dc:	call   9d09d0 <MVM_bigint_fallback_sub@plt>
  8001e1:	jmp    7fff71 <MVM_interp_run@@Base+0x16311>
  8001e6:	movzwl 0xa(%r12),%eax
