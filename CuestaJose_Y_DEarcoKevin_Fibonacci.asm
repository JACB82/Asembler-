# TuApellidoTuNombre_Fibonacci.asm
# Programa MIPS que pide n y genera los n primeros numeros de Fibonacci,
# los imprime y al final imprime la suma total.
# Comentarios en español en cada instrucción.

.data
prompt_n:      .asciiz "Cuantos numeros de la serie Fibonacci desea generar? "
err_n:         .asciiz "Error: debe ingresar un numero positivo menor o igual a 50.\n"
comma_space:   .asciiz ", "
newline:       .asciiz "\n"
sum_msg:       .asciiz "Suma de la serie: "
# espacio para hasta 50 enteros (50 * 4 = 200 bytes)
.align 2
fibspace:      .space 200

.text
.globl main
main:
    la $a0, prompt_n
    li $v0, 4
    syscall

    li $v0, 5
    syscall
    move $t0, $v0       # t0 = n

    # validar n > 0 y n <= 50 (limite práctico)
    li $t1, 1
    li $t2, 50
    blt $t0, $t1, invalid_n
    bgt $t0, $t2, invalid_n

    # caso n == 1 -> imprimir 0 y suma = 0
    li $t3, 1
    beq $t0, $t3, fib_one

    # Inicializar fib[0] = 0, fib[1] = 1
    la $t4, fibspace
    li $t5, 0
    sw $t5, 0($t4)       # fib[0] = 0
    li $t5, 1
    sw $t5, 4($t4)       # fib[1] = 1

    # i desde 2 hasta n-1: fib[i] = fib[i-1] + fib[i-2]
    li $t3, 2
fib_build_loop:
    beq $t3, $t0, fib_print     # si i == n, terminar
    # cargar fib[i-1]
    la $t6, fibspace
    sll $t7, $t3, 2
    add $t8, $t6, $t7
    addi $t8, $t8, -4          # address fib[i-1]
    lw $s0, 0($t8)             # s0 = fib[i-1]

    # cargar fib[i-2]
    addi $t8, $t8, -4          # address fib[i-2]
    lw $s1, 0($t8)             # s1 = fib[i-2]

    add $s2, $s0, $s1          # s2 = fib[i-1] + fib[i-2]

    # guardar fib[i]
    la $t6, fibspace
    sll $t7, $t3, 2
    add $t9, $t6, $t7
    sw $s2, 0($t9)

    addi $t3, $t3, 1
    j fib_build_loop

fib_one:
    # imprimir 0 y salida (n == 1)
    li $v0, 1
    li $a0, 0
    syscall
    la $a0, newline
    li $v0, 4
    syscall
    # imprimir suma = 0
    la $a0, sum_msg
    li $v0, 4
    syscall
    li $a0, 0
    li $v0, 1
    syscall
    la $a0, newline
    li $v0, 4
    syscall
    j exit

fib_print:
    # imprimir los n numeros separados por ", " y calcular suma
    li $t3, 0            # i = 0
    li $s5, 0            # suma = 0
print_loop:
    beq $t3, $t0, after_print
    la $t6, fibspace
    sll $t7, $t3, 2
    add $t8, $t6, $t7
    lw $t9, 0($t8)       # t9 = fib[i]

    # print int
    move $a0, $t9
    li $v0, 1
    syscall

    # agregar a suma
    add $s5, $s5, $t9

    # si no es el ultimo, imprimir ", "
    addi $t3, $t3, 1
    beq $t3, $t0, skip_comma
    la $a0, comma_space
    li $v0, 4
    syscall
    j print_loop

skip_comma:
    j print_loop

after_print:
    la $a0, newline
    li $v0, 4
    syscall

    # imprimir suma
    la $a0, sum_msg
    li $v0, 4
    syscall

    move $a0, $s5
    li $v0, 1
    syscall

    la $a0, newline
    li $v0, 4
    syscall

exit:
    li $v0, 10
    syscall

invalid_n:
    la $a0, err_n
    li $v0, 4
    syscall
    j exit
