
.superpowers/pb/po-c-base/lib/libmoar.so:     file format elf64-x86-64


Disassembly of section .text:

000000000086f5b0 <MVM_p6bigint_get_int64@@Base>:
  86f5b0:	push   %rbp
  86f5b1:	push   %r15
  86f5b3:	push   %r14
  86f5b5:	push   %rbx
  86f5b6:	push   %rax
  86f5b7:	mov    (%rsi),%rbx
  86f5ba:	cmp    $0xffffffff,%ebx
  86f5bd:	jne    86f5c5 <MVM_p6bigint_get_int64@@Base+0x15>
  86f5bf:	sar    $0x20,%rbx
  86f5c3:	jmp    86f60f <MVM_p6bigint_get_int64@@Base+0x5f>
  86f5c5:	mov    %rdi,%r14
  86f5c8:	movabs $0x7fffffffffffffff,%r15
  86f5d2:	mov    %rbx,%rdi
  86f5d5:	call   9cec10 <mp_count_bits@plt>
  86f5da:	mov    %eax,%ebp
  86f5dc:	cmpl   $0x1,0x8(%rbx)
  86f5e0:	jne    86f5ec <MVM_p6bigint_get_int64@@Base+0x3c>
  86f5e2:	cmp    $0x41,%ebp
  86f5e5:	jge    86f61d <MVM_p6bigint_get_int64@@Base+0x6d>
  86f5e7:	inc    %r15
  86f5ea:	jmp    86f5f1 <MVM_p6bigint_get_int64@@Base+0x41>
  86f5ec:	cmp    $0x40,%ebp
  86f5ef:	jge    86f61d <MVM_p6bigint_get_int64@@Base+0x6d>
  86f5f1:	mov    %rbx,%rdi
  86f5f4:	call   9ced00 <mp_get_mag_u64@plt>
  86f5f9:	cmp    %r15,%rax
  86f5fc:	ja     86f61d <MVM_p6bigint_get_int64@@Base+0x6d>
  86f5fe:	mov    %rax,%rcx
  86f601:	neg    %rcx
  86f604:	cmpl   $0x1,0x8(%rbx)
  86f608:	cmovne %rax,%rcx
  86f60c:	mov    %rcx,%rbx
  86f60f:	mov    %rbx,%rax
  86f612:	add    $0x8,%rsp
  86f616:	pop    %rbx
  86f617:	pop    %r14
  86f619:	pop    %r15
  86f61b:	pop    %rbp
  86f61c:	ret
  86f61d:	lea    -0x4e3f58(%rip),%rsi        # 38b6cc <MVM_running_threads_context@@Base+0x34b6a4>
  86f624:	mov    %r14,%rdi
  86f627:	mov    %ebp,%edx
  86f629:	xor    %eax,%eax
  86f62b:	call   9ccab0 <MVM_exception_throw_adhoc@plt>

000000000086f630 <MVM_p6bigint_store_as_mp_int@@Base>:
  86f630:	push   %rbp
  86f631:	push   %r15
  86f633:	push   %r14
  86f635:	push   %r12
  86f637:	push   %rbx
  86f638:	mov    %rdx,%rbx
  86f63b:	mov    %rsi,%r15
  86f63e:	mov    %rdi,%r14
  86f641:	lea    0x24b528(%rip),%rdi        # abab70 <OP_INFO_TABLE@@Base+0xcec0>
  86f648:	call   9d2b10 <__tls_get_addr@plt>
  86f64d:	mov    0x0(%rax),%rdi
  86f654:	mov    0x18(%rdi),%rax
  86f658:	mov    0x10(%rax),%r12
  86f65c:	mov    0x28(%rax),%rcx
  86f660:	test   %r12,%r12
  86f663:	je     86f693 <MVM_p6bigint_store_as_mp_int@@Base+0x63>
  86f665:	add    $0x10001,%rcx
  86f66c:	mov    (%r12),%rdx
  86f670:	mov    %rdx,0x10(%rax)
  86f674:	mov    %rcx,0x28(%rax)
  86f678:	mov    %r12,%rdi
  86f67b:	mov    %rbx,%rsi
  86f67e:	call   9ced40 <mp_init_i64@plt>
  86f683:	test   %eax,%eax
  86f685:	jne    86f6b8 <MVM_p6bigint_store_as_mp_int@@Base+0x88>
  86f687:	mov    %r12,(%r15)
  86f68a:	pop    %rbx
  86f68b:	pop    %r12
  86f68d:	pop    %r14
  86f68f:	pop    %r15
  86f691:	pop    %rbp
  86f692:	ret
  86f693:	mov    $0x18,%esi
  86f698:	xor    %edx,%edx
  86f69a:	xor    %ecx,%ecx
  86f69c:	call   9d2790 <_mi_malloc_generic@plt>
  86f6a1:	mov    %rax,%r12
  86f6a4:	test   %rax,%rax
  86f6a7:	jne    86f678 <MVM_p6bigint_store_as_mp_int@@Base+0x48>
  86f6a9:	mov    $0x18,%edi
  86f6ae:	call   9ccaf0 <MVM_malloc_after_null@plt>
  86f6b3:	mov    %rax,%r12
  86f6b6:	jmp    86f678 <MVM_p6bigint_store_as_mp_int@@Base+0x48>
  86f6b8:	mov    %r12,%rdi
  86f6bb:	mov    %eax,%ebp
  86f6bd:	call   9ccac0 <mi_free@plt>
  86f6c2:	mov    %ebp,%edi
  86f6c4:	call   9cec80 <mp_error_to_string@plt>
  86f6c9:	lea    -0x62254a(%rip),%rsi        # 24d186 <MVM_running_threads_context@@Base+0x20d15e>
  86f6d0:	mov    %r14,%rdi
  86f6d3:	mov    %rbx,%rdx
  86f6d6:	mov    %rax,%rcx
  86f6d9:	xor    %eax,%eax
  86f6db:	call   9ccab0 <MVM_exception_throw_adhoc@plt>
  86f6e0:	jmp    9ccac0 <mi_free@plt>
  86f6e5:	int3
  86f6e6:	int3
  86f6e7:	int3
  86f6e8:	int3
  86f6e9:	int3
  86f6ea:	int3
  86f6eb:	int3
  86f6ec:	int3
  86f6ed:	int3
  86f6ee:	int3
  86f6ef:	int3

000000000086f6f0 <MVM_p6bigint_store_uint64_as_mp_int@@Base>:
  86f6f0:	push   %rbp
  86f6f1:	push   %r15
  86f6f3:	push   %r14
  86f6f5:	push   %r12
  86f6f7:	push   %rbx
  86f6f8:	mov    %rdx,%rbx
  86f6fb:	mov    %rsi,%r15
  86f6fe:	mov    %rdi,%r14
  86f701:	lea    0x24b468(%rip),%rdi        # abab70 <OP_INFO_TABLE@@Base+0xcec0>
  86f708:	call   9d2b10 <__tls_get_addr@plt>
  86f70d:	mov    0x0(%rax),%rdi
  86f714:	mov    0x18(%rdi),%rax
  86f718:	mov    0x10(%rax),%r12
  86f71c:	mov    0x28(%rax),%rcx
  86f720:	test   %r12,%r12
  86f723:	je     86f753 <MVM_p6bigint_store_uint64_as_mp_int@@Base+0x63>
  86f725:	add    $0x10001,%rcx
  86f72c:	mov    (%r12),%rdx
  86f730:	mov    %rdx,0x10(%rax)
  86f734:	mov    %rcx,0x28(%rax)
  86f738:	mov    %r12,%rdi
  86f73b:	mov    %rbx,%rsi
  86f73e:	call   9ced90 <mp_init_u64@plt>
  86f743:	test   %eax,%eax
  86f745:	jne    86f778 <MVM_p6bigint_store_uint64_as_mp_int@@Base+0x88>
  86f747:	mov    %r12,(%r15)
  86f74a:	pop    %rbx
  86f74b:	pop    %r12
  86f74d:	pop    %r14
  86f74f:	pop    %r15
  86f751:	pop    %rbp
  86f752:	ret
  86f753:	mov    $0x18,%esi
  86f758:	xor    %edx,%edx
  86f75a:	xor    %ecx,%ecx
  86f75c:	call   9d2790 <_mi_malloc_generic@plt>
  86f761:	mov    %rax,%r12
  86f764:	test   %rax,%rax
  86f767:	jne    86f738 <MVM_p6bigint_store_uint64_as_mp_int@@Base+0x48>
  86f769:	mov    $0x18,%edi
  86f76e:	call   9ccaf0 <MVM_malloc_after_null@plt>
  86f773:	mov    %rax,%r12
  86f776:	jmp    86f738 <MVM_p6bigint_store_uint64_as_mp_int@@Base+0x48>
  86f778:	mov    %r12,%rdi
  86f77b:	mov    %eax,%ebp
  86f77d:	call   9ccac0 <mi_free@plt>
  86f782:	mov    %ebp,%edi
  86f784:	call   9cec80 <mp_error_to_string@plt>
  86f789:	lea    -0x622685(%rip),%rsi        # 24d10b <MVM_running_threads_context@@Base+0x20d0e3>
  86f790:	mov    %r14,%rdi
  86f793:	mov    %rbx,%rdx
  86f796:	mov    %rax,%rcx
  86f799:	xor    %eax,%eax
  86f79b:	call   9ccab0 <MVM_exception_throw_adhoc@plt>

000000000086f7a0 <MVM_p6bigint_get_uint64@@Base>:
  86f7a0:	push   %r14
  86f7a2:	push   %rbx
  86f7a3:	push   %rax
  86f7a4:	mov    (%rsi),%r14
  86f7a7:	cmp    $0xffffffff,%r14d
  86f7ab:	jne    86f7bc <MVM_p6bigint_get_uint64@@Base+0x1c>
  86f7ad:	sar    $0x20,%r14
  86f7b1:	mov    %r14,%rax
  86f7b4:	add    $0x8,%rsp
  86f7b8:	pop    %rbx
  86f7b9:	pop    %r14
  86f7bb:	ret
  86f7bc:	mov    %rdi,%rbx
  86f7bf:	cmpl   $0x1,0x8(%r14)
  86f7c4:	je     86f7e2 <MVM_p6bigint_get_uint64@@Base+0x42>
  86f7c6:	mov    %r14,%rdi
  86f7c9:	call   9cec10 <mp_count_bits@plt>
  86f7ce:	cmp    $0x41,%eax
  86f7d1:	jge    86f7f3 <MVM_p6bigint_get_uint64@@Base+0x53>
  86f7d3:	mov    %r14,%rdi
  86f7d6:	add    $0x8,%rsp
  86f7da:	pop    %rbx
  86f7db:	pop    %r14
  86f7dd:	jmp    9ced00 <mp_get_mag_u64@plt>
  86f7e2:	lea    -0x61face(%rip),%rsi        # 24fd1b <MVM_running_threads_context@@Base+0x20fcf3>
  86f7e9:	mov    %rbx,%rdi
  86f7ec:	xor    %eax,%eax
  86f7ee:	call   9ccab0 <MVM_exception_throw_adhoc@plt>
  86f7f3:	lea    -0x4e412e(%rip),%rsi        # 38b6cc <MVM_running_threads_context@@Base+0x34b6a4>
  86f7fa:	mov    %rbx,%rdi
  86f7fd:	mov    %eax,%edx
  86f7ff:	xor    %eax,%eax
  86f801:	call   9ccab0 <MVM_exception_throw_adhoc@plt>
  86f806:	int3
  86f807:	int3
  86f808:	int3
  86f809:	int3
  86f80a:	int3
  86f80b:	int3
  86f80c:	int3
  86f80d:	int3
  86f80e:	int3
  86f80f:	int3

000000000086f810 <MVMP6bigint_initialize@@Base>:
  86f810:	lea    0x173289(%rip),%rax        # 9e2aa0 <MVM_zig_repr_ops@@Base+0xef18>
  86f817:	ret
  86f818:	int3
  86f819:	int3
  86f81a:	int3
  86f81b:	int3
  86f81c:	int3
  86f81d:	int3
  86f81e:	int3
  86f81f:	int3
  86f820:	push   %r14
  86f822:	push   %rbx
  86f823:	push   %rax
  86f824:	mov    %rsi,%rdx
  86f827:	mov    %rdi,%rbx
  86f82a:	lea    0x17326f(%rip),%rsi        # 9e2aa0 <MVM_zig_repr_ops@@Base+0xef18>
  86f831:	call   7b1360 <MVM_platform_nanosleep@@Base+0x80>
  86f836:	mov    %rax,(%rsp)
  86f83a:	mov    0x60(%rbx),%ecx
  86f83d:	cmp    $0xf,%rcx
  86f841:	ja     86f8b9 <MVMP6bigint_initialize@@Base+0xa9>
  86f843:	mov    0x70(%rbx),%rdx
  86f847:	mov    %rsp,%rsi
  86f84a:	mov    %rsi,(%rdx,%rcx,8)
  86f84e:	inc    %ecx
  86f850:	mov    %ecx,0x60(%rbx)
  86f853:	mov    %rbx,%rdi
  86f856:	mov    %rax,%rsi
  86f859:	call   7b14c0 <MVM_platform_nanosleep@@Base+0x1e0>
  86f85e:	mov    (%rsp),%rsi
  86f862:	movzbl 0xd(%rsi),%edx
  86f866:	test   $0x2,%dl
  86f869:	sete   %cl
  86f86c:	test   %rax,%rax
  86f86f:	sete   %dil
  86f873:	or     %cl,%dil
  86f876:	jne    86f8a3 <MVMP6bigint_initialize@@Base+0x93>
  86f878:	movzbl 0xd(%rax),%ecx
  86f87c:	test   $0x2,%cl
  86f87f:	jne    86f8a3 <MVMP6bigint_initialize@@Base+0x93>
  86f881:	test   $0x4,%dl
  86f884:	jne    86f89d <MVMP6bigint_initialize@@Base+0x8d>
  86f886:	mov    %rbx,%rdi
  86f889:	mov    %rax,%r14
  86f88c:	call   7aaca0 <MVMP6str_get_str@@Base+0x6f0>
  86f891:	mov    %r14,%rax
  86f894:	movzbl 0xd(%r14),%ecx
  86f899:	mov    (%rsp),%rsi
  86f89d:	or     $0x20,%cl
  86f8a0:	mov    %cl,0xd(%rax)
  86f8a3:	mov    %rax,0x60(%rsi)
  86f8a7:	movl   $0x20,0x20(%rsi)
  86f8ae:	decl   0x60(%rbx)
  86f8b1:	add    $0x8,%rsp
  86f8b5:	pop    %rbx
  86f8b6:	pop    %r14
  86f8b8:	ret
  86f8b9:	mov    %rsp,%rsi
  86f8bc:	mov    %rbx,%rdi
  86f8bf:	call   7aaf20 <MVMP6str_get_str@@Base+0x970>
  86f8c4:	mov    (%rsp),%rax
  86f8c8:	jmp    86f853 <MVMP6bigint_initialize@@Base+0x43>
  86f8ca:	int3
  86f8cb:	int3
  86f8cc:	int3
  86f8cd:	int3
  86f8ce:	int3
  86f8cf:	int3
  86f8d0:	mov    $0xffffffff,%eax
  86f8d5:	mov    %rax,(%rcx)
  86f8d8:	ret
  86f8d9:	int3
  86f8da:	int3
  86f8db:	int3
  86f8dc:	int3
  86f8dd:	int3
  86f8de:	int3
  86f8df:	int3
  86f8e0:	push   %r15
  86f8e2:	push   %r14
  86f8e4:	push   %r12
  86f8e6:	push   %rbx
  86f8e7:	push   %rax
  86f8e8:	mov    %r8,%rbx
  86f8eb:	mov    (%rdx),%r15
  86f8ee:	cmp    $0xffffffff,%r15d
  86f8f2:	je     86f940 <MVMP6bigint_initialize@@Base+0x130>
  86f8f4:	mov    %rdi,%r14
  86f8f7:	lea    0x24b272(%rip),%rdi        # abab70 <OP_INFO_TABLE@@Base+0xcec0>
  86f8fe:	call   9d2b10 <__tls_get_addr@plt>
  86f903:	mov    0x0(%rax),%rdi
  86f90a:	mov    0x18(%rdi),%rax
  86f90e:	mov    0x10(%rax),%r12
  86f912:	mov    0x28(%rax),%rcx
  86f916:	test   %r12,%r12
  86f919:	je     86f97e <MVMP6bigint_initialize@@Base+0x16e>
  86f91b:	add    $0x10001,%rcx
  86f922:	mov    (%r12),%rdx
  86f926:	mov    %rdx,0x10(%rax)
  86f92a:	mov    %rcx,0x28(%rax)
  86f92e:	mov    %r12,%rdi
  86f931:	mov    %r15,%rsi
  86f934:	call   9ced30 <mp_init_copy@plt>
  86f939:	test   %eax,%eax
  86f93b:	jne    86f9a3 <MVMP6bigint_initialize@@Base+0x193>
  86f93d:	mov    %r12,%r15
  86f940:	mov    (%rbx),%r14
  86f943:	mov    %r15,(%rbx)
  86f946:	cmp    $0xffffffff,%r14d
  86f94a:	sete   %al
  86f94d:	test   %r14,%r14
  86f950:	sete   %cl
  86f953:	or     %al,%cl
  86f955:	jne    86f972 <MVMP6bigint_initialize@@Base+0x162>
  86f957:	mov    %r14,%rdi
  86f95a:	call   9ceba0 <mp_clear@plt>
  86f95f:	mov    %r14,%rdi
  86f962:	add    $0x8,%rsp
  86f966:	pop    %rbx
  86f967:	pop    %r12
  86f969:	pop    %r14
  86f96b:	pop    %r15
  86f96d:	jmp    9ccac0 <mi_free@plt>
  86f972:	add    $0x8,%rsp
  86f976:	pop    %rbx
  86f977:	pop    %r12
  86f979:	pop    %r14
  86f97b:	pop    %r15
  86f97d:	ret
  86f97e:	mov    $0x18,%esi
  86f983:	xor    %edx,%edx
  86f985:	xor    %ecx,%ecx
  86f987:	call   9d2790 <_mi_malloc_generic@plt>
  86f98c:	mov    %rax,%r12
  86f98f:	test   %rax,%rax
  86f992:	jne    86f92e <MVMP6bigint_initialize@@Base+0x11e>
  86f994:	mov    $0x18,%edi
  86f999:	call   9ccaf0 <MVM_malloc_after_null@plt>
  86f99e:	mov    %rax,%r12
  86f9a1:	jmp    86f92e <MVMP6bigint_initialize@@Base+0x11e>
  86f9a3:	mov    %r12,%rdi
  86f9a6:	mov    %eax,%ebx
  86f9a8:	call   9ccac0 <mi_free@plt>
  86f9ad:	mov    %ebx,%edi
  86f9af:	call   9cec80 <mp_error_to_string@plt>
  86f9b4:	lea    -0x623217(%rip),%rsi        # 24c7a4 <MVM_running_threads_context@@Base+0x20c77c>
  86f9bb:	mov    %r14,%rdi
  86f9be:	mov    %rax,%rdx
  86f9c1:	xor    %eax,%eax
  86f9c3:	call   9ccab0 <MVM_exception_throw_adhoc@plt>
  86f9c8:	int3
  86f9c9:	int3
  86f9ca:	int3
  86f9cb:	int3
  86f9cc:	int3
  86f9cd:	int3
  86f9ce:	int3
  86f9cf:	int3
  86f9d0:	push   %rbp
  86f9d1:	push   %r15
  86f9d3:	push   %r14
  86f9d5:	push   %r12
  86f9d7:	push   %rbx
  86f9d8:	sub    $0x10,%rsp
  86f9dc:	mov    %r8,%rbx
  86f9df:	mov    %rcx,%r14
  86f9e2:	movslq %ebx,%rax
  86f9e5:	cmp    %r8,%rax
  86f9e8:	jne    86f9fd <MVMP6bigint_initialize@@Base+0x1ed>
  86f9ea:	movl   $0xffffffff,0x8(%rsp)
  86f9f2:	mov    %ebx,0xc(%rsp)
  86f9f6:	mov    0x8(%rsp),%r12
  86f9fb:	jmp    86fa4b <MVMP6bigint_initialize@@Base+0x23b>
  86f9fd:	mov    %rdi,%r15
  86fa00:	lea    0x24b169(%rip),%rdi        # abab70 <OP_INFO_TABLE@@Base+0xcec0>
  86fa07:	call   9d2b10 <__tls_get_addr@plt>
  86fa0c:	mov    0x0(%rax),%rdi
  86fa13:	mov    0x18(%rdi),%rax
  86fa17:	mov    0x10(%rax),%r12
  86fa1b:	mov    0x28(%rax),%rcx
  86fa1f:	test   %r12,%r12
  86fa22:	je     86fa8a <MVMP6bigint_initialize@@Base+0x27a>
  86fa24:	add    $0x10001,%rcx
  86fa2b:	mov    (%r12),%rdx
  86fa2f:	mov    %rdx,0x10(%rax)
  86fa33:	mov    %rcx,0x28(%rax)
  86fa37:	mov    %r12,%rdi
  86fa3a:	mov    %rbx,%rsi
  86fa3d:	call   9ced40 <mp_init_i64@plt>
  86fa42:	test   %eax,%eax
  86fa44:	jne    86faaf <MVMP6bigint_initialize@@Base+0x29f>
  86fa46:	mov    %r12,0x8(%rsp)
  86fa4b:	mov    (%r14),%rbx
  86fa4e:	mov    %r12,(%r14)
  86fa51:	cmp    $0xffffffff,%ebx
  86fa54:	sete   %al
  86fa57:	test   %rbx,%rbx
  86fa5a:	sete   %cl
  86fa5d:	or     %al,%cl
  86fa5f:	jne    86fa7d <MVMP6bigint_initialize@@Base+0x26d>
  86fa61:	mov    %rbx,%rdi
  86fa64:	call   9ceba0 <mp_clear@plt>
  86fa69:	mov    %rbx,%rdi
  86fa6c:	add    $0x10,%rsp
  86fa70:	pop    %rbx
  86fa71:	pop    %r12
  86fa73:	pop    %r14
  86fa75:	pop    %r15
  86fa77:	pop    %rbp
  86fa78:	jmp    9ccac0 <mi_free@plt>
  86fa7d:	add    $0x10,%rsp
  86fa81:	pop    %rbx
  86fa82:	pop    %r12
  86fa84:	pop    %r14
  86fa86:	pop    %r15
  86fa88:	pop    %rbp
  86fa89:	ret
  86fa8a:	mov    $0x18,%esi
  86fa8f:	xor    %edx,%edx
  86fa91:	xor    %ecx,%ecx
  86fa93:	call   9d2790 <_mi_malloc_generic@plt>
  86fa98:	mov    %rax,%r12
  86fa9b:	test   %rax,%rax
  86fa9e:	jne    86fa37 <MVMP6bigint_initialize@@Base+0x227>
  86faa0:	mov    $0x18,%edi
  86faa5:	call   9ccaf0 <MVM_malloc_after_null@plt>
  86faaa:	mov    %rax,%r12
  86faad:	jmp    86fa37 <MVMP6bigint_initialize@@Base+0x227>
  86faaf:	mov    %r12,%rdi
  86fab2:	mov    %eax,%ebp
  86fab4:	call   9ccac0 <mi_free@plt>
  86fab9:	mov    %ebp,%edi
  86fabb:	call   9cec80 <mp_error_to_string@plt>
  86fac0:	lea    -0x622941(%rip),%rsi        # 24d186 <MVM_running_threads_context@@Base+0x20d15e>
  86fac7:	mov    %r15,%rdi
  86faca:	mov    %rbx,%rdx
  86facd:	mov    %rax,%rcx
  86fad0:	xor    %eax,%eax
  86fad2:	call   9ccab0 <MVM_exception_throw_adhoc@plt>
  86fad7:	int3
  86fad8:	int3
  86fad9:	int3
  86fada:	int3
  86fadb:	int3
  86fadc:	int3
  86fadd:	int3
  86fade:	int3
  86fadf:	int3
  86fae0:	push   %r15
  86fae2:	push   %r14
  86fae4:	push   %r12
  86fae6:	push   %rbx
  86fae7:	push   %rax
  86fae8:	mov    (%rcx),%r15
  86faeb:	cmp    $0xffffffff,%r15d
  86faef:	jne    86fafa <MVMP6bigint_initialize@@Base+0x2ea>
  86faf1:	sar    $0x20,%r15
  86faf5:	mov    %r15,%rax
  86faf8:	jmp    86fb43 <MVMP6bigint_initialize@@Base+0x333>
  86fafa:	mov    %rdi,%r14
  86fafd:	movabs $0x7fffffffffffffff,%r12
  86fb07:	mov    %r15,%rdi
  86fb0a:	call   9cec10 <mp_count_bits@plt>
  86fb0f:	mov    %eax,%ebx
  86fb11:	cmpl   $0x1,0x8(%r15)
  86fb16:	jne    86fb22 <MVMP6bigint_initialize@@Base+0x312>
  86fb18:	cmp    $0x41,%ebx
  86fb1b:	jge    86fb4f <MVMP6bigint_initialize@@Base+0x33f>
  86fb1d:	inc    %r12
  86fb20:	jmp    86fb27 <MVMP6bigint_initialize@@Base+0x317>
  86fb22:	cmp    $0x40,%ebx
  86fb25:	jge    86fb4f <MVMP6bigint_initialize@@Base+0x33f>
  86fb27:	mov    %r15,%rdi
  86fb2a:	call   9ced00 <mp_get_mag_u64@plt>
  86fb2f:	cmp    %r12,%rax
  86fb32:	ja     86fb4f <MVMP6bigint_initialize@@Base+0x33f>
  86fb34:	mov    %rax,%rcx
  86fb37:	neg    %rax
  86fb3a:	cmpl   $0x1,0x8(%r15)
  86fb3f:	cmovne %rcx,%rax
  86fb43:	add    $0x8,%rsp
  86fb47:	pop    %rbx
  86fb48:	pop    %r12
  86fb4a:	pop    %r14
  86fb4c:	pop    %r15
  86fb4e:	ret
  86fb4f:	lea    -0x4e448a(%rip),%rsi        # 38b6cc <MVM_running_threads_context@@Base+0x34b6a4>
  86fb56:	mov    %r14,%rdi
  86fb59:	mov    %ebx,%edx
  86fb5b:	xor    %eax,%eax
  86fb5d:	call   9ccab0 <MVM_exception_throw_adhoc@plt>
  86fb62:	int3
  86fb63:	int3
  86fb64:	int3
  86fb65:	int3
  86fb66:	int3
  86fb67:	int3
  86fb68:	int3
  86fb69:	int3
  86fb6a:	int3
  86fb6b:	int3
  86fb6c:	int3
  86fb6d:	int3
  86fb6e:	int3
  86fb6f:	int3
  86fb70:	push   %rbp
  86fb71:	push   %r15
  86fb73:	push   %r14
  86fb75:	push   %r12
  86fb77:	push   %rbx
  86fb78:	sub    $0x10,%rsp
  86fb7c:	mov    %r8,%rbx
  86fb7f:	mov    %rcx,%r14
  86fb82:	cmp    $0x7fffffff,%r8
  86fb89:	ja     86fb9e <MVMP6bigint_initialize@@Base+0x38e>
  86fb8b:	movl   $0xffffffff,0x8(%rsp)
  86fb93:	mov    %ebx,0xc(%rsp)
  86fb97:	mov    0x8(%rsp),%r12
  86fb9c:	jmp    86fbec <MVMP6bigint_initialize@@Base+0x3dc>
  86fb9e:	mov    %rdi,%r15
  86fba1:	lea    0x24afc8(%rip),%rdi        # abab70 <OP_INFO_TABLE@@Base+0xcec0>
  86fba8:	call   9d2b10 <__tls_get_addr@plt>
  86fbad:	mov    0x0(%rax),%rdi
  86fbb4:	mov    0x18(%rdi),%rax
  86fbb8:	mov    0x10(%rax),%r12
  86fbbc:	mov    0x28(%rax),%rcx
  86fbc0:	test   %r12,%r12
  86fbc3:	je     86fc2b <MVMP6bigint_initialize@@Base+0x41b>
  86fbc5:	add    $0x10001,%rcx
  86fbcc:	mov    (%r12),%rdx
  86fbd0:	mov    %rdx,0x10(%rax)
  86fbd4:	mov    %rcx,0x28(%rax)
  86fbd8:	mov    %r12,%rdi
  86fbdb:	mov    %rbx,%rsi
  86fbde:	call   9ced90 <mp_init_u64@plt>
  86fbe3:	test   %eax,%eax
  86fbe5:	jne    86fc50 <MVMP6bigint_initialize@@Base+0x440>
  86fbe7:	mov    %r12,0x8(%rsp)
  86fbec:	mov    (%r14),%rbx
  86fbef:	mov    %r12,(%r14)
  86fbf2:	cmp    $0xffffffff,%ebx
  86fbf5:	sete   %al
  86fbf8:	test   %rbx,%rbx
  86fbfb:	sete   %cl
  86fbfe:	or     %al,%cl
  86fc00:	jne    86fc1e <MVMP6bigint_initialize@@Base+0x40e>
  86fc02:	mov    %rbx,%rdi
  86fc05:	call   9ceba0 <mp_clear@plt>
  86fc0a:	mov    %rbx,%rdi
  86fc0d:	add    $0x10,%rsp
  86fc11:	pop    %rbx
  86fc12:	pop    %r12
  86fc14:	pop    %r14
  86fc16:	pop    %r15
  86fc18:	pop    %rbp
  86fc19:	jmp    9ccac0 <mi_free@plt>
  86fc1e:	add    $0x10,%rsp
  86fc22:	pop    %rbx
  86fc23:	pop    %r12
  86fc25:	pop    %r14
  86fc27:	pop    %r15
  86fc29:	pop    %rbp
  86fc2a:	ret
  86fc2b:	mov    $0x18,%esi
  86fc30:	xor    %edx,%edx
  86fc32:	xor    %ecx,%ecx
  86fc34:	call   9d2790 <_mi_malloc_generic@plt>
  86fc39:	mov    %rax,%r12
  86fc3c:	test   %rax,%rax
  86fc3f:	jne    86fbd8 <MVMP6bigint_initialize@@Base+0x3c8>
  86fc41:	mov    $0x18,%edi
  86fc46:	call   9ccaf0 <MVM_malloc_after_null@plt>
  86fc4b:	mov    %rax,%r12
  86fc4e:	jmp    86fbd8 <MVMP6bigint_initialize@@Base+0x3c8>
  86fc50:	mov    %r12,%rdi
  86fc53:	mov    %eax,%ebp
  86fc55:	call   9ccac0 <mi_free@plt>
  86fc5a:	mov    %ebp,%edi
  86fc5c:	call   9cec80 <mp_error_to_string@plt>
  86fc61:	lea    -0x622b5d(%rip),%rsi        # 24d10b <MVM_running_threads_context@@Base+0x20d0e3>
  86fc68:	mov    %r15,%rdi
  86fc6b:	mov    %rbx,%rdx
  86fc6e:	mov    %rax,%rcx
  86fc71:	xor    %eax,%eax
  86fc73:	call   9ccab0 <MVM_exception_throw_adhoc@plt>
  86fc78:	int3
  86fc79:	int3
  86fc7a:	int3
  86fc7b:	int3
  86fc7c:	int3
  86fc7d:	int3
  86fc7e:	int3
  86fc7f:	int3
  86fc80:	push   %r14
  86fc82:	push   %rbx
  86fc83:	push   %rax
  86fc84:	mov    (%rcx),%r14
  86fc87:	cmp    $0xffffffff,%r14d
  86fc8b:	jne    86fc9c <MVMP6bigint_initialize@@Base+0x48c>
  86fc8d:	sar    $0x20,%r14
  86fc91:	mov    %r14,%rax
  86fc94:	add    $0x8,%rsp
  86fc98:	pop    %rbx
  86fc99:	pop    %r14
  86fc9b:	ret
  86fc9c:	mov    %rdi,%rbx
  86fc9f:	cmpl   $0x1,0x8(%r14)
  86fca4:	je     86fcc2 <MVMP6bigint_initialize@@Base+0x4b2>
  86fca6:	mov    %r14,%rdi
  86fca9:	call   9cec10 <mp_count_bits@plt>
  86fcae:	cmp    $0x41,%eax
  86fcb1:	jge    86fcd3 <MVMP6bigint_initialize@@Base+0x4c3>
  86fcb3:	mov    %r14,%rdi
  86fcb6:	add    $0x8,%rsp
  86fcba:	pop    %rbx
  86fcbb:	pop    %r14
  86fcbd:	jmp    9ced00 <mp_get_mag_u64@plt>
  86fcc2:	lea    -0x61ffae(%rip),%rsi        # 24fd1b <MVM_running_threads_context@@Base+0x20fcf3>
  86fcc9:	mov    %rbx,%rdi
  86fccc:	xor    %eax,%eax
  86fcce:	call   9ccab0 <MVM_exception_throw_adhoc@plt>
  86fcd3:	lea    -0x4e460e(%rip),%rsi        # 38b6cc <MVM_running_threads_context@@Base+0x34b6a4>
  86fcda:	mov    %rbx,%rdi
  86fcdd:	mov    %eax,%edx
  86fcdf:	xor    %eax,%eax
  86fce1:	call   9ccab0 <MVM_exception_throw_adhoc@plt>
  86fce6:	int3
  86fce7:	int3
  86fce8:	int3
  86fce9:	int3
  86fcea:	int3
  86fceb:	int3
  86fcec:	int3
  86fced:	int3
  86fcee:	int3
  86fcef:	int3
  86fcf0:	cmp    $0x13,%r8d
  86fcf4:	jne    86fcfa <MVMP6bigint_initialize@@Base+0x4ea>
  86fcf6:	mov    %rcx,%rax
  86fcf9:	ret
  86fcfa:	push   %rbx
  86fcfb:	mov    %rdi,%rbx
  86fcfe:	mov    %r8d,%esi
  86fd01:	call   9d1000 <MVM_repr_get_by_id@plt>
  86fd06:	mov    0x1c0(%rax),%rdx
  86fd0d:	lea    -0x624172(%rip),%rsi        # 24bba2 <MVM_running_threads_context@@Base+0x20bb7a>
  86fd14:	mov    %rbx,%rdi
  86fd17:	xor    %eax,%eax
  86fd19:	call   9ccab0 <MVM_exception_throw_adhoc@plt>
  86fd1e:	int3
  86fd1f:	int3
  86fd20:	lea    -0x43ed57(%rip),%rax        # 430fd0 <ltm_prime_tab@@Base+0x585d0>
  86fd27:	ret
  86fd28:	int3
  86fd29:	int3
  86fd2a:	int3
  86fd2b:	int3
  86fd2c:	int3
  86fd2d:	int3
  86fd2e:	int3
  86fd2f:	int3
  86fd30:	push   %rbp
  86fd31:	push   %r15
  86fd33:	push   %r14
  86fd35:	push   %r13
  86fd37:	push   %r12
  86fd39:	push   %rbx
  86fd3a:	push   %rax
  86fd3b:	mov    %rcx,%r14
  86fd3e:	mov    (%rdx),%r15
  86fd41:	cmp    $0xffffffff,%r15d
  86fd45:	jne    86fd71 <MVMP6bigint_initialize@@Base+0x561>
  86fd47:	mov    $0x1,%edx
  86fd4c:	mov    %r14,%rsi
  86fd4f:	call   9ccb10 <MVM_serialization_write_int@plt>
  86fd54:	sar    $0x20,%r15
  86fd58:	mov    %r14,%rsi
  86fd5b:	mov    %r15,%rdx
  86fd5e:	add    $0x8,%rsp
  86fd62:	pop    %rbx
  86fd63:	pop    %r12
  86fd65:	pop    %r13
  86fd67:	pop    %r14
  86fd69:	pop    %r15
  86fd6b:	pop    %rbp
  86fd6c:	jmp    9ccb10 <MVM_serialization_write_int@plt>
  86fd71:	mov    %rdi,%rbx
  86fd74:	lea    0x4(%rsp),%rdx
  86fd79:	mov    %r15,%rdi
  86fd7c:	mov    $0xa,%esi
  86fd81:	call   9ceee0 <mp_radix_size@plt>
  86fd86:	test   %eax,%eax
  86fd88:	jne    86fe7c <MVMP6bigint_initialize@@Base+0x66c>
  86fd8e:	movslq 0x4(%rsp),%r13
  86fd93:	lea    0x24add6(%rip),%rdi        # abab70 <OP_INFO_TABLE@@Base+0xcec0>
  86fd9a:	call   9d2b10 <__tls_get_addr@plt>
  86fd9f:	mov    0x0(%rax),%rdi
  86fda6:	cmp    $0x400,%r13
  86fdad:	ja     86fe54 <MVMP6bigint_initialize@@Base+0x644>
  86fdb3:	lea    0x7(%r13),%rax
  86fdb7:	and    $0xfffffffffffffff8,%rax
  86fdbb:	mov    (%rdi,%rax,1),%rax
  86fdbf:	mov    0x10(%rax),%r12
  86fdc3:	mov    0x28(%rax),%rcx
  86fdc7:	test   %r12,%r12
  86fdca:	je     86fe54 <MVMP6bigint_initialize@@Base+0x644>
  86fdd0:	add    $0x10001,%rcx
  86fdd7:	mov    (%r12),%rdx
  86fddb:	mov    %rdx,0x10(%rax)
  86fddf:	mov    %rcx,0x28(%rax)
  86fde3:	movslq 0x4(%rsp),%rdx
  86fde8:	mov    %r15,%rdi
  86fdeb:	mov    %r12,%rsi
  86fdee:	xor    %ecx,%ecx
  86fdf0:	mov    $0xa,%r8d
  86fdf6:	call   9cf020 <mp_to_radix@plt>
  86fdfb:	test   %eax,%eax
  86fdfd:	jne    86fe97 <MVMP6bigint_initialize@@Base+0x687>
  86fe03:	mov    0x10(%rbx),%rax
  86fe07:	mov    0x610(%rax),%rsi
  86fe0e:	mov    0x4(%rsp),%eax
  86fe12:	dec    %eax
  86fe14:	movslq %eax,%rcx
  86fe17:	mov    %rbx,%rdi
  86fe1a:	mov    %r12,%rdx
  86fe1d:	call   9d0fc0 <MVM_string_ascii_decode@plt>
  86fe22:	mov    %rax,%r15
  86fe25:	mov    %r14,%rsi
  86fe28:	xor    %edx,%edx
  86fe2a:	call   9ccb10 <MVM_serialization_write_int@plt>
  86fe2f:	mov    %rbx,%rdi
  86fe32:	mov    %r14,%rsi
  86fe35:	mov    %r15,%rdx
  86fe38:	call   9cca60 <MVM_serialization_write_str@plt>
  86fe3d:	mov    %r12,%rdi
  86fe40:	call   9ccac0 <mi_free@plt>
  86fe45:	add    $0x8,%rsp
  86fe49:	pop    %rbx
  86fe4a:	pop    %r12
  86fe4c:	pop    %r13
  86fe4e:	pop    %r14
  86fe50:	pop    %r15
  86fe52:	pop    %rbp
  86fe53:	ret
  86fe54:	mov    %r13,%rsi
  86fe57:	xor    %edx,%edx
  86fe59:	xor    %ecx,%ecx
  86fe5b:	call   9d2790 <_mi_malloc_generic@plt>
  86fe60:	mov    %rax,%r12
  86fe63:	test   %rax,%rax
  86fe66:	jne    86fde3 <MVMP6bigint_initialize@@Base+0x5d3>
  86fe6c:	mov    %r13,%rdi
  86fe6f:	call   9ccaf0 <MVM_malloc_after_null@plt>
  86fe74:	mov    %rax,%r12
  86fe77:	jmp    86fde3 <MVMP6bigint_initialize@@Base+0x5d3>
  86fe7c:	mov    %eax,%edi
  86fe7e:	call   9cec80 <mp_error_to_string@plt>
  86fe83:	lea    -0x623390(%rip),%rsi        # 24cafa <MVM_running_threads_context@@Base+0x20cad2>
  86fe8a:	mov    %rbx,%rdi
  86fe8d:	mov    %rax,%rdx
  86fe90:	xor    %eax,%eax
  86fe92:	call   9ccab0 <MVM_exception_throw_adhoc@plt>
  86fe97:	mov    %r12,%rdi
  86fe9a:	mov    %eax,%ebp
  86fe9c:	call   9ccac0 <mi_free@plt>
  86fea1:	mov    %ebp,%edi
  86fea3:	call   9cec80 <mp_error_to_string@plt>
  86fea8:	lea    -0x6232e2(%rip),%rsi        # 24cbcd <MVM_running_threads_context@@Base+0x20cba5>
  86feaf:	mov    %rbx,%rdi
  86feb2:	mov    %rax,%rdx
  86feb5:	xor    %eax,%eax
  86feb7:	call   9ccab0 <MVM_exception_throw_adhoc@plt>
  86febc:	int3
  86febd:	int3
  86febe:	int3
  86febf:	int3
  86fec0:	push   %rbp
  86fec1:	push   %r15
  86fec3:	push   %r14
  86fec5:	push   %r12
  86fec7:	push   %rbx
  86fec8:	sub    $0x10,%rsp
  86fecc:	mov    %r8,%r15
  86fecf:	mov    %rcx,%r14
  86fed2:	mov    %rdi,%rbx
  86fed5:	mov    %r8,%rsi
  86fed8:	call   9ccb00 <MVM_serialization_read_int@plt>
  86fedd:	cmp    $0x1,%rax
  86fee1:	jne    86ff00 <MVMP6bigint_initialize@@Base+0x6f0>
  86fee3:	mov    %rbx,%rdi
  86fee6:	mov    %r15,%rsi
  86fee9:	call   9ccb00 <MVM_serialization_read_int@plt>
  86feee:	shl    $0x20,%rax
  86fef2:	mov    $0xffffffff,%r12d
  86fef8:	or     %rax,%r12
  86fefb:	jmp    86ff8d <MVMP6bigint_initialize@@Base+0x77d>
  86ff00:	mov    %rbx,%rdi
  86ff03:	mov    %r15,%rsi
  86ff06:	call   9cca50 <MVM_serialization_read_str@plt>
  86ff0b:	movl   $0x0,(%rsp)
  86ff12:	mov    %rbx,%rdi
  86ff15:	mov    %rax,%rsi
  86ff18:	xor    %edx,%edx
  86ff1a:	xor    %ecx,%ecx
  86ff1c:	mov    $0xffffffffffffffff,%r8
  86ff23:	xor    %r9d,%r9d
  86ff26:	call   9d1bf0 <MVM_string_ascii_encode_substr@plt>
  86ff2b:	mov    %rax,%r15
  86ff2e:	lea    0x24ac3b(%rip),%rdi        # abab70 <OP_INFO_TABLE@@Base+0xcec0>
  86ff35:	call   9d2b10 <__tls_get_addr@plt>
  86ff3a:	mov    0x0(%rax),%rdi
  86ff41:	mov    0x18(%rdi),%rax
  86ff45:	mov    0x10(%rax),%r12
  86ff49:	mov    0x28(%rax),%rcx
  86ff4d:	test   %r12,%r12
  86ff50:	je     86ff9d <MVMP6bigint_initialize@@Base+0x78d>
  86ff52:	add    $0x10001,%rcx
  86ff59:	mov    (%r12),%rdx
  86ff5d:	mov    %rdx,0x10(%rax)
  86ff61:	mov    %rcx,0x28(%rax)
  86ff65:	mov    %r12,%rdi
  86ff68:	call   9ced20 <mp_init@plt>
  86ff6d:	test   %eax,%eax
  86ff6f:	jne    86ffc2 <MVMP6bigint_initialize@@Base+0x7b2>
  86ff71:	mov    %r12,%rdi
  86ff74:	mov    %r15,%rsi
  86ff77:	mov    $0xa,%edx
  86ff7c:	call   9cef00 <mp_read_radix@plt>
  86ff81:	test   %eax,%eax
  86ff83:	jne    86ffef <MVMP6bigint_initialize@@Base+0x7df>
  86ff85:	mov    %r15,%rdi
  86ff88:	call   9ccac0 <mi_free@plt>
  86ff8d:	mov    %r12,(%r14)
  86ff90:	add    $0x10,%rsp
  86ff94:	pop    %rbx
  86ff95:	pop    %r12
  86ff97:	pop    %r14
  86ff99:	pop    %r15
  86ff9b:	pop    %rbp
  86ff9c:	ret
  86ff9d:	mov    $0x18,%esi
  86ffa2:	xor    %edx,%edx
  86ffa4:	xor    %ecx,%ecx
  86ffa6:	call   9d2790 <_mi_malloc_generic@plt>
  86ffab:	mov    %rax,%r12
  86ffae:	test   %rax,%rax
  86ffb1:	jne    86ff65 <MVMP6bigint_initialize@@Base+0x755>
  86ffb3:	mov    $0x18,%edi
  86ffb8:	call   9ccaf0 <MVM_malloc_after_null@plt>
  86ffbd:	mov    %rax,%r12
  86ffc0:	jmp    86ff65 <MVMP6bigint_initialize@@Base+0x755>
  86ffc2:	mov    %r12,%rdi
  86ffc5:	mov    %eax,%ebp
  86ffc7:	call   9ccac0 <mi_free@plt>
  86ffcc:	mov    %r15,%rdi
  86ffcf:	call   9ccac0 <mi_free@plt>
  86ffd4:	mov    %ebp,%edi
  86ffd6:	call   9cec80 <mp_error_to_string@plt>
  86ffdb:	lea    -0x623647(%rip),%rsi        # 24c99b <MVM_running_threads_context@@Base+0x20c973>
  86ffe2:	mov    %rbx,%rdi
  86ffe5:	mov    %rax,%rdx
  86ffe8:	xor    %eax,%eax
  86ffea:	call   9ccab0 <MVM_exception_throw_adhoc@plt>
  86ffef:	mov    %r12,%rdi
  86fff2:	mov    %eax,%ebp
  86fff4:	call   9ceba0 <mp_clear@plt>
  86fff9:	mov    %r12,%rdi
  86fffc:	call   9ccac0 <mi_free@plt>
  870001:	mov    %r15,%rdi
  870004:	call   9ccac0 <mi_free@plt>
  870009:	mov    %ebp,%edi
  87000b:	call   9cec80 <mp_error_to_string@plt>
  870010:	lea    -0x62375f(%rip),%rsi        # 24c8b8 <MVM_running_threads_context@@Base+0x20c890>
  870017:	mov    %rbx,%rdi
  87001a:	mov    %rax,%rdx
  87001d:	xor    %eax,%eax
  87001f:	call   9ccab0 <MVM_exception_throw_adhoc@plt>
  870024:	int3
  870025:	int3
  870026:	int3
  870027:	int3
  870028:	int3
  870029:	int3
  87002a:	int3
  87002b:	int3
  87002c:	int3
  87002d:	int3
  87002e:	int3
  87002f:	int3
  870030:	movl   $0x20,0x20(%rsi)
  870037:	ret
  870038:	int3
  870039:	int3
  87003a:	int3
  87003b:	int3
  87003c:	int3
  87003d:	int3
  87003e:	int3
  87003f:	int3
  870040:	cmpl   $0xffffffff,0x18(%rsi)
  870044:	je     87005d <MVMP6bigint_initialize@@Base+0x84d>
  870046:	push   %rbx
  870047:	mov    0x18(%rsi),%rdi
  87004b:	mov    %rsi,%rbx
  87004e:	call   9ceba0 <mp_clear@plt>
  870053:	mov    0x18(%rbx),%rdi
  870057:	pop    %rbx
  870058:	jmp    9ccac0 <mi_free@plt>
  87005d:	ret
  87005e:	int3
  87005f:	int3
  870060:	cmpl   $0xffffffff,(%rdx)
  870063:	je     87007a <MVMP6bigint_initialize@@Base+0x86a>
  870065:	push   %rbx
  870066:	mov    (%rdx),%rdi
  870069:	mov    %rdx,%rbx
  87006c:	call   9ceba0 <mp_clear@plt>
  870071:	mov    (%rbx),%rdi
  870074:	pop    %rbx
  870075:	jmp    9ccac0 <mi_free@plt>
  87007a:	ret
  87007b:	int3
  87007c:	int3
  87007d:	int3
  87007e:	int3
  87007f:	int3
  870080:	ret
  870081:	int3
  870082:	int3
  870083:	int3
  870084:	int3
  870085:	int3
  870086:	int3
  870087:	int3
  870088:	int3
  870089:	int3
  87008a:	int3
  87008b:	int3
  87008c:	int3
  87008d:	int3
  87008e:	int3
  87008f:	int3
  870090:	mov    (%rdx),%rax
  870093:	cmp    $0xffffffff,%eax
  870096:	jne    87009b <MVMP6bigint_initialize@@Base+0x88b>
  870098:	xor    %eax,%eax
  87009a:	ret
  87009b:	movslq 0x4(%rax),%rax
  87009f:	ret
