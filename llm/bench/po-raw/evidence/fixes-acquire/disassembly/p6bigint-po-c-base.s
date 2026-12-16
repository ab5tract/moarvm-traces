
.superpowers/pb/po-c-base/lib/libmoar.so:     file format elf64-x86-64


Disassembly of section .text:

000000000086f560 <MVM_p6bigint_get_int64@@Base>:
  86f560:	push   %rbp
  86f561:	push   %r15
  86f563:	push   %r14
  86f565:	push   %rbx
  86f566:	push   %rax
  86f567:	mov    (%rsi),%rbx
  86f56a:	cmp    $0xffffffff,%ebx
  86f56d:	jne    86f575 <MVM_p6bigint_get_int64@@Base+0x15>
  86f56f:	sar    $0x20,%rbx
  86f573:	jmp    86f5bf <MVM_p6bigint_get_int64@@Base+0x5f>
  86f575:	mov    %rdi,%r14
  86f578:	movabs $0x7fffffffffffffff,%r15
  86f582:	mov    %rbx,%rdi
  86f585:	call   9cebd0 <mp_count_bits@plt>
  86f58a:	mov    %eax,%ebp
  86f58c:	cmpl   $0x1,0x8(%rbx)
  86f590:	jne    86f59c <MVM_p6bigint_get_int64@@Base+0x3c>
  86f592:	cmp    $0x41,%ebp
  86f595:	jge    86f5cd <MVM_p6bigint_get_int64@@Base+0x6d>
  86f597:	inc    %r15
  86f59a:	jmp    86f5a1 <MVM_p6bigint_get_int64@@Base+0x41>
  86f59c:	cmp    $0x40,%ebp
  86f59f:	jge    86f5cd <MVM_p6bigint_get_int64@@Base+0x6d>
  86f5a1:	mov    %rbx,%rdi
  86f5a4:	call   9cecc0 <mp_get_mag_u64@plt>
  86f5a9:	cmp    %r15,%rax
  86f5ac:	ja     86f5cd <MVM_p6bigint_get_int64@@Base+0x6d>
  86f5ae:	mov    %rax,%rcx
  86f5b1:	neg    %rcx
  86f5b4:	cmpl   $0x1,0x8(%rbx)
  86f5b8:	cmovne %rax,%rcx
  86f5bc:	mov    %rcx,%rbx
  86f5bf:	mov    %rbx,%rax
  86f5c2:	add    $0x8,%rsp
  86f5c6:	pop    %rbx
  86f5c7:	pop    %r14
  86f5c9:	pop    %r15
  86f5cb:	pop    %rbp
  86f5cc:	ret
  86f5cd:	lea    -0x4e3ef1(%rip),%rsi        # 38b6e3 <MVM_running_threads_context@@Base+0x34b6bb>
  86f5d4:	mov    %r14,%rdi
  86f5d7:	mov    %ebp,%edx
  86f5d9:	xor    %eax,%eax
  86f5db:	call   9cca70 <MVM_exception_throw_adhoc@plt>

000000000086f5e0 <MVM_p6bigint_store_as_mp_int@@Base>:
  86f5e0:	push   %rbp
  86f5e1:	push   %r15
  86f5e3:	push   %r14
  86f5e5:	push   %r12
  86f5e7:	push   %rbx
  86f5e8:	mov    %rdx,%rbx
  86f5eb:	mov    %rsi,%r15
  86f5ee:	mov    %rdi,%r14
  86f5f1:	lea    0x24b538(%rip),%rdi        # abab30 <OP_INFO_TABLE@@Base+0xcec0>
  86f5f8:	call   9d2ad0 <__tls_get_addr@plt>
  86f5fd:	mov    0x0(%rax),%rdi
  86f604:	mov    0x18(%rdi),%rax
  86f608:	mov    0x10(%rax),%r12
  86f60c:	mov    0x28(%rax),%rcx
  86f610:	test   %r12,%r12
  86f613:	je     86f643 <MVM_p6bigint_store_as_mp_int@@Base+0x63>
  86f615:	add    $0x10001,%rcx
  86f61c:	mov    (%r12),%rdx
  86f620:	mov    %rdx,0x10(%rax)
  86f624:	mov    %rcx,0x28(%rax)
  86f628:	mov    %r12,%rdi
  86f62b:	mov    %rbx,%rsi
  86f62e:	call   9ced00 <mp_init_i64@plt>
  86f633:	test   %eax,%eax
  86f635:	jne    86f668 <MVM_p6bigint_store_as_mp_int@@Base+0x88>
  86f637:	mov    %r12,(%r15)
  86f63a:	pop    %rbx
  86f63b:	pop    %r12
  86f63d:	pop    %r14
  86f63f:	pop    %r15
  86f641:	pop    %rbp
  86f642:	ret
  86f643:	mov    $0x18,%esi
  86f648:	xor    %edx,%edx
  86f64a:	xor    %ecx,%ecx
  86f64c:	call   9d2750 <_mi_malloc_generic@plt>
  86f651:	mov    %rax,%r12
  86f654:	test   %rax,%rax
  86f657:	jne    86f628 <MVM_p6bigint_store_as_mp_int@@Base+0x48>
  86f659:	mov    $0x18,%edi
  86f65e:	call   9ccab0 <MVM_malloc_after_null@plt>
  86f663:	mov    %rax,%r12
  86f666:	jmp    86f628 <MVM_p6bigint_store_as_mp_int@@Base+0x48>
  86f668:	mov    %r12,%rdi
  86f66b:	mov    %eax,%ebp
  86f66d:	call   9cca80 <mi_free@plt>
  86f672:	mov    %ebp,%edi
  86f674:	call   9cec40 <mp_error_to_string@plt>
  86f679:	lea    -0x6224fa(%rip),%rsi        # 24d186 <MVM_running_threads_context@@Base+0x20d15e>
  86f680:	mov    %r14,%rdi
  86f683:	mov    %rbx,%rdx
  86f686:	mov    %rax,%rcx
  86f689:	xor    %eax,%eax
  86f68b:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  86f690:	jmp    9cca80 <mi_free@plt>
  86f695:	int3
  86f696:	int3
  86f697:	int3
  86f698:	int3
  86f699:	int3
  86f69a:	int3
  86f69b:	int3
  86f69c:	int3
  86f69d:	int3
  86f69e:	int3
  86f69f:	int3

000000000086f6a0 <MVM_p6bigint_store_uint64_as_mp_int@@Base>:
  86f6a0:	push   %rbp
  86f6a1:	push   %r15
  86f6a3:	push   %r14
  86f6a5:	push   %r12
  86f6a7:	push   %rbx
  86f6a8:	mov    %rdx,%rbx
  86f6ab:	mov    %rsi,%r15
  86f6ae:	mov    %rdi,%r14
  86f6b1:	lea    0x24b478(%rip),%rdi        # abab30 <OP_INFO_TABLE@@Base+0xcec0>
  86f6b8:	call   9d2ad0 <__tls_get_addr@plt>
  86f6bd:	mov    0x0(%rax),%rdi
  86f6c4:	mov    0x18(%rdi),%rax
  86f6c8:	mov    0x10(%rax),%r12
  86f6cc:	mov    0x28(%rax),%rcx
  86f6d0:	test   %r12,%r12
  86f6d3:	je     86f703 <MVM_p6bigint_store_uint64_as_mp_int@@Base+0x63>
  86f6d5:	add    $0x10001,%rcx
  86f6dc:	mov    (%r12),%rdx
  86f6e0:	mov    %rdx,0x10(%rax)
  86f6e4:	mov    %rcx,0x28(%rax)
  86f6e8:	mov    %r12,%rdi
  86f6eb:	mov    %rbx,%rsi
  86f6ee:	call   9ced50 <mp_init_u64@plt>
  86f6f3:	test   %eax,%eax
  86f6f5:	jne    86f728 <MVM_p6bigint_store_uint64_as_mp_int@@Base+0x88>
  86f6f7:	mov    %r12,(%r15)
  86f6fa:	pop    %rbx
  86f6fb:	pop    %r12
  86f6fd:	pop    %r14
  86f6ff:	pop    %r15
  86f701:	pop    %rbp
  86f702:	ret
  86f703:	mov    $0x18,%esi
  86f708:	xor    %edx,%edx
  86f70a:	xor    %ecx,%ecx
  86f70c:	call   9d2750 <_mi_malloc_generic@plt>
  86f711:	mov    %rax,%r12
  86f714:	test   %rax,%rax
  86f717:	jne    86f6e8 <MVM_p6bigint_store_uint64_as_mp_int@@Base+0x48>
  86f719:	mov    $0x18,%edi
  86f71e:	call   9ccab0 <MVM_malloc_after_null@plt>
  86f723:	mov    %rax,%r12
  86f726:	jmp    86f6e8 <MVM_p6bigint_store_uint64_as_mp_int@@Base+0x48>
  86f728:	mov    %r12,%rdi
  86f72b:	mov    %eax,%ebp
  86f72d:	call   9cca80 <mi_free@plt>
  86f732:	mov    %ebp,%edi
  86f734:	call   9cec40 <mp_error_to_string@plt>
  86f739:	lea    -0x622635(%rip),%rsi        # 24d10b <MVM_running_threads_context@@Base+0x20d0e3>
  86f740:	mov    %r14,%rdi
  86f743:	mov    %rbx,%rdx
  86f746:	mov    %rax,%rcx
  86f749:	xor    %eax,%eax
  86f74b:	call   9cca70 <MVM_exception_throw_adhoc@plt>

000000000086f750 <MVM_p6bigint_get_uint64@@Base>:
  86f750:	push   %r14
  86f752:	push   %rbx
  86f753:	push   %rax
  86f754:	mov    (%rsi),%r14
  86f757:	cmp    $0xffffffff,%r14d
  86f75b:	jne    86f76c <MVM_p6bigint_get_uint64@@Base+0x1c>
  86f75d:	sar    $0x20,%r14
  86f761:	mov    %r14,%rax
  86f764:	add    $0x8,%rsp
  86f768:	pop    %rbx
  86f769:	pop    %r14
  86f76b:	ret
  86f76c:	mov    %rdi,%rbx
  86f76f:	cmpl   $0x1,0x8(%r14)
  86f774:	je     86f792 <MVM_p6bigint_get_uint64@@Base+0x42>
  86f776:	mov    %r14,%rdi
  86f779:	call   9cebd0 <mp_count_bits@plt>
  86f77e:	cmp    $0x41,%eax
  86f781:	jge    86f7a3 <MVM_p6bigint_get_uint64@@Base+0x53>
  86f783:	mov    %r14,%rdi
  86f786:	add    $0x8,%rsp
  86f78a:	pop    %rbx
  86f78b:	pop    %r14
  86f78d:	jmp    9cecc0 <mp_get_mag_u64@plt>
  86f792:	lea    -0x61fa7e(%rip),%rsi        # 24fd1b <MVM_running_threads_context@@Base+0x20fcf3>
  86f799:	mov    %rbx,%rdi
  86f79c:	xor    %eax,%eax
  86f79e:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  86f7a3:	lea    -0x4e40c7(%rip),%rsi        # 38b6e3 <MVM_running_threads_context@@Base+0x34b6bb>
  86f7aa:	mov    %rbx,%rdi
  86f7ad:	mov    %eax,%edx
  86f7af:	xor    %eax,%eax
  86f7b1:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  86f7b6:	int3
  86f7b7:	int3
  86f7b8:	int3
  86f7b9:	int3
  86f7ba:	int3
  86f7bb:	int3
  86f7bc:	int3
  86f7bd:	int3
  86f7be:	int3
  86f7bf:	int3

000000000086f7c0 <MVMP6bigint_initialize@@Base>:
  86f7c0:	lea    0x173299(%rip),%rax        # 9e2a60 <MVM_zig_repr_ops@@Base+0xef18>
  86f7c7:	ret
  86f7c8:	int3
  86f7c9:	int3
  86f7ca:	int3
  86f7cb:	int3
  86f7cc:	int3
  86f7cd:	int3
  86f7ce:	int3
  86f7cf:	int3
  86f7d0:	push   %r14
  86f7d2:	push   %rbx
  86f7d3:	push   %rax
  86f7d4:	mov    %rsi,%rdx
  86f7d7:	mov    %rdi,%rbx
  86f7da:	lea    0x17327f(%rip),%rsi        # 9e2a60 <MVM_zig_repr_ops@@Base+0xef18>
  86f7e1:	call   7b1360 <MVM_platform_nanosleep@@Base+0x80>
  86f7e6:	mov    %rax,(%rsp)
  86f7ea:	mov    0x60(%rbx),%ecx
  86f7ed:	cmp    $0xf,%rcx
  86f7f1:	ja     86f869 <MVMP6bigint_initialize@@Base+0xa9>
  86f7f3:	mov    0x70(%rbx),%rdx
  86f7f7:	mov    %rsp,%rsi
  86f7fa:	mov    %rsi,(%rdx,%rcx,8)
  86f7fe:	inc    %ecx
  86f800:	mov    %ecx,0x60(%rbx)
  86f803:	mov    %rbx,%rdi
  86f806:	mov    %rax,%rsi
  86f809:	call   7b14c0 <MVM_platform_nanosleep@@Base+0x1e0>
  86f80e:	mov    (%rsp),%rsi
  86f812:	movzbl 0xd(%rsi),%edx
  86f816:	test   $0x2,%dl
  86f819:	sete   %cl
  86f81c:	test   %rax,%rax
  86f81f:	sete   %dil
  86f823:	or     %cl,%dil
  86f826:	jne    86f853 <MVMP6bigint_initialize@@Base+0x93>
  86f828:	movzbl 0xd(%rax),%ecx
  86f82c:	test   $0x2,%cl
  86f82f:	jne    86f853 <MVMP6bigint_initialize@@Base+0x93>
  86f831:	test   $0x4,%dl
  86f834:	jne    86f84d <MVMP6bigint_initialize@@Base+0x8d>
  86f836:	mov    %rbx,%rdi
  86f839:	mov    %rax,%r14
  86f83c:	call   7aaca0 <MVMP6str_get_str@@Base+0x6f0>
  86f841:	mov    %r14,%rax
  86f844:	movzbl 0xd(%r14),%ecx
  86f849:	mov    (%rsp),%rsi
  86f84d:	or     $0x20,%cl
  86f850:	mov    %cl,0xd(%rax)
  86f853:	mov    %rax,0x60(%rsi)
  86f857:	movl   $0x20,0x20(%rsi)
  86f85e:	decl   0x60(%rbx)
  86f861:	add    $0x8,%rsp
  86f865:	pop    %rbx
  86f866:	pop    %r14
  86f868:	ret
  86f869:	mov    %rsp,%rsi
  86f86c:	mov    %rbx,%rdi
  86f86f:	call   7aaf20 <MVMP6str_get_str@@Base+0x970>
  86f874:	mov    (%rsp),%rax
  86f878:	jmp    86f803 <MVMP6bigint_initialize@@Base+0x43>
  86f87a:	int3
  86f87b:	int3
  86f87c:	int3
  86f87d:	int3
  86f87e:	int3
  86f87f:	int3
  86f880:	mov    $0xffffffff,%eax
  86f885:	mov    %rax,(%rcx)
  86f888:	ret
  86f889:	int3
  86f88a:	int3
  86f88b:	int3
  86f88c:	int3
  86f88d:	int3
  86f88e:	int3
  86f88f:	int3
  86f890:	push   %r15
  86f892:	push   %r14
  86f894:	push   %r12
  86f896:	push   %rbx
  86f897:	push   %rax
  86f898:	mov    %r8,%rbx
  86f89b:	mov    (%rdx),%r15
  86f89e:	cmp    $0xffffffff,%r15d
  86f8a2:	je     86f8f0 <MVMP6bigint_initialize@@Base+0x130>
  86f8a4:	mov    %rdi,%r14
  86f8a7:	lea    0x24b282(%rip),%rdi        # abab30 <OP_INFO_TABLE@@Base+0xcec0>
  86f8ae:	call   9d2ad0 <__tls_get_addr@plt>
  86f8b3:	mov    0x0(%rax),%rdi
  86f8ba:	mov    0x18(%rdi),%rax
  86f8be:	mov    0x10(%rax),%r12
  86f8c2:	mov    0x28(%rax),%rcx
  86f8c6:	test   %r12,%r12
  86f8c9:	je     86f92e <MVMP6bigint_initialize@@Base+0x16e>
  86f8cb:	add    $0x10001,%rcx
  86f8d2:	mov    (%r12),%rdx
  86f8d6:	mov    %rdx,0x10(%rax)
  86f8da:	mov    %rcx,0x28(%rax)
  86f8de:	mov    %r12,%rdi
  86f8e1:	mov    %r15,%rsi
  86f8e4:	call   9cecf0 <mp_init_copy@plt>
  86f8e9:	test   %eax,%eax
  86f8eb:	jne    86f953 <MVMP6bigint_initialize@@Base+0x193>
  86f8ed:	mov    %r12,%r15
  86f8f0:	mov    (%rbx),%r14
  86f8f3:	mov    %r15,(%rbx)
  86f8f6:	cmp    $0xffffffff,%r14d
  86f8fa:	sete   %al
  86f8fd:	test   %r14,%r14
  86f900:	sete   %cl
  86f903:	or     %al,%cl
  86f905:	jne    86f922 <MVMP6bigint_initialize@@Base+0x162>
  86f907:	mov    %r14,%rdi
  86f90a:	call   9ceb60 <mp_clear@plt>
  86f90f:	mov    %r14,%rdi
  86f912:	add    $0x8,%rsp
  86f916:	pop    %rbx
  86f917:	pop    %r12
  86f919:	pop    %r14
  86f91b:	pop    %r15
  86f91d:	jmp    9cca80 <mi_free@plt>
  86f922:	add    $0x8,%rsp
  86f926:	pop    %rbx
  86f927:	pop    %r12
  86f929:	pop    %r14
  86f92b:	pop    %r15
  86f92d:	ret
  86f92e:	mov    $0x18,%esi
  86f933:	xor    %edx,%edx
  86f935:	xor    %ecx,%ecx
  86f937:	call   9d2750 <_mi_malloc_generic@plt>
  86f93c:	mov    %rax,%r12
  86f93f:	test   %rax,%rax
  86f942:	jne    86f8de <MVMP6bigint_initialize@@Base+0x11e>
  86f944:	mov    $0x18,%edi
  86f949:	call   9ccab0 <MVM_malloc_after_null@plt>
  86f94e:	mov    %rax,%r12
  86f951:	jmp    86f8de <MVMP6bigint_initialize@@Base+0x11e>
  86f953:	mov    %r12,%rdi
  86f956:	mov    %eax,%ebx
  86f958:	call   9cca80 <mi_free@plt>
  86f95d:	mov    %ebx,%edi
  86f95f:	call   9cec40 <mp_error_to_string@plt>
  86f964:	lea    -0x6231c7(%rip),%rsi        # 24c7a4 <MVM_running_threads_context@@Base+0x20c77c>
  86f96b:	mov    %r14,%rdi
  86f96e:	mov    %rax,%rdx
  86f971:	xor    %eax,%eax
  86f973:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  86f978:	int3
  86f979:	int3
  86f97a:	int3
  86f97b:	int3
  86f97c:	int3
  86f97d:	int3
  86f97e:	int3
  86f97f:	int3
  86f980:	push   %rbp
  86f981:	push   %r15
  86f983:	push   %r14
  86f985:	push   %r12
  86f987:	push   %rbx
  86f988:	sub    $0x10,%rsp
  86f98c:	mov    %r8,%rbx
  86f98f:	mov    %rcx,%r14
  86f992:	movslq %ebx,%rax
  86f995:	cmp    %r8,%rax
  86f998:	jne    86f9ad <MVMP6bigint_initialize@@Base+0x1ed>
  86f99a:	movl   $0xffffffff,0x8(%rsp)
  86f9a2:	mov    %ebx,0xc(%rsp)
  86f9a6:	mov    0x8(%rsp),%r12
  86f9ab:	jmp    86f9fb <MVMP6bigint_initialize@@Base+0x23b>
  86f9ad:	mov    %rdi,%r15
  86f9b0:	lea    0x24b179(%rip),%rdi        # abab30 <OP_INFO_TABLE@@Base+0xcec0>
  86f9b7:	call   9d2ad0 <__tls_get_addr@plt>
  86f9bc:	mov    0x0(%rax),%rdi
  86f9c3:	mov    0x18(%rdi),%rax
  86f9c7:	mov    0x10(%rax),%r12
  86f9cb:	mov    0x28(%rax),%rcx
  86f9cf:	test   %r12,%r12
  86f9d2:	je     86fa3a <MVMP6bigint_initialize@@Base+0x27a>
  86f9d4:	add    $0x10001,%rcx
  86f9db:	mov    (%r12),%rdx
  86f9df:	mov    %rdx,0x10(%rax)
  86f9e3:	mov    %rcx,0x28(%rax)
  86f9e7:	mov    %r12,%rdi
  86f9ea:	mov    %rbx,%rsi
  86f9ed:	call   9ced00 <mp_init_i64@plt>
  86f9f2:	test   %eax,%eax
  86f9f4:	jne    86fa5f <MVMP6bigint_initialize@@Base+0x29f>
  86f9f6:	mov    %r12,0x8(%rsp)
  86f9fb:	mov    (%r14),%rbx
  86f9fe:	mov    %r12,(%r14)
  86fa01:	cmp    $0xffffffff,%ebx
  86fa04:	sete   %al
  86fa07:	test   %rbx,%rbx
  86fa0a:	sete   %cl
  86fa0d:	or     %al,%cl
  86fa0f:	jne    86fa2d <MVMP6bigint_initialize@@Base+0x26d>
  86fa11:	mov    %rbx,%rdi
  86fa14:	call   9ceb60 <mp_clear@plt>
  86fa19:	mov    %rbx,%rdi
  86fa1c:	add    $0x10,%rsp
  86fa20:	pop    %rbx
  86fa21:	pop    %r12
  86fa23:	pop    %r14
  86fa25:	pop    %r15
  86fa27:	pop    %rbp
  86fa28:	jmp    9cca80 <mi_free@plt>
  86fa2d:	add    $0x10,%rsp
  86fa31:	pop    %rbx
  86fa32:	pop    %r12
  86fa34:	pop    %r14
  86fa36:	pop    %r15
  86fa38:	pop    %rbp
  86fa39:	ret
  86fa3a:	mov    $0x18,%esi
  86fa3f:	xor    %edx,%edx
  86fa41:	xor    %ecx,%ecx
  86fa43:	call   9d2750 <_mi_malloc_generic@plt>
  86fa48:	mov    %rax,%r12
  86fa4b:	test   %rax,%rax
  86fa4e:	jne    86f9e7 <MVMP6bigint_initialize@@Base+0x227>
  86fa50:	mov    $0x18,%edi
  86fa55:	call   9ccab0 <MVM_malloc_after_null@plt>
  86fa5a:	mov    %rax,%r12
  86fa5d:	jmp    86f9e7 <MVMP6bigint_initialize@@Base+0x227>
  86fa5f:	mov    %r12,%rdi
  86fa62:	mov    %eax,%ebp
  86fa64:	call   9cca80 <mi_free@plt>
  86fa69:	mov    %ebp,%edi
  86fa6b:	call   9cec40 <mp_error_to_string@plt>
  86fa70:	lea    -0x6228f1(%rip),%rsi        # 24d186 <MVM_running_threads_context@@Base+0x20d15e>
  86fa77:	mov    %r15,%rdi
  86fa7a:	mov    %rbx,%rdx
  86fa7d:	mov    %rax,%rcx
  86fa80:	xor    %eax,%eax
  86fa82:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  86fa87:	int3
  86fa88:	int3
  86fa89:	int3
  86fa8a:	int3
  86fa8b:	int3
  86fa8c:	int3
  86fa8d:	int3
  86fa8e:	int3
  86fa8f:	int3
  86fa90:	push   %r15
  86fa92:	push   %r14
  86fa94:	push   %r12
  86fa96:	push   %rbx
  86fa97:	push   %rax
  86fa98:	mov    (%rcx),%r15
  86fa9b:	cmp    $0xffffffff,%r15d
  86fa9f:	jne    86faaa <MVMP6bigint_initialize@@Base+0x2ea>
  86faa1:	sar    $0x20,%r15
  86faa5:	mov    %r15,%rax
  86faa8:	jmp    86faf3 <MVMP6bigint_initialize@@Base+0x333>
  86faaa:	mov    %rdi,%r14
  86faad:	movabs $0x7fffffffffffffff,%r12
  86fab7:	mov    %r15,%rdi
  86faba:	call   9cebd0 <mp_count_bits@plt>
  86fabf:	mov    %eax,%ebx
  86fac1:	cmpl   $0x1,0x8(%r15)
  86fac6:	jne    86fad2 <MVMP6bigint_initialize@@Base+0x312>
  86fac8:	cmp    $0x41,%ebx
  86facb:	jge    86faff <MVMP6bigint_initialize@@Base+0x33f>
  86facd:	inc    %r12
  86fad0:	jmp    86fad7 <MVMP6bigint_initialize@@Base+0x317>
  86fad2:	cmp    $0x40,%ebx
  86fad5:	jge    86faff <MVMP6bigint_initialize@@Base+0x33f>
  86fad7:	mov    %r15,%rdi
  86fada:	call   9cecc0 <mp_get_mag_u64@plt>
  86fadf:	cmp    %r12,%rax
  86fae2:	ja     86faff <MVMP6bigint_initialize@@Base+0x33f>
  86fae4:	mov    %rax,%rcx
  86fae7:	neg    %rax
  86faea:	cmpl   $0x1,0x8(%r15)
  86faef:	cmovne %rcx,%rax
  86faf3:	add    $0x8,%rsp
  86faf7:	pop    %rbx
  86faf8:	pop    %r12
  86fafa:	pop    %r14
  86fafc:	pop    %r15
  86fafe:	ret
  86faff:	lea    -0x4e4423(%rip),%rsi        # 38b6e3 <MVM_running_threads_context@@Base+0x34b6bb>
  86fb06:	mov    %r14,%rdi
  86fb09:	mov    %ebx,%edx
  86fb0b:	xor    %eax,%eax
  86fb0d:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  86fb12:	int3
  86fb13:	int3
  86fb14:	int3
  86fb15:	int3
  86fb16:	int3
  86fb17:	int3
  86fb18:	int3
  86fb19:	int3
  86fb1a:	int3
  86fb1b:	int3
  86fb1c:	int3
  86fb1d:	int3
  86fb1e:	int3
  86fb1f:	int3
  86fb20:	push   %rbp
  86fb21:	push   %r15
  86fb23:	push   %r14
  86fb25:	push   %r12
  86fb27:	push   %rbx
  86fb28:	sub    $0x10,%rsp
  86fb2c:	mov    %r8,%rbx
  86fb2f:	mov    %rcx,%r14
  86fb32:	cmp    $0x7fffffff,%r8
  86fb39:	ja     86fb4e <MVMP6bigint_initialize@@Base+0x38e>
  86fb3b:	movl   $0xffffffff,0x8(%rsp)
  86fb43:	mov    %ebx,0xc(%rsp)
  86fb47:	mov    0x8(%rsp),%r12
  86fb4c:	jmp    86fb9c <MVMP6bigint_initialize@@Base+0x3dc>
  86fb4e:	mov    %rdi,%r15
  86fb51:	lea    0x24afd8(%rip),%rdi        # abab30 <OP_INFO_TABLE@@Base+0xcec0>
  86fb58:	call   9d2ad0 <__tls_get_addr@plt>
  86fb5d:	mov    0x0(%rax),%rdi
  86fb64:	mov    0x18(%rdi),%rax
  86fb68:	mov    0x10(%rax),%r12
  86fb6c:	mov    0x28(%rax),%rcx
  86fb70:	test   %r12,%r12
  86fb73:	je     86fbdb <MVMP6bigint_initialize@@Base+0x41b>
  86fb75:	add    $0x10001,%rcx
  86fb7c:	mov    (%r12),%rdx
  86fb80:	mov    %rdx,0x10(%rax)
  86fb84:	mov    %rcx,0x28(%rax)
  86fb88:	mov    %r12,%rdi
  86fb8b:	mov    %rbx,%rsi
  86fb8e:	call   9ced50 <mp_init_u64@plt>
  86fb93:	test   %eax,%eax
  86fb95:	jne    86fc00 <MVMP6bigint_initialize@@Base+0x440>
  86fb97:	mov    %r12,0x8(%rsp)
  86fb9c:	mov    (%r14),%rbx
  86fb9f:	mov    %r12,(%r14)
  86fba2:	cmp    $0xffffffff,%ebx
  86fba5:	sete   %al
  86fba8:	test   %rbx,%rbx
  86fbab:	sete   %cl
  86fbae:	or     %al,%cl
  86fbb0:	jne    86fbce <MVMP6bigint_initialize@@Base+0x40e>
  86fbb2:	mov    %rbx,%rdi
  86fbb5:	call   9ceb60 <mp_clear@plt>
  86fbba:	mov    %rbx,%rdi
  86fbbd:	add    $0x10,%rsp
  86fbc1:	pop    %rbx
  86fbc2:	pop    %r12
  86fbc4:	pop    %r14
  86fbc6:	pop    %r15
  86fbc8:	pop    %rbp
  86fbc9:	jmp    9cca80 <mi_free@plt>
  86fbce:	add    $0x10,%rsp
  86fbd2:	pop    %rbx
  86fbd3:	pop    %r12
  86fbd5:	pop    %r14
  86fbd7:	pop    %r15
  86fbd9:	pop    %rbp
  86fbda:	ret
  86fbdb:	mov    $0x18,%esi
  86fbe0:	xor    %edx,%edx
  86fbe2:	xor    %ecx,%ecx
  86fbe4:	call   9d2750 <_mi_malloc_generic@plt>
  86fbe9:	mov    %rax,%r12
  86fbec:	test   %rax,%rax
  86fbef:	jne    86fb88 <MVMP6bigint_initialize@@Base+0x3c8>
  86fbf1:	mov    $0x18,%edi
  86fbf6:	call   9ccab0 <MVM_malloc_after_null@plt>
  86fbfb:	mov    %rax,%r12
  86fbfe:	jmp    86fb88 <MVMP6bigint_initialize@@Base+0x3c8>
  86fc00:	mov    %r12,%rdi
  86fc03:	mov    %eax,%ebp
  86fc05:	call   9cca80 <mi_free@plt>
  86fc0a:	mov    %ebp,%edi
  86fc0c:	call   9cec40 <mp_error_to_string@plt>
  86fc11:	lea    -0x622b0d(%rip),%rsi        # 24d10b <MVM_running_threads_context@@Base+0x20d0e3>
  86fc18:	mov    %r15,%rdi
  86fc1b:	mov    %rbx,%rdx
  86fc1e:	mov    %rax,%rcx
  86fc21:	xor    %eax,%eax
  86fc23:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  86fc28:	int3
  86fc29:	int3
  86fc2a:	int3
  86fc2b:	int3
  86fc2c:	int3
  86fc2d:	int3
  86fc2e:	int3
  86fc2f:	int3
  86fc30:	push   %r14
  86fc32:	push   %rbx
  86fc33:	push   %rax
  86fc34:	mov    (%rcx),%r14
  86fc37:	cmp    $0xffffffff,%r14d
  86fc3b:	jne    86fc4c <MVMP6bigint_initialize@@Base+0x48c>
  86fc3d:	sar    $0x20,%r14
  86fc41:	mov    %r14,%rax
  86fc44:	add    $0x8,%rsp
  86fc48:	pop    %rbx
  86fc49:	pop    %r14
  86fc4b:	ret
  86fc4c:	mov    %rdi,%rbx
  86fc4f:	cmpl   $0x1,0x8(%r14)
  86fc54:	je     86fc72 <MVMP6bigint_initialize@@Base+0x4b2>
  86fc56:	mov    %r14,%rdi
  86fc59:	call   9cebd0 <mp_count_bits@plt>
  86fc5e:	cmp    $0x41,%eax
  86fc61:	jge    86fc83 <MVMP6bigint_initialize@@Base+0x4c3>
  86fc63:	mov    %r14,%rdi
  86fc66:	add    $0x8,%rsp
  86fc6a:	pop    %rbx
  86fc6b:	pop    %r14
  86fc6d:	jmp    9cecc0 <mp_get_mag_u64@plt>
  86fc72:	lea    -0x61ff5e(%rip),%rsi        # 24fd1b <MVM_running_threads_context@@Base+0x20fcf3>
  86fc79:	mov    %rbx,%rdi
  86fc7c:	xor    %eax,%eax
  86fc7e:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  86fc83:	lea    -0x4e45a7(%rip),%rsi        # 38b6e3 <MVM_running_threads_context@@Base+0x34b6bb>
  86fc8a:	mov    %rbx,%rdi
  86fc8d:	mov    %eax,%edx
  86fc8f:	xor    %eax,%eax
  86fc91:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  86fc96:	int3
  86fc97:	int3
  86fc98:	int3
  86fc99:	int3
  86fc9a:	int3
  86fc9b:	int3
  86fc9c:	int3
  86fc9d:	int3
  86fc9e:	int3
  86fc9f:	int3
  86fca0:	cmp    $0x13,%r8d
  86fca4:	jne    86fcaa <MVMP6bigint_initialize@@Base+0x4ea>
  86fca6:	mov    %rcx,%rax
  86fca9:	ret
  86fcaa:	push   %rbx
  86fcab:	mov    %rdi,%rbx
  86fcae:	mov    %r8d,%esi
  86fcb1:	call   9d0fc0 <MVM_repr_get_by_id@plt>
  86fcb6:	mov    0x1c0(%rax),%rdx
  86fcbd:	lea    -0x624122(%rip),%rsi        # 24bba2 <MVM_running_threads_context@@Base+0x20bb7a>
  86fcc4:	mov    %rbx,%rdi
  86fcc7:	xor    %eax,%eax
  86fcc9:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  86fcce:	int3
  86fccf:	int3
  86fcd0:	lea    -0x43ed07(%rip),%rax        # 430fd0 <ltm_prime_tab@@Base+0x585d0>
  86fcd7:	ret
  86fcd8:	int3
  86fcd9:	int3
  86fcda:	int3
  86fcdb:	int3
  86fcdc:	int3
  86fcdd:	int3
  86fcde:	int3
  86fcdf:	int3
  86fce0:	push   %rbp
  86fce1:	push   %r15
  86fce3:	push   %r14
  86fce5:	push   %r13
  86fce7:	push   %r12
  86fce9:	push   %rbx
  86fcea:	push   %rax
  86fceb:	mov    %rcx,%r14
  86fcee:	mov    (%rdx),%r15
  86fcf1:	cmp    $0xffffffff,%r15d
  86fcf5:	jne    86fd21 <MVMP6bigint_initialize@@Base+0x561>
  86fcf7:	mov    $0x1,%edx
  86fcfc:	mov    %r14,%rsi
  86fcff:	call   9ccad0 <MVM_serialization_write_int@plt>
  86fd04:	sar    $0x20,%r15
  86fd08:	mov    %r14,%rsi
  86fd0b:	mov    %r15,%rdx
  86fd0e:	add    $0x8,%rsp
  86fd12:	pop    %rbx
  86fd13:	pop    %r12
  86fd15:	pop    %r13
  86fd17:	pop    %r14
  86fd19:	pop    %r15
  86fd1b:	pop    %rbp
  86fd1c:	jmp    9ccad0 <MVM_serialization_write_int@plt>
  86fd21:	mov    %rdi,%rbx
  86fd24:	lea    0x4(%rsp),%rdx
  86fd29:	mov    %r15,%rdi
  86fd2c:	mov    $0xa,%esi
  86fd31:	call   9ceea0 <mp_radix_size@plt>
  86fd36:	test   %eax,%eax
  86fd38:	jne    86fe2c <MVMP6bigint_initialize@@Base+0x66c>
  86fd3e:	movslq 0x4(%rsp),%r13
  86fd43:	lea    0x24ade6(%rip),%rdi        # abab30 <OP_INFO_TABLE@@Base+0xcec0>
  86fd4a:	call   9d2ad0 <__tls_get_addr@plt>
  86fd4f:	mov    0x0(%rax),%rdi
  86fd56:	cmp    $0x400,%r13
  86fd5d:	ja     86fe04 <MVMP6bigint_initialize@@Base+0x644>
  86fd63:	lea    0x7(%r13),%rax
  86fd67:	and    $0xfffffffffffffff8,%rax
  86fd6b:	mov    (%rdi,%rax,1),%rax
  86fd6f:	mov    0x10(%rax),%r12
  86fd73:	mov    0x28(%rax),%rcx
  86fd77:	test   %r12,%r12
  86fd7a:	je     86fe04 <MVMP6bigint_initialize@@Base+0x644>
  86fd80:	add    $0x10001,%rcx
  86fd87:	mov    (%r12),%rdx
  86fd8b:	mov    %rdx,0x10(%rax)
  86fd8f:	mov    %rcx,0x28(%rax)
  86fd93:	movslq 0x4(%rsp),%rdx
  86fd98:	mov    %r15,%rdi
  86fd9b:	mov    %r12,%rsi
  86fd9e:	xor    %ecx,%ecx
  86fda0:	mov    $0xa,%r8d
  86fda6:	call   9cefe0 <mp_to_radix@plt>
  86fdab:	test   %eax,%eax
  86fdad:	jne    86fe47 <MVMP6bigint_initialize@@Base+0x687>
  86fdb3:	mov    0x10(%rbx),%rax
  86fdb7:	mov    0x610(%rax),%rsi
  86fdbe:	mov    0x4(%rsp),%eax
  86fdc2:	dec    %eax
  86fdc4:	movslq %eax,%rcx
  86fdc7:	mov    %rbx,%rdi
  86fdca:	mov    %r12,%rdx
  86fdcd:	call   9d0f80 <MVM_string_ascii_decode@plt>
  86fdd2:	mov    %rax,%r15
  86fdd5:	mov    %r14,%rsi
  86fdd8:	xor    %edx,%edx
  86fdda:	call   9ccad0 <MVM_serialization_write_int@plt>
  86fddf:	mov    %rbx,%rdi
  86fde2:	mov    %r14,%rsi
  86fde5:	mov    %r15,%rdx
  86fde8:	call   9cca20 <MVM_serialization_write_str@plt>
  86fded:	mov    %r12,%rdi
  86fdf0:	call   9cca80 <mi_free@plt>
  86fdf5:	add    $0x8,%rsp
  86fdf9:	pop    %rbx
  86fdfa:	pop    %r12
  86fdfc:	pop    %r13
  86fdfe:	pop    %r14
  86fe00:	pop    %r15
  86fe02:	pop    %rbp
  86fe03:	ret
  86fe04:	mov    %r13,%rsi
  86fe07:	xor    %edx,%edx
  86fe09:	xor    %ecx,%ecx
  86fe0b:	call   9d2750 <_mi_malloc_generic@plt>
  86fe10:	mov    %rax,%r12
  86fe13:	test   %rax,%rax
  86fe16:	jne    86fd93 <MVMP6bigint_initialize@@Base+0x5d3>
  86fe1c:	mov    %r13,%rdi
  86fe1f:	call   9ccab0 <MVM_malloc_after_null@plt>
  86fe24:	mov    %rax,%r12
  86fe27:	jmp    86fd93 <MVMP6bigint_initialize@@Base+0x5d3>
  86fe2c:	mov    %eax,%edi
  86fe2e:	call   9cec40 <mp_error_to_string@plt>
  86fe33:	lea    -0x623340(%rip),%rsi        # 24cafa <MVM_running_threads_context@@Base+0x20cad2>
  86fe3a:	mov    %rbx,%rdi
  86fe3d:	mov    %rax,%rdx
  86fe40:	xor    %eax,%eax
  86fe42:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  86fe47:	mov    %r12,%rdi
  86fe4a:	mov    %eax,%ebp
  86fe4c:	call   9cca80 <mi_free@plt>
  86fe51:	mov    %ebp,%edi
  86fe53:	call   9cec40 <mp_error_to_string@plt>
  86fe58:	lea    -0x623292(%rip),%rsi        # 24cbcd <MVM_running_threads_context@@Base+0x20cba5>
  86fe5f:	mov    %rbx,%rdi
  86fe62:	mov    %rax,%rdx
  86fe65:	xor    %eax,%eax
  86fe67:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  86fe6c:	int3
  86fe6d:	int3
  86fe6e:	int3
  86fe6f:	int3
  86fe70:	push   %rbp
  86fe71:	push   %r15
  86fe73:	push   %r14
  86fe75:	push   %r12
  86fe77:	push   %rbx
  86fe78:	sub    $0x10,%rsp
  86fe7c:	mov    %r8,%r15
  86fe7f:	mov    %rcx,%r14
  86fe82:	mov    %rdi,%rbx
  86fe85:	mov    %r8,%rsi
  86fe88:	call   9ccac0 <MVM_serialization_read_int@plt>
  86fe8d:	cmp    $0x1,%rax
  86fe91:	jne    86feb0 <MVMP6bigint_initialize@@Base+0x6f0>
  86fe93:	mov    %rbx,%rdi
  86fe96:	mov    %r15,%rsi
  86fe99:	call   9ccac0 <MVM_serialization_read_int@plt>
  86fe9e:	shl    $0x20,%rax
  86fea2:	mov    $0xffffffff,%r12d
  86fea8:	or     %rax,%r12
  86feab:	jmp    86ff3d <MVMP6bigint_initialize@@Base+0x77d>
  86feb0:	mov    %rbx,%rdi
  86feb3:	mov    %r15,%rsi
  86feb6:	call   9cca10 <MVM_serialization_read_str@plt>
  86febb:	movl   $0x0,(%rsp)
  86fec2:	mov    %rbx,%rdi
  86fec5:	mov    %rax,%rsi
  86fec8:	xor    %edx,%edx
  86feca:	xor    %ecx,%ecx
  86fecc:	mov    $0xffffffffffffffff,%r8
  86fed3:	xor    %r9d,%r9d
  86fed6:	call   9d1bb0 <MVM_string_ascii_encode_substr@plt>
  86fedb:	mov    %rax,%r15
  86fede:	lea    0x24ac4b(%rip),%rdi        # abab30 <OP_INFO_TABLE@@Base+0xcec0>
  86fee5:	call   9d2ad0 <__tls_get_addr@plt>
  86feea:	mov    0x0(%rax),%rdi
  86fef1:	mov    0x18(%rdi),%rax
  86fef5:	mov    0x10(%rax),%r12
  86fef9:	mov    0x28(%rax),%rcx
  86fefd:	test   %r12,%r12
  86ff00:	je     86ff4d <MVMP6bigint_initialize@@Base+0x78d>
  86ff02:	add    $0x10001,%rcx
  86ff09:	mov    (%r12),%rdx
  86ff0d:	mov    %rdx,0x10(%rax)
  86ff11:	mov    %rcx,0x28(%rax)
  86ff15:	mov    %r12,%rdi
  86ff18:	call   9cece0 <mp_init@plt>
  86ff1d:	test   %eax,%eax
  86ff1f:	jne    86ff72 <MVMP6bigint_initialize@@Base+0x7b2>
  86ff21:	mov    %r12,%rdi
  86ff24:	mov    %r15,%rsi
  86ff27:	mov    $0xa,%edx
  86ff2c:	call   9ceec0 <mp_read_radix@plt>
  86ff31:	test   %eax,%eax
  86ff33:	jne    86ff9f <MVMP6bigint_initialize@@Base+0x7df>
  86ff35:	mov    %r15,%rdi
  86ff38:	call   9cca80 <mi_free@plt>
  86ff3d:	mov    %r12,(%r14)
  86ff40:	add    $0x10,%rsp
  86ff44:	pop    %rbx
  86ff45:	pop    %r12
  86ff47:	pop    %r14
  86ff49:	pop    %r15
  86ff4b:	pop    %rbp
  86ff4c:	ret
  86ff4d:	mov    $0x18,%esi
  86ff52:	xor    %edx,%edx
  86ff54:	xor    %ecx,%ecx
  86ff56:	call   9d2750 <_mi_malloc_generic@plt>
  86ff5b:	mov    %rax,%r12
  86ff5e:	test   %rax,%rax
  86ff61:	jne    86ff15 <MVMP6bigint_initialize@@Base+0x755>
  86ff63:	mov    $0x18,%edi
  86ff68:	call   9ccab0 <MVM_malloc_after_null@plt>
  86ff6d:	mov    %rax,%r12
  86ff70:	jmp    86ff15 <MVMP6bigint_initialize@@Base+0x755>
  86ff72:	mov    %r12,%rdi
  86ff75:	mov    %eax,%ebp
  86ff77:	call   9cca80 <mi_free@plt>
  86ff7c:	mov    %r15,%rdi
  86ff7f:	call   9cca80 <mi_free@plt>
  86ff84:	mov    %ebp,%edi
  86ff86:	call   9cec40 <mp_error_to_string@plt>
  86ff8b:	lea    -0x6235f7(%rip),%rsi        # 24c99b <MVM_running_threads_context@@Base+0x20c973>
  86ff92:	mov    %rbx,%rdi
  86ff95:	mov    %rax,%rdx
  86ff98:	xor    %eax,%eax
  86ff9a:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  86ff9f:	mov    %r12,%rdi
  86ffa2:	mov    %eax,%ebp
  86ffa4:	call   9ceb60 <mp_clear@plt>
  86ffa9:	mov    %r12,%rdi
  86ffac:	call   9cca80 <mi_free@plt>
  86ffb1:	mov    %r15,%rdi
  86ffb4:	call   9cca80 <mi_free@plt>
  86ffb9:	mov    %ebp,%edi
  86ffbb:	call   9cec40 <mp_error_to_string@plt>
  86ffc0:	lea    -0x62370f(%rip),%rsi        # 24c8b8 <MVM_running_threads_context@@Base+0x20c890>
  86ffc7:	mov    %rbx,%rdi
  86ffca:	mov    %rax,%rdx
  86ffcd:	xor    %eax,%eax
  86ffcf:	call   9cca70 <MVM_exception_throw_adhoc@plt>
  86ffd4:	int3
  86ffd5:	int3
  86ffd6:	int3
  86ffd7:	int3
  86ffd8:	int3
  86ffd9:	int3
  86ffda:	int3
  86ffdb:	int3
  86ffdc:	int3
  86ffdd:	int3
  86ffde:	int3
  86ffdf:	int3
  86ffe0:	movl   $0x20,0x20(%rsi)
  86ffe7:	ret
  86ffe8:	int3
  86ffe9:	int3
  86ffea:	int3
  86ffeb:	int3
  86ffec:	int3
  86ffed:	int3
  86ffee:	int3
  86ffef:	int3
  86fff0:	cmpl   $0xffffffff,0x18(%rsi)
  86fff4:	je     87000d <MVMP6bigint_initialize@@Base+0x84d>
  86fff6:	push   %rbx
  86fff7:	mov    0x18(%rsi),%rdi
  86fffb:	mov    %rsi,%rbx
  86fffe:	call   9ceb60 <mp_clear@plt>
  870003:	mov    0x18(%rbx),%rdi
  870007:	pop    %rbx
  870008:	jmp    9cca80 <mi_free@plt>
  87000d:	ret
  87000e:	int3
  87000f:	int3
  870010:	cmpl   $0xffffffff,(%rdx)
  870013:	je     87002a <MVMP6bigint_initialize@@Base+0x86a>
  870015:	push   %rbx
  870016:	mov    (%rdx),%rdi
  870019:	mov    %rdx,%rbx
  87001c:	call   9ceb60 <mp_clear@plt>
  870021:	mov    (%rbx),%rdi
  870024:	pop    %rbx
  870025:	jmp    9cca80 <mi_free@plt>
  87002a:	ret
  87002b:	int3
  87002c:	int3
  87002d:	int3
  87002e:	int3
  87002f:	int3
  870030:	ret
  870031:	int3
  870032:	int3
  870033:	int3
  870034:	int3
  870035:	int3
  870036:	int3
  870037:	int3
  870038:	int3
  870039:	int3
  87003a:	int3
  87003b:	int3
  87003c:	int3
  87003d:	int3
  87003e:	int3
  87003f:	int3
  870040:	mov    (%rdx),%rax
  870043:	cmp    $0xffffffff,%eax
  870046:	jne    87004b <MVMP6bigint_initialize@@Base+0x88b>
  870048:	xor    %eax,%eax
  87004a:	ret
  87004b:	movslq 0x4(%rax),%rax
  87004f:	ret
