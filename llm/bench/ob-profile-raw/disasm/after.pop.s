  891d70:	push   rax
  891d71:	mov    rdx,QWORD PTR [rcx]
  891d74:	test   rdx,rdx
  891d77:	je     891ecd <pop+0x15d>
  891d7d:	mov    rsi,QWORD PTR [rsi+0x18]
  891d81:	movzx  r10d,BYTE PTR [rsi+0x8]
  891d86:	cmp    r10,0xb
  891d8a:	ja     891ef7 <pop+0x187>
  891d90:	mov    r11,QWORD PTR [rcx+0x8]
  891d94:	lea    rax,[rdx+r11*1]
  891d98:	add    rdx,r11
  891d9b:	dec    rdx
  891d9e:	lea    r11,[rip+0xffffffffffb4bd47]        # 3ddaec <__anon_22292+0x8b
  891da5:	movsxd r10,DWORD PTR [r11+r10*4]
  891da9:	add    r10,r11
  891dac:	jmp    r10
  891daf:	cmp    r9w,0x4
  891db4:	je     891e3b <pop+0xcb>
  891dba:	jmp    891edb <pop+0x16b>
  891dbf:	cmp    r9w,0x4
  891dc4:	jne    891edb <pop+0x16b>
  891dca:	mov    r9,QWORD PTR [rcx+0x18]
  891dce:	movzx  r9d,BYTE PTR [r9+rdx*1]
  891dd3:	jmp    891e99 <pop+0x129>
  891dd8:	cmp    r9w,0x4
  891ddd:	jne    891edb <pop+0x16b>
  891de3:	mov    r9,QWORD PTR [rcx+0x18]
  891de7:	movsxd r9,DWORD PTR [r9+rax*4-0x4]
  891dec:	jmp    891e99 <pop+0x129>
  891df1:	cmp    r9w,0x4
  891df6:	jne    891edb <pop+0x16b>
  891dfc:	mov    r9,QWORD PTR [rcx+0x18]
  891e00:	mov    r9d,DWORD PTR [r9+rax*4-0x4]
  891e05:	jmp    891e99 <pop+0x129>
  891e0a:	cmp    r9w,0x8
  891e0f:	jne    891f05 <pop+0x195>
  891e15:	mov    r9,QWORD PTR [rcx+0x18]
  891e19:	mov    r9,QWORD PTR [r9+rax*8-0x8]
  891e1e:	test   r9,r9
  891e21:	jne    891e99 <pop+0x129>
  891e23:	mov    r9,QWORD PTR [rdi+0x10]
  891e27:	mov    r9,QWORD PTR [r9+0x708]
  891e2e:	jmp    891e99 <pop+0x129>
  891e30:	cmp    r9w,0x7
  891e35:	jne    891f13 <pop+0x1a3>
  891e3b:	mov    r9,QWORD PTR [rcx+0x18]
  891e3f:	mov    r9,QWORD PTR [r9+rax*8-0x8]
  891e44:	jmp    891e99 <pop+0x129>
  891e46:	cmp    r9w,0x6
  891e4b:	jne    891ee9 <pop+0x179>
  891e51:	mov    r9,QWORD PTR [rcx+0x18]
  891e55:	vmovsd xmm0,QWORD PTR [r9+rax*8-0x8]
  891e5c:	vmovsd QWORD PTR [r8],xmm0
  891e61:	jmp    891e9c <pop+0x12c>
  891e63:	cmp    r9w,0x4
  891e68:	jne    891edb <pop+0x16b>
  891e6a:	mov    r9,QWORD PTR [rcx+0x18]
  891e6e:	movsx  r9,WORD PTR [r9+rax*2-0x2]
  891e74:	jmp    891e99 <pop+0x129>
  891e76:	cmp    r9w,0x4
  891e7b:	jne    891edb <pop+0x16b>
  891e7d:	mov    r9,QWORD PTR [rcx+0x18]
  891e81:	movsx  r9,BYTE PTR [r9+rdx*1]
  891e86:	jmp    891e99 <pop+0x129>
  891e88:	cmp    r9w,0x4
  891e8d:	jne    891edb <pop+0x16b>
  891e8f:	mov    r9,QWORD PTR [rcx+0x18]
  891e93:	movzx  r9d,WORD PTR [r9+rax*2-0x2]
  891e99:	mov    QWORD PTR [r8],r9
  891e9c:	dec    QWORD PTR [rcx]
  891e9f:	movzx  r8d,BYTE PTR [rsi+0x8]
  891ea4:	mov    rsi,rcx
  891ea7:	mov    rcx,rax
  891eaa:	pop    rax
  891eab:	jmp    8918e0 <zero_slots>
  891eb0:	cmp    r9w,0x6
  891eb5:	jne    891ee9 <pop+0x179>
  891eb7:	mov    r9,QWORD PTR [rcx+0x18]
  891ebb:	vmovss xmm0,DWORD PTR [r9+rax*4-0x4]
  891ec2:	vcvtss2sd xmm0,xmm0,xmm0
  891ec6:	vmovsd QWORD PTR [r8],xmm0
  891ecb:	jmp    891e9c <pop+0x12c>
  891ecd:	lea    rsi,[rip+0xffffffffff9aaf93]        # 23ce67 <__anon_3903+0x25b
  891ed4:	xor    eax,eax
  891ed6:	call   9fae30 <MVM_exception_throw_adhoc@plt>
  891edb:	lea    rsi,[rip+0xffffffffff9b876e]        # 24a650 <__anon_9930+0x794
  891ee2:	xor    eax,eax
  891ee4:	call   9fae30 <MVM_exception_throw_adhoc@plt>
  891ee9:	lea    rsi,[rip+0xffffffffff9b8c4b]        # 24ab3b <__anon_9930+0xc7f
  891ef0:	xor    eax,eax
  891ef2:	call   9fae30 <MVM_exception_throw_adhoc@plt>
  891ef7:	lea    rsi,[rip+0xffffffffff9c932c]        # 25b22a <__anon_3990+0xcda
  891efe:	xor    eax,eax
  891f00:	call   9fae30 <MVM_exception_throw_adhoc@plt>
  891f05:	lea    rsi,[rip+0xffffffffff9b8af0]        # 24a9fc <__anon_9930+0xb40
  891f0c:	xor    eax,eax
  891f0e:	call   9fae30 <MVM_exception_throw_adhoc@plt>
  891f13:	lea    rsi,[rip+0xffffffffff9b8d4b]        # 24ac65 <__anon_9930+0xda9
  891f1a:	xor    eax,eax
  891f1c:	call   9fae30 <MVM_exception_throw_adhoc@plt>
