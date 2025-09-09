# TuApellidoTuNombre_Menor.asm
# Programa MIPS que pide cuántos numeros (3..5) y determina el menor

.data
prompt_count:    .asciiz "Cuantos numeros desea comparar (min 3 - max 5)? "
prompt_num:      .asciiz "Ingrese numero: "
err_count:       .asciiz "Error: debe ingresar un numero entre 3 y 5.\n"
result_msg:      .asciiz "El numero menor es: "
newline:         .asciiz "\n"

.align 2
nums:            .space 20     # espacio para 5 enteros


.text
.globl main
main:
    la $a0, prompt_count
    li $v0, 4
    syscall

    li $v0, 5
    syscall
    move $t0, $v0        # t0 = n

    li $t1, 3
    li $t2, 5
    blt $t0, $t1, invalid_count
    bgt $t0, $t2, invalid_count

    li $t3, 0            # i=0
read_loop:
    beq $t3, $t0, compute_min
    la $a0, prompt_num
    li $v0, 4
    syscall

    li $v0, 5
    syscall
    move $t4, $v0

    la $t5, nums
    sll $t6, $t3, 2
    add $t5, $t5, $t6
    sw $t4, 0($t5)

    addi $t3, $t3, 1
    j read_loop

invalid_count:
    la $a0, err_count
    li $v0, 4
    syscall
    j exit

compute_min:
    la $t5, nums
    lw $t7, 0($t5)       # t7 = min = nums[0]
    li $t3, 1

comp_loop:
    beq $t3, $t0, print_result
    la $t5, nums
    sll $t6, $t3, 2
    add $t5, $t5, $t6
    lw $t4, 0($t5)       # t4 = nums[i]

    bge $t4, $t7, skip_update
    move $t7, $t4        # t4 < min -> actualizar

skip_update:
    addi $t3, $t3, 1
    j comp_loop

print_result:
    la $a0, result_msg
    li $v0, 4
    syscall

    move $a0, $t7
    li $v0, 1
    syscall

    la $a0, newline
    li $v0, 4
    syscall

exit:
    li $v0, 10
    syscall
