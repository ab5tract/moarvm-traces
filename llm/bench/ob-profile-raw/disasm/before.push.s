  891880:	push   rbp
  891881:	push   r15
  891883:	push   r14
  891885:	push   r13
  891887:	push   r12
  891889:	push   rbx
  89188a:	push   rax
  89188b:	mov    ebp,r9d
  89188e:	mov    rbx,r8
  891891:	mov    r14,rcx
  891894:	mov    r12,rdx
  891897:	mov    r15,rdi
  89189a:	mov    r13,QWORD PTR [rsi+0x18]
  89189e:	mov    rdx,QWORD PTR [rcx]
  8918a1:	inc    rdx
  8918a4:	mov    rsi,rcx
  8918a7:	mov    rcx,r13
  8918aa:	call   8915e0 <set_size_internal>
  8918af:	movzx  eax,BYTE PTR [r13+0x8]
  8918b4:	cmp    rax,0xb
  8918b8:	ja     891a0e <MVM_VMArray_push+0x18e>
  8918be:	lea    rcx,[rip+0xffffffffffb4c087]        # 3dd94c <__anon_22292+0x8b
  8918c5:	movsxd rax,DWORD PTR [rcx+rax*4]
  8918c9:	add    rax,rcx
  8918cc:	jmp    rax
  8918ce:	cmp    bp,0x4
  8918d2:	je     8919c9 <MVM_VMArray_push+0x149>
  8918d8:	jmp    8919ec <MVM_VMArray_push+0x16c>
  8918dd:	cmp    bp,0x4
  8918e1:	jne    8919ec <MVM_VMArray_push+0x16c>
  8918e7:	mov    rax,QWORD PTR [r14]
  8918ea:	mov    rcx,QWORD PTR [r14+0x18]
  8918ee:	add    rcx,QWORD PTR [r14+0x8]
  8918f2:	mov    BYTE PTR [rax+rcx*1-0x1],bl
  8918f6:	jmp    8919dd <MVM_VMArray_push+0x15d>
  8918fb:	cmp    bp,0x4
  8918ff:	jne    8919ec <MVM_VMArray_push+0x16c>
  891905:	mov    rax,QWORD PTR [r14]
  891908:	mov    rcx,QWORD PTR [r14+0x8]
  89190c:	shl    rcx,0x2
  891910:	add    rcx,QWORD PTR [r14+0x18]
  891914:	mov    DWORD PTR [rcx+rax*4-0x4],ebx
  891918:	jmp    8919dd <MVM_VMArray_push+0x15d>
  89191d:	cmp    bp,0x4
  891921:	jne    8919ec <MVM_VMArray_push+0x16c>
  891927:	mov    rax,QWORD PTR [r14]
  89192a:	mov    rcx,QWORD PTR [r14+0x8]
  89192e:	add    rcx,rcx
  891931:	add    rcx,QWORD PTR [r14+0x18]
  891935:	mov    WORD PTR [rcx+rax*2-0x2],bx
  89193a:	jmp    8919dd <MVM_VMArray_push+0x15d>
  89193f:	cmp    bp,0x6
  891943:	jne    8919fd <MVM_VMArray_push+0x17d>
  891949:	vmovq  xmm0,rbx
  89194e:	vcvtsd2ss xmm0,xmm0,xmm0
  891952:	mov    rax,QWORD PTR [r14]
  891955:	mov    rcx,QWORD PTR [r14+0x8]
  891959:	shl    rcx,0x2
  89195d:	add    rcx,QWORD PTR [r14+0x18]
  891961:	vmovss DWORD PTR [rcx+rax*4-0x4],xmm0
  891967:	jmp    8919dd <MVM_VMArray_push+0x15d>
  891969:	cmp    bp,0x8
  89196d:	je     89198a <MVM_VMArray_push+0x10a>
  89196f:	lea    rsi,[rip+0xffffffffff9b8f05]        # 24a87b <__anon_9930+0xb8c
  891976:	mov    rdi,r15
  891979:	xor    eax,eax
  89197b:	call   9faad0 <MVM_exception_throw_adhoc@plt>
  891980:	cmp    bp,0x7
  891984:	jne    891a1f <MVM_VMArray_push+0x19f>
  89198a:	movzx  eax,BYTE PTR [r12+0xd]
  891990:	test   al,0x2
  891992:	sete   cl
  891995:	test   rbx,rbx
  891998:	sete   dl
  89199b:	or     dl,cl
  89199d:	jne    8919c9 <MVM_VMArray_push+0x149>
  89199f:	movzx  ecx,BYTE PTR [rbx+0xd]
  8919a3:	test   cl,0x2
  8919a6:	jne    8919c9 <MVM_VMArray_push+0x149>
  8919a8:	test   al,0x4
  8919aa:	jne    8919bb <MVM_VMArray_push+0x13b>
  8919ac:	mov    rdi,r15
  8919af:	mov    rsi,r12
  8919b2:	call   7a3e10 <gc.roots.gen2Add>
  8919b7:	movzx  ecx,BYTE PTR [rbx+0xd]
  8919bb:	or     cl,0x20
  8919be:	mov    BYTE PTR [rbx+0xd],cl
  8919c1:	jmp    8919c9 <MVM_VMArray_push+0x149>
  8919c3:	cmp    bp,0x6
  8919c7:	jne    8919fd <MVM_VMArray_push+0x17d>
  8919c9:	mov    rax,QWORD PTR [r14]
  8919cc:	mov    rcx,QWORD PTR [r14+0x8]
  8919d0:	shl    rcx,0x3
  8919d4:	add    rcx,QWORD PTR [r14+0x18]
  8919d8:	mov    QWORD PTR [rcx+rax*8-0x8],rbx
  8919dd:	add    rsp,0x8
  8919e1:	pop    rbx
  8919e2:	pop    r12
  8919e4:	pop    r13
  8919e6:	pop    r14
  8919e8:	pop    r15
  8919ea:	pop    rbp
  8919eb:	ret
  8919ec:	lea    rsi,[rip+0xffffffffff9b8ab4]        # 24a4a7 <__anon_9930+0x7b8
  8919f3:	mov    rdi,r15
  8919f6:	xor    eax,eax
  8919f8:	call   9faad0 <MVM_exception_throw_adhoc@plt>
  8919fd:	lea    rsi,[rip+0xffffffffff9b8fb7]        # 24a9bb <__anon_9930+0xccc
  891a04:	mov    rdi,r15
  891a07:	xor    eax,eax
  891a09:	call   9faad0 <MVM_exception_throw_adhoc@plt>
  891a0e:	lea    rsi,[rip+0xffffffffff9c9682]        # 25b097 <__anon_3990+0xcf9
  891a15:	mov    rdi,r15
  891a18:	xor    eax,eax
  891a1a:	call   9faad0 <MVM_exception_throw_adhoc@plt>
  891a1f:	lea    rsi,[rip+0xffffffffff9b90e7]        # 24ab0d <__anon_9930+0xe1e
  891a26:	mov    rdi,r15
  891a29:	xor    eax,eax
  891a2b:	call   9faad0 <MVM_exception_throw_adhoc@plt>
