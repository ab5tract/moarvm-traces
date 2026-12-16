  7ffd21:	mov    %r12,0x20(%rsp)
  7ffd26:	mov    %eax,%r13d
  7ffd29:	jmp    *0x0(%rbp,%r13,8)
  7ffd2e:	movzwl 0xa(%r12),%eax
  7ffd34:	mov    %eax,%r14d
  7ffd37:	mov    0x28(%rsp),%rax
  7ffd3c:	movzwl 0x6(%r12),%ecx
  7ffd42:	mov    (%rax,%rcx,8),%rcx
  7ffd46:	mov    0x18(%rcx),%rdx
  7ffd4a:	add    $0x18,%rcx
  7ffd4e:	test   %rdx,%rdx
  7ffd51:	cmovne %rdx,%rcx
  7ffd55:	movzwl 0x8(%r12),%edx
  7ffd5b:	mov    (%rax,%rdx,8),%rax
  7ffd5f:	mov    0x18(%rax),%rdx
  7ffd63:	add    $0x18,%rax
  7ffd67:	test   %rdx,%rdx
  7ffd6a:	cmovne %rdx,%rax
  7ffd6e:	mov    -0x18(%rcx,%r14,1),%rcx
  7ffd73:	mov    -0x18(%rax,%r14,1),%rax
  7ffd78:	cmp    $0xffffffff,%ecx
  7ffd7b:	jne    7ffe87 <MVM_interp_run@@Base+0x16227>
  7ffd81:	mov    %eax,%edx
  7ffd83:	cmp    $0xffffffff,%edx
  7ffd86:	jne    7ffe87 <MVM_interp_run@@Base+0x16227>
  7ffd8c:	sar    $0x20,%rcx
  7ffd90:	sar    $0x20,%rax
  7ffd94:	mov    %rax,%rbx
  7ffd97:	add    %rcx,%rbx
  7ffd9a:	movslq %ebx,%rax
  7ffd9d:	cmp    %rbx,%rax
  7ffda0:	jne    7ffe87 <MVM_interp_run@@Base+0x16227>
  7ffda6:	lea    -0xf(%rbx),%rax
  7ffdaa:	cmp    $0xffffffffffffffef,%rax
  7ffdae:	ja     7ffe62 <MVM_interp_run@@Base+0x16202>
  7ffdb4:	mov    %r15,%rdi
  7ffdb7:	mov    0x20(%rsp),%r15
  7ffdbc:	movzwl 0x2(%r15),%ebp
  7ffdc1:	cmpq   $0x0,0x40(%rdi)
  7ffdc6:	je     7ffdd0 <MVM_interp_run@@Base+0x16170>
  7ffdc8:	vzeroupper
  7ffdcb:	call   7ab4b0 <MVMP6str_get_str@@Base+0xf00>
  7ffdd0:	test   %bp,%bp
  7ffdd3:	je     8003e6 <MVM_interp_run@@Base+0x16786>
  7ffdd9:	movzwl %bp,%eax
  7ffddc:	mov    %eax,%r12d
  7ffddf:	mov    0x38(%rsp),%r13
  7ffde4:	mov    0x30(%r13),%rax
  7ffde8:	lea    (%r12,%rax,1),%rcx
  7ffdec:	cmp    0x38(%r13),%rcx
  7ffdf0:	jb     7ffe19 <MVM_interp_run@@Base+0x161b9>
  7ffdf2:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ffe00:	mov    %r13,%rdi
  7ffe03:	vzeroupper
  7ffe06:	call   7ab8b0 <MVMP6str_get_str@@Base+0x1300>
  7ffe0b:	mov    0x30(%r13),%rax
  7ffe0f:	lea    (%r12,%rax,1),%rcx
  7ffe13:	cmp    0x38(%r13),%rcx
  7ffe17:	jae    7ffe00 <MVM_interp_run@@Base+0x161a0>
  7ffe19:	mov    %rcx,0x30(%r13)
  7ffe1d:	mov    0x1a8(%r13),%rcx
  7ffe24:	mov    0x68(%rcx),%rcx
  7ffe28:	movzwl 0x4(%r15),%edx
  7ffe2d:	mov    (%rcx,%rdx,8),%rcx
  7ffe31:	mov    %rcx,0x10(%rax)
  7ffe35:	mov    %bp,0xe(%rax)
  7ffe39:	mov    0x0(%r13),%ecx
  7ffe3d:	mov    %ecx,0x8(%rax)
  7ffe40:	shl    $0x20,%rbx
  7ffe44:	mov    $0xffffffff,%ecx
  7ffe49:	or     %rcx,%rbx
  7ffe4c:	mov    %rbx,(%rax,%r14,1)
  7ffe50:	mov    %rax,%r12
  7ffe53:	mov    %r13,%r15
  7ffe56:	lea    0x1d4973(%rip),%rbp        # 9d47d0 <MVM_zig_repr_ops@@Base+0xc48>
  7ffe5d:	jmp    7fff74 <MVM_interp_run@@Base+0x16314>
  7ffe62:	mov    0x10(%r15),%rax
  7ffe66:	mov    0x20(%rsp),%rcx
  7ffe6b:	movzwl 0xc(%rcx),%ecx
  7ffe6f:	shl    $0x7,%ecx
  7ffe72:	add    0x538(%rax),%rcx
  7ffe79:	mov    0x28(%rcx,%rbx,8),%r12
  7ffe7e:	test   %r12,%r12
  7ffe81:	jne    7fff74 <MVM_interp_run@@Base+0x16314>
  7ffe87:	mov    %r15,%rdi
  7ffe8a:	mov    0x20(%rsp),%r15
  7ffe8f:	movzwl 0x2(%r15),%ebx
  7ffe94:	cmpq   $0x0,0x40(%rdi)
  7ffe99:	je     7ffea3 <MVM_interp_run@@Base+0x16243>
  7ffe9b:	vzeroupper
  7ffe9e:	call   7ab4b0 <MVMP6str_get_str@@Base+0xf00>
  7ffea3:	test   %bx,%bx
  7ffea6:	je     8003e6 <MVM_interp_run@@Base+0x16786>
  7ffeac:	movzwl %bx,%eax
  7ffeaf:	mov    %eax,%r12d
  7ffeb2:	mov    0x38(%rsp),%r13
  7ffeb7:	mov    0x30(%r13),%rax
  7ffebb:	lea    (%r12,%rax,1),%rcx
  7ffebf:	cmp    0x38(%r13),%rcx
  7ffec3:	jb     7ffee9 <MVM_interp_run@@Base+0x16289>
  7ffec5:	data16 cs nopw 0x0(%rax,%rax,1)
  7ffed0:	mov    %r13,%rdi
  7ffed3:	vzeroupper
  7ffed6:	call   7ab8b0 <MVMP6str_get_str@@Base+0x1300>
  7ffedb:	mov    0x30(%r13),%rax
  7ffedf:	lea    (%r12,%rax,1),%rcx
  7ffee3:	cmp    0x38(%r13),%rcx
  7ffee7:	jae    7ffed0 <MVM_interp_run@@Base+0x16270>
  7ffee9:	mov    %rax,%r12
  7ffeec:	mov    %rcx,0x30(%r13)
  7ffef0:	mov    0x1a8(%r13),%rax
  7ffef7:	mov    0x68(%rax),%rax
  7ffefb:	movzwl 0x4(%r15),%ecx
  7fff00:	mov    (%rax,%rcx,8),%rax
  7fff04:	mov    %rax,0x10(%r12)
  7fff09:	mov    %bx,0xe(%r12)
  7fff0f:	mov    0x0(%r13),%eax
  7fff13:	mov    %eax,0x8(%r12)
  7fff18:	mov    0x28(%rsp),%rax
  7fff1d:	mov    0x20(%rsp),%rcx
  7fff22:	movzwl 0x6(%rcx),%edx
  7fff26:	mov    (%rax,%rdx,8),%rdx
  7fff2a:	mov    0x18(%rdx),%rsi
  7fff2e:	add    $0x18,%rdx
  7fff32:	test   %rsi,%rsi
  7fff35:	cmovne %rsi,%rdx
  7fff39:	movzwl 0x8(%rcx),%ecx
  7fff3d:	mov    (%rax,%rcx,8),%rax
  7fff41:	mov    0x18(%rax),%rcx
  7fff45:	add    $0x18,%rax
  7fff49:	test   %rcx,%rcx
  7fff4c:	cmovne %rcx,%rax
  7fff50:	lea    (%rdx,%r14,1),%rsi
  7fff54:	add    $0xffffffffffffffe8,%rsi
  7fff58:	lea    (%rax,%r14,1),%rdx
  7fff5c:	add    $0xffffffffffffffe8,%rdx
  7fff60:	mov    %r14,%rcx
  7fff63:	add    %r12,%rcx
  7fff66:	mov    %r13,%rdi
  7fff69:	vzeroupper
  7fff6c:	call   9d09c0 <MVM_bigint_fallback_add@plt>
  7fff71:	mov    %r13,%r15
  7fff74:	mov    0x28(%rsp),%rax
