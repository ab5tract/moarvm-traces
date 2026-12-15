0000000000000770 <set_int>:
 770:	sub    $0x28,%rsp
 774:	mov    %fs:0x28,%rax
 77d:	mov    %rax,0x18(%rsp)
 782:	mov    $0x80000000,%eax
 787:	add    %r8,%rax
 78a:	shr    $0x20,%rax
 78e:	jne    7e0 <set_int+0x70>
 790:	movl   $0xffffffff,0x10(%rsp)
 798:	mov    %r8d,0x14(%rsp)
 79d:	mov    (%rcx),%rdi
 7a0:	mov    0x10(%rsp),%rax
 7a5:	mov    %rax,(%rcx)
 7a8:	cmp    $0xffffffff,%edi
 7ab:	je     7c6 <set_int+0x56>
 7ad:	test   %rdi,%rdi
 7b0:	je     7c6 <set_int+0x56>
 7b2:	mov    %rdi,0x8(%rsp)
 7b7:	call   7bc <set_int+0x4c>
 7bc:	mov    0x8(%rsp),%rdi
 7c1:	call   7c6 <set_int+0x56>
 7c6:	mov    0x18(%rsp),%rax
 7cb:	sub    %fs:0x28,%rax
 7d4:	jne    7f9 <set_int+0x89>
 7d6:	add    $0x28,%rsp
 7da:	ret
