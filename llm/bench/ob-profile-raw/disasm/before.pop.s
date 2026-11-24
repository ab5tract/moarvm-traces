  891cf0:	push   rax
  891cf1:	mov    rdx,QWORD PTR [rcx]
  891cf4:	test   rdx,rdx
  891cf7:	je     891e32 <pop+0x142>
  891cfd:	mov    rsi,QWORD PTR [rsi+0x18]
  891d01:	movzx  r10d,BYTE PTR [rsi+0x8]
  891d06:	cmp    r10,0xb
  891d0a:	ja     891e5c <pop+0x16c>
  891d10:	mov    r11,QWORD PTR [rcx+0x8]
  891d14:	lea    rax,[rdx+r11*1]
  891d18:	add    rdx,r11
  891d1b:	dec    rdx
  891d1e:	lea    r11,[rip+0xffffffffffb4bc57]        # 3dd97c <__anon_22292+0x8b
  891d25:	movsxd r10,DWORD PTR [r11+r10*4]
  891d29:	add    r10,r11
  891d2c:	jmp    r10
  891d2f:	cmp    r9w,0x4
  891d34:	je     891d9d <pop+0xad>
  891d36:	jmp    891e40 <pop+0x150>
  891d3b:	cmp    r9w,0x4
  891d40:	jne    891e40 <pop+0x150>
  891d46:	mov    r9,QWORD PTR [rcx+0x18]
  891d4a:	movzx  r9d,BYTE PTR [r9+rdx*1]
  891d4f:	jmp    891da6 <pop+0xb6>
  891d51:	cmp    r9w,0x4
  891d56:	jne    891e40 <pop+0x150>
  891d5c:	mov    r9,QWORD PTR [rcx+0x18]
  891d60:	movsxd r9,DWORD PTR [r9+rax*4-0x4]
  891d65:	jmp    891da6 <pop+0xb6>
  891d67:	cmp    r9w,0x4
  891d6c:	jne    891e40 <pop+0x150>
  891d72:	mov    r9,QWORD PTR [rcx+0x18]
  891d76:	mov    r9d,DWORD PTR [r9+rax*4-0x4]
  891d7b:	jmp    891da6 <pop+0xb6>
  891d7d:	cmp    r9w,0x8
  891d82:	je     891d9d <pop+0xad>
  891d84:	lea    rsi,[rip+0xffffffffff9b8ac9]        # 24a854 <__anon_9930+0xb65
  891d8b:	xor    eax,eax
  891d8d:	call   9faad0 <MVM_exception_throw_adhoc@plt>
  891d92:	cmp    r9w,0x7
  891d97:	jne    891e6a <pop+0x17a>
  891d9d:	mov    r9,QWORD PTR [rcx+0x18]
  891da1:	mov    r9,QWORD PTR [r9+rax*8-0x8]
  891da6:	mov    QWORD PTR [r8],r9
  891da9:	dec    QWORD PTR [rcx]
  891dac:	movzx  r8d,BYTE PTR [rsi+0x8]
  891db1:	mov    rsi,rcx
  891db4:	mov    rcx,rax
  891db7:	pop    rax
  891db8:	jmp    891800 <zero_slots>
  891dbd:	cmp    r9w,0x6
  891dc2:	jne    891e4e <pop+0x15e>
  891dc8:	mov    r9,QWORD PTR [rcx+0x18]
  891dcc:	vmovsd xmm0,QWORD PTR [r9+rax*8-0x8]
  891dd3:	vmovsd QWORD PTR [r8],xmm0
  891dd8:	jmp    891da9 <pop+0xb9>
  891dda:	cmp    r9w,0x4
  891ddf:	jne    891e40 <pop+0x150>
  891de1:	mov    r9,QWORD PTR [rcx+0x18]
  891de5:	movsx  r9,WORD PTR [r9+rax*2-0x2]
  891deb:	jmp    891da6 <pop+0xb6>
  891ded:	cmp    r9w,0x4
  891df2:	jne    891e40 <pop+0x150>
  891df4:	mov    r9,QWORD PTR [rcx+0x18]
  891df8:	movsx  r9,BYTE PTR [r9+rdx*1]
  891dfd:	jmp    891da6 <pop+0xb6>
  891dff:	cmp    r9w,0x4
  891e04:	jne    891e40 <pop+0x150>
  891e06:	mov    r9,QWORD PTR [rcx+0x18]
  891e0a:	movzx  r9d,WORD PTR [r9+rax*2-0x2]
  891e10:	jmp    891da6 <pop+0xb6>
  891e12:	cmp    r9w,0x6
  891e17:	jne    891e4e <pop+0x15e>
  891e19:	mov    r9,QWORD PTR [rcx+0x18]
  891e1d:	vmovss xmm0,DWORD PTR [r9+rax*4-0x4]
  891e24:	vcvtss2sd xmm0,xmm0,xmm0
  891e28:	vmovsd QWORD PTR [r8],xmm0
  891e2d:	jmp    891da9 <pop+0xb9>
  891e32:	lea    rsi,[rip+0xffffffffff9aaf2e]        # 23cd67 <__anon_3903+0x25b
  891e39:	xor    eax,eax
  891e3b:	call   9faad0 <MVM_exception_throw_adhoc@plt>
  891e40:	lea    rsi,[rip+0xffffffffff9b863c]        # 24a483 <__anon_9930+0x794
  891e47:	xor    eax,eax
  891e49:	call   9faad0 <MVM_exception_throw_adhoc@plt>
  891e4e:	lea    rsi,[rip+0xffffffffff9b8b42]        # 24a997 <__anon_9930+0xca8
  891e55:	xor    eax,eax
  891e57:	call   9faad0 <MVM_exception_throw_adhoc@plt>
  891e5c:	lea    rsi,[rip+0xffffffffff9c9234]        # 25b097 <__anon_3990+0xcf9
  891e63:	xor    eax,eax
  891e65:	call   9faad0 <MVM_exception_throw_adhoc@plt>
  891e6a:	lea    rsi,[rip+0xffffffffff9b8c75]        # 24aae6 <__anon_9930+0xdf7
  891e71:	xor    eax,eax
  891e73:	call   9faad0 <MVM_exception_throw_adhoc@plt>
