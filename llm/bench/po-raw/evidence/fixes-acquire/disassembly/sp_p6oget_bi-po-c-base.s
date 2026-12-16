  7fe82b:	mov    (%rax,%rcx,1),%rax
  7fe82f:	mov    %rax,0x3c0(%rsp)
  7fe837:	cmp    $0xffffffff,%eax
  7fe83a:	jne    7fe842 <MVM_interp_run@@Base+0x14be2>
  7fe83c:	sar    $0x20,%rax
  7fe840:	jmp    7fe855 <MVM_interp_run@@Base+0x14bf5>
  7fe842:	lea    0x3c0(%rsp),%rsi
