  7ffd1c:	mov    %r12,0x28(%rsp)
  7ffd21:	mov    0x10(%rsi),%rax
  7ffd25:	mov    0x38(%rax),%rax
  7ffd29:	mov    %r15,%rdi
  7ffd2c:	vzeroupper
  7ffd2f:	call   *0xa8(%rax)
  7ffd35:	mov    0x28(%rsp),%rax
  7ffd3a:	lea    0x2(%rax),%r12
  7ffd3e:	movzwl (%rax),%eax
  7ffd41:	mov    %r12,0x28(%rsp)
  7ffd46:	mov    %eax,%r13d
  7ffd49:	jmp    *0x0(%rbp,%r13,8)
  7ffd4e:	mov    0x30(%rsp),%rcx
  7ffd53:	movzwl 0x6(%r12),%eax
  7ffd59:	mov    (%rcx,%rax,8),%rax
  7ffd5d:	mov    0x18(%rax),%rdx
  7ffd61:	add    $0x18,%rax
  7ffd65:	test   %rdx,%rdx
  7ffd68:	cmovne %rdx,%rax
  7ffd6c:	movzwl 0xa(%r12),%edx
  7ffd72:	mov    %edx,%ebx
  7ffd74:	movzwl 0x8(%r12),%edx
  7ffd7a:	mov    (%rcx,%rdx,8),%rcx
  7ffd7e:	mov    0x18(%rcx),%rdx
  7ffd82:	add    $0x18,%rcx
  7ffd86:	test   %rdx,%rdx
  7ffd89:	cmovne %rdx,%rcx
  7ffd8d:	cmpl   $0xffffffff,-0x18(%rax,%rbx,1)
  7ffd92:	jne    7ffe8e <MVM_interp_run@@Base+0x1622e>
  7ffd98:	cmpl   $0xffffffff,-0x18(%rcx,%rbx,1)
  7ffd9d:	jne    7ffe8e <MVM_interp_run@@Base+0x1622e>
  7ffda3:	movslq -0x14(%rax,%rbx,1),%rax
  7ffda8:	movslq -0x14(%rcx,%rbx,1),%r14
  7ffdad:	add    %rax,%r14
  7ffdb0:	movslq %r14d,%rax
  7ffdb3:	cmp    %r14,%rax
  7ffdb6:	jne    7ffe8e <MVM_interp_run@@Base+0x1622e>
  7ffdbc:	lea    -0xf(%r14),%rax
  7ffdc0:	cmp    $0xffffffffffffffef,%rax
  7ffdc4:	ja     7ffe6c <MVM_interp_run@@Base+0x1620c>
  7ffdca:	movzwl 0x2(%r12),%ebp
  7ffdd0:	cmpq   $0x0,0x40(%r15)
  7ffdd5:	je     7ffde2 <MVM_interp_run@@Base+0x16182>
  7ffdd7:	mov    %r15,%rdi
  7ffdda:	vzeroupper
  7ffddd:	call   7ab4b0 <MVMP6str_get_str@@Base+0xf00>
  7ffde2:	test   %bp,%bp
  7ffde5:	je     800363 <MVM_interp_run@@Base+0x16703>
  7ffdeb:	movzwl %bp,%eax
  7ffdee:	mov    %eax,%r15d
  7ffdf1:	mov    0x40(%rsp),%r13
  7ffdf6:	mov    0x30(%r13),%rax
  7ffdfa:	lea    (%r15,%rax,1),%rcx
  7ffdfe:	cmp    0x38(%r13),%rcx
  7ffe02:	jb     7ffe29 <MVM_interp_run@@Base+0x161c9>
  7ffe04:	data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ffe10:	mov    %r13,%rdi
  7ffe13:	vzeroupper
  7ffe16:	call   7ab8b0 <MVMP6str_get_str@@Base+0x1300>
  7ffe1b:	mov    0x30(%r13),%rax
  7ffe1f:	lea    (%r15,%rax,1),%rcx
  7ffe23:	cmp    0x38(%r13),%rcx
  7ffe27:	jae    7ffe10 <MVM_interp_run@@Base+0x161b0>
  7ffe29:	mov    %rcx,0x30(%r13)
  7ffe2d:	mov    0x1a8(%r13),%rcx
  7ffe34:	mov    0x68(%rcx),%rcx
  7ffe38:	movzwl 0x4(%r12),%edx
  7ffe3e:	mov    (%rcx,%rdx,8),%rcx
  7ffe42:	mov    %rcx,0x10(%rax)
  7ffe46:	mov    %bp,0xe(%rax)
  7ffe4a:	mov    0x0(%r13),%ecx
  7ffe4e:	mov    %ecx,0x8(%rax)
  7ffe51:	shl    $0x20,%r14
  7ffe55:	mov    $0xffffffff,%ecx
  7ffe5a:	or     %rcx,%r14
  7ffe5d:	mov    %r14,(%rax,%rbx,1)
  7ffe61:	mov    %rax,%r14
  7ffe64:	mov    %r13,%r15
  7ffe67:	jmp    7fff6e <MVM_interp_run@@Base+0x1630e>
  7ffe6c:	mov    0x10(%r15),%rax
  7ffe70:	movzwl 0xc(%r12),%ecx
  7ffe76:	shl    $0x7,%ecx
  7ffe79:	add    0x538(%rax),%rcx
  7ffe80:	mov    0x28(%rcx,%r14,8),%r14
  7ffe85:	test   %r14,%r14
  7ffe88:	jne    7fff75 <MVM_interp_run@@Base+0x16315>
  7ffe8e:	movzwl 0x2(%r12),%ebp
  7ffe94:	cmpq   $0x0,0x40(%r15)
  7ffe99:	je     7ffea6 <MVM_interp_run@@Base+0x16246>
  7ffe9b:	mov    %r15,%rdi
  7ffe9e:	vzeroupper
  7ffea1:	call   7ab4b0 <MVMP6str_get_str@@Base+0xf00>
  7ffea6:	test   %bp,%bp
  7ffea9:	je     800363 <MVM_interp_run@@Base+0x16703>
  7ffeaf:	movzwl %bp,%eax
  7ffeb2:	mov    %eax,%r14d
  7ffeb5:	mov    0x30(%r15),%rax
  7ffeb9:	lea    (%r14,%rax,1),%rcx
  7ffebd:	cmp    0x38(%r15),%rcx
  7ffec1:	jb     7ffee9 <MVM_interp_run@@Base+0x16289>
  7ffec3:	data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
  7ffed0:	mov    %r15,%rdi
  7ffed3:	vzeroupper
  7ffed6:	call   7ab8b0 <MVMP6str_get_str@@Base+0x1300>
  7ffedb:	mov    0x30(%r15),%rax
  7ffedf:	lea    (%r14,%rax,1),%rcx
  7ffee3:	cmp    0x38(%r15),%rcx
  7ffee7:	jae    7ffed0 <MVM_interp_run@@Base+0x16270>
  7ffee9:	mov    %rax,%r14
  7ffeec:	mov    %rcx,0x30(%r15)
  7ffef0:	mov    0x1a8(%r15),%rax
  7ffef7:	mov    0x68(%rax),%rax
  7ffefb:	movzwl 0x4(%r12),%ecx
  7fff01:	mov    (%rax,%rcx,8),%rax
  7fff05:	mov    %rax,0x10(%r14)
  7fff09:	mov    %bp,0xe(%r14)
  7fff0e:	mov    (%r15),%eax
  7fff11:	mov    %eax,0x8(%r14)
  7fff15:	mov    0x30(%rsp),%rax
  7fff1a:	mov    0x28(%rsp),%rcx
  7fff1f:	movzwl 0x6(%rcx),%edx
  7fff23:	mov    (%rax,%rdx,8),%rdx
  7fff27:	mov    0x18(%rdx),%rsi
  7fff2b:	add    $0x18,%rdx
  7fff2f:	test   %rsi,%rsi
  7fff32:	cmovne %rsi,%rdx
  7fff36:	movzwl 0x8(%rcx),%ecx
  7fff3a:	mov    (%rax,%rcx,8),%rax
  7fff3e:	mov    0x18(%rax),%rcx
  7fff42:	add    $0x18,%rax
  7fff46:	test   %rcx,%rcx
  7fff49:	cmovne %rcx,%rax
  7fff4d:	lea    (%rdx,%rbx,1),%rsi
  7fff51:	add    $0xffffffffffffffe8,%rsi
  7fff55:	lea    (%rax,%rbx,1),%rdx
  7fff59:	add    $0xffffffffffffffe8,%rdx
  7fff5d:	mov    %rbx,%rcx
  7fff60:	add    %r14,%rcx
  7fff63:	mov    %r15,%rdi
  7fff66:	vzeroupper
  7fff69:	call   9d0980 <MVM_bigint_fallback_add@plt>
  7fff6e:	lea    0x1d481b(%rip),%rbp        # 9d4790 <MVM_zig_repr_ops@@Base+0xc48>
  7fff75:	mov    0x30(%rsp),%rax
