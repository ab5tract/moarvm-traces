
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
 3e4:	mov    %r12,0x30(%rsp)
 3e9:	mov    %rdi,%r12
 3ec:	mov    %rbp,0x28(%rsp)
 3f1:	mov    %r13,0x38(%rsp)
 3f6:	mov    %fs:0x28,%r13
 3ff:	mov    %r13,0x18(%rsp)
 404:	mov    %rcx,%r13
 407:	mov    (%rdx),%rbp
 40a:	cmp    $0xffffffff,%ebp
 40d:	je     4f0 <serialize+0x110>
 413:	lea    0x14(%rsp),%rdx
 418:	mov    $0xa,%esi
 41d:	mov    %rbp,%rdi
 420:	mov    %rbx,0x20(%rsp)
 425:	mov    %r14,0x40(%rsp)
 42a:	call   42f <serialize+0x4f>
 42f:	test   %eax,%eax
 431:	jne    560 <serialize+0x180>
 437:	movslq 0x14(%rsp),%rax
 43c:	mov    %rax,%rdi
 43f:	mov    %rax,%r14
 442:	call   447 <serialize+0x67>
 447:	mov    %rax,%rbx
 44a:	test   %rax,%rax
 44d:	je     453 <serialize+0x73>
 453:	movslq 0x14(%rsp),%rdx
 458:	xor    %ecx,%ecx
 45a:	mov    $0xa,%r8d
 460:	mov    %rbx,%rsi
 463:	mov    %rbp,%rdi
 466:	call   46b <serialize+0x8b>
 46b:	test   %eax,%eax
 46d:	jne    537 <serialize+0x157>
 473:	mov    0x14(%rsp),%eax
 477:	mov    %rbx,%rdx
 47a:	mov    %r12,%rdi
 47d:	lea    -0x1(%rax),%ecx
 480:	mov    0x10(%r12),%rax
 485:	movslq %ecx,%rcx
 488:	mov    0x610(%rax),%rsi
 48f:	call   494 <serialize+0xb4>
 494:	xor    %edx,%edx
 496:	mov    %r13,%rsi
 499:	mov    %r12,%rdi
 49c:	mov    %rax,%rbp
 49f:	call   4a4 <serialize+0xc4>
 4a4:	mov    %r12,%rdi
 4a7:	mov    %rbp,%rdx
 4aa:	mov    %r13,%rsi
 4ad:	call   4b2 <serialize+0xd2>
 4b2:	mov    %rbx,%rdi
 4b5:	call   4ba <serialize+0xda>
 4ba:	mov    0x18(%rsp),%rax
 4bf:	sub    %fs:0x28,%rax
 4c8:	jne    532 <serialize+0x152>
 4ca:	mov    0x20(%rsp),%rbx
 4cf:	mov    0x40(%rsp),%r14
 4d4:	mov    0x28(%rsp),%rbp
 4d9:	mov    0x30(%rsp),%r12
 4de:	mov    0x38(%rsp),%r13
 4e3:	add    $0x48,%rsp
 4e7:	ret
 4e8:	nopl   0x0(%rax,%rax,1)
 4f0:	mov    $0x1,%edx
 4f5:	mov    %r13,%rsi
 4f8:	call   4fd <serialize+0x11d>
 4fd:	mov    0x18(%rsp),%rax
 502:	sub    %fs:0x28,%rax
 50b:	jne    57b <serialize+0x19b>
 50d:	mov    %rbp,%rdx
 510:	mov    %r13,%rsi
 513:	mov    0x28(%rsp),%rbp
 518:	mov    0x38(%rsp),%r13
 51d:	mov    %r12,%rdi
 520:	mov    0x30(%rsp),%r12
 525:	sar    $0x20,%rdx
 529:	add    $0x48,%rsp
 52d:	jmp    532 <serialize+0x152>
 532:	call   537 <serialize+0x157>
 537:	mov    %rbx,%rdi
 53a:	mov    %eax,0xc(%rsp)
 53e:	call   543 <serialize+0x163>
 543:	mov    0xc(%rsp),%edi
 547:	call   54c <serialize+0x16c>
 54c:	lea    0x0(%rip),%rsi        # 553 <serialize+0x173>
 553:	mov    %r12,%rdi
 556:	mov    %rax,%rdx
 559:	xor    %eax,%eax
 55b:	call   560 <serialize+0x180>
 560:	mov    %eax,%edi
 562:	call   567 <serialize+0x187>
 567:	lea    0x0(%rip),%rsi        # 56e <serialize+0x18e>
 56e:	mov    %r12,%rdi
 571:	mov    %rax,%rdx
 574:	xor    %eax,%eax
 576:	call   57b <serialize+0x19b>
 57b:	mov    %rbx,0x20(%rsp)
 580:	mov    %r14,0x40(%rsp)
 585:	call   58a <serialize+0x1aa>
 58a:	nopw   0x0(%rax,%rax,1)

0000000000000590 <copy_to>:
 590:	sub    $0x28,%rsp
 594:	mov    %rbp,0x18(%rsp)
 599:	mov    %r8,%rbp
 59c:	mov    %rbx,0x10(%rsp)
 5a1:	mov    (%rdx),%rsi
 5a4:	cmp    $0xffffffff,%esi
 5a7:	je     5e5 <copy_to+0x55>
 5a9:	mov    %r14,0x20(%rsp)
 5ae:	mov    %rdi,%r14
 5b1:	mov    $0x18,%edi
 5b6:	mov    %rsi,0x8(%rsp)
 5bb:	call   5c0 <copy_to+0x30>
 5c0:	mov    0x8(%rsp),%rsi
 5c5:	test   %rax,%rax
 5c8:	mov    %rax,%rbx
 5cb:	je     5d1 <copy_to+0x41>
 5d1:	mov    %rbx,%rdi
 5d4:	call   5d9 <copy_to+0x49>
 5d9:	test   %eax,%eax
 5db:	jne    627 <copy_to+0x97>
 5dd:	mov    0x20(%rsp),%r14
 5e2:	mov    %rbx,%rsi
 5e5:	mov    0x0(%rbp),%rbx
 5e9:	mov    %rsi,0x0(%rbp)
 5ed:	cmp    $0xffffffff,%ebx
 5f0:	je     618 <copy_to+0x88>
 5f2:	test   %rbx,%rbx
 5f5:	je     618 <copy_to+0x88>
 5f7:	mov    %rbx,%rdi
 5fa:	call   5ff <copy_to+0x6f>
 5ff:	mov    0x18(%rsp),%rbp
 604:	mov    %rbx,%rdi
 607:	mov    0x10(%rsp),%rbx
 60c:	add    $0x28,%rsp
 610:	jmp    615 <copy_to+0x85>
 615:	nopl   (%rax)
 618:	mov    0x10(%rsp),%rbx
 61d:	mov    0x18(%rsp),%rbp
 622:	add    $0x28,%rsp
 626:	ret
 627:	mov    %rbx,%rdi
 62a:	mov    %eax,0x8(%rsp)
 62e:	call   633 <copy_to+0xa3>
 633:	mov    0x8(%rsp),%edi
 637:	call   63c <copy_to+0xac>
 63c:	lea    0x0(%rip),%rsi        # 643 <copy_to+0xb3>
 643:	mov    %r14,%rdi
 646:	mov    %rax,%rdx
 649:	xor    %eax,%eax
 64b:	call   650 <MVM_p6bigint_get_int64>

0000000000000650 <MVM_p6bigint_get_int64>:
 650:	sub    $0x28,%rsp
 654:	mov    %rbx,0x8(%rsp)
 659:	mov    (%rsi),%rbx
 65c:	mov    %rbx,%rax
 65f:	sar    $0x20,%rax
 663:	cmp    $0xffffffff,%ebx
 666:	je     6c4 <MVM_p6bigint_get_int64+0x74>
 668:	mov    %r15,0x20(%rsp)
 66d:	mov    %rdi,%r15
 670:	mov    %rbx,%rdi
 673:	mov    %r14,0x18(%rsp)
 678:	mov    %rbp,0x10(%rsp)
 67d:	call   682 <MVM_p6bigint_get_int64+0x32>
 682:	mov    %eax,%r14d
 685:	cmpl   $0x1,0x8(%rbx)
 689:	je     6d0 <MVM_p6bigint_get_int64+0x80>
 68b:	cmp    $0x3f,%eax
 68e:	jg     6e1 <MVM_p6bigint_get_int64+0x91>
 690:	movabs $0x7fffffffffffffff,%rbp
 69a:	mov    %rbx,%rdi
 69d:	call   6a2 <MVM_p6bigint_get_int64+0x52>
 6a2:	cmp    %rax,%rbp
 6a5:	jb     6e1 <MVM_p6bigint_get_int64+0x91>
 6a7:	mov    %rax,%rdx
 6aa:	mov    0x10(%rsp),%rbp
 6af:	mov    0x18(%rsp),%r14
 6b4:	neg    %rdx
 6b7:	cmpl   $0x1,0x8(%rbx)
 6bb:	mov    0x20(%rsp),%r15
 6c0:	cmove  %rdx,%rax
 6c4:	mov    0x8(%rsp),%rbx
 6c9:	add    $0x28,%rsp
 6cd:	ret
 6ce:	xchg   %ax,%ax
 6d0:	cmp    $0x40,%eax
 6d3:	jg     6e1 <MVM_p6bigint_get_int64+0x91>
 6d5:	movabs $0x8000000000000000,%rbp
 6df:	jmp    69a <MVM_p6bigint_get_int64+0x4a>
 6e1:	mov    %r14d,%edx
 6e4:	lea    0x0(%rip),%rsi        # 6eb <MVM_p6bigint_get_int64+0x9b>
 6eb:	mov    %r15,%rdi
 6ee:	xor    %eax,%eax
 6f0:	call   6f5 <MVM_p6bigint_get_int64+0xa5>
 6f5:	data16 cs nopw 0x0(%rax,%rax,1)

0000000000000700 <MVM_p6bigint_store_as_mp_int>:
 700:	push   %r14
 702:	mov    %rdi,%r14
 705:	mov    $0x18,%edi
 70a:	push   %r12
 70c:	mov    %rsi,%r12
 70f:	push   %rbp
 710:	mov    %rdx,%rbp
 713:	push   %rbx
 714:	sub    $0x18,%rsp
 718:	call   71d <MVM_p6bigint_store_as_mp_int+0x1d>
 71d:	test   %rax,%rax
 720:	je     726 <MVM_p6bigint_store_as_mp_int+0x26>
 726:	mov    %rax,%rbx
 729:	mov    %rbp,%rsi
 72c:	mov    %rbx,%rdi
 72f:	call   734 <MVM_p6bigint_store_as_mp_int+0x34>
 734:	test   %eax,%eax
 736:	jne    747 <MVM_p6bigint_store_as_mp_int+0x47>
 738:	mov    %rbx,(%r12)
 73c:	add    $0x18,%rsp
 740:	pop    %rbx
 741:	pop    %rbp
 742:	pop    %r12
 744:	pop    %r14
 746:	ret
 747:	mov    %rbx,%rdi
 74a:	mov    %eax,0xc(%rsp)
 74e:	call   753 <MVM_p6bigint_store_as_mp_int+0x53>
 753:	mov    0xc(%rsp),%edi
 757:	call   75c <MVM_p6bigint_store_as_mp_int+0x5c>
 75c:	mov    %rbp,%rdx
 75f:	lea    0x0(%rip),%rsi        # 766 <MVM_p6bigint_store_as_mp_int+0x66>
 766:	mov    %r14,%rdi
 769:	mov    %rax,%rcx
 76c:	xor    %eax,%eax
 76e:	call   773 <MVM_p6bigint_store_as_mp_int+0x73>
 773:	xchg   %ax,%ax
 775:	data16 cs nopw 0x0(%rax,%rax,1)

0000000000000780 <set_int>:
 780:	sub    $0x28,%rsp
 784:	mov    %fs:0x28,%rax
 78d:	mov    %rax,0x18(%rsp)
 792:	mov    $0x80000000,%eax
 797:	add    %r8,%rax
 79a:	shr    $0x20,%rax
 79e:	jne    7f0 <set_int+0x70>
 7a0:	movl   $0xffffffff,0x10(%rsp)
 7a8:	mov    %r8d,0x14(%rsp)
 7ad:	mov    0x10(%rsp),%rax
 7b2:	mov    (%rcx),%rdi
 7b5:	mov    %rax,(%rcx)
 7b8:	cmp    $0xffffffff,%edi
 7bb:	je     7d6 <set_int+0x56>
 7bd:	test   %rdi,%rdi
 7c0:	je     7d6 <set_int+0x56>
 7c2:	mov    %rdi,0x8(%rsp)
 7c7:	call   7cc <set_int+0x4c>
 7cc:	mov    0x8(%rsp),%rdi
 7d1:	call   7d6 <set_int+0x56>
 7d6:	mov    0x18(%rsp),%rax
 7db:	sub    %fs:0x28,%rax
 7e4:	jne    809 <set_int+0x89>
 7e6:	add    $0x28,%rsp
 7ea:	ret
 7eb:	nopl   0x0(%rax,%rax,1)
 7f0:	lea    0x10(%rsp),%rsi
 7f5:	mov    %r8,%rdx
 7f8:	mov    %rcx,0x8(%rsp)
 7fd:	call   802 <set_int+0x82>
 802:	mov    0x8(%rsp),%rcx
 807:	jmp    7ad <set_int+0x2d>
 809:	call   80e <set_int+0x8e>
 80e:	xchg   %ax,%ax

0000000000000810 <MVM_p6bigint_store_uint64_as_mp_int>:
 810:	push   %r14
 812:	mov    %rdi,%r14
 815:	mov    $0x18,%edi
 81a:	push   %r12
 81c:	mov    %rsi,%r12
 81f:	push   %rbp
 820:	mov    %rdx,%rbp
 823:	push   %rbx
 824:	sub    $0x18,%rsp
 828:	call   82d <MVM_p6bigint_store_uint64_as_mp_int+0x1d>
 82d:	test   %rax,%rax
 830:	je     836 <MVM_p6bigint_store_uint64_as_mp_int+0x26>
 836:	mov    %rax,%rbx
 839:	mov    %rbp,%rsi
 83c:	mov    %rbx,%rdi
 83f:	call   844 <MVM_p6bigint_store_uint64_as_mp_int+0x34>
 844:	test   %eax,%eax
 846:	jne    857 <MVM_p6bigint_store_uint64_as_mp_int+0x47>
 848:	mov    %rbx,(%r12)
 84c:	add    $0x18,%rsp
 850:	pop    %rbx
 851:	pop    %rbp
 852:	pop    %r12
 854:	pop    %r14
 856:	ret
 857:	mov    %rbx,%rdi
 85a:	mov    %eax,0xc(%rsp)
 85e:	call   863 <MVM_p6bigint_store_uint64_as_mp_int+0x53>
 863:	mov    0xc(%rsp),%edi
 867:	call   86c <MVM_p6bigint_store_uint64_as_mp_int+0x5c>
 86c:	mov    %rbp,%rdx
 86f:	lea    0x0(%rip),%rsi        # 876 <MVM_p6bigint_store_uint64_as_mp_int+0x66>
 876:	mov    %r14,%rdi
 879:	mov    %rax,%rcx
 87c:	xor    %eax,%eax
 87e:	call   883 <MVM_p6bigint_store_uint64_as_mp_int+0x73>
 883:	xchg   %ax,%ax
 885:	data16 cs nopw 0x0(%rax,%rax,1)

0000000000000890 <set_uint>:
 890:	sub    $0x28,%rsp
 894:	mov    %fs:0x28,%rax
 89d:	mov    %rax,0x18(%rsp)
 8a2:	xor    %eax,%eax
 8a4:	cmp    $0x7fffffff,%r8
 8ab:	ja     900 <set_uint+0x70>
 8ad:	movl   $0xffffffff,0x10(%rsp)
 8b5:	mov    %r8d,0x14(%rsp)
 8ba:	mov    0x10(%rsp),%rax
 8bf:	mov    (%rcx),%rdi
 8c2:	mov    %rax,(%rcx)
 8c5:	cmp    $0xffffffff,%edi
 8c8:	je     8e3 <set_uint+0x53>
 8ca:	test   %rdi,%rdi
 8cd:	je     8e3 <set_uint+0x53>
 8cf:	mov    %rdi,0x8(%rsp)
 8d4:	call   8d9 <set_uint+0x49>
 8d9:	mov    0x8(%rsp),%rdi
 8de:	call   8e3 <set_uint+0x53>
 8e3:	mov    0x18(%rsp),%rax
 8e8:	sub    %fs:0x28,%rax
 8f1:	jne    919 <set_uint+0x89>
 8f3:	add    $0x28,%rsp
 8f7:	ret
 8f8:	nopl   0x0(%rax,%rax,1)
 900:	lea    0x10(%rsp),%rsi
 905:	mov    %r8,%rdx
 908:	mov    %rcx,0x8(%rsp)
 90d:	call   912 <set_uint+0x82>
 912:	mov    0x8(%rsp),%rcx
 917:	jmp    8ba <set_uint+0x2a>
 919:	call   91e <set_uint+0x8e>
 91e:	xchg   %ax,%ax

0000000000000920 <MVM_p6bigint_get_uint64>:
 920:	sub    $0x18,%rsp
 924:	mov    %rbx,0x8(%rsp)
 929:	mov    (%rsi),%rbx
 92c:	cmp    $0xffffffff,%ebx
 92f:	je     968 <MVM_p6bigint_get_uint64+0x48>
 931:	mov    %r14,0x10(%rsp)
 936:	mov    %rdi,%r14
 939:	cmpl   $0x1,0x8(%rbx)
 93d:	je     98c <MVM_p6bigint_get_uint64+0x6c>
 93f:	mov    %rbx,%rdi
 942:	call   947 <MVM_p6bigint_get_uint64+0x27>
 947:	cmp    $0x40,%eax
 94a:	jg     979 <MVM_p6bigint_get_uint64+0x59>
 94c:	mov    0x10(%rsp),%r14
 951:	mov    %rbx,%rdi
 954:	mov    0x8(%rsp),%rbx
 959:	add    $0x18,%rsp
 95d:	jmp    962 <MVM_p6bigint_get_uint64+0x42>
 962:	nopw   0x0(%rax,%rax,1)
 968:	mov    %rbx,%rax
 96b:	mov    0x8(%rsp),%rbx
 970:	add    $0x18,%rsp
 974:	sar    $0x20,%rax
 978:	ret
 979:	mov    %eax,%edx
 97b:	lea    0x0(%rip),%rsi        # 982 <MVM_p6bigint_get_uint64+0x62>
 982:	mov    %r14,%rdi
 985:	xor    %eax,%eax
 987:	call   98c <MVM_p6bigint_get_uint64+0x6c>
 98c:	lea    0x0(%rip),%rsi        # 993 <MVM_p6bigint_get_uint64+0x73>
 993:	xor    %eax,%eax
 995:	call   99a <MVM_p6bigint_get_uint64+0x7a>
 99a:	nopw   0x0(%rax,%rax,1)

00000000000009a0 <get_uint>:
 9a0:	mov    %rcx,%rsi
 9a3:	jmp    9a8 <get_uint+0x8>
 9a8:	nopl   0x0(%rax,%rax,1)

00000000000009b0 <MVMP6bigint_initialize>:
 9b0:	lea    0x0(%rip),%rax        # 9b7 <MVMP6bigint_initialize+0x7>
 9b7:	ret

Disassembly of section .text.unlikely:

0000000000000000 <deserialize.cold>:
   0:	mov    $0x18,%edi
   5:	call   a <deserialize.cold+0xa>
   a:	mov    %rax,%rbx
   d:	jmp    12 <serialize.cold>

0000000000000012 <serialize.cold>:
  12:	mov    %r14,%rdi
  15:	call   1a <serialize.cold+0x8>
  1a:	mov    %rax,%rbx
  1d:	jmp    22 <copy_to.cold>

0000000000000022 <copy_to.cold>:
  22:	mov    $0x18,%edi
  27:	mov    %rsi,0x8(%rsp)
  2c:	call   31 <copy_to.cold+0xf>
  31:	mov    0x8(%rsp),%rsi
  36:	mov    %rax,%rbx
  39:	jmp    3e <MVM_p6bigint_store_as_mp_int.cold>

000000000000003e <MVM_p6bigint_store_as_mp_int.cold>:
  3e:	mov    $0x18,%edi
  43:	call   48 <MVM_p6bigint_store_as_mp_int.cold+0xa>
  48:	mov    %rax,%rbx
  4b:	jmp    50 <MVM_p6bigint_store_uint64_as_mp_int.cold>

0000000000000050 <MVM_p6bigint_store_uint64_as_mp_int.cold>:
  50:	mov    $0x18,%edi
  55:	call   5a <MVM_p6bigint_store_uint64_as_mp_int.cold+0xa>
  5a:	mov    %rax,%rbx
  5d:	jmp    62 <.LC1+0x2>
