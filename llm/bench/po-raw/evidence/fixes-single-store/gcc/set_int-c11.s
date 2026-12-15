0000000000000780 <set_int>:
 780:	sub    $0x28,%rsp
 784:	mov    %fs:0x28,%rax
 78d:	mov    %rax,0x18(%rsp)
 792:	mov    $0x80000000,%eax
 797:	add    %r8,%rax
 79a:	shr    $0x20,%rax
 79e:	jne    7f0 <set_int+0x70>
 7a0:	movl   $0xffffffff,0x10(%rsp)
 7a8:	mov    %r8d,0x14(%rsp)
 7ad:	mov    (%rcx),%rdi
 7b0:	mov    0x10(%rsp),%rax
 7b5:	mov    %rax,(%rcx)
 7b8:	cmp    $0xffffffff,%edi
 7bb:	je     7d6 <set_int+0x56>
 7bd:	test   %rdi,%rdi
 7c0:	je     7d6 <set_int+0x56>
 7c2:	mov    %rdi,0x8(%rsp)
 7c7:	call   7cc <set_int+0x4c>
 7cc:	mov    0x8(%rsp),%rdi
 7d1:	call   7d6 <set_int+0x56>
 7d6:	mov    0x18(%rsp),%rax
 7db:	sub    %fs:0x28,%rax
 7e4:	jne    809 <set_int+0x89>
 7e6:	add    $0x28,%rsp
 7ea:	ret
