  891690:	push   rbp
  891691:	push   r15
  891693:	push   r14
  891695:	push   r13
  891697:	push   r12
  891699:	push   rbx
  89169a:	sub    rsp,0x18
  89169e:	mov    r15,QWORD PTR [rsi]
  8916a1:	cmp    rdx,r15
  8916a4:	je     8918a1 <set_size_internal_with+0x211>
  8916aa:	mov    r12,rcx
  8916ad:	mov    rbx,rdx
  8916b0:	mov    r14,rsi
  8916b3:	mov    DWORD PTR [rsp+0xc],r8d
  8916b8:	mov    rsi,QWORD PTR [rsi+0x8]
  8916bc:	mov    r13,QWORD PTR [r14+0x10]
  8916c0:	mov    rax,QWORD PTR [r14+0x18]
  8916c4:	mov    QWORD PTR [rsp+0x10],rax
  8916c9:	lea    rax,[rsi+r15*1]
  8916cd:	mov    QWORD PTR [rsp],rax
  8916d1:	test   rsi,rsi
  8916d4:	setne  cl
  8916d7:	lea    rax,[rsi+rdx*1]
  8916db:	cmp    rax,r13
  8916de:	seta   dl
  8916e1:	and    dl,cl
  8916e3:	cmp    dl,0x1
  8916e6:	jne    89171f <set_size_internal_with+0x8f>
  8916e8:	test   r15,r15
  8916eb:	je     891715 <set_size_internal_with+0x85>
  8916ed:	mov    rdx,QWORD PTR [r12]
  8916f1:	imul   rsi,rdx
  8916f5:	mov    rax,QWORD PTR [rsp+0x10]
  8916fa:	add    rsi,rax
  8916fd:	imul   rdx,r15
  891701:	mov    rbp,r12
  891704:	mov    r12,rdi
  891707:	mov    rdi,rax
  89170a:	call   79e320 <compiler_rt.memmove.memmoveFast>
  89170f:	mov    rdi,r12
  891712:	mov    r12,rbp
  891715:	mov    QWORD PTR [r14+0x8],0x0
  89171d:	jmp    891727 <set_size_internal_with+0x97>
  89171f:	cmp    rbx,r15
  891722:	mov    r15,rax
  891725:	jae    891748 <set_size_internal_with+0xb8>
  891727:	movzx  r8d,BYTE PTR [r12+0x8]
  89172d:	mov    rbp,r12
  891730:	mov    r12,rdi
  891733:	mov    rsi,r14
  891736:	mov    rdx,r15
  891739:	mov    rcx,QWORD PTR [rsp]
  89173d:	call   8918e0 <zero_slots>
  891742:	mov    rdi,r12
  891745:	mov    r12,rbp
  891748:	cmp    rbx,r13
  89174b:	jbe    89176f <set_size_internal_with+0xdf>
  89174d:	cmp    r13,0x1fff
  891754:	ja     8917a2 <set_size_internal_with+0x112>
  891756:	add    r13,r13
  891759:	cmp    rbx,r13
  89175c:	cmova  r13,rbx
  891760:	cmp    r13,0x9
  891764:	mov    ebp,0x8
  891769:	cmovae rbp,r13
  89176d:	jmp    8917bc <set_size_internal_with+0x12c>
  89176f:	cmp    BYTE PTR [rsp+0xc],0x0
  891774:	je     89189e <set_size_internal_with+0x20e>
  89177a:	mov    rcx,QWORD PTR [r14+0x8]
  89177e:	add    rcx,rbx
  891781:	cmp    rcx,QWORD PTR [rsp]
  891785:	jbe    89189e <set_size_internal_with+0x20e>
  89178b:	movzx  r8d,BYTE PTR [r12+0x8]
  891791:	mov    rsi,r14
  891794:	mov    rdx,QWORD PTR [rsp]
  891798:	call   8918e0 <zero_slots>
  89179d:	jmp    89189e <set_size_internal_with+0x20e>
  8917a2:	mov    rbp,rbx
  8917a5:	and    rbp,0xfffffffffffff000
  8917ac:	add    rbp,0x1000
  8917b3:	cmp    rbp,rbx
  8917b6:	jb     8918c4 <set_size_internal_with+0x234>
  8917bc:	mov    r15,QWORD PTR [r12]
  8917c0:	lea    rcx,[r15-0x2]
  8917c4:	mov    eax,0x3f
  8917c9:	cmp    rcx,0x6
  8917cd:	ja     8917db <set_size_internal_with+0x14b>
  8917cf:	lea    rax,[rip+0xffffffffffb9d0a2]        # 42e878 <storage_spec.2382
  8917d6:	mov    rax,QWORD PTR [rax+r15*8-0x10]
  8917db:	mov    r13,rdi
  8917de:	mov    ecx,0x1
  8917e3:	shlx   rax,rcx,rax
  8917e8:	cmp    rbp,rax
  8917eb:	ja     8918b0 <set_size_internal_with+0x220>
  8917f1:	imul   r15,rbp
  8917f5:	lea    rdi,[rip+0x25609c]        # ae7898 <_DYNAMIC+0x1f0>
  8917fc:	call   a002b0 <__tls_get_addr@plt>
  891801:	mov    rdi,QWORD PTR [rax+0x0]
  891808:	mov    rsi,QWORD PTR [rsp+0x10]
  89180d:	test   rsi,rsi
  891810:	je     891834 <set_size_internal_with+0x1a4>
  891812:	mov    rdx,r15
  891815:	xor    ecx,ecx
  891817:	call   9ffd10 <_mi_theap_realloc_zero@plt>
  89181c:	test   rax,rax
  89181f:	setne  cl
  891822:	test   r15,r15
  891825:	sete   dl
  891828:	or     dl,cl
  89182a:	jne    89187e <set_size_internal_with+0x1ee>
  89182c:	mov    rdi,r15
  89182f:	call   9fa7e0 <MVM_panic_allocation_failed@plt>
  891834:	cmp    r15,0x400
  89183b:	ja     89186d <set_size_internal_with+0x1dd>
  89183d:	lea    rax,[r15+0x7]
  891841:	and    rax,0xfffffffffffffff8
  891845:	mov    rcx,QWORD PTR [rdi+rax*1]
  891849:	mov    rax,QWORD PTR [rcx+0x10]
  89184d:	mov    rdx,QWORD PTR [rcx+0x18]
  891851:	test   rax,rax
  891854:	je     89186d <set_size_internal_with+0x1dd>
  891856:	mov    rsi,QWORD PTR [rax]
  891859:	mov    QWORD PTR [rax],0x0
  891860:	mov    QWORD PTR [rcx+0x10],rsi
  891864:	inc    rdx
  891867:	mov    QWORD PTR [rcx+0x18],rdx
  89186b:	jmp    89187e <set_size_internal_with+0x1ee>
  89186d:	mov    rsi,r15
  891870:	xor    edx,edx
  891872:	xor    ecx,ecx
  891874:	call   a00190 <_mi_malloc_generic@plt>
  891879:	test   rax,rax
  89187c:	je     89182c <set_size_internal_with+0x19c>
  89187e:	mov    rdi,r13
  891881:	mov    QWORD PTR [r14+0x18],rax
  891885:	movzx  r8d,BYTE PTR [r12+0x8]
  89188b:	mov    rsi,r14
  89188e:	mov    rdx,QWORD PTR [rsp]
  891892:	mov    rcx,rbp
  891895:	call   8918e0 <zero_slots>
  89189a:	mov    QWORD PTR [r14+0x10],rbp
  89189e:	mov    QWORD PTR [r14],rbx
  8918a1:	add    rsp,0x18
  8918a5:	pop    rbx
  8918a6:	pop    r12
  8918a8:	pop    r13
  8918aa:	pop    r14
  8918ac:	pop    r15
  8918ae:	pop    rbp
  8918af:	ret
  8918b0:	lea    rsi,[rip+0xffffffffff9b181f]        # 2430d6 <__anon_16530+0x22
  8918b7:	mov    rdi,r13
  8918ba:	mov    rdx,rbp
  8918bd:	xor    eax,eax
  8918bf:	call   9fae30 <MVM_exception_throw_adhoc@plt>
  8918c4:	lea    rsi,[rip+0xffffffffff9b180b]        # 2430d6 <__anon_16530+0x22
  8918cb:	mov    rdx,rbx
  8918ce:	xor    eax,eax
  8918d0:	call   9fae30 <MVM_exception_throw_adhoc@plt>
