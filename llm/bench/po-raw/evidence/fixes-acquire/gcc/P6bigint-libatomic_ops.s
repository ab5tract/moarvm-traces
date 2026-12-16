
src/6model/reprs/P6bigint.o:     file format elf64-x86-64


Disassembly of section .text:

0000000000000000 <get_storage_spec>:
   0:	lea    0x0(%rip),%rax        # 7 <get_storage_spec+0x7>
   7:	ret
   8:	nopl   0x0(%rax,%rax,1)

0000000000000010 <compose>:
  10:	ret
  11:	nopl   0x0(%rax)
  15:	data16 cs nopw 0x0(%rax,%rax,1)

0000000000000020 <deserialize_stable_size>:
  20:	movl   $0x20,0x20(%rsi)
  27:	ret
  28:	nopl   0x0(%rax,%rax,1)

0000000000000030 <unmanaged_size>:
  30:	mov    (%rdx),%rdx
  33:	xor    %eax,%eax
  35:	cmp    $0xffffffff,%edx
  38:	je     3e <unmanaged_size+0xe>
  3a:	movslq 0x4(%rdx),%rax
  3e:	ret
  3f:	nop

0000000000000040 <get_int>:
  40:	sub    $0x28,%rsp
  44:	mov    %rbx,0x8(%rsp)
  49:	mov    (%rcx),%rbx
  4c:	mov    %rbx,%rax
  4f:	sar    $0x20,%rax
  53:	cmp    $0xffffffff,%ebx
  56:	jne    68 <get_int+0x28>
  58:	mov    0x8(%rsp),%rbx
  5d:	add    $0x28,%rsp
  61:	ret
  62:	nopw   0x0(%rax,%rax,1)
  68:	mov    %rbp,0x10(%rsp)
  6d:	mov    %rdi,%rbp
  70:	mov    %rbx,%rdi
  73:	mov    %r14,0x18(%rsp)
  78:	mov    %r15,0x20(%rsp)
  7d:	call   82 <get_int+0x42>
  82:	mov    %eax,%r14d
  85:	cmpl   $0x1,0x8(%rbx)
  89:	je     d0 <get_int+0x90>
  8b:	cmp    $0x3f,%eax
  8e:	jg     e1 <get_int+0xa1>
  90:	movabs $0x7fffffffffffffff,%r15
  9a:	mov    %rbx,%rdi
  9d:	call   a2 <get_int+0x62>
  a2:	mov    %rax,%rdx
  a5:	cmp    %rax,%r15
  a8:	jb     e1 <get_int+0xa1>
  aa:	neg    %rax
  ad:	cmpl   $0x1,0x8(%rbx)
  b1:	mov    0x10(%rsp),%rbp
  b6:	cmovne %rdx,%rax
  ba:	mov    0x18(%rsp),%r14
  bf:	mov    0x20(%rsp),%r15
  c4:	mov    0x8(%rsp),%rbx
  c9:	add    $0x28,%rsp
  cd:	ret
  ce:	xchg   %ax,%ax
  d0:	cmp    $0x40,%eax
  d3:	jg     e1 <get_int+0xa1>
  d5:	movabs $0x8000000000000000,%r15
  df:	jmp    9a <get_int+0x5a>
  e1:	mov    %r14d,%edx
  e4:	lea    0x0(%rip),%rsi        # eb <get_int+0xab>
  eb:	mov    %rbp,%rdi
  ee:	xor    %eax,%eax
  f0:	call   f5 <get_int+0xb5>
  f5:	data16 cs nopw 0x0(%rax,%rax,1)

0000000000000100 <initialize>:
 100:	mov    $0xffffffff,%eax
 105:	mov    %rax,(%rcx)
 108:	ret
 109:	nopl   0x0(%rax)

0000000000000110 <type_object_for>:
 110:	push   %rbx
 111:	mov    %rdi,%rbx
 114:	sub    $0x20,%rsp
 118:	mov    %fs:0x28,%rdx
 121:	mov    %rdx,0x18(%rsp)
 126:	mov    %rsi,%rdx
 129:	lea    0x0(%rip),%rsi        # 130 <type_object_for+0x20>
 130:	call   135 <type_object_for+0x25>
 135:	mov    0x60(%rbx),%edx
 138:	mov    %rax,0x10(%rsp)
 13d:	cmp    $0xf,%edx
 140:	ja     1c0 <type_object_for+0xb0>
 142:	mov    %rax,%rsi
 145:	mov    0x70(%rbx),%rax
 149:	mov    %edx,%ecx
 14b:	lea    0x10(%rsp),%rdi
 150:	add    $0x1,%edx
 153:	mov    %rdi,(%rax,%rcx,8)
 157:	mov    %edx,0x60(%rbx)
 15a:	mov    %rbx,%rdi
 15d:	call   162 <type_object_for+0x52>
 162:	mov    0x10(%rsp),%rsi
 167:	testb  $0x2,0xd(%rsi)
 16b:	je     178 <type_object_for+0x68>
 16d:	test   %rax,%rax
 170:	je     178 <type_object_for+0x68>
 172:	testb  $0x2,0xd(%rax)
 176:	je     1a0 <type_object_for+0x90>
 178:	mov    %rax,0x60(%rsi)
 17c:	movl   $0x20,0x20(%rsi)
 183:	subl   $0x1,0x60(%rbx)
 187:	mov    0x18(%rsp),%rdx
 18c:	sub    %fs:0x28,%rdx
 195:	jne    1d4 <type_object_for+0xc4>
 197:	add    $0x20,%rsp
 19b:	pop    %rbx
 19c:	ret
 19d:	nopl   (%rax)
 1a0:	mov    %rax,%rdx
 1a3:	mov    %rbx,%rdi
 1a6:	mov    %rax,0x8(%rsp)
 1ab:	call   1b0 <type_object_for+0xa0>
 1b0:	mov    0x10(%rsp),%rsi
 1b5:	mov    0x8(%rsp),%rax
 1ba:	jmp    178 <type_object_for+0x68>
 1bc:	nopl   0x0(%rax)
 1c0:	lea    0x10(%rsp),%rsi
 1c5:	mov    %rbx,%rdi
 1c8:	call   1cd <type_object_for+0xbd>
 1cd:	mov    0x10(%rsp),%rsi
 1d2:	jmp    15a <type_object_for+0x4a>
 1d4:	call   1d9 <type_object_for+0xc9>
 1d9:	nopl   0x0(%rax)

00000000000001e0 <gc_cleanup>:
 1e0:	cmpl   $0xffffffff,(%rdx)
 1e3:	jne    1f0 <gc_cleanup+0x10>
 1e5:	ret
 1e6:	cs nopw 0x0(%rax,%rax,1)
 1f0:	sub    $0x18,%rsp
 1f4:	mov    (%rdx),%rdi
 1f7:	mov    %rdx,0x8(%rsp)
 1fc:	call   201 <gc_cleanup+0x21>
 201:	mov    0x8(%rsp),%rdx
 206:	mov    (%rdx),%rdi
 209:	add    $0x18,%rsp
 20d:	jmp    212 <gc_cleanup+0x32>
 212:	nopl   (%rax)
 215:	data16 cs nopw 0x0(%rax,%rax,1)

0000000000000220 <gc_free>:
 220:	cmpl   $0xffffffff,0x18(%rsi)
 224:	jne    230 <gc_free+0x10>
 226:	ret
 227:	nopw   0x0(%rax,%rax,1)
 230:	sub    $0x18,%rsp
 234:	mov    0x18(%rsi),%rdi
 238:	mov    %rsi,0x8(%rsp)
 23d:	call   242 <gc_free+0x22>
 242:	mov    0x8(%rsp),%rsi
 247:	mov    0x18(%rsi),%rdi
 24b:	add    $0x18,%rsp
 24f:	jmp    254 <gc_free+0x34>
 254:	nop
 255:	data16 cs nopw 0x0(%rax,%rax,1)

0000000000000260 <get_boxed_ref>:
 260:	cmp    $0x13,%r8d
 264:	jne    26a <get_boxed_ref+0xa>
 266:	mov    %rcx,%rax
 269:	ret
 26a:	sub    $0x18,%rsp
 26e:	mov    %r8d,%esi
 271:	mov    %rdi,0x8(%rsp)
 276:	call   27b <get_boxed_ref+0x1b>
 27b:	mov    0x8(%rsp),%rdi
 280:	lea    0x0(%rip),%rsi        # 287 <get_boxed_ref+0x27>
 287:	mov    0x1c0(%rax),%rdx
 28e:	xor    %eax,%eax
 290:	call   295 <get_boxed_ref+0x35>
 295:	data16 cs nopw 0x0(%rax,%rax,1)

00000000000002a0 <deserialize>:
 2a0:	sub    $0x38,%rsp
 2a4:	mov    %r8,%rsi
 2a7:	mov    %rbx,0x18(%rsp)
 2ac:	mov    %r8,%rbx
 2af:	mov    %rbp,0x20(%rsp)
 2b4:	mov    %rdi,%rbp
 2b7:	mov    %r12,0x28(%rsp)
 2bc:	mov    %rcx,%r12
 2bf:	call   2c4 <deserialize+0x24>
 2c4:	cmp    $0x1,%rax
 2c8:	je     350 <deserialize+0xb0>
 2ce:	mov    %rbx,%rsi
 2d1:	mov    %rbp,%rdi
 2d4:	mov    %r13,0x30(%rsp)
 2d9:	call   2de <deserialize+0x3e>
 2de:	mov    %rbp,%rdi
 2e1:	mov    %rax,%rsi
 2e4:	call   2e9 <deserialize+0x49>
 2e9:	mov    $0x18,%edi
 2ee:	mov    %rax,%r13
 2f1:	call   2f6 <deserialize+0x56>
 2f6:	mov    %rax,%rbx
 2f9:	test   %rax,%rax
 2fc:	je     302 <deserialize+0x62>
 302:	mov    %rbx,%rdi
 305:	call   30a <deserialize+0x6a>
 30a:	test   %eax,%eax
 30c:	jne    3a6 <deserialize+0x106>
 312:	mov    $0xa,%edx
 317:	mov    %r13,%rsi
 31a:	mov    %rbx,%rdi
 31d:	call   322 <deserialize+0x82>
 322:	test   %eax,%eax
 324:	jne    36d <deserialize+0xcd>
 326:	mov    %r13,%rdi
 329:	call   32e <deserialize+0x8e>
 32e:	mov    %rbx,(%r12)
 332:	mov    0x30(%rsp),%r13
 337:	mov    0x18(%rsp),%rbx
 33c:	mov    0x20(%rsp),%rbp
 341:	mov    0x28(%rsp),%r12
 346:	add    $0x38,%rsp
 34a:	ret
 34b:	nopl   0x0(%rax,%rax,1)
 350:	mov    %rbx,%rsi
 353:	mov    %rbp,%rdi
 356:	call   35b <deserialize+0xbb>
 35b:	mov    $0xffffffff,%edx
 360:	shl    $0x20,%rax
 364:	or     %rdx,%rax
 367:	mov    %rax,(%r12)
 36b:	jmp    337 <deserialize+0x97>
 36d:	mov    %rbx,%rdi
 370:	mov    %eax,0xc(%rsp)
 374:	call   379 <deserialize+0xd9>
 379:	mov    %rbx,%rdi
 37c:	call   381 <deserialize+0xe1>
 381:	mov    %r13,%rdi
 384:	call   389 <deserialize+0xe9>
 389:	mov    0xc(%rsp),%edi
 38d:	call   392 <deserialize+0xf2>
 392:	lea    0x0(%rip),%rsi        # 399 <deserialize+0xf9>
 399:	mov    %rbp,%rdi
 39c:	mov    %rax,%rdx
 39f:	xor    %eax,%eax
 3a1:	call   3a6 <deserialize+0x106>
 3a6:	mov    %rbx,%rdi
 3a9:	mov    %eax,0xc(%rsp)
 3ad:	call   3b2 <deserialize+0x112>
 3b2:	mov    %r13,%rdi
 3b5:	call   3ba <deserialize+0x11a>
 3ba:	mov    0xc(%rsp),%edi
 3be:	call   3c3 <deserialize+0x123>
 3c3:	lea    0x0(%rip),%rsi        # 3ca <deserialize+0x12a>
 3ca:	mov    %rbp,%rdi
 3cd:	mov    %rax,%rdx
 3d0:	xor    %eax,%eax
 3d2:	call   3d7 <deserialize+0x137>
 3d7:	nopw   0x0(%rax,%rax,1)

00000000000003e0 <serialize>:
 3e0:	sub    $0x48,%rsp
 3e4:	mov    %r12,0x38(%rsp)
 3e9:	mov    %rdi,%r12
 3ec:	mov    %rbp,0x30(%rsp)
 3f1:	mov    %r13,0x40(%rsp)
 3f6:	mov    %fs:0x28,%r13
 3ff:	mov    %r13,0x18(%rsp)
 404:	mov    %rcx,%r13
 407:	mov    (%rdx),%rbp
 40a:	cmp    $0xffffffff,%ebp
 40d:	je     4e0 <serialize+0x100>
 413:	lea    0x14(%rsp),%rdx
 418:	mov    $0xa,%esi
 41d:	mov    %rbp,%rdi
 420:	mov    %rbx,0x28(%rsp)
 425:	call   42a <serialize+0x4a>
 42a:	test   %eax,%eax
 42c:	jne    550 <serialize+0x170>
 432:	movslq 0x14(%rsp),%rdx
 437:	mov    %rdx,%rdi
 43a:	mov    %rdx,0x8(%rsp)
 43f:	call   444 <serialize+0x64>
 444:	mov    0x8(%rsp),%rdx
 449:	test   %rax,%rax
 44c:	mov    %rax,%rbx
 44f:	je     455 <serialize+0x75>
 455:	xor    %ecx,%ecx
 457:	mov    $0xa,%r8d
 45d:	mov    %rbx,%rsi
 460:	mov    %rbp,%rdi
 463:	call   468 <serialize+0x88>
 468:	test   %eax,%eax
 46a:	jne    527 <serialize+0x147>
 470:	mov    0x14(%rsp),%eax
 474:	mov    %rbx,%rdx
 477:	mov    %r12,%rdi
 47a:	lea    -0x1(%rax),%ecx
 47d:	mov    0x10(%r12),%rax
 482:	movslq %ecx,%rcx
 485:	mov    0x610(%rax),%rsi
 48c:	call   491 <serialize+0xb1>
 491:	xor    %edx,%edx
 493:	mov    %r13,%rsi
 496:	mov    %r12,%rdi
 499:	mov    %rax,%rbp
 49c:	call   4a1 <serialize+0xc1>
 4a1:	mov    %r12,%rdi
 4a4:	mov    %rbp,%rdx
 4a7:	mov    %r13,%rsi
 4aa:	call   4af <serialize+0xcf>
 4af:	mov    %rbx,%rdi
 4b2:	call   4b7 <serialize+0xd7>
 4b7:	mov    0x18(%rsp),%rax
 4bc:	sub    %fs:0x28,%rax
 4c5:	jne    522 <serialize+0x142>
 4c7:	mov    0x28(%rsp),%rbx
 4cc:	mov    0x30(%rsp),%rbp
 4d1:	mov    0x38(%rsp),%r12
 4d6:	mov    0x40(%rsp),%r13
 4db:	add    $0x48,%rsp
 4df:	ret
 4e0:	mov    $0x1,%edx
 4e5:	mov    %r13,%rsi
 4e8:	call   4ed <serialize+0x10d>
 4ed:	mov    0x18(%rsp),%rax
 4f2:	sub    %fs:0x28,%rax
 4fb:	jne    56b <serialize+0x18b>
 4fd:	mov    %rbp,%rdx
 500:	mov    %r13,%rsi
 503:	mov    0x30(%rsp),%rbp
 508:	mov    0x40(%rsp),%r13
 50d:	mov    %r12,%rdi
 510:	mov    0x38(%rsp),%r12
 515:	sar    $0x20,%rdx
 519:	add    $0x48,%rsp
 51d:	jmp    522 <serialize+0x142>
 522:	call   527 <serialize+0x147>
 527:	mov    %rbx,%rdi
 52a:	mov    %eax,0x8(%rsp)
 52e:	call   533 <serialize+0x153>
 533:	mov    0x8(%rsp),%edi
 537:	call   53c <serialize+0x15c>
 53c:	lea    0x0(%rip),%rsi        # 543 <serialize+0x163>
 543:	mov    %r12,%rdi
 546:	mov    %rax,%rdx
 549:	xor    %eax,%eax
 54b:	call   550 <serialize+0x170>
 550:	mov    %eax,%edi
 552:	call   557 <serialize+0x177>
 557:	lea    0x0(%rip),%rsi        # 55e <serialize+0x17e>
 55e:	mov    %r12,%rdi
 561:	mov    %rax,%rdx
 564:	xor    %eax,%eax
 566:	call   56b <serialize+0x18b>
 56b:	mov    %rbx,0x28(%rsp)
 570:	call   575 <serialize+0x195>
 575:	data16 cs nopw 0x0(%rax,%rax,1)

0000000000000580 <copy_to>:
 580:	sub    $0x28,%rsp
 584:	mov    %rbp,0x18(%rsp)
 589:	mov    %r8,%rbp
 58c:	mov    %rbx,0x10(%rsp)
 591:	mov    (%rdx),%rsi
 594:	cmp    $0xffffffff,%esi
 597:	je     5d5 <copy_to+0x55>
 599:	mov    %r14,0x20(%rsp)
 59e:	mov    %rdi,%r14
 5a1:	mov    $0x18,%edi
 5a6:	mov    %rsi,0x8(%rsp)
 5ab:	call   5b0 <copy_to+0x30>
 5b0:	mov    0x8(%rsp),%rsi
 5b5:	test   %rax,%rax
 5b8:	mov    %rax,%rbx
 5bb:	je     5c1 <copy_to+0x41>
 5c1:	mov    %rbx,%rdi
 5c4:	call   5c9 <copy_to+0x49>
 5c9:	test   %eax,%eax
 5cb:	jne    617 <copy_to+0x97>
 5cd:	mov    0x20(%rsp),%r14
 5d2:	mov    %rbx,%rsi
 5d5:	mov    0x0(%rbp),%rbx
 5d9:	mov    %rsi,0x0(%rbp)
 5dd:	cmp    $0xffffffff,%ebx
 5e0:	je     608 <copy_to+0x88>
 5e2:	test   %rbx,%rbx
 5e5:	je     608 <copy_to+0x88>
 5e7:	mov    %rbx,%rdi
 5ea:	call   5ef <copy_to+0x6f>
 5ef:	mov    0x18(%rsp),%rbp
 5f4:	mov    %rbx,%rdi
 5f7:	mov    0x10(%rsp),%rbx
 5fc:	add    $0x28,%rsp
 600:	jmp    605 <copy_to+0x85>
 605:	nopl   (%rax)
 608:	mov    0x10(%rsp),%rbx
 60d:	mov    0x18(%rsp),%rbp
 612:	add    $0x28,%rsp
 616:	ret
 617:	mov    %rbx,%rdi
 61a:	mov    %eax,0x8(%rsp)
 61e:	call   623 <copy_to+0xa3>
 623:	mov    0x8(%rsp),%edi
 627:	call   62c <copy_to+0xac>
 62c:	lea    0x0(%rip),%rsi        # 633 <copy_to+0xb3>
 633:	mov    %r14,%rdi
 636:	mov    %rax,%rdx
 639:	xor    %eax,%eax
 63b:	call   640 <MVM_p6bigint_get_int64>

0000000000000640 <MVM_p6bigint_get_int64>:
 640:	sub    $0x28,%rsp
 644:	mov    %rbx,0x8(%rsp)
 649:	mov    (%rsi),%rbx
 64c:	mov    %rbx,%rax
 64f:	sar    $0x20,%rax
 653:	cmp    $0xffffffff,%ebx
 656:	je     6b4 <MVM_p6bigint_get_int64+0x74>
 658:	mov    %r15,0x20(%rsp)
 65d:	mov    %rdi,%r15
 660:	mov    %rbx,%rdi
 663:	mov    %r14,0x18(%rsp)
 668:	mov    %rbp,0x10(%rsp)
 66d:	call   672 <MVM_p6bigint_get_int64+0x32>
 672:	mov    %eax,%r14d
 675:	cmpl   $0x1,0x8(%rbx)
 679:	je     6c0 <MVM_p6bigint_get_int64+0x80>
 67b:	cmp    $0x3f,%eax
 67e:	jg     6d1 <MVM_p6bigint_get_int64+0x91>
 680:	movabs $0x7fffffffffffffff,%rbp
 68a:	mov    %rbx,%rdi
 68d:	call   692 <MVM_p6bigint_get_int64+0x52>
 692:	cmp    %rax,%rbp
 695:	jb     6d1 <MVM_p6bigint_get_int64+0x91>
 697:	mov    %rax,%rdx
 69a:	mov    0x10(%rsp),%rbp
 69f:	mov    0x18(%rsp),%r14
 6a4:	neg    %rdx
 6a7:	cmpl   $0x1,0x8(%rbx)
 6ab:	mov    0x20(%rsp),%r15
 6b0:	cmove  %rdx,%rax
 6b4:	mov    0x8(%rsp),%rbx
 6b9:	add    $0x28,%rsp
 6bd:	ret
 6be:	xchg   %ax,%ax
 6c0:	cmp    $0x40,%eax
 6c3:	jg     6d1 <MVM_p6bigint_get_int64+0x91>
 6c5:	movabs $0x8000000000000000,%rbp
 6cf:	jmp    68a <MVM_p6bigint_get_int64+0x4a>
 6d1:	mov    %r14d,%edx
 6d4:	lea    0x0(%rip),%rsi        # 6db <MVM_p6bigint_get_int64+0x9b>
 6db:	mov    %r15,%rdi
 6de:	xor    %eax,%eax
 6e0:	call   6e5 <MVM_p6bigint_get_int64+0xa5>
 6e5:	data16 cs nopw 0x0(%rax,%rax,1)

00000000000006f0 <MVM_p6bigint_store_as_mp_int>:
 6f0:	push   %r14
 6f2:	mov    %rdi,%r14
 6f5:	mov    $0x18,%edi
 6fa:	push   %r12
 6fc:	mov    %rsi,%r12
 6ff:	push   %rbp
 700:	mov    %rdx,%rbp
 703:	push   %rbx
 704:	sub    $0x18,%rsp
 708:	call   70d <MVM_p6bigint_store_as_mp_int+0x1d>
 70d:	test   %rax,%rax
 710:	je     716 <MVM_p6bigint_store_as_mp_int+0x26>
 716:	mov    %rax,%rbx
 719:	mov    %rbp,%rsi
 71c:	mov    %rbx,%rdi
 71f:	call   724 <MVM_p6bigint_store_as_mp_int+0x34>
 724:	test   %eax,%eax
 726:	jne    737 <MVM_p6bigint_store_as_mp_int+0x47>
 728:	mov    %rbx,(%r12)
 72c:	add    $0x18,%rsp
 730:	pop    %rbx
 731:	pop    %rbp
 732:	pop    %r12
 734:	pop    %r14
 736:	ret
 737:	mov    %rbx,%rdi
 73a:	mov    %eax,0xc(%rsp)
 73e:	call   743 <MVM_p6bigint_store_as_mp_int+0x53>
 743:	mov    0xc(%rsp),%edi
 747:	call   74c <MVM_p6bigint_store_as_mp_int+0x5c>
 74c:	mov    %rbp,%rdx
 74f:	lea    0x0(%rip),%rsi        # 756 <MVM_p6bigint_store_as_mp_int+0x66>
 756:	mov    %r14,%rdi
 759:	mov    %rax,%rcx
 75c:	xor    %eax,%eax
 75e:	call   763 <MVM_p6bigint_store_as_mp_int+0x73>
 763:	xchg   %ax,%ax
 765:	data16 cs nopw 0x0(%rax,%rax,1)

0000000000000770 <set_int>:
 770:	sub    $0x28,%rsp
 774:	mov    %fs:0x28,%rax
 77d:	mov    %rax,0x18(%rsp)
 782:	mov    $0x80000000,%eax
 787:	add    %r8,%rax
 78a:	shr    $0x20,%rax
 78e:	jne    7e0 <set_int+0x70>
 790:	movl   $0xffffffff,0x10(%rsp)
 798:	mov    %r8d,0x14(%rsp)
 79d:	mov    0x10(%rsp),%rax
 7a2:	mov    (%rcx),%rdi
 7a5:	mov    %rax,(%rcx)
 7a8:	cmp    $0xffffffff,%edi
 7ab:	je     7c6 <set_int+0x56>
 7ad:	test   %rdi,%rdi
 7b0:	je     7c6 <set_int+0x56>
 7b2:	mov    %rdi,0x8(%rsp)
 7b7:	call   7bc <set_int+0x4c>
 7bc:	mov    0x8(%rsp),%rdi
 7c1:	call   7c6 <set_int+0x56>
 7c6:	mov    0x18(%rsp),%rax
 7cb:	sub    %fs:0x28,%rax
 7d4:	jne    7f9 <set_int+0x89>
 7d6:	add    $0x28,%rsp
 7da:	ret
 7db:	nopl   0x0(%rax,%rax,1)
 7e0:	lea    0x10(%rsp),%rsi
 7e5:	mov    %r8,%rdx
 7e8:	mov    %rcx,0x8(%rsp)
 7ed:	call   7f2 <set_int+0x82>
 7f2:	mov    0x8(%rsp),%rcx
 7f7:	jmp    79d <set_int+0x2d>
 7f9:	call   7fe <set_int+0x8e>
 7fe:	xchg   %ax,%ax

0000000000000800 <MVM_p6bigint_store_uint64_as_mp_int>:
 800:	push   %r14
 802:	mov    %rdi,%r14
 805:	mov    $0x18,%edi
 80a:	push   %r12
 80c:	mov    %rsi,%r12
 80f:	push   %rbp
 810:	mov    %rdx,%rbp
 813:	push   %rbx
 814:	sub    $0x18,%rsp
 818:	call   81d <MVM_p6bigint_store_uint64_as_mp_int+0x1d>
 81d:	test   %rax,%rax
 820:	je     826 <MVM_p6bigint_store_uint64_as_mp_int+0x26>
 826:	mov    %rax,%rbx
 829:	mov    %rbp,%rsi
 82c:	mov    %rbx,%rdi
 82f:	call   834 <MVM_p6bigint_store_uint64_as_mp_int+0x34>
 834:	test   %eax,%eax
 836:	jne    847 <MVM_p6bigint_store_uint64_as_mp_int+0x47>
 838:	mov    %rbx,(%r12)
 83c:	add    $0x18,%rsp
 840:	pop    %rbx
 841:	pop    %rbp
 842:	pop    %r12
 844:	pop    %r14
 846:	ret
 847:	mov    %rbx,%rdi
 84a:	mov    %eax,0xc(%rsp)
 84e:	call   853 <MVM_p6bigint_store_uint64_as_mp_int+0x53>
 853:	mov    0xc(%rsp),%edi
 857:	call   85c <MVM_p6bigint_store_uint64_as_mp_int+0x5c>
 85c:	mov    %rbp,%rdx
 85f:	lea    0x0(%rip),%rsi        # 866 <MVM_p6bigint_store_uint64_as_mp_int+0x66>
 866:	mov    %r14,%rdi
 869:	mov    %rax,%rcx
 86c:	xor    %eax,%eax
 86e:	call   873 <MVM_p6bigint_store_uint64_as_mp_int+0x73>
 873:	xchg   %ax,%ax
 875:	data16 cs nopw 0x0(%rax,%rax,1)

0000000000000880 <set_uint>:
 880:	sub    $0x28,%rsp
 884:	mov    %fs:0x28,%rax
 88d:	mov    %rax,0x18(%rsp)
 892:	xor    %eax,%eax
 894:	cmp    $0x7fffffff,%r8
 89b:	ja     8f0 <set_uint+0x70>
 89d:	movl   $0xffffffff,0x10(%rsp)
 8a5:	mov    %r8d,0x14(%rsp)
 8aa:	mov    0x10(%rsp),%rax
 8af:	mov    (%rcx),%rdi
 8b2:	mov    %rax,(%rcx)
 8b5:	cmp    $0xffffffff,%edi
 8b8:	je     8d3 <set_uint+0x53>
 8ba:	test   %rdi,%rdi
 8bd:	je     8d3 <set_uint+0x53>
 8bf:	mov    %rdi,0x8(%rsp)
 8c4:	call   8c9 <set_uint+0x49>
 8c9:	mov    0x8(%rsp),%rdi
 8ce:	call   8d3 <set_uint+0x53>
 8d3:	mov    0x18(%rsp),%rax
 8d8:	sub    %fs:0x28,%rax
 8e1:	jne    909 <set_uint+0x89>
 8e3:	add    $0x28,%rsp
 8e7:	ret
 8e8:	nopl   0x0(%rax,%rax,1)
 8f0:	lea    0x10(%rsp),%rsi
 8f5:	mov    %r8,%rdx
 8f8:	mov    %rcx,0x8(%rsp)
 8fd:	call   902 <set_uint+0x82>
 902:	mov    0x8(%rsp),%rcx
 907:	jmp    8aa <set_uint+0x2a>
 909:	call   90e <set_uint+0x8e>
 90e:	xchg   %ax,%ax

0000000000000910 <MVM_p6bigint_get_uint64>:
 910:	sub    $0x18,%rsp
 914:	mov    %rbx,0x8(%rsp)
 919:	mov    (%rsi),%rbx
 91c:	cmp    $0xffffffff,%ebx
 91f:	je     958 <MVM_p6bigint_get_uint64+0x48>
 921:	mov    %r14,0x10(%rsp)
 926:	mov    %rdi,%r14
 929:	cmpl   $0x1,0x8(%rbx)
 92d:	je     97c <MVM_p6bigint_get_uint64+0x6c>
 92f:	mov    %rbx,%rdi
 932:	call   937 <MVM_p6bigint_get_uint64+0x27>
 937:	cmp    $0x40,%eax
 93a:	jg     969 <MVM_p6bigint_get_uint64+0x59>
 93c:	mov    0x10(%rsp),%r14
 941:	mov    %rbx,%rdi
 944:	mov    0x8(%rsp),%rbx
 949:	add    $0x18,%rsp
 94d:	jmp    952 <MVM_p6bigint_get_uint64+0x42>
 952:	nopw   0x0(%rax,%rax,1)
 958:	mov    %rbx,%rax
 95b:	mov    0x8(%rsp),%rbx
 960:	add    $0x18,%rsp
 964:	sar    $0x20,%rax
 968:	ret
 969:	mov    %eax,%edx
 96b:	lea    0x0(%rip),%rsi        # 972 <MVM_p6bigint_get_uint64+0x62>
 972:	mov    %r14,%rdi
 975:	xor    %eax,%eax
 977:	call   97c <MVM_p6bigint_get_uint64+0x6c>
 97c:	lea    0x0(%rip),%rsi        # 983 <MVM_p6bigint_get_uint64+0x73>
 983:	xor    %eax,%eax
 985:	call   98a <MVM_p6bigint_get_uint64+0x7a>
 98a:	nopw   0x0(%rax,%rax,1)

0000000000000990 <get_uint>:
 990:	mov    %rcx,%rsi
 993:	jmp    998 <get_uint+0x8>
 998:	nopl   0x0(%rax,%rax,1)

00000000000009a0 <MVMP6bigint_initialize>:
 9a0:	lea    0x0(%rip),%rax        # 9a7 <MVMP6bigint_initialize+0x7>
 9a7:	ret

Disassembly of section .text.unlikely:

0000000000000000 <deserialize.cold>:
   0:	mov    $0x18,%edi
   5:	call   a <deserialize.cold+0xa>
   a:	mov    %rax,%rbx
   d:	jmp    12 <serialize.cold>

0000000000000012 <serialize.cold>:
  12:	mov    %rdx,%rdi
  15:	call   1a <serialize.cold+0x8>
  1a:	movslq 0x14(%rsp),%rdx
  1f:	mov    %rax,%rbx
  22:	jmp    27 <copy_to.cold>

0000000000000027 <copy_to.cold>:
  27:	mov    $0x18,%edi
  2c:	mov    %rsi,0x8(%rsp)
  31:	call   36 <copy_to.cold+0xf>
  36:	mov    0x8(%rsp),%rsi
  3b:	mov    %rax,%rbx
  3e:	jmp    43 <MVM_p6bigint_store_as_mp_int.cold>

0000000000000043 <MVM_p6bigint_store_as_mp_int.cold>:
  43:	mov    $0x18,%edi
  48:	call   4d <MVM_p6bigint_store_as_mp_int.cold+0xa>
  4d:	mov    %rax,%rbx
  50:	jmp    55 <MVM_p6bigint_store_uint64_as_mp_int.cold>

0000000000000055 <MVM_p6bigint_store_uint64_as_mp_int.cold>:
  55:	mov    $0x18,%edi
  5a:	call   5f <MVM_p6bigint_store_uint64_as_mp_int.cold+0xa>
  5f:	mov    %rax,%rbx
  62:	jmp    67 <.LC1+0x7>
