
.superpowers/pb/po-c-base/lib/libmoar.so:     file format elf64-x86-64


Disassembly of section .text:

000000000086f870 <MVM_p6bigint_get_int64@@Base>:
  86f870:	push   %rbp
  86f871:	push   %r15
  86f873:	push   %r14
  86f875:	push   %rbx
  86f876:	push   %rax
  86f877:	mov    (%rsi),%rbx
  86f87a:	cmp    $0xffffffff,%ebx
  86f87d:	jne    86f885 <MVM_p6bigint_get_int64@@Base+0x15>
  86f87f:	sar    $0x20,%rbx
  86f883:	jmp    86f8cf <MVM_p6bigint_get_int64@@Base+0x5f>
  86f885:	mov    %rdi,%r14
  86f888:	movabs $0x7fffffffffffffff,%r15
  86f892:	mov    %rbx,%rdi
  86f895:	call   9cf060 <mp_count_bits@plt>
  86f89a:	mov    %eax,%ebp
  86f89c:	cmpl   $0x1,0x8(%rbx)
  86f8a0:	jne    86f8ac <MVM_p6bigint_get_int64@@Base+0x3c>
  86f8a2:	cmp    $0x41,%ebp
  86f8a5:	jge    86f8dd <MVM_p6bigint_get_int64@@Base+0x6d>
  86f8a7:	inc    %r15
  86f8aa:	jmp    86f8b1 <MVM_p6bigint_get_int64@@Base+0x41>
  86f8ac:	cmp    $0x40,%ebp
  86f8af:	jge    86f8dd <MVM_p6bigint_get_int64@@Base+0x6d>
  86f8b1:	mov    %rbx,%rdi
  86f8b4:	call   9cf150 <mp_get_mag_u64@plt>
  86f8b9:	cmp    %r15,%rax
  86f8bc:	ja     86f8dd <MVM_p6bigint_get_int64@@Base+0x6d>
  86f8be:	mov    %rax,%rcx
  86f8c1:	neg    %rcx
  86f8c4:	cmpl   $0x1,0x8(%rbx)
  86f8c8:	cmovne %rax,%rcx
  86f8cc:	mov    %rcx,%rbx
  86f8cf:	mov    %rbx,%rax
  86f8d2:	add    $0x8,%rsp
  86f8d6:	pop    %rbx
  86f8d7:	pop    %r14
  86f8d9:	pop    %r15
  86f8db:	pop    %rbp
  86f8dc:	ret
  86f8dd:	lea    -0x4e4179(%rip),%rsi        # 38b76b <MVM_running_threads_context@@Base+0x34b743>
  86f8e4:	mov    %r14,%rdi
  86f8e7:	mov    %ebp,%edx
  86f8e9:	xor    %eax,%eax
  86f8eb:	call   9ccf00 <MVM_exception_throw_adhoc@plt>

000000000086f8f0 <MVM_p6bigint_store_as_mp_int@@Base>:
  86f8f0:	push   %rbp
  86f8f1:	push   %r15
  86f8f3:	push   %r14
  86f8f5:	push   %r12
  86f8f7:	push   %rbx
  86f8f8:	mov    %rdx,%rbx
  86f8fb:	mov    %rsi,%r15
  86f8fe:	mov    %rdi,%r14
  86f901:	lea    0x24b6a8(%rip),%rdi        # abafb0 <OP_INFO_TABLE@@Base+0xcec0>
  86f908:	call   9d2f60 <__tls_get_addr@plt>
  86f90d:	mov    0x0(%rax),%rdi
  86f914:	mov    0x18(%rdi),%rax
  86f918:	mov    0x10(%rax),%r12
  86f91c:	mov    0x28(%rax),%rcx
  86f920:	test   %r12,%r12
  86f923:	je     86f953 <MVM_p6bigint_store_as_mp_int@@Base+0x63>
  86f925:	add    $0x10001,%rcx
  86f92c:	mov    (%r12),%rdx
  86f930:	mov    %rdx,0x10(%rax)
  86f934:	mov    %rcx,0x28(%rax)
  86f938:	mov    %r12,%rdi
  86f93b:	mov    %rbx,%rsi
  86f93e:	call   9cf190 <mp_init_i64@plt>
  86f943:	test   %eax,%eax
  86f945:	jne    86f978 <MVM_p6bigint_store_as_mp_int@@Base+0x88>
  86f947:	mov    %r12,(%r15)
  86f94a:	pop    %rbx
  86f94b:	pop    %r12
  86f94d:	pop    %r14
  86f94f:	pop    %r15
  86f951:	pop    %rbp
  86f952:	ret
  86f953:	mov    $0x18,%esi
  86f958:	xor    %edx,%edx
  86f95a:	xor    %ecx,%ecx
  86f95c:	call   9d2be0 <_mi_malloc_generic@plt>
  86f961:	mov    %rax,%r12
  86f964:	test   %rax,%rax
  86f967:	jne    86f938 <MVM_p6bigint_store_as_mp_int@@Base+0x48>
  86f969:	mov    $0x18,%edi
  86f96e:	call   9ccf40 <MVM_malloc_after_null@plt>
  86f973:	mov    %rax,%r12
  86f976:	jmp    86f938 <MVM_p6bigint_store_as_mp_int@@Base+0x48>
  86f978:	mov    %r12,%rdi
  86f97b:	mov    %eax,%ebp
  86f97d:	call   9ccf10 <mi_free@plt>
  86f982:	mov    %ebp,%edi
  86f984:	call   9cf0d0 <mp_error_to_string@plt>
  86f989:	lea    -0x6227ca(%rip),%rsi        # 24d1c6 <MVM_running_threads_context@@Base+0x20d19e>
  86f990:	mov    %r14,%rdi
  86f993:	mov    %rbx,%rdx
  86f996:	mov    %rax,%rcx
  86f999:	xor    %eax,%eax
  86f99b:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  86f9a0:	jmp    9ccf10 <mi_free@plt>
  86f9a5:	int3
  86f9a6:	int3
  86f9a7:	int3
  86f9a8:	int3
  86f9a9:	int3
  86f9aa:	int3
  86f9ab:	int3
  86f9ac:	int3
  86f9ad:	int3
  86f9ae:	int3
  86f9af:	int3

000000000086f9b0 <MVM_p6bigint_store_uint64_as_mp_int@@Base>:
  86f9b0:	push   %rbp
  86f9b1:	push   %r15
  86f9b3:	push   %r14
  86f9b5:	push   %r12
  86f9b7:	push   %rbx
  86f9b8:	mov    %rdx,%rbx
  86f9bb:	mov    %rsi,%r15
  86f9be:	mov    %rdi,%r14
  86f9c1:	lea    0x24b5e8(%rip),%rdi        # abafb0 <OP_INFO_TABLE@@Base+0xcec0>
  86f9c8:	call   9d2f60 <__tls_get_addr@plt>
  86f9cd:	mov    0x0(%rax),%rdi
  86f9d4:	mov    0x18(%rdi),%rax
  86f9d8:	mov    0x10(%rax),%r12
  86f9dc:	mov    0x28(%rax),%rcx
  86f9e0:	test   %r12,%r12
  86f9e3:	je     86fa13 <MVM_p6bigint_store_uint64_as_mp_int@@Base+0x63>
  86f9e5:	add    $0x10001,%rcx
  86f9ec:	mov    (%r12),%rdx
  86f9f0:	mov    %rdx,0x10(%rax)
  86f9f4:	mov    %rcx,0x28(%rax)
  86f9f8:	mov    %r12,%rdi
  86f9fb:	mov    %rbx,%rsi
  86f9fe:	call   9cf1e0 <mp_init_u64@plt>
  86fa03:	test   %eax,%eax
  86fa05:	jne    86fa38 <MVM_p6bigint_store_uint64_as_mp_int@@Base+0x88>
  86fa07:	mov    %r12,(%r15)
  86fa0a:	pop    %rbx
  86fa0b:	pop    %r12
  86fa0d:	pop    %r14
  86fa0f:	pop    %r15
  86fa11:	pop    %rbp
  86fa12:	ret
  86fa13:	mov    $0x18,%esi
  86fa18:	xor    %edx,%edx
  86fa1a:	xor    %ecx,%ecx
  86fa1c:	call   9d2be0 <_mi_malloc_generic@plt>
  86fa21:	mov    %rax,%r12
  86fa24:	test   %rax,%rax
  86fa27:	jne    86f9f8 <MVM_p6bigint_store_uint64_as_mp_int@@Base+0x48>
  86fa29:	mov    $0x18,%edi
  86fa2e:	call   9ccf40 <MVM_malloc_after_null@plt>
  86fa33:	mov    %rax,%r12
  86fa36:	jmp    86f9f8 <MVM_p6bigint_store_uint64_as_mp_int@@Base+0x48>
  86fa38:	mov    %r12,%rdi
  86fa3b:	mov    %eax,%ebp
  86fa3d:	call   9ccf10 <mi_free@plt>
  86fa42:	mov    %ebp,%edi
  86fa44:	call   9cf0d0 <mp_error_to_string@plt>
  86fa49:	lea    -0x622905(%rip),%rsi        # 24d14b <MVM_running_threads_context@@Base+0x20d123>
  86fa50:	mov    %r14,%rdi
  86fa53:	mov    %rbx,%rdx
  86fa56:	mov    %rax,%rcx
  86fa59:	xor    %eax,%eax
  86fa5b:	call   9ccf00 <MVM_exception_throw_adhoc@plt>

000000000086fa60 <MVM_p6bigint_get_uint64@@Base>:
  86fa60:	push   %r14
  86fa62:	push   %rbx
  86fa63:	push   %rax
  86fa64:	mov    (%rsi),%r14
  86fa67:	cmp    $0xffffffff,%r14d
  86fa6b:	jne    86fa7c <MVM_p6bigint_get_uint64@@Base+0x1c>
  86fa6d:	sar    $0x20,%r14
  86fa71:	mov    %r14,%rax
  86fa74:	add    $0x8,%rsp
  86fa78:	pop    %rbx
  86fa79:	pop    %r14
  86fa7b:	ret
  86fa7c:	mov    %rdi,%rbx
  86fa7f:	cmpl   $0x1,0x8(%r14)
  86fa84:	je     86faa2 <MVM_p6bigint_get_uint64@@Base+0x42>
  86fa86:	mov    %r14,%rdi
  86fa89:	call   9cf060 <mp_count_bits@plt>
  86fa8e:	cmp    $0x41,%eax
  86fa91:	jge    86fab3 <MVM_p6bigint_get_uint64@@Base+0x53>
  86fa93:	mov    %r14,%rdi
  86fa96:	add    $0x8,%rsp
  86fa9a:	pop    %rbx
  86fa9b:	pop    %r14
  86fa9d:	jmp    9cf150 <mp_get_mag_u64@plt>
  86faa2:	lea    -0x61fd4e(%rip),%rsi        # 24fd5b <MVM_running_threads_context@@Base+0x20fd33>
  86faa9:	mov    %rbx,%rdi
  86faac:	xor    %eax,%eax
  86faae:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  86fab3:	lea    -0x4e434f(%rip),%rsi        # 38b76b <MVM_running_threads_context@@Base+0x34b743>
  86faba:	mov    %rbx,%rdi
  86fabd:	mov    %eax,%edx
  86fabf:	xor    %eax,%eax
  86fac1:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  86fac6:	int3
  86fac7:	int3
  86fac8:	int3
  86fac9:	int3
  86faca:	int3
  86facb:	int3
  86facc:	int3
  86facd:	int3
  86face:	int3
  86facf:	int3

000000000086fad0 <MVMP6bigint_initialize@@Base>:
  86fad0:	lea    0x173409(%rip),%rax        # 9e2ee0 <MVM_zig_repr_ops@@Base+0xef18>
  86fad7:	ret
  86fad8:	int3
  86fad9:	int3
  86fada:	int3
  86fadb:	int3
  86fadc:	int3
  86fadd:	int3
  86fade:	int3
  86fadf:	int3
  86fae0:	push   %r14
  86fae2:	push   %rbx
  86fae3:	push   %rax
  86fae4:	mov    %rsi,%rdx
  86fae7:	mov    %rdi,%rbx
  86faea:	lea    0x1733ef(%rip),%rsi        # 9e2ee0 <MVM_zig_repr_ops@@Base+0xef18>
  86faf1:	call   7b1560 <MVM_platform_nanosleep@@Base+0x80>
  86faf6:	mov    %rax,(%rsp)
  86fafa:	mov    0x60(%rbx),%ecx
  86fafd:	cmp    $0xf,%rcx
  86fb01:	ja     86fb79 <MVMP6bigint_initialize@@Base+0xa9>
  86fb03:	mov    0x70(%rbx),%rdx
  86fb07:	mov    %rsp,%rsi
  86fb0a:	mov    %rsi,(%rdx,%rcx,8)
  86fb0e:	inc    %ecx
  86fb10:	mov    %ecx,0x60(%rbx)
  86fb13:	mov    %rbx,%rdi
  86fb16:	mov    %rax,%rsi
  86fb19:	call   7b16c0 <MVM_platform_nanosleep@@Base+0x1e0>
  86fb1e:	mov    (%rsp),%rsi
  86fb22:	movzbl 0xd(%rsi),%edx
  86fb26:	test   $0x2,%dl
  86fb29:	sete   %cl
  86fb2c:	test   %rax,%rax
  86fb2f:	sete   %dil
  86fb33:	or     %cl,%dil
  86fb36:	jne    86fb63 <MVMP6bigint_initialize@@Base+0x93>
  86fb38:	movzbl 0xd(%rax),%ecx
  86fb3c:	test   $0x2,%cl
  86fb3f:	jne    86fb63 <MVMP6bigint_initialize@@Base+0x93>
  86fb41:	test   $0x4,%dl
  86fb44:	jne    86fb5d <MVMP6bigint_initialize@@Base+0x8d>
  86fb46:	mov    %rbx,%rdi
  86fb49:	mov    %rax,%r14
  86fb4c:	call   7aaea0 <MVMP6str_get_str@@Base+0x6f0>
  86fb51:	mov    %r14,%rax
  86fb54:	movzbl 0xd(%r14),%ecx
  86fb59:	mov    (%rsp),%rsi
  86fb5d:	or     $0x20,%cl
  86fb60:	mov    %cl,0xd(%rax)
  86fb63:	mov    %rax,0x60(%rsi)
  86fb67:	movl   $0x20,0x20(%rsi)
  86fb6e:	decl   0x60(%rbx)
  86fb71:	add    $0x8,%rsp
  86fb75:	pop    %rbx
  86fb76:	pop    %r14
  86fb78:	ret
  86fb79:	mov    %rsp,%rsi
  86fb7c:	mov    %rbx,%rdi
  86fb7f:	call   7ab120 <MVMP6str_get_str@@Base+0x970>
  86fb84:	mov    (%rsp),%rax
  86fb88:	jmp    86fb13 <MVMP6bigint_initialize@@Base+0x43>
  86fb8a:	int3
  86fb8b:	int3
  86fb8c:	int3
  86fb8d:	int3
  86fb8e:	int3
  86fb8f:	int3
  86fb90:	mov    $0xffffffff,%eax
  86fb95:	mov    %rax,(%rcx)
  86fb98:	ret
  86fb99:	int3
  86fb9a:	int3
  86fb9b:	int3
  86fb9c:	int3
  86fb9d:	int3
  86fb9e:	int3
  86fb9f:	int3
  86fba0:	push   %r15
  86fba2:	push   %r14
  86fba4:	push   %r12
  86fba6:	push   %rbx
  86fba7:	push   %rax
  86fba8:	mov    %r8,%rbx
  86fbab:	mov    (%rdx),%r15
  86fbae:	cmp    $0xffffffff,%r15d
  86fbb2:	je     86fc00 <MVMP6bigint_initialize@@Base+0x130>
  86fbb4:	mov    %rdi,%r14
  86fbb7:	lea    0x24b3f2(%rip),%rdi        # abafb0 <OP_INFO_TABLE@@Base+0xcec0>
  86fbbe:	call   9d2f60 <__tls_get_addr@plt>
  86fbc3:	mov    0x0(%rax),%rdi
  86fbca:	mov    0x18(%rdi),%rax
  86fbce:	mov    0x10(%rax),%r12
  86fbd2:	mov    0x28(%rax),%rcx
  86fbd6:	test   %r12,%r12
  86fbd9:	je     86fc3e <MVMP6bigint_initialize@@Base+0x16e>
  86fbdb:	add    $0x10001,%rcx
  86fbe2:	mov    (%r12),%rdx
  86fbe6:	mov    %rdx,0x10(%rax)
  86fbea:	mov    %rcx,0x28(%rax)
  86fbee:	mov    %r12,%rdi
  86fbf1:	mov    %r15,%rsi
  86fbf4:	call   9cf180 <mp_init_copy@plt>
  86fbf9:	test   %eax,%eax
  86fbfb:	jne    86fc63 <MVMP6bigint_initialize@@Base+0x193>
  86fbfd:	mov    %r12,%r15
  86fc00:	mov    (%rbx),%r14
  86fc03:	mov    %r15,(%rbx)
  86fc06:	cmp    $0xffffffff,%r14d
  86fc0a:	sete   %al
  86fc0d:	test   %r14,%r14
  86fc10:	sete   %cl
  86fc13:	or     %al,%cl
  86fc15:	jne    86fc32 <MVMP6bigint_initialize@@Base+0x162>
  86fc17:	mov    %r14,%rdi
  86fc1a:	call   9ceff0 <mp_clear@plt>
  86fc1f:	mov    %r14,%rdi
  86fc22:	add    $0x8,%rsp
  86fc26:	pop    %rbx
  86fc27:	pop    %r12
  86fc29:	pop    %r14
  86fc2b:	pop    %r15
  86fc2d:	jmp    9ccf10 <mi_free@plt>
  86fc32:	add    $0x8,%rsp
  86fc36:	pop    %rbx
  86fc37:	pop    %r12
  86fc39:	pop    %r14
  86fc3b:	pop    %r15
  86fc3d:	ret
  86fc3e:	mov    $0x18,%esi
  86fc43:	xor    %edx,%edx
  86fc45:	xor    %ecx,%ecx
  86fc47:	call   9d2be0 <_mi_malloc_generic@plt>
  86fc4c:	mov    %rax,%r12
  86fc4f:	test   %rax,%rax
  86fc52:	jne    86fbee <MVMP6bigint_initialize@@Base+0x11e>
  86fc54:	mov    $0x18,%edi
  86fc59:	call   9ccf40 <MVM_malloc_after_null@plt>
  86fc5e:	mov    %rax,%r12
  86fc61:	jmp    86fbee <MVMP6bigint_initialize@@Base+0x11e>
  86fc63:	mov    %r12,%rdi
  86fc66:	mov    %eax,%ebx
  86fc68:	call   9ccf10 <mi_free@plt>
  86fc6d:	mov    %ebx,%edi
  86fc6f:	call   9cf0d0 <mp_error_to_string@plt>
  86fc74:	lea    -0x623497(%rip),%rsi        # 24c7e4 <MVM_running_threads_context@@Base+0x20c7bc>
  86fc7b:	mov    %r14,%rdi
  86fc7e:	mov    %rax,%rdx
  86fc81:	xor    %eax,%eax
  86fc83:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  86fc88:	int3
  86fc89:	int3
  86fc8a:	int3
  86fc8b:	int3
  86fc8c:	int3
  86fc8d:	int3
  86fc8e:	int3
  86fc8f:	int3
  86fc90:	push   %rbp
  86fc91:	push   %r15
  86fc93:	push   %r14
  86fc95:	push   %r12
  86fc97:	push   %rbx
  86fc98:	sub    $0x10,%rsp
  86fc9c:	mov    %r8,%rbx
  86fc9f:	mov    %rcx,%r14
  86fca2:	movslq %ebx,%rax
  86fca5:	cmp    %r8,%rax
  86fca8:	jne    86fcbd <MVMP6bigint_initialize@@Base+0x1ed>
  86fcaa:	movl   $0xffffffff,0x8(%rsp)
  86fcb2:	mov    %ebx,0xc(%rsp)
  86fcb6:	mov    0x8(%rsp),%r12
  86fcbb:	jmp    86fd0b <MVMP6bigint_initialize@@Base+0x23b>
  86fcbd:	mov    %rdi,%r15
  86fcc0:	lea    0x24b2e9(%rip),%rdi        # abafb0 <OP_INFO_TABLE@@Base+0xcec0>
  86fcc7:	call   9d2f60 <__tls_get_addr@plt>
  86fccc:	mov    0x0(%rax),%rdi
  86fcd3:	mov    0x18(%rdi),%rax
  86fcd7:	mov    0x10(%rax),%r12
  86fcdb:	mov    0x28(%rax),%rcx
  86fcdf:	test   %r12,%r12
  86fce2:	je     86fd4a <MVMP6bigint_initialize@@Base+0x27a>
  86fce4:	add    $0x10001,%rcx
  86fceb:	mov    (%r12),%rdx
  86fcef:	mov    %rdx,0x10(%rax)
  86fcf3:	mov    %rcx,0x28(%rax)
  86fcf7:	mov    %r12,%rdi
  86fcfa:	mov    %rbx,%rsi
  86fcfd:	call   9cf190 <mp_init_i64@plt>
  86fd02:	test   %eax,%eax
  86fd04:	jne    86fd6f <MVMP6bigint_initialize@@Base+0x29f>
  86fd06:	mov    %r12,0x8(%rsp)
  86fd0b:	mov    (%r14),%rbx
  86fd0e:	mov    %r12,(%r14)
  86fd11:	cmp    $0xffffffff,%ebx
  86fd14:	sete   %al
  86fd17:	test   %rbx,%rbx
  86fd1a:	sete   %cl
  86fd1d:	or     %al,%cl
  86fd1f:	jne    86fd3d <MVMP6bigint_initialize@@Base+0x26d>
  86fd21:	mov    %rbx,%rdi
  86fd24:	call   9ceff0 <mp_clear@plt>
  86fd29:	mov    %rbx,%rdi
  86fd2c:	add    $0x10,%rsp
  86fd30:	pop    %rbx
  86fd31:	pop    %r12
  86fd33:	pop    %r14
  86fd35:	pop    %r15
  86fd37:	pop    %rbp
  86fd38:	jmp    9ccf10 <mi_free@plt>
  86fd3d:	add    $0x10,%rsp
  86fd41:	pop    %rbx
  86fd42:	pop    %r12
  86fd44:	pop    %r14
  86fd46:	pop    %r15
  86fd48:	pop    %rbp
  86fd49:	ret
  86fd4a:	mov    $0x18,%esi
  86fd4f:	xor    %edx,%edx
  86fd51:	xor    %ecx,%ecx
  86fd53:	call   9d2be0 <_mi_malloc_generic@plt>
  86fd58:	mov    %rax,%r12
  86fd5b:	test   %rax,%rax
  86fd5e:	jne    86fcf7 <MVMP6bigint_initialize@@Base+0x227>
  86fd60:	mov    $0x18,%edi
  86fd65:	call   9ccf40 <MVM_malloc_after_null@plt>
  86fd6a:	mov    %rax,%r12
  86fd6d:	jmp    86fcf7 <MVMP6bigint_initialize@@Base+0x227>
  86fd6f:	mov    %r12,%rdi
  86fd72:	mov    %eax,%ebp
  86fd74:	call   9ccf10 <mi_free@plt>
  86fd79:	mov    %ebp,%edi
  86fd7b:	call   9cf0d0 <mp_error_to_string@plt>
  86fd80:	lea    -0x622bc1(%rip),%rsi        # 24d1c6 <MVM_running_threads_context@@Base+0x20d19e>
  86fd87:	mov    %r15,%rdi
  86fd8a:	mov    %rbx,%rdx
  86fd8d:	mov    %rax,%rcx
  86fd90:	xor    %eax,%eax
  86fd92:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  86fd97:	int3
  86fd98:	int3
  86fd99:	int3
  86fd9a:	int3
  86fd9b:	int3
  86fd9c:	int3
  86fd9d:	int3
  86fd9e:	int3
  86fd9f:	int3
  86fda0:	push   %r15
  86fda2:	push   %r14
  86fda4:	push   %r12
  86fda6:	push   %rbx
  86fda7:	push   %rax
  86fda8:	mov    (%rcx),%r15
  86fdab:	cmp    $0xffffffff,%r15d
  86fdaf:	jne    86fdba <MVMP6bigint_initialize@@Base+0x2ea>
  86fdb1:	sar    $0x20,%r15
  86fdb5:	mov    %r15,%rax
  86fdb8:	jmp    86fe03 <MVMP6bigint_initialize@@Base+0x333>
  86fdba:	mov    %rdi,%r14
  86fdbd:	movabs $0x7fffffffffffffff,%r12
  86fdc7:	mov    %r15,%rdi
  86fdca:	call   9cf060 <mp_count_bits@plt>
  86fdcf:	mov    %eax,%ebx
  86fdd1:	cmpl   $0x1,0x8(%r15)
  86fdd6:	jne    86fde2 <MVMP6bigint_initialize@@Base+0x312>
  86fdd8:	cmp    $0x41,%ebx
  86fddb:	jge    86fe0f <MVMP6bigint_initialize@@Base+0x33f>
  86fddd:	inc    %r12
  86fde0:	jmp    86fde7 <MVMP6bigint_initialize@@Base+0x317>
  86fde2:	cmp    $0x40,%ebx
  86fde5:	jge    86fe0f <MVMP6bigint_initialize@@Base+0x33f>
  86fde7:	mov    %r15,%rdi
  86fdea:	call   9cf150 <mp_get_mag_u64@plt>
  86fdef:	cmp    %r12,%rax
  86fdf2:	ja     86fe0f <MVMP6bigint_initialize@@Base+0x33f>
  86fdf4:	mov    %rax,%rcx
  86fdf7:	neg    %rax
  86fdfa:	cmpl   $0x1,0x8(%r15)
  86fdff:	cmovne %rcx,%rax
  86fe03:	add    $0x8,%rsp
  86fe07:	pop    %rbx
  86fe08:	pop    %r12
  86fe0a:	pop    %r14
  86fe0c:	pop    %r15
  86fe0e:	ret
  86fe0f:	lea    -0x4e46ab(%rip),%rsi        # 38b76b <MVM_running_threads_context@@Base+0x34b743>
  86fe16:	mov    %r14,%rdi
  86fe19:	mov    %ebx,%edx
  86fe1b:	xor    %eax,%eax
  86fe1d:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  86fe22:	int3
  86fe23:	int3
  86fe24:	int3
  86fe25:	int3
  86fe26:	int3
  86fe27:	int3
  86fe28:	int3
  86fe29:	int3
  86fe2a:	int3
  86fe2b:	int3
  86fe2c:	int3
  86fe2d:	int3
  86fe2e:	int3
  86fe2f:	int3
  86fe30:	push   %rbp
  86fe31:	push   %r15
  86fe33:	push   %r14
  86fe35:	push   %r12
  86fe37:	push   %rbx
  86fe38:	sub    $0x10,%rsp
  86fe3c:	mov    %r8,%rbx
  86fe3f:	mov    %rcx,%r14
  86fe42:	cmp    $0x7fffffff,%r8
  86fe49:	ja     86fe5e <MVMP6bigint_initialize@@Base+0x38e>
  86fe4b:	movl   $0xffffffff,0x8(%rsp)
  86fe53:	mov    %ebx,0xc(%rsp)
  86fe57:	mov    0x8(%rsp),%r12
  86fe5c:	jmp    86feac <MVMP6bigint_initialize@@Base+0x3dc>
  86fe5e:	mov    %rdi,%r15
  86fe61:	lea    0x24b148(%rip),%rdi        # abafb0 <OP_INFO_TABLE@@Base+0xcec0>
  86fe68:	call   9d2f60 <__tls_get_addr@plt>
  86fe6d:	mov    0x0(%rax),%rdi
  86fe74:	mov    0x18(%rdi),%rax
  86fe78:	mov    0x10(%rax),%r12
  86fe7c:	mov    0x28(%rax),%rcx
  86fe80:	test   %r12,%r12
  86fe83:	je     86feeb <MVMP6bigint_initialize@@Base+0x41b>
  86fe85:	add    $0x10001,%rcx
  86fe8c:	mov    (%r12),%rdx
  86fe90:	mov    %rdx,0x10(%rax)
  86fe94:	mov    %rcx,0x28(%rax)
  86fe98:	mov    %r12,%rdi
  86fe9b:	mov    %rbx,%rsi
  86fe9e:	call   9cf1e0 <mp_init_u64@plt>
  86fea3:	test   %eax,%eax
  86fea5:	jne    86ff10 <MVMP6bigint_initialize@@Base+0x440>
  86fea7:	mov    %r12,0x8(%rsp)
  86feac:	mov    (%r14),%rbx
  86feaf:	mov    %r12,(%r14)
  86feb2:	cmp    $0xffffffff,%ebx
  86feb5:	sete   %al
  86feb8:	test   %rbx,%rbx
  86febb:	sete   %cl
  86febe:	or     %al,%cl
  86fec0:	jne    86fede <MVMP6bigint_initialize@@Base+0x40e>
  86fec2:	mov    %rbx,%rdi
  86fec5:	call   9ceff0 <mp_clear@plt>
  86feca:	mov    %rbx,%rdi
  86fecd:	add    $0x10,%rsp
  86fed1:	pop    %rbx
  86fed2:	pop    %r12
  86fed4:	pop    %r14
  86fed6:	pop    %r15
  86fed8:	pop    %rbp
  86fed9:	jmp    9ccf10 <mi_free@plt>
  86fede:	add    $0x10,%rsp
  86fee2:	pop    %rbx
  86fee3:	pop    %r12
  86fee5:	pop    %r14
  86fee7:	pop    %r15
  86fee9:	pop    %rbp
  86feea:	ret
  86feeb:	mov    $0x18,%esi
  86fef0:	xor    %edx,%edx
  86fef2:	xor    %ecx,%ecx
  86fef4:	call   9d2be0 <_mi_malloc_generic@plt>
  86fef9:	mov    %rax,%r12
  86fefc:	test   %rax,%rax
  86feff:	jne    86fe98 <MVMP6bigint_initialize@@Base+0x3c8>
  86ff01:	mov    $0x18,%edi
  86ff06:	call   9ccf40 <MVM_malloc_after_null@plt>
  86ff0b:	mov    %rax,%r12
  86ff0e:	jmp    86fe98 <MVMP6bigint_initialize@@Base+0x3c8>
  86ff10:	mov    %r12,%rdi
  86ff13:	mov    %eax,%ebp
  86ff15:	call   9ccf10 <mi_free@plt>
  86ff1a:	mov    %ebp,%edi
  86ff1c:	call   9cf0d0 <mp_error_to_string@plt>
  86ff21:	lea    -0x622ddd(%rip),%rsi        # 24d14b <MVM_running_threads_context@@Base+0x20d123>
  86ff28:	mov    %r15,%rdi
  86ff2b:	mov    %rbx,%rdx
  86ff2e:	mov    %rax,%rcx
  86ff31:	xor    %eax,%eax
  86ff33:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  86ff38:	int3
  86ff39:	int3
  86ff3a:	int3
  86ff3b:	int3
  86ff3c:	int3
  86ff3d:	int3
  86ff3e:	int3
  86ff3f:	int3
  86ff40:	push   %r14
  86ff42:	push   %rbx
  86ff43:	push   %rax
  86ff44:	mov    (%rcx),%r14
  86ff47:	cmp    $0xffffffff,%r14d
  86ff4b:	jne    86ff5c <MVMP6bigint_initialize@@Base+0x48c>
  86ff4d:	sar    $0x20,%r14
  86ff51:	mov    %r14,%rax
  86ff54:	add    $0x8,%rsp
  86ff58:	pop    %rbx
  86ff59:	pop    %r14
  86ff5b:	ret
  86ff5c:	mov    %rdi,%rbx
  86ff5f:	cmpl   $0x1,0x8(%r14)
  86ff64:	je     86ff82 <MVMP6bigint_initialize@@Base+0x4b2>
  86ff66:	mov    %r14,%rdi
  86ff69:	call   9cf060 <mp_count_bits@plt>
  86ff6e:	cmp    $0x41,%eax
  86ff71:	jge    86ff93 <MVMP6bigint_initialize@@Base+0x4c3>
  86ff73:	mov    %r14,%rdi
  86ff76:	add    $0x8,%rsp
  86ff7a:	pop    %rbx
  86ff7b:	pop    %r14
  86ff7d:	jmp    9cf150 <mp_get_mag_u64@plt>
  86ff82:	lea    -0x62022e(%rip),%rsi        # 24fd5b <MVM_running_threads_context@@Base+0x20fd33>
  86ff89:	mov    %rbx,%rdi
  86ff8c:	xor    %eax,%eax
  86ff8e:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  86ff93:	lea    -0x4e482f(%rip),%rsi        # 38b76b <MVM_running_threads_context@@Base+0x34b743>
  86ff9a:	mov    %rbx,%rdi
  86ff9d:	mov    %eax,%edx
  86ff9f:	xor    %eax,%eax
  86ffa1:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  86ffa6:	int3
  86ffa7:	int3
  86ffa8:	int3
  86ffa9:	int3
  86ffaa:	int3
  86ffab:	int3
  86ffac:	int3
  86ffad:	int3
  86ffae:	int3
  86ffaf:	int3
  86ffb0:	cmp    $0x13,%r8d
  86ffb4:	jne    86ffba <MVMP6bigint_initialize@@Base+0x4ea>
  86ffb6:	mov    %rcx,%rax
  86ffb9:	ret
  86ffba:	push   %rbx
  86ffbb:	mov    %rdi,%rbx
  86ffbe:	mov    %r8d,%esi
  86ffc1:	call   9d1450 <MVM_repr_get_by_id@plt>
  86ffc6:	mov    0x1c0(%rax),%rdx
  86ffcd:	lea    -0x6243f2(%rip),%rsi        # 24bbe2 <MVM_running_threads_context@@Base+0x20bbba>
  86ffd4:	mov    %rbx,%rdi
  86ffd7:	xor    %eax,%eax
  86ffd9:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  86ffde:	int3
  86ffdf:	int3
  86ffe0:	lea    -0x43ef77(%rip),%rax        # 431070 <ltm_prime_tab@@Base+0x585d0>
  86ffe7:	ret
  86ffe8:	int3
  86ffe9:	int3
  86ffea:	int3
  86ffeb:	int3
  86ffec:	int3
  86ffed:	int3
  86ffee:	int3
  86ffef:	int3
  86fff0:	push   %rbp
  86fff1:	push   %r15
  86fff3:	push   %r14
  86fff5:	push   %r13
  86fff7:	push   %r12
  86fff9:	push   %rbx
  86fffa:	push   %rax
  86fffb:	mov    %rcx,%r14
  86fffe:	mov    (%rdx),%r15
  870001:	cmp    $0xffffffff,%r15d
  870005:	jne    870031 <MVMP6bigint_initialize@@Base+0x561>
  870007:	mov    $0x1,%edx
  87000c:	mov    %r14,%rsi
  87000f:	call   9ccf60 <MVM_serialization_write_int@plt>
  870014:	sar    $0x20,%r15
  870018:	mov    %r14,%rsi
  87001b:	mov    %r15,%rdx
  87001e:	add    $0x8,%rsp
  870022:	pop    %rbx
  870023:	pop    %r12
  870025:	pop    %r13
  870027:	pop    %r14
  870029:	pop    %r15
  87002b:	pop    %rbp
  87002c:	jmp    9ccf60 <MVM_serialization_write_int@plt>
  870031:	mov    %rdi,%rbx
  870034:	lea    0x4(%rsp),%rdx
  870039:	mov    %r15,%rdi
  87003c:	mov    $0xa,%esi
  870041:	call   9cf330 <mp_radix_size@plt>
  870046:	test   %eax,%eax
  870048:	jne    87013c <MVMP6bigint_initialize@@Base+0x66c>
  87004e:	movslq 0x4(%rsp),%r13
  870053:	lea    0x24af56(%rip),%rdi        # abafb0 <OP_INFO_TABLE@@Base+0xcec0>
  87005a:	call   9d2f60 <__tls_get_addr@plt>
  87005f:	mov    0x0(%rax),%rdi
  870066:	cmp    $0x400,%r13
  87006d:	ja     870114 <MVMP6bigint_initialize@@Base+0x644>
  870073:	lea    0x7(%r13),%rax
  870077:	and    $0xfffffffffffffff8,%rax
  87007b:	mov    (%rdi,%rax,1),%rax
  87007f:	mov    0x10(%rax),%r12
  870083:	mov    0x28(%rax),%rcx
  870087:	test   %r12,%r12
  87008a:	je     870114 <MVMP6bigint_initialize@@Base+0x644>
  870090:	add    $0x10001,%rcx
  870097:	mov    (%r12),%rdx
  87009b:	mov    %rdx,0x10(%rax)
  87009f:	mov    %rcx,0x28(%rax)
  8700a3:	movslq 0x4(%rsp),%rdx
  8700a8:	mov    %r15,%rdi
  8700ab:	mov    %r12,%rsi
  8700ae:	xor    %ecx,%ecx
  8700b0:	mov    $0xa,%r8d
  8700b6:	call   9cf470 <mp_to_radix@plt>
  8700bb:	test   %eax,%eax
  8700bd:	jne    870157 <MVMP6bigint_initialize@@Base+0x687>
  8700c3:	mov    0x10(%rbx),%rax
  8700c7:	mov    0x610(%rax),%rsi
  8700ce:	mov    0x4(%rsp),%eax
  8700d2:	dec    %eax
  8700d4:	movslq %eax,%rcx
  8700d7:	mov    %rbx,%rdi
  8700da:	mov    %r12,%rdx
  8700dd:	call   9d1410 <MVM_string_ascii_decode@plt>
  8700e2:	mov    %rax,%r15
  8700e5:	mov    %r14,%rsi
  8700e8:	xor    %edx,%edx
  8700ea:	call   9ccf60 <MVM_serialization_write_int@plt>
  8700ef:	mov    %rbx,%rdi
  8700f2:	mov    %r14,%rsi
  8700f5:	mov    %r15,%rdx
  8700f8:	call   9cceb0 <MVM_serialization_write_str@plt>
  8700fd:	mov    %r12,%rdi
  870100:	call   9ccf10 <mi_free@plt>
  870105:	add    $0x8,%rsp
  870109:	pop    %rbx
  87010a:	pop    %r12
  87010c:	pop    %r13
  87010e:	pop    %r14
  870110:	pop    %r15
  870112:	pop    %rbp
  870113:	ret
  870114:	mov    %r13,%rsi
  870117:	xor    %edx,%edx
  870119:	xor    %ecx,%ecx
  87011b:	call   9d2be0 <_mi_malloc_generic@plt>
  870120:	mov    %rax,%r12
  870123:	test   %rax,%rax
  870126:	jne    8700a3 <MVMP6bigint_initialize@@Base+0x5d3>
  87012c:	mov    %r13,%rdi
  87012f:	call   9ccf40 <MVM_malloc_after_null@plt>
  870134:	mov    %rax,%r12
  870137:	jmp    8700a3 <MVMP6bigint_initialize@@Base+0x5d3>
  87013c:	mov    %eax,%edi
  87013e:	call   9cf0d0 <mp_error_to_string@plt>
  870143:	lea    -0x623610(%rip),%rsi        # 24cb3a <MVM_running_threads_context@@Base+0x20cb12>
  87014a:	mov    %rbx,%rdi
  87014d:	mov    %rax,%rdx
  870150:	xor    %eax,%eax
  870152:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  870157:	mov    %r12,%rdi
  87015a:	mov    %eax,%ebp
  87015c:	call   9ccf10 <mi_free@plt>
  870161:	mov    %ebp,%edi
  870163:	call   9cf0d0 <mp_error_to_string@plt>
  870168:	lea    -0x623562(%rip),%rsi        # 24cc0d <MVM_running_threads_context@@Base+0x20cbe5>
  87016f:	mov    %rbx,%rdi
  870172:	mov    %rax,%rdx
  870175:	xor    %eax,%eax
  870177:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  87017c:	int3
  87017d:	int3
  87017e:	int3
  87017f:	int3
  870180:	push   %rbp
  870181:	push   %r15
  870183:	push   %r14
  870185:	push   %r12
  870187:	push   %rbx
  870188:	sub    $0x10,%rsp
  87018c:	mov    %r8,%r15
  87018f:	mov    %rcx,%r14
  870192:	mov    %rdi,%rbx
  870195:	mov    %r8,%rsi
  870198:	call   9ccf50 <MVM_serialization_read_int@plt>
  87019d:	cmp    $0x1,%rax
  8701a1:	jne    8701c0 <MVMP6bigint_initialize@@Base+0x6f0>
  8701a3:	mov    %rbx,%rdi
  8701a6:	mov    %r15,%rsi
  8701a9:	call   9ccf50 <MVM_serialization_read_int@plt>
  8701ae:	shl    $0x20,%rax
  8701b2:	mov    $0xffffffff,%r12d
  8701b8:	or     %rax,%r12
  8701bb:	jmp    87024d <MVMP6bigint_initialize@@Base+0x77d>
  8701c0:	mov    %rbx,%rdi
  8701c3:	mov    %r15,%rsi
  8701c6:	call   9ccea0 <MVM_serialization_read_str@plt>
  8701cb:	movl   $0x0,(%rsp)
  8701d2:	mov    %rbx,%rdi
  8701d5:	mov    %rax,%rsi
  8701d8:	xor    %edx,%edx
  8701da:	xor    %ecx,%ecx
  8701dc:	mov    $0xffffffffffffffff,%r8
  8701e3:	xor    %r9d,%r9d
  8701e6:	call   9d2040 <MVM_string_ascii_encode_substr@plt>
  8701eb:	mov    %rax,%r15
  8701ee:	lea    0x24adbb(%rip),%rdi        # abafb0 <OP_INFO_TABLE@@Base+0xcec0>
  8701f5:	call   9d2f60 <__tls_get_addr@plt>
  8701fa:	mov    0x0(%rax),%rdi
  870201:	mov    0x18(%rdi),%rax
  870205:	mov    0x10(%rax),%r12
  870209:	mov    0x28(%rax),%rcx
  87020d:	test   %r12,%r12
  870210:	je     87025d <MVMP6bigint_initialize@@Base+0x78d>
  870212:	add    $0x10001,%rcx
  870219:	mov    (%r12),%rdx
  87021d:	mov    %rdx,0x10(%rax)
  870221:	mov    %rcx,0x28(%rax)
  870225:	mov    %r12,%rdi
  870228:	call   9cf170 <mp_init@plt>
  87022d:	test   %eax,%eax
  87022f:	jne    870282 <MVMP6bigint_initialize@@Base+0x7b2>
  870231:	mov    %r12,%rdi
  870234:	mov    %r15,%rsi
  870237:	mov    $0xa,%edx
  87023c:	call   9cf350 <mp_read_radix@plt>
  870241:	test   %eax,%eax
  870243:	jne    8702af <MVMP6bigint_initialize@@Base+0x7df>
  870245:	mov    %r15,%rdi
  870248:	call   9ccf10 <mi_free@plt>
  87024d:	mov    %r12,(%r14)
  870250:	add    $0x10,%rsp
  870254:	pop    %rbx
  870255:	pop    %r12
  870257:	pop    %r14
  870259:	pop    %r15
  87025b:	pop    %rbp
  87025c:	ret
  87025d:	mov    $0x18,%esi
  870262:	xor    %edx,%edx
  870264:	xor    %ecx,%ecx
  870266:	call   9d2be0 <_mi_malloc_generic@plt>
  87026b:	mov    %rax,%r12
  87026e:	test   %rax,%rax
  870271:	jne    870225 <MVMP6bigint_initialize@@Base+0x755>
  870273:	mov    $0x18,%edi
  870278:	call   9ccf40 <MVM_malloc_after_null@plt>
  87027d:	mov    %rax,%r12
  870280:	jmp    870225 <MVMP6bigint_initialize@@Base+0x755>
  870282:	mov    %r12,%rdi
  870285:	mov    %eax,%ebp
  870287:	call   9ccf10 <mi_free@plt>
  87028c:	mov    %r15,%rdi
  87028f:	call   9ccf10 <mi_free@plt>
  870294:	mov    %ebp,%edi
  870296:	call   9cf0d0 <mp_error_to_string@plt>
  87029b:	lea    -0x6238c7(%rip),%rsi        # 24c9db <MVM_running_threads_context@@Base+0x20c9b3>
  8702a2:	mov    %rbx,%rdi
  8702a5:	mov    %rax,%rdx
  8702a8:	xor    %eax,%eax
  8702aa:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  8702af:	mov    %r12,%rdi
  8702b2:	mov    %eax,%ebp
  8702b4:	call   9ceff0 <mp_clear@plt>
  8702b9:	mov    %r12,%rdi
  8702bc:	call   9ccf10 <mi_free@plt>
  8702c1:	mov    %r15,%rdi
  8702c4:	call   9ccf10 <mi_free@plt>
  8702c9:	mov    %ebp,%edi
  8702cb:	call   9cf0d0 <mp_error_to_string@plt>
  8702d0:	lea    -0x6239df(%rip),%rsi        # 24c8f8 <MVM_running_threads_context@@Base+0x20c8d0>
  8702d7:	mov    %rbx,%rdi
  8702da:	mov    %rax,%rdx
  8702dd:	xor    %eax,%eax
  8702df:	call   9ccf00 <MVM_exception_throw_adhoc@plt>
  8702e4:	int3
  8702e5:	int3
  8702e6:	int3
  8702e7:	int3
  8702e8:	int3
  8702e9:	int3
  8702ea:	int3
  8702eb:	int3
  8702ec:	int3
  8702ed:	int3
  8702ee:	int3
  8702ef:	int3
  8702f0:	movl   $0x20,0x20(%rsi)
  8702f7:	ret
  8702f8:	int3
  8702f9:	int3
  8702fa:	int3
  8702fb:	int3
  8702fc:	int3
  8702fd:	int3
  8702fe:	int3
  8702ff:	int3
  870300:	cmpl   $0xffffffff,0x18(%rsi)
  870304:	je     87031d <MVMP6bigint_initialize@@Base+0x84d>
  870306:	push   %rbx
  870307:	mov    0x18(%rsi),%rdi
  87030b:	mov    %rsi,%rbx
  87030e:	call   9ceff0 <mp_clear@plt>
  870313:	mov    0x18(%rbx),%rdi
  870317:	pop    %rbx
  870318:	jmp    9ccf10 <mi_free@plt>
  87031d:	ret
  87031e:	int3
  87031f:	int3
  870320:	cmpl   $0xffffffff,(%rdx)
  870323:	je     87033a <MVMP6bigint_initialize@@Base+0x86a>
  870325:	push   %rbx
  870326:	mov    (%rdx),%rdi
  870329:	mov    %rdx,%rbx
  87032c:	call   9ceff0 <mp_clear@plt>
  870331:	mov    (%rbx),%rdi
  870334:	pop    %rbx
  870335:	jmp    9ccf10 <mi_free@plt>
  87033a:	ret
  87033b:	int3
  87033c:	int3
  87033d:	int3
  87033e:	int3
  87033f:	int3
  870340:	ret
  870341:	int3
  870342:	int3
  870343:	int3
  870344:	int3
  870345:	int3
  870346:	int3
  870347:	int3
  870348:	int3
  870349:	int3
  87034a:	int3
  87034b:	int3
  87034c:	int3
  87034d:	int3
  87034e:	int3
  87034f:	int3
  870350:	mov    (%rdx),%rax
  870353:	cmp    $0xffffffff,%eax
  870356:	jne    87035b <MVMP6bigint_initialize@@Base+0x88b>
  870358:	xor    %eax,%eax
  87035a:	ret
  87035b:	movslq 0x4(%rax),%rax
  87035f:	ret
