  891960:	push   r15
  891962:	push   r14
  891964:	push   r13
  891966:	push   r12
  891968:	push   rbx
  891969:	mov    rbx,r8
  89196c:	mov    r14,rcx
  89196f:	mov    r12,rdx
  891972:	mov    r15,rdi
  891975:	mov    rcx,QWORD PTR [rsi+0x18]
  891979:	movzx  r13d,BYTE PTR [rcx+0x8]
  89197e:	cmp    r13,0xb
  891982:	ja     89199c <MVM_VMArray_push+0x3c>
  891984:	mov    eax,r13d
  891987:	shl    eax,0x4
  89198a:	lea    rdx,[rip+0x17c5af]        # a0df40 <push_register_kinds>
  891991:	cmp    r9w,WORD PTR [rax+rdx*1]
  891996:	jne    891a7a <MVM_VMArray_push+0x11a>
  89199c:	mov    rdx,QWORD PTR [r14]
  89199f:	inc    rdx
  8919a2:	mov    rdi,r15
  8919a5:	mov    rsi,r14
  8919a8:	xor    r8d,r8d
  8919ab:	call   891690 <set_size_internal_with>
  8919b0:	cmp    r13b,0xb
  8919b4:	ja     891a92 <MVM_VMArray_push+0x132>
  8919ba:	lea    rax,[rip+0xffffffffffb4c0fb]        # 3ddabc <__anon_22292+0x8b
  8919c1:	movsxd rcx,DWORD PTR [rax+r13*4]
  8919c5:	add    rcx,rax
  8919c8:	jmp    rcx
  8919ca:	movzx  eax,BYTE PTR [r12+0xd]
  8919d0:	test   al,0x2
  8919d2:	sete   cl
  8919d5:	test   rbx,rbx
  8919d8:	sete   dl
  8919db:	or     dl,cl
  8919dd:	jne    891a01 <MVM_VMArray_push+0xa1>
  8919df:	movzx  ecx,BYTE PTR [rbx+0xd]
  8919e3:	test   cl,0x2
  8919e6:	jne    891a01 <MVM_VMArray_push+0xa1>
  8919e8:	test   al,0x4
  8919ea:	jne    8919fb <MVM_VMArray_push+0x9b>
  8919ec:	mov    rdi,r15
  8919ef:	mov    rsi,r12
  8919f2:	call   7a3f90 <gc.roots.gen2Add>
  8919f7:	movzx  ecx,BYTE PTR [rbx+0xd]
  8919fb:	or     cl,0x20
  8919fe:	mov    BYTE PTR [rbx+0xd],cl
  891a01:	mov    rax,QWORD PTR [r14]
  891a04:	mov    rcx,QWORD PTR [r14+0x8]
  891a08:	shl    rcx,0x3
  891a0c:	add    rcx,QWORD PTR [r14+0x18]
  891a10:	mov    QWORD PTR [rcx+rax*8-0x8],rbx
  891a15:	jmp    891a70 <MVM_VMArray_push+0x110>
  891a17:	mov    rax,QWORD PTR [r14]
  891a1a:	mov    rcx,QWORD PTR [r14+0x8]
  891a1e:	shl    rcx,0x2
  891a22:	add    rcx,QWORD PTR [r14+0x18]
  891a26:	mov    DWORD PTR [rcx+rax*4-0x4],ebx
  891a2a:	jmp    891a70 <MVM_VMArray_push+0x110>
  891a2c:	mov    rax,QWORD PTR [r14]
  891a2f:	mov    rcx,QWORD PTR [r14+0x8]
  891a33:	add    rcx,rcx
  891a36:	add    rcx,QWORD PTR [r14+0x18]
  891a3a:	mov    WORD PTR [rcx+rax*2-0x2],bx
  891a3f:	jmp    891a70 <MVM_VMArray_push+0x110>
  891a41:	mov    rax,QWORD PTR [r14]
  891a44:	mov    rcx,QWORD PTR [r14+0x18]
  891a48:	add    rcx,QWORD PTR [r14+0x8]
  891a4c:	mov    BYTE PTR [rax+rcx*1-0x1],bl
  891a50:	jmp    891a70 <MVM_VMArray_push+0x110>
  891a52:	vmovq  xmm0,rbx
  891a57:	vcvtsd2ss xmm0,xmm0,xmm0
  891a5b:	mov    rax,QWORD PTR [r14]
  891a5e:	mov    rcx,QWORD PTR [r14+0x8]
  891a62:	shl    rcx,0x2
  891a66:	add    rcx,QWORD PTR [r14+0x18]
  891a6a:	vmovss DWORD PTR [rcx+rax*4-0x4],xmm0
  891a70:	pop    rbx
  891a71:	pop    r12
  891a73:	pop    r13
  891a75:	pop    r14
  891a77:	pop    r15
  891a79:	ret
  891a7a:	add    rdx,rax
  891a7d:	mov    rdx,QWORD PTR [rdx+0x8]
  891a81:	lea    rsi,[rip+0xffffffffff9b8f9b]        # 24aa23 <__anon_9930+0xb67
  891a88:	mov    rdi,r15
  891a8b:	xor    eax,eax
  891a8d:	call   9fae30 <MVM_exception_throw_adhoc@plt>
  891a92:	lea    rsi,[rip+0xffffffffff9c9791]        # 25b22a <__anon_3990+0xcda
  891a99:	mov    rdi,r15
  891a9c:	xor    eax,eax
  891a9e:	call   9fae30 <MVM_exception_throw_adhoc@plt>
