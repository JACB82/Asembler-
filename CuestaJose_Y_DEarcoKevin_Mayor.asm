# TuApellidoTuNombre_Mayor.asm
# Programa MIPS que pide cuántos números (3..5) y determina el mayor
# Comentarios: cada línea explica lo que hace

.data
prompt_count:    .asciiz "Cuantos numeros desea comparar (min 3 - max 5)? "
prompt_num:      .asciiz "Ingrese numero: "
err_count:       .asciiz "Error: debe ingresar un numero entre 3 y 5.\n"
result_msg:      .asciiz "El numero mayor es: "
newline:         .asciiz "\n"
# espacio para guardar hasta 5 enteros (5 * 4 bytes = 20)
.align 2      # Se alinea la dirección para poder usar el sw
nums:            .space 20

.text
.globl main
main:
    # imprimir prompt para la cantidad
    la $a0, prompt_count
    li $v0, 4
    syscall        # Se usa para hacer que el sistema haga acciones, (Imprimir, guardar, finalizar, esto acompañado de un cargado de memoria)

    # leer cantidad (syscall 5)
    li $v0, 5
    syscall
    move $t0, $v0        # $t0 = n (cantidad)

    # validar 3 <= n <= 5
    li $t1, 3
    li $t2, 5
    blt $t0, $t1, invalid_count
    bgt $t0, $t2, invalid_count

    # leer n numeros y guardarlos en nums
    li $t3, 0            # contador i = 0
read_loop:
    beq $t3, $t0, compute_max   # si i == n salir
    la $a0, prompt_num
    li $v0, 4
    syscall

    li $v0, 5            # leer entero
    syscall
    move $t4, $v0        # $t4 = valor leido

    # guardar en nums[i] -> address = nums + i*4
    la $t5, nums
    sll $t6, $t3, 2      # t6 = i*4
    add $t5, $t5, $t6
    sw $t4, 0($t5)

    addi $t3, $t3, 1
    j read_loop

invalid_count:
    la $a0, err_count
    li $v0, 4
    syscall
    j exit

compute_max:
    # cargar nums[0] en max
    la $t5, nums
    lw $t7, 0($t5)       # t7 = max

    li $t3, 1            # i = 1
comp_loop:
    beq $t3, $t0, print_result  # si i == n -> imprimir
    la $t5, nums
    sll $t6, $t3, 2
    add $t5, $t5, $t6
    lw $t4, 0($t5)       # t4 = nums[i]

    # comparar t4 con t7 (max)
    ble $t4, $t7, skip_update
    move $t7, $t4        # si t4 > max, max = t4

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
