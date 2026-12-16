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
  8001ec:	mov    %eax,%r14d
  8001ef:	mov    0x28(%rsp),%rax
  8001f4:	movzwl 0x6(%r12),%ecx
  8001fa:	mov    (%rax,%rcx,8),%rcx
  8001fe:	mov    0x18(%rcx),%rdx
  800202:	add    $0x18,%rcx
  800206:	test   %rdx,%rdx
  800209:	cmovne %rdx,%rcx
  80020d:	movzwl 0x8(%r12),%edx
  800213:	mov    (%rax,%rdx,8),%rax
  800217:	mov    0x18(%rax),%rdx
  80021b:	add    $0x18,%rax
  80021f:	test   %rdx,%rdx
  800222:	cmovne %rdx,%rax
  800226:	mov    -0x18(%rcx,%r14,1),%rcx
  80022b:	mov    -0x18(%rax,%r14,1),%rax
  800230:	cmp    $0xffffffff,%ecx
  800233:	jne    8002f3 <MVM_interp_run@@Base+0x16693>
  800239:	mov    %eax,%edx
  80023b:	cmp    $0xffffffff,%edx
  80023e:	jne    8002f3 <MVM_interp_run@@Base+0x16693>
  800244:	sar    $0x20,%rcx
  800248:	sar    $0x20,%rax
  80024c:	mov    %rax,%rbx
  80024f:	imul   %rcx,%rbx
  800253:	movslq %ebx,%rax
  800256:	cmp    %rbx,%rax
  800259:	jne    8002f3 <MVM_interp_run@@Base+0x16693>
  80025f:	lea    -0xf(%rbx),%rax
  800263:	cmp    $0xffffffffffffffef,%rax
  800267:	ja     8002ce <MVM_interp_run@@Base+0x1666e>
  800269:	mov    %r15,%rdi
  80026c:	mov    0x20(%rsp),%r15
  800271:	movzwl 0x2(%r15),%ebp
  800276:	cmpq   $0x0,0x40(%rdi)
  80027b:	je     800285 <MVM_interp_run@@Base+0x16625>
  80027d:	vzeroupper
  800280:	call   7ab4b0 <MVMP6str_get_str@@Base+0xf00>
  800285:	test   %bp,%bp
  800288:	je     8003e6 <MVM_interp_run@@Base+0x16786>
  80028e:	movzwl %bp,%eax
  800291:	mov    %eax,%r12d
  800294:	mov    0x38(%rsp),%r13
  800299:	mov    0x30(%r13),%rax
  80029d:	lea    (%r12,%rax,1),%rcx
  8002a1:	cmp    0x38(%r13),%rcx
  8002a5:	jb     7ffe19 <MVM_interp_run@@Base+0x161b9>
  8002ab:	nopl   0x0(%rax,%rax,1)
  8002b0:	mov    %r13,%rdi
  8002b3:	vzeroupper
  8002b6:	call   7ab8b0 <MVMP6str_get_str@@Base+0x1300>
  8002bb:	mov    0x30(%r13),%rax
  8002bf:	lea    (%r12,%rax,1),%rcx
  8002c3:	cmp    0x38(%r13),%rcx
  8002c7:	jae    8002b0 <MVM_interp_run@@Base+0x16650>
  8002c9:	jmp    7ffe19 <MVM_interp_run@@Base+0x161b9>
  8002ce:	mov    0x10(%r15),%rax
  8002d2:	mov    0x20(%rsp),%rcx
  8002d7:	movzwl 0xc(%rcx),%ecx
  8002db:	shl    $0x7,%ecx
  8002de:	add    0x538(%rax),%rcx
  8002e5:	mov    0x28(%rcx,%rbx,8),%r12
  8002ea:	test   %r12,%r12
  8002ed:	jne    7fff74 <MVM_interp_run@@Base+0x16314>
  8002f3:	mov    %r15,%rdi
  8002f6:	mov    0x20(%rsp),%r15
  8002fb:	movzwl 0x2(%r15),%ebx
  800300:	cmpq   $0x0,0x40(%rdi)
  800305:	je     80030f <MVM_interp_run@@Base+0x166af>
  800307:	vzeroupper
  80030a:	call   7ab4b0 <MVMP6str_get_str@@Base+0xf00>
  80030f:	test   %bx,%bx
  800312:	je     8003e6 <MVM_interp_run@@Base+0x16786>
  800318:	movzwl %bx,%eax
  80031b:	mov    %eax,%r12d
  80031e:	mov    0x38(%rsp),%r13
  800323:	mov    0x30(%r13),%rax
  800327:	lea    (%r12,%rax,1),%rcx
  80032b:	cmp    0x38(%r13),%rcx
  80032f:	jb     800359 <MVM_interp_run@@Base+0x166f9>
  800331:	data16 data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  800340:	mov    %r13,%rdi
  800343:	vzeroupper
  800346:	call   7ab8b0 <MVMP6str_get_str@@Base+0x1300>
  80034b:	mov    0x30(%r13),%rax
  80034f:	lea    (%r12,%rax,1),%rcx
  800353:	cmp    0x38(%r13),%rcx
  800357:	jae    800340 <MVM_interp_run@@Base+0x166e0>
  800359:	mov    %rax,%r12
  80035c:	mov    %rcx,0x30(%r13)
  800360:	mov    0x1a8(%r13),%rax
  800367:	mov    0x68(%rax),%rax
  80036b:	movzwl 0x4(%r15),%ecx
  800370:	mov    (%rax,%rcx,8),%rax
  800374:	mov    %rax,0x10(%r12)
  800379:	mov    %bx,0xe(%r12)
  80037f:	mov    0x0(%r13),%eax
  800383:	mov    %eax,0x8(%r12)
  800388:	mov    0x28(%rsp),%rax
  80038d:	mov    0x20(%rsp),%rcx
  800392:	movzwl 0x6(%rcx),%edx
  800396:	mov    (%rax,%rdx,8),%rdx
  80039a:	mov    0x18(%rdx),%rsi
  80039e:	add    $0x18,%rdx
  8003a2:	test   %rsi,%rsi
  8003a5:	cmovne %rsi,%rdx
  8003a9:	movzwl 0x8(%rcx),%ecx
  8003ad:	mov    (%rax,%rcx,8),%rax
  8003b1:	mov    0x18(%rax),%rcx
  8003b5:	add    $0x18,%rax
  8003b9:	test   %rcx,%rcx
  8003bc:	cmovne %rcx,%rax
  8003c0:	lea    (%rdx,%r14,1),%rsi
  8003c4:	add    $0xffffffffffffffe8,%rsi
  8003c8:	lea    (%rax,%r14,1),%rdx
  8003cc:	add    $0xffffffffffffffe8,%rdx
  8003d0:	mov    %r14,%rcx
  8003d3:	add    %r12,%rcx
  8003d6:	mov    %r13,%rdi
  8003d9:	vzeroupper
  8003dc:	call   9d09e0 <MVM_bigint_fallback_mul@plt>
  8003e1:	jmp    7fff71 <MVM_interp_run@@Base+0x16311>
  8003e6:	lea    -0x5c01e9(%rip),%rsi        # 240204 <MVM_running_threads_context@@Base+0x2001dc>
