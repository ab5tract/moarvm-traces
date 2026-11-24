  8915e0:	push   rbp
  8915e1:	push   r15
  8915e3:	push   r14
  8915e5:	push   r13
  8915e7:	push   r12
  8915e9:	push   rbx
  8915ea:	sub    rsp,0x18
  8915ee:	mov    r13,QWORD PTR [rsi]
  8915f1:	cmp    rdx,r13
  8915f4:	je     8917c0 <set_size_internal+0x1e0>
  8915fa:	mov    rbx,rdx
  8915fd:	mov    r15,rsi
  891600:	mov    r14,QWORD PTR [rsi+0x8]
  891604:	mov    r12,QWORD PTR [rsi+0x10]
  891608:	mov    rax,QWORD PTR [rsi+0x18]
  89160c:	mov    QWORD PTR [rsp+0x10],rax
  891611:	test   r14,r14
  891614:	setne  al
  891617:	add    rdx,r14
  89161a:	cmp    rdx,r12
  89161d:	seta   sil
  891621:	and    sil,al
  891624:	cmp    sil,0x1
  891628:	mov    QWORD PTR [rsp],rcx
  89162c:	mov    QWORD PTR [rsp+0x8],rdi
  891631:	jne    891670 <set_size_internal+0x90>
  891633:	test   r13,r13
  891636:	je     891660 <set_size_internal+0x80>
  891638:	mov    rdx,QWORD PTR [rcx]
  89163b:	mov    rsi,rdx
  89163e:	imul   rsi,r14
  891642:	mov    rax,QWORD PTR [rsp+0x10]
  891647:	add    rsi,rax
  89164a:	imul   rdx,r13
  89164e:	mov    rbp,rdi
  891651:	mov    rdi,rax
  891654:	call   79e1a0 <compiler_rt.memmove.memmoveFast>
  891659:	mov    rcx,QWORD PTR [rsp]
  89165d:	mov    rdi,rbp
  891660:	mov    QWORD PTR [r15+0x8],0x0
  891668:	mov    rdx,r13
  89166b:	mov    rbp,r12
  89166e:	jmp    891678 <set_size_internal+0x98>
  891670:	mov    rbp,r13
  891673:	cmp    rbx,r13
  891676:	jae    89168e <set_size_internal+0xae>
  891678:	add    r14,r13
  89167b:	movzx  r8d,BYTE PTR [rcx+0x8]
  891680:	mov    rsi,r15
  891683:	mov    rcx,r14
  891686:	call   891800 <zero_slots>
  89168b:	mov    r13,rbp
  89168e:	cmp    rbx,r12
  891691:	jbe    8917bd <set_size_internal+0x1dd>
  891697:	cmp    r12,0x1fff
  89169e:	ja     8916bd <set_size_internal+0xdd>
  8916a0:	add    r12,r12
  8916a3:	cmp    rbx,r12
  8916a6:	cmova  r12,rbx
  8916aa:	cmp    r12,0x9
  8916ae:	mov    ebp,0x8
  8916b3:	cmovae rbp,r12
  8916b7:	mov    rax,QWORD PTR [rsp]
  8916bb:	jmp    8916db <set_size_internal+0xfb>
  8916bd:	mov    rbp,rbx
  8916c0:	and    rbp,0xfffffffffffff000
  8916c7:	add    rbp,0x1000
  8916ce:	cmp    rbp,rbx
  8916d1:	mov    rax,QWORD PTR [rsp]
  8916d5:	jb     8917e5 <set_size_internal+0x205>
  8916db:	mov    r14,QWORD PTR [rax]
  8916de:	lea    rcx,[r14-0x2]
  8916e2:	mov    eax,0x3f
  8916e7:	cmp    rcx,0x6
  8916eb:	ja     8916f9 <set_size_internal+0x119>
  8916ed:	lea    rax,[rip+0xffffffffffb9cfbc]        # 42e6b0 <storage_spec.2377
  8916f4:	mov    rax,QWORD PTR [rax+r14*8-0x10]
  8916f9:	mov    ecx,0x1
  8916fe:	shlx   rax,rcx,rax
  891703:	cmp    rbp,rax
  891706:	ja     8917cf <set_size_internal+0x1ef>
  89170c:	imul   r14,rbp
  891710:	lea    rdi,[rip+0x255d81]        # ae7498 <_DYNAMIC+0x1f0>
  891717:	call   9fff50 <__tls_get_addr@plt>
  89171c:	mov    rdi,QWORD PTR [rax+0x0]
  891723:	mov    rsi,QWORD PTR [rsp+0x10]
  891728:	test   rsi,rsi
  89172b:	je     89174f <set_size_internal+0x16f>
  89172d:	mov    rdx,r14
  891730:	xor    ecx,ecx
  891732:	call   9ff9b0 <_mi_theap_realloc_zero@plt>
  891737:	test   rax,rax
  89173a:	setne  cl
  89173d:	test   r14,r14
  891740:	sete   dl
  891743:	or     dl,cl
  891745:	jne    891799 <set_size_internal+0x1b9>
  891747:	mov    rdi,r14
  89174a:	call   9fa480 <MVM_panic_allocation_failed@plt>
  89174f:	cmp    r14,0x400
  891756:	ja     891788 <set_size_internal+0x1a8>
  891758:	lea    rax,[r14+0x7]
  89175c:	and    rax,0xfffffffffffffff8
  891760:	mov    rcx,QWORD PTR [rdi+rax*1]
  891764:	mov    rax,QWORD PTR [rcx+0x10]
  891768:	mov    rdx,QWORD PTR [rcx+0x18]
  89176c:	test   rax,rax
  89176f:	je     891788 <set_size_internal+0x1a8>
  891771:	mov    rsi,QWORD PTR [rax]
  891774:	mov    QWORD PTR [rax],0x0
  89177b:	mov    QWORD PTR [rcx+0x10],rsi
  89177f:	inc    rdx
  891782:	mov    QWORD PTR [rcx+0x18],rdx
  891786:	jmp    891799 <set_size_internal+0x1b9>
  891788:	mov    rsi,r14
  89178b:	xor    edx,edx
  89178d:	xor    ecx,ecx
  89178f:	call   9ffe30 <_mi_malloc_generic@plt>
  891794:	test   rax,rax
  891797:	je     891747 <set_size_internal+0x167>
  891799:	mov    rdi,QWORD PTR [rsp+0x8]
  89179e:	mov    rcx,QWORD PTR [rsp]
  8917a2:	mov    QWORD PTR [r15+0x18],rax
  8917a6:	movzx  r8d,BYTE PTR [rcx+0x8]
  8917ab:	mov    rsi,r15
  8917ae:	mov    rdx,r13
  8917b1:	mov    rcx,rbp
  8917b4:	call   891800 <zero_slots>
  8917b9:	mov    QWORD PTR [r15+0x10],rbp
  8917bd:	mov    QWORD PTR [r15],rbx
  8917c0:	add    rsp,0x18
  8917c4:	pop    rbx
  8917c5:	pop    r12
  8917c7:	pop    r13
  8917c9:	pop    r14
  8917cb:	pop    r15
  8917cd:	pop    rbp
  8917ce:	ret
  8917cf:	lea    rsi,[rip+0xffffffffff9b17ab]        # 242f81 <__anon_16530+0x22
  8917d6:	mov    rdi,QWORD PTR [rsp+0x8]
  8917db:	mov    rdx,rbp
  8917de:	xor    eax,eax
  8917e0:	call   9faad0 <MVM_exception_throw_adhoc@plt>
  8917e5:	lea    rsi,[rip+0xffffffffff9b1795]        # 242f81 <__anon_16530+0x22
  8917ec:	mov    rdi,QWORD PTR [rsp+0x8]
  8917f1:	mov    rdx,rbx
  8917f4:	xor    eax,eax
  8917f6:	call   9faad0 <MVM_exception_throw_adhoc@plt>
