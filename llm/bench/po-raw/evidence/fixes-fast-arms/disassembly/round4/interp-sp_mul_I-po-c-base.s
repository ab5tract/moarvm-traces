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
