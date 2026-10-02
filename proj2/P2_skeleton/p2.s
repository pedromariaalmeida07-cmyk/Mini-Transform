###########################################################################
# Upper bound constants for static memory reservation
###########################################################################
.equ CONST_DIMENSION 4
.equ CONST_BUFFER_SIZE 1024
.equ CONST_MAX_VOCAB_TOKENS 100
.equ CONST_MAX_INPUT_TOKENS 10

###########################################################################
# System call constants
###########################################################################
.equ CONST_SYSCALL_PRINT_INT 1
.equ CONST_SYSCALL_PRINT_STRING 4
.equ CONST_SYSCALL_PRINT_CHAR 11
.equ CONST_SYSCALL_EXIT 10
.equ CONST_SYSCALL_EXIT2 93
.equ CONST_SYSCALL_OPEN 1024
.equ CONST_SYSCALL_CLOSE 57
.equ CONST_SYSCALL_READ 63
.equ CONST_SYSCALL_WRITE 64

###########################################################################
# ASCII character constants
###########################################################################
.equ CONST_CHAR_EOF 0
.equ CONST_CHAR_SPACE 32
.equ CONST_CHAR_NEWLINE 10
.equ CONST_CHAR_HYPHEN 45
.equ CONST_CHAR_ZERO 48

.data
###########################################################################
# Data section with static memory reservations.
# Feel free to add more if needed.
###########################################################################
VOCABULARY_FILENAME:     .string "vocab.txt"
EMBEDDINGS_FILENAME:     .string "embeddings.txt"
INPUT_FILENAME:          .string "input.txt"

W_Q_FILENAME:            .string "W_Q.txt"
W_K_FILENAME:            .string "W_K.txt"
W_V_FILENAME:            .string "W_V.txt"

VOCAB_BUFFER:            .zero CONST_BUFFER_SIZE                              # Contents of the vocabulary file
INPUT_BUFFER:            .zero CONST_BUFFER_SIZE                              # Contents of the input file
MATRIX_BUFFER:           .zero CONST_BUFFER_SIZE                              # Contents of a matrix file (used for W_Q, W_K, W_V, and embeddings)

INPUT_INDICES_VECTOR:    .zero (CONST_MAX_INPUT_TOKENS * 4)                   # Vector of input token indices (#inputs x 4 bytes)
SCORES_VECTOR:           .zero (CONST_MAX_INPUT_TOKENS * 4)                   # Vector of scores (#tokens x 4 bytes)

INPUT_TOTAL_TOKENS:      .word 0                                              # Number of tokens in the input
VOCAB_TOTAL_TOKENS:      .word 0                                              # Number of tokens in the vocabulary

VOCAB_EMBEDDINGS_MATRIX: .zero (CONST_MAX_VOCAB_TOKENS * CONST_DIMENSION * 4) # Embedding matrix (#tokens x dimension x 4 bytes)
INPUT_EMBEDDINGS_MATRIX: .zero (CONST_MAX_INPUT_TOKENS * CONST_DIMENSION * 4) # Embedding matrix (#tokens x dimension x 4 bytes)
W_Q_MATRIX:              .zero (CONST_DIMENSION * CONST_DIMENSION * 4)        # W_Q matrix (dimension x dimension x 4 bytes)
W_K_MATRIX:              .zero (CONST_DIMENSION * CONST_DIMENSION * 4)        # W_K matrix (dimension x dimension x 4 bytes)
W_V_MATRIX:              .zero (CONST_DIMENSION * CONST_DIMENSION * 4)        # W_V matrix (dimension x dimension x 4 bytes)
Q_MATRIX:                .zero (CONST_MAX_INPUT_TOKENS * CONST_DIMENSION * 4) # Q matrix (#tokens x dimension x 4 bytes)
K_MATRIX:                .zero (CONST_MAX_INPUT_TOKENS * CONST_DIMENSION * 4) # K matrix (#tokens x dimension x 4 bytes)
V_MATRIX:                .zero (CONST_MAX_INPUT_TOKENS * CONST_DIMENSION * 4) # V matrix (#tokens x dimension x 4 bytes)

.text
main:
    ###########################################################################
    # Read vocabulary
    ###########################################################################
    la a0, VOCABULARY_FILENAME
    la a1, VOCAB_BUFFER
    li a2, CONST_BUFFER_SIZE
    jal read_file

    ###########################################################################
    # Read input
    ###########################################################################
    la a0, INPUT_FILENAME
    la a1, INPUT_BUFFER
    li a2, CONST_BUFFER_SIZE
    jal read_file

    ###########################################################################
    # Read W_Q matrix and parse it
    ###########################################################################
    la a0, W_Q_FILENAME
    la a1, MATRIX_BUFFER
    li a2, CONST_BUFFER_SIZE
    jal read_file

    la a0, W_Q_MATRIX
    la a1, MATRIX_BUFFER
    jal parse_matrix_buffer
    # a1 = número de linhas (descartado; W_Q é sempre DIMENSION x DIMENSION)

    ###########################################################################
    # Read W_K matrix and parse it
    ###########################################################################
    la a0, W_K_FILENAME
    la a1, MATRIX_BUFFER
    li a2, CONST_BUFFER_SIZE
    jal read_file

    la a0, W_K_MATRIX
    la a1, MATRIX_BUFFER
    jal parse_matrix_buffer

    ###########################################################################
    # Read W_V matrix and parse it
    ###########################################################################
    la a0, W_V_FILENAME
    la a1, MATRIX_BUFFER
    li a2, CONST_BUFFER_SIZE
    jal read_file

    la a0, W_V_MATRIX
    la a1, MATRIX_BUFFER
    jal parse_matrix_buffer

    ###########################################################################
    # Read embeddings matrix and parse it
    ###########################################################################
    la a0, EMBEDDINGS_FILENAME
    la a1, MATRIX_BUFFER
    li a2, CONST_BUFFER_SIZE
    jal read_file

    la a0, VOCAB_EMBEDDINGS_MATRIX
    la a1, MATRIX_BUFFER
    jal parse_matrix_buffer
    # a1 = número de linhas (= número de tokens no vocabulário)
    la t0, VOCAB_TOTAL_TOKENS
    sw a1, 0(t0)

    ###########################################################################
    # Convert input tokens to indices
    ###########################################################################
    la a0, INPUT_INDICES_VECTOR
    la a2, INPUT_BUFFER
    la a3, VOCAB_BUFFER
    jal tokens_to_indices
    # a1 = número de tokens no input
    la t0, INPUT_TOTAL_TOKENS
    sw a1, 0(t0)

    ###########################################################################
    # Build input embeddings matrix
    ###########################################################################
    la a0, INPUT_EMBEDDINGS_MATRIX
    la a1, VOCAB_EMBEDDINGS_MATRIX
    la a2, INPUT_INDICES_VECTOR
    la t0, INPUT_TOTAL_TOKENS
    lw a3, 0(t0)
    jal build_input_embeddings_matrix

    ###########################################################################
    # Build matrix Q
    ###########################################################################
    la a0, Q_MATRIX
    la a1, INPUT_EMBEDDINGS_MATRIX
    la t0, INPUT_TOTAL_TOKENS
    lw a2, 0(t0)
    li a3, CONST_DIMENSION
    la a4, W_Q_MATRIX
    li a5, CONST_DIMENSION
    li a6, CONST_DIMENSION
    jal matrix_multiply

    ###########################################################################
    # Build matrix K
    ###########################################################################
    la a0, K_MATRIX
    la a1, INPUT_EMBEDDINGS_MATRIX
    la t0, INPUT_TOTAL_TOKENS
    lw a2, 0(t0)
    li a3, CONST_DIMENSION
    la a4, W_K_MATRIX
    li a5, CONST_DIMENSION
    li a6, CONST_DIMENSION
    jal matrix_multiply

    ###########################################################################
    # Build matrix V
    ###########################################################################
    la a0, V_MATRIX
    la a1, INPUT_EMBEDDINGS_MATRIX
    la t0, INPUT_TOTAL_TOKENS
    lw a2, 0(t0)
    li a3, CONST_DIMENSION
    la a4, W_V_MATRIX
    li a5, CONST_DIMENSION
    li a6, CONST_DIMENSION
    jal matrix_multiply

    ###########################################################################
    # Compute scores for the last input token
    ###########################################################################
    la a0, SCORES_VECTOR
    la a1, Q_MATRIX
    la a2, K_MATRIX
    la t0, INPUT_TOTAL_TOKENS
    lw a3, 0(t0)
    li a4, CONST_DIMENSION
    lw a5, 0(t0)
    addi a5, a5, -1            # índice do último token = n - 1
    jal compute_scores

    ###########################################################################
    # Get the highest score index using argmax
    ###########################################################################
    la   a1, SCORES_VECTOR           # a1 = endereço do vetor de scores
    la   t0, INPUT_TOTAL_TOKENS
    lw   a2, 0(t0)
    jal  ra, argmax                  # argmax; a1 = índice do score mais alto

    ###########################################################################
    # Select chosen vector in V using the index from argmax
    ###########################################################################
    mv   a4, a1                      # a4 = índice da linha a selecionar (do argmax)
    la   a1, V_MATRIX                # a1 = endereço base da matriz V
    la   t0, INPUT_TOTAL_TOKENS
    lw   a2, 0(t0)
    li   a3, CONST_DIMENSION         # a3 = número de colunas (4)
    jal  ra, select_vector_in_matrix # a0 = endereço do vetor V[índice]

    ###########################################################################
    # Pick the next token in the vocabulary with the highest score
    ###########################################################################
    # a0 já tem o endereço de "V" selecionado (resultado anterior)

    la   a1, VOCAB_EMBEDDINGS_MATRIX
    la   t0, VOCAB_TOTAL_TOKENS
    lw   a2, 0(t0)      # a2 = número total de tokens no vocabulário
    jal  ra, decide_next_token       # a0 = índice do próximo token previsto

    # a0 = índice do token previsto
    # Navegar o VOCAB_BUFFER para encontrar o endereço da string do token previsto
    mv   t0, a0                      # t0 = contador de '\n' a saltar
    la   t1, VOCAB_BUFFER            # t1 = ponteiro no buffer
    jal  ra, find_predicted_token    # navega e imprime; a0 = endereço da string

    ###########################################################################
    # Terminate program successfully
    ###########################################################################
    li a0, 0
    j exit_with_code

# Read from a text file into a buffer.
# (in)     a0: filename address (char*)
# (in/out) a1: destination buffer
# (in)     a2: maximum number of bytes to read

# Assumes the matrix is stored in the buffer as space-separated integers.
# Assumes columns are separated by 1 space (' '), and rows by 1 newline ('\n').
# Assumes only signed integers are provided.
# (in/out) a0: address of the matrix to fill (int*)
# (out)    a1: number of rows in the matrix (int)
# (in)     a1: address of the buffer containing the matrix data (char*)
read_file:

    addi sp, sp, -16
    sw ra, 0(sp)
    sw s0, 4(sp)
    sw s1, 8(sp)
    sw s2, 12(sp)

    mv s0, a1                   # s0 = destination buffer
    mv s1, a2                   # s1 = max bytes to read

    # Open the file (read-only, flags = 0)
    # a0 already has filename address
    li a1, 0                    # flags: O_RDONLY = 0
    li a2, 0                    # mode: 0 (boa prática para limpar o lixo do registo)
    li a7, CONST_SYSCALL_OPEN
    ecall                       # a0 = file descriptor (fd)
    mv s2, a0                   # s2 = fd

    # Read the file contents into the buffer
    mv a0, s2                   # a0 = fd
    mv a1, s0                   # a1 = destination buffer
    mv a2, s1                   # a2 = max bytes
    li a7, CONST_SYSCALL_READ
    ecall                       # reads bytes into buffer

    # Close the file
    mv a0, s2                   # a0 = fd
    li a7, CONST_SYSCALL_CLOSE
    ecall

    lw ra, 0(sp)
    lw s0, 4(sp)
    lw s1, 8(sp)
    lw s2, 12(sp)
    addi sp, sp, 16
    ret

parse_matrix_buffer:

    addi sp, sp, -24
    sw ra, 0(sp)
    sw s0, 4(sp)       # matrix destination pointer 
    sw s1, 8(sp)       # buffer pointer
    sw s2, 12(sp)      # row counter
    sw s3, 16(sp)      # current number being built
    sw s4, 20(sp)      # sign flag: 1 = positive, -1 = negative

    mv s0, a0          # s0 = matrix destination
    mv s1, a1          # s1 = buffer source
    li s2, 0           # row counter = 0

parse_matrix_row:
    # Check for end of buffer (EOF = 0)
    lb t0, 0(s1)
    beq t0, zero, parse_matrix_done

    # Start parsing a new row, increment row counter
    addi s2, s2, 1

parse_matrix_number:
    # Check for end of buffer
    lb t0, 0(s1)
    beq t0, zero, parse_matrix_done

    # Skip spaces between numbers on the same row
    li t1, CONST_CHAR_SPACE
    beq t0, t1, parse_matrix_skip_space

    # If newline, this row is done, go parse next row
    li t1, CONST_CHAR_NEWLINE
    beq t0, t1, parse_matrix_next_row

    # Otherwise we are at the start of a number, parse it
    li s3, 0           # current number = 0
    li s4, 1           # sign = positive

    # Check for negative sign
    li t1, CONST_CHAR_HYPHEN
    bne t0, t1, parse_matrix_digits
    li s4, -1          # sign = negative
    addi s1, s1, 1     # advance past '-'

parse_matrix_digits:
    lb t0, 0(s1)

    # End of number: space, newline, or EOF
    li t1, CONST_CHAR_SPACE
    beq t0, t1, parse_matrix_store

    li t1, CONST_CHAR_NEWLINE
    beq t0, t1, parse_matrix_store

    beq t0, zero, parse_matrix_store

    # Digit: t0 is ASCII, subtract '0' to get value
    li t1, CONST_CHAR_ZERO
    sub t0, t0, t1     # t0 = digit value

    # s3 = s3 * 10 + digit
    li t1, 10
    mul s3, s3, t1
    add s3, s3, t0

    addi s1, s1, 1     # advance buffer
    j parse_matrix_digits

parse_matrix_store:
    # Apply sign
    mul s3, s3, s4     # s3 = signed integer value

    # Store integer into matrix
    sw s3, 0(s0)
    addi s0, s0, 4     # advance matrix pointer

    # Do NOT advance s1 here, the terminator char is handled below
    j parse_matrix_number

parse_matrix_skip_space:
    addi s1, s1, 1     # advance past space
    j parse_matrix_number

parse_matrix_next_row:
    addi s1, s1, 1     # advance past newline
    j parse_matrix_row

parse_matrix_done:
    mv a1, s2          # return number of rows in a1

    lw ra, 0(sp)
    lw s0, 4(sp)
    lw s1, 8(sp)
    lw s2, 12(sp)
    lw s3, 16(sp)
    lw s4, 20(sp)
    addi sp, sp, 24
    ret


# Converts the input tokens into their corresponding indices in the vocabulary.
# (in/out) a0: address of input indices vector to fill (int*)
# (out)    a1: size of input indices vector (number of tokens in input)
# (in)     a2: address to input buffer
# (in)     a3: address to vocabulary buffer

tokens_to_indices:
# (in/out) a0: address of the output matrix to fill (int*)
# (in)     a1: address of the vocabulary embeddings matrix (int*)
# (in)     a2: address of the input indices array (int*)
# (in)     a3: number of tokens in the input (int)

    addi sp, sp, -28
    sw ra,  0(sp)
    sw s0,  4(sp)    # output vector pointer (advances per token found)
    sw s1,  8(sp)    # pointer into INPUT_BUFFER (current char of input token)
    sw s2, 12(sp)    # pointer into VOCAB_BUFFER (current char of vocab token)
    sw s3, 16(sp)    # current vocab index (0-based)
    sw s4, 20(sp)    # number of input tokens found (return value)
    sw s5, 24(sp)    # saved start of current input token (for retry on mismatch)

    mv   s0, a0          # s0 = output vector base
    mv   s1, a2          # s1 = current position in INPUT_BUFFER
    mv   s2, a3          # s2 = start of VOCAB_BUFFER (reset for each input token)
    li   s3, 0           # vocab index = 0
    li   s4, 0           # tokens found = 0

tokens_to_indices_next_input_token:
    # Check if we reached end of input buffer
    lb   t0, 0(s1)
    beq  t0, zero, tokens_to_indices_done      # EOF

    # s1 points to the start of an input token
    # Save this position so we can retry with next vocab entry on mismatch
    mv   s5, s1                  # s5 = start of current input token

    # Reset vocab scan to beginning for this input token
    mv   t6, s2                  # reset t6 ao início do vocab buffer
    li   s3, 0                   # vocab index = 0

tokens_to_indices_try_vocab_token:
    # Compare input token (starting at s5) with vocab token (starting at t6)
    # Walk both char by char
    mv   s1, s5                  # reset input pointer to start of current input token
    mv   t5, t6                  # t5 = current vocab token start (saved for skip-to-next)

tokens_to_indices_compare_chars:
    lb   t0, 0(s1)               # char from input
    lb   t1, 0(t6)               # char from vocab

    # Check if input token ended
    li   t2, CONST_CHAR_NEWLINE
    beq  t0, t2, tokens_to_indices_check_vocab_end
    beq  t0, zero, tokens_to_indices_check_vocab_end

    # Input char is not a terminator, check if vocab ended (mismatch)
    beq  t1, t2, tokens_to_indices_mismatch    # vocab ended but input didn't

    # Neither ended: compare chars
    bne  t0, t1, tokens_to_indices_mismatch    # chars differ

    # Chars match: advance both and continue
    addi s1, s1, 1
    addi t6, t6, 1
    j    tokens_to_indices_compare_chars

tokens_to_indices_check_vocab_end:
    # Input ended: vocab must also end here for a match
    li   t2, CONST_CHAR_NEWLINE
    beq  t1, t2, tokens_to_indices_match
    j    tokens_to_indices_mismatch

tokens_to_indices_match:
    # Store vocab index s3 into output vector
    sw   s3, 0(s0)
    addi s0, s0, 4               # advance output pointer
    addi s4, s4, 1               # tokens found++

    # Advance s1 past the matched input token (skip to after its '\n')
tokens_to_indices_skip_input_newline:
    lb   t0, 0(s1)
    beq  t0, zero, tokens_to_indices_done      # EOF
    addi s1, s1, 1
    li   t2, CONST_CHAR_NEWLINE
    bne  t0, t2, tokens_to_indices_skip_input_newline
    # s1 now points to the first char of the next input token

    j    tokens_to_indices_next_input_token

tokens_to_indices_mismatch:
    # Advance t6 (vocab pointer) past the rest of this vocab token (skip to after '\n')
tokens_to_indices_skip_vocab_token:
    lb   t0, 0(t6)
    beq  t0, zero, tokens_to_indices_done      # EOF of vocab: token not found (shouldn't happen per spec)
    addi t6, t6, 1
    li   t2, CONST_CHAR_NEWLINE
    bne  t0, t2, tokens_to_indices_skip_vocab_token
    # t6 now points to start of next vocab token

    addi s3, s3, 1               # vocab index++
    j    tokens_to_indices_try_vocab_token      # try next vocab token

tokens_to_indices_done:
    mv   a1, s4                  # return number of tokens found

    lw ra,  0(sp)
    lw s0,  4(sp)
    lw s1,  8(sp)
    lw s2, 12(sp)
    lw s3, 16(sp)
    lw s4, 20(sp)
    lw s5, 24(sp)
    addi sp, sp, 28
    ret

build_input_embeddings_matrix:
# (in/out) a0: address of the output matrix to fill (int*)
# (in)     a1: address of the vocabulary embeddings matrix (int*)
# (in)     a2: address of the input indices array (int*)
# (in)     a3: number of tokens in the input (int)
# (in)     a4: address of the second matrix (int*)
# (in)     a5: #rows of the second matrix (int)
# (in)     a6: #columns of the second matrix (int)

    li t0, 0                  # Inicializa o contador do ciclo principal (i = 0)
build_input_embeddings_matrix_loop:
    beq t0, a3, build_input_embeddings_matrix_end      # Se i == número de tokens na frase, termina a função
    lw t1, 0(a2)              # CORREÇÃO: era 'tw', foi mudado para 't1'

    # A dimensão do embedding é fixada em CONST_DIMENSION = 4 (4 palavras por linha)
    # Cálculo do offset: offset = índice * 4 colunas * 4 bytes/inteiro = índice * 16
    li t2, 16                 # Tamanho de uma linha da matriz em bytes (16)
    mul t2, t1, t2            # t2 = offset em bytes para a linha correspondente
    add t2, a1, t2            # t2 = endereço exato da linha no vocabulário
    
    # Otimização: Cópias manuais em bloco
    lw t3, 0(t2)              
    sw t3, 0(a0)              
    lw t3, 4(t2)              
    sw t3, 4(a0)              
    lw t3, 8(t2)              
    sw t3, 8(a0)              
    lw t3, 12(t2)             
    sw t3, 12(a0)             

    addi a0, a0, 16           # Avança o ponteiro de saída para a próxima linha (16 bytes)
    addi a2, a2, 4            # Avança o ponteiro de índices para o próximo token
    addi t0, t0, 1            # Incrementa o contador do ciclo principal
    j build_input_embeddings_matrix_loop               
build_input_embeddings_matrix_end:
    ret

matrix_multiply:
# (in/out) a0: address of the output scores vector to fill (int*)
# (in)     a1: address of Q matrix (int*)
# (in)     a2: address of K matrix (int*)
# (in)     a3: #rows of Q and K (int)
# (in)     a4: #columns of Q and K (int)
# (in)     a5: target token index for which we want to compute the score (int)

li t0, 0                  # t0 = iterador i (índice da linha de A), inicia a 0
matrix_multiply_row_loop:
    beq t0, a2, matrix_multiply_end        # Se i alcançar as linhas totais de A, terminámos
    li t1, 0                  # t1 = iterador j (índice da coluna de B), inicia a 0
matrix_multiply_col_loop:
    beq t1, a6, matrix_multiply_next_row   # Se j alcançar as colunas de B, passamos à próxima linha de A

    li t3, 0                  # t3 = acumulador da multiplicação para a célula atual, inicia a 0
    li t2, 0                  # t2 = iterador k (índice interno partilhado), inicia a 0

    # Calcula endereço de memória base da linha i da matriz A
    # Posição A[i][0] = base_A + (i * colunas_A * 4)

    mul t4, t0, a3            # t4 = i * colunas_A
    slli t4, t4, 2            # t4 = multiplica por 4 bytes
    add t4, a1, t4            # t4 = endereço inicial para a linha i em A

    # Calcula endereço de memória base da coluna j da matriz B
    # Posição B[0][j] = base_B + (j * 4)

    slli t5, t1, 2            # t5 = j * 4 bytes
    add t5, a4, t5            # t5 = endereço inicial para a coluna j em B

    # Calcula o tamanho do salto (stride) para iterar B por coluna (Avançar de B[k][j] para B[k+1][j])
    # O salto é equivalente a pular o número total de colunas de B em bytes

    slli t6, a6, 2            # t6 = colunas_B * 4 bytes
matrix_multiply_k_loop:
    beq t2, a3, matrix_multiply_k_done             # Se k atingir as colunas_A, completámos o produto interno desta célula

    lw a7, 0(t4)                      # a7 = carrega A[i][k]
    lw a5, 0(t5)                      # a5 = carrega B[k][j] (podemos reutilizar a5 porque não precisamos dele aqui)
    mul a7, a7, a5                    # a7 = A[i][k] * B[k][j]
    add t3, t3, a7                    # Adiciona a multiplicação ao acumulador (t3 += a7)

    addi t4, t4, 4                    # Avança o ponteiro A horizontalmente para próxima coluna
    add t5, t5, t6                    # Avança o ponteiro B verticalmente para a próxima linha
    addi t2, t2, 1                    # Incrementa k++
    j matrix_multiply_k_loop                       # Volta à multiplicação
matrix_multiply_k_done:
    sw t3, 0(a0)                      # Guarda a soma da célula atual na matriz de saída
    addi a0, a0, 4                    # Avança o ponteiro principal de saída uma posição
    addi t1, t1, 1                    # Incrementa j++
    j matrix_multiply_col_loop                     # Reinicia para iterar a próxima coluna
matrix_multiply_next_row:
    addi t0, t0, 1                    # Incrementa i++
    j matrix_multiply_row_loop                     # Reinicia para iterar a próxima linha
matrix_multiply_end:
    ret                               # Retorna o controlo ao chamador

compute_scores:
# (out) a0: address of the selected vector (int*)
# (in)  a1: address of matrix (int*)
# (in)  a2: #rows (int)
# (in)  a3: #cols (int)
# (in)  a4: target row

# Preparação: Alocação de memória na Stack. A função dot modifica muitos registos (a0-a3, t0-t6).
    # Como tal, temos de usar registos "callee-saved" (s0-s4) salvando-os primeiro.
    addi sp, sp, -24                  # Aloca espaço para guardar 6 variáveis críticas (6 * 4 bytes)
    sw ra, 0(sp)                      # Registo de endereço de retorno obrigatório
    sw s0, 4(sp)                      # Backup registo s0
    sw s1, 8(sp)                      # Backup registo s1
    sw s2, 12(sp)                     # Backup registo s2
    sw s3, 16(sp)                     # Backup registo s3
    sw s4, 20(sp)                     # Backup registo s4

    mv s0, a0                         # s0 mantém o ponteiro móvel para popular o vetor de pontuação de saída
    mv s1, a2                         # s1 mantém o ponteiro móvel pela matriz K
    mv s2, a3                         # s2 iterador das linhas a processar
    mv s3, a4                         # s3 guarda permanentemente a dimensão (número de colunas)

    # Identificação do único vetor "query" requerido pela arquitetura: Q[posição_alvo]
    # base_vetor_Q = endereço_inicio_Q + (índice_alvo * colunas * 4 bytes)
    mul t0, a5, a4                    # Multiplica o índice pretendido por tamanho da linha
    slli t0, t0, 2                    # Multiplica por 4 para dar salto real de memória em bytes
    add s4, a1, t0                    # s4 passa a conter a morada absoluta inalterável para o vetor Q alvo

compute_scores_loop:
    beq s2, zero, compute_scores_end              # Verificação principal, se restarem zero linhas a processar: termina loop

    # Antes de cada execução da sub-função (dot), temos de alocar os seus argumentos
    mv a1, s4                         # A sub-função (dot) requer o Vetor 1 fixo em a1 (O nosso vetor Q alvo)
    mv a2, s1                         # A sub-função requer o Vetor 2 mutável em a2 (A linha iterativa de K)
    mv a3, s3                         # A sub-função requer que a3 contenha o seu comprimento

    jal ra, dot                           # Salto com ligação para calcular o produto interno.

    # O retorno de (dot) regressa no registo a1 e o registo a0 confirma o status. 
    sw a1, 0(s0)                      # Grava pontuação (calculada por 'dot') no vetor de pontuação final

    # Post-processamento e incrementação de ponteiros para preparar a próxima linha:
    addi s0, s0, 4                    # O registo de pontuação final tem de avançar para a próxima word (+4 Bytes)
    slli t0, s3, 2                    # Converte as colunas totais (em s3) para bytes (tamanho salto de K)
    add s1, s1, t0                    # Aplica o salto ao ponteiro temporário de memória da matriz K
    addi s2, s2, -1                   # Diminui as linhas ainda necessárias a verificar
    j compute_scores_loop                         # Reinicia para pontuar o próximo vetor com loop 'compute_scores_loop'

compute_scores_end:
    # Restauro rigoroso de todos os registos protegidos de stack pré-sub-função
    lw ra, 0(sp)
    lw s0, 4(sp)
    lw s1, 8(sp)
    lw s2, 12(sp)
    lw s3, 16(sp)
    lw s4, 20(sp)
    addi sp, sp, 24                   # Fecha quadro de stack libertando espaço
    ret                               # Retorna à thread de main do esqueleto

find_predicted_token:
    addi sp, sp, -4
    sw   ra, 0(sp)
find_predicted_token_loop:
    beq  t0, zero, found_predicted_token
    lb   t2, 0(t1)
    addi t1, t1, 1
    li   t3, CONST_CHAR_NEWLINE
    bne  t2, t3, find_predicted_token_loop
    addi t0, t0, -1
    j    find_predicted_token_loop

found_predicted_token:
    mv   a0, t1
    jal  ra, print_predicted_token
    lw   ra, 0(sp)
    addi sp, sp, 4
    ret

select_vector_in_matrix:
# (out) a0: index of the predicted token in the vocabulary (int)
# (in)  a0: address of target vector (int*)
# (in)  a1: vocabulary embeddings address (int*)
# (in)  a2: number of tokens in vocabulary (int)

    # endereço = base_matriz + (linha_alvo × #colunas × 4)
    # A matriz está em memória de forma linear, linha a linha
    mul  t0, a4, a3        # t0 = linha_alvo × #colunas (número de inteiros a saltar)
    slli t0, t0, 2         # t0 = t0 × 4 (converte de inteiros para bytes)
    add  a0, a1, t0        # a0 = endereço_base + offset = endereço da linha alvo
    ret

decide_next_token:
     # Guarda registos na pilha (vai chamar dot em loop, que destrói a1, a2)
    addi sp, sp, -28
    sw   ra,  0(sp)        # endereço de retorno
    sw   s0,  4(sp)        # s0 = endereço do vetor alvo (argumento a0)
    sw   s1,  8(sp)        # s1 = ponteiro para o embedding atual do vocabulário
    sw   s2, 12(sp)        # s2 = número total de tokens no vocabulário
    sw   s3, 16(sp)        # s3 = índice do token atual no loop (i)
    sw   s4, 20(sp)        # s4 = melhor score encontrado até agora
    sw   s5, 24(sp)        # s5 = índice do token com o melhor score

    mv   s0, a0            # salva o endereço do vetor alvo
    mv   s1, a1            # s1 aponta para vocab_embeddings[0]
    mv   s2, a2            # s2 = número de tokens no vocabulário

    # Inicializa com o score do token 0 para ter um valor de referência
    mv   a1, s0            # a1 = vetor alvo
    mv   a2, s1            # a2 = embedding do token 0
    li   a3, CONST_DIMENSION
    jal  ra, dot           # a1 = dot(vetor_alvo, vocab[0])
    mv   s4, a1            # s4 = melhor score = dot com token 0
    li   s5, 0             # melhor índice = 0

    # Avança s1 para vocab[1] e começa o loop em i = 1
    li   t0, CONST_DIMENSION
    slli t0, t0, 2         # t0 = DIMENSION × 4 bytes (tamanho de um embedding)
    add  s1, s1, t0        # s1 aponta agora para vocab[1]
    li   s3, 1             # i = 1

decide_next_token_loop:
    bge  s3, s2, decide_next_token_done   # se i >= num_vocab, termina loop

    mv   a1, s0            # a1 = vetor alvo (sempre o mesmo)
    mv   a2, s1            # a2 = embedding do token i
    li   a3, CONST_DIMENSION
    jal  ra, dot           # a1 = dot(vetor_alvo, vocab[i])

    ble  a1, s4, decide_next_token_no_update  # se score atual <= melhor, não atualiza
    mv   s4, a1            # novo melhor score
    mv   s5, s3            # novo melhor índice

decide_next_token_no_update:
    li   t0, CONST_DIMENSION
    slli t0, t0, 2         # t0 = DIMENSION × 4 bytes
    add  s1, s1, t0        # avança s1 para o próximo embedding (vocab[i+1])
    addi s3, s3, 1         # i++
    j    decide_next_token_loop

decide_next_token_done:
    mv   a0, s5            # a0 = índice do token mais semelhante (retorno)

    lw   ra,  0(sp)
    lw   s0,  4(sp)
    lw   s1,  8(sp)
    lw   s2, 12(sp)
    lw   s3, 16(sp)
    lw   s4, 20(sp)
    lw   s5, 24(sp)
    addi sp, sp, 28
    ret
end: j end

#############################################################################################################
# Dot product and argmax helper functions.
#############################################################################################################

# (in)  a1: address of first vector (int*)
# (in)  a2: address of second vector (int*)
# (in)  a3: length of the vectors (int)
# (out) a0: status code (0 for success, non-zero for error)
# (out) a1: dot product result (int)
dot:
    addi sp, sp, -4
    sw ra, 0(sp)                                    # Save return address on the stack
    # Initialize the result and the loop index.
    mv t0, zero                                     # t0 will hold the result (dot product)
    mv t1, zero                                     # t1 will be our loop index
    # if SIZE < 1, and jump to dot_end if that's the case.
    slti t2, a3, 1                                  # t2 = (SIZE < 1)
    beq t2, zero, dot_loop                          # If SIZE >= 1, we can proceed to the loop
    li a0, 50                                       # Set a0 to 50 to indicate an error (invalid size)
    j dot_end                                       # If SIZE < 1, jump to dot_end
dot_loop:
    beq t1, a3, dot_end_loop                        # If t1 == SIZE, we are done
    lw t2, 0(a1)                                    # Load A[t1] into t2
    lw t3, 0(a2)                                    # Load B[t1] into t3
    mul t4, t2, t3                                  # t4 = A[t1] * B[t1]
    # Check if the multiplication of A[t1] and B[t1] overflows
    mulh t5, t2, t3                                 # t5 = high 32 bits of A[t1] * B[t1] (signed)
    srai t6, t4, 31                                 # t6 = sign extension of low 32 bits (0 or -1)
    bne t5, t6, overflow                            # Overflow if high bits != sign extension of low bits
    mv t6, t0                                       # Store the current result in t6 for overflow checking
    add t0, t0, t4                                  # t0 += A[t1] * B[t1]

    # Check if the previous addition caused an overflow
    bgt t6, zero, check_positive_overflow           # If previous result was positive, check for positive overflow
    blt t6, zero, check_negative_overflow           # If previous result was negative, check for negative overflow
    j dot_continue_loop
check_positive_overflow:
    blt t4, zero, dot_continue_loop                 # If we added a negative number, we can't have a positive overflow
    blt t0, zero, overflow                          # If t0 < 0 after adding a positive number, we have an overflow
    j dot_continue_loop
check_negative_overflow:
    bgt t4, zero, dot_continue_loop                 # If we added a positive number, we can't have a negative overflow
    bgt t0, zero, overflow                          # If t0 > 0 after adding a negative number, we have an overflow
    j dot_continue_loop
dot_continue_loop:
    addi a1, a1, 4                                  # Move to the next element in A
    addi a2, a2, 4                                  # Move to the next element in B
    addi t1, t1, 1                                  # t1++
    j dot_loop                                      # Repeat the loop
dot_end_loop:
    li a0, 0                                        # Set a0 to 0 to indicate success
    mv a1, t0                                       # Move the result into a1 for return
    j dot_end                                       # Jump to the end of the function
overflow:
    li a0, 200                                      # Set a0 to 200 to indicate an overflow error
    j dot_end                                       # Jump to the end of the function
dot_end:
    lw ra, 0(sp)                                    # Restore return address
    addi sp, sp, 4                                  # Deallocate stack space
    ret                                             # Return to the caller

# (in)  a1: pointer to int array
# (in)  a2: array length
# (out) a0: status code
# (out) a1: index of the largest element
argmax:
    # Get the index of the maximum value in A, which is of size SIZE.
    # The result will be stored in a0.
    # If here's a draw, return the smallest index among the maximum values.
    addi sp, sp, -4
    sw ra, 0(sp)                                    # Save return address on the stack
    # Initialize the max value and the index of the max value.
    lw t0, 0(a1)                                    # t0 will hold the max value
    mv t1, zero                                     # t1 will hold the index of the max value
    mv t2, zero                                     # t2 will be our loop index
    # Error checking first: if SIZE < 1, we should return 50 to indicate an error.
    slti t3, a2, 1                                  # t3 = (SIZE < 1)
    beq t3, zero, argmax_loop                       # if SIZE >= 1, we can proceed to the loop
    li a0, 50                                       # set a0 to 50 to indicate an error (invalid size)
    j argmax_end                                    # if SIZE < 1, jump to argmax_end
argmax_loop:
    # The actual loop logic.
    beq t2, a2, argmax_end_loop                     # if t2 == SIZE, we are done
    lw t3, 0(a1)                                    # load A[t2] into t3
    ble t3, t0, argmax_next                         # if A[t2] <= max_value, skip to next
    mv t0, t3                                       # max_value = A[t2]
    mv t1, t2                                       # index_of_max = t2
argmax_next:
    addi a1, a1, 4                                  # move to the next element in A
    addi t2, t2, 1                                  # t2++
    j argmax_loop                                   # repeat the loop
argmax_end_loop:
    mv a1, t1                                       # move the index of the max value into a1 for return
    li a0, 0                                        # set a0 to 0 to indicate success
argmax_end:
    lw ra, 0(sp)                                    # Restore return address
    addi sp, sp, 4                                  # Deallocate stack space
    ret                                             # return to the caller

exit_with_code:
    li a7, CONST_SYSCALL_EXIT2
    ecall

#############################################################################################################
# Helper functions for printing and debugging.
#############################################################################################################

.data
PRINT_HEADER_VOCABULARY:    .string "=== Vocabulary ==="
PRINT_HEADER_INPUT:         .string "=== Input ==="
PRINT_HEADER_INPUT_INDICES: .string "=== Input Indices ==="
PRINT_HEADER_MATRIX:        .string "=== Matrix ==="
PRINT_HEADER_SCORES:        .string "=== Scores ==="
PRINT_HEADER_NEXT_TOKEN:    .string "=== Decision ==="
PRINT_VECTOR_LB:            .string "[ "
PRINT_VECTOR_RB:            .string "]"

.text
# Prints a null-terminated string followed by a newline.
# (in) a0: buffer to print (char*)
println:
    li a7, CONST_SYSCALL_PRINT_STRING
    ecall
    li a0, CONST_CHAR_NEWLINE
    li a7, CONST_SYSCALL_PRINT_CHAR
    ecall
    ret

# Prints the vocabulary buffer.
# (in) a0: address of the vocabulary buffer (char*)
print_vocabulary:
    addi sp, sp, -8
    sw ra, 0(sp)
    sw s0, 4(sp)
    mv s0, a0
    la a0, PRINT_HEADER_VOCABULARY
    jal println
    mv a0, s0
    jal println
    lw ra, 0(sp)
    lw s0, 4(sp)
    addi sp, sp, 8
    ret

# Prints the input buffer as a string.
# (in) a0: address of the input buffer (char*)
print_input:
    addi sp, sp, -8
    sw ra, 0(sp)
    sw s0, 4(sp)
    mv s0, a0
    la a0, PRINT_HEADER_INPUT
    jal println
    mv a0, s0
    jal println
    lw ra, 0(sp)
    lw s0, 4(sp)
    addi sp, sp, 8
    ret

# Prints the input indices vector.
# (in) a0: address of the input indices vector (int*)
# (in) a1: size of the input indices vector (int)
print_indices:
    addi sp, sp, -12
    sw ra, 0(sp)
    sw s0, 4(sp)
    sw s1, 8(sp)
    mv s0, a0
    mv s1, a1
    la a0, PRINT_HEADER_INPUT_INDICES
    jal println
    mv a0, s0
    mv a1, s1
    jal print_vector
    lw ra, 0(sp)
    lw s0, 4(sp)
    lw s1, 8(sp)
    addi sp, sp, 12
    ret

print_scores:
    addi sp, sp, -4
    sw ra, 0(sp)
    la a0, PRINT_HEADER_SCORES
    jal println
    la a0, SCORES_VECTOR
    lw a1, INPUT_TOTAL_TOKENS
    jal print_vector
    lw ra, 0(sp)
    addi sp, sp, 4
    ret

# a0: address of matrix to print (int*)
# a1: number of rows
# a2: number of columns
print_matrix:
    addi sp, sp, -24
    sw ra, 0(sp)                                    # return address
    sw s0, 4(sp)                                    # matrix pointer
    sw s1, 8(sp)                                    # row index
    sw s2, 12(sp)                                   # col index
    sw s3, 16(sp)                                   # number of rows
    sw s4, 20(sp)                                   # number of columns
    mv s0, a0                                       # s0 = pointer to matrix
    mv s3, a1                                       # s3 = number of rows
    mv s4, a2                                       # s4 = number of columns
    li s1, 0                                        # s1 = current row index
    la a0, PRINT_HEADER_MATRIX
    jal println
print_matrix_row_loop:
    beq s1, s3, print_matrix_done
    li s2, 0
print_matrix_col_loop:
    beq s2, s4, print_matrix_next_row
    lw a0, 0(s0)
    li a7, CONST_SYSCALL_PRINT_INT
    ecall
    addi s0, s0, 4
    addi s2, s2, 1
    li a0, CONST_CHAR_SPACE
    li a7, CONST_SYSCALL_PRINT_CHAR
    ecall
    j print_matrix_col_loop
print_matrix_next_row:
    li a0, CONST_CHAR_NEWLINE
    li a7, CONST_SYSCALL_PRINT_CHAR
    ecall
    addi s1, s1, 1
    j print_matrix_row_loop
print_matrix_done:
    lw ra, 0(sp)
    lw s0, 4(sp)
    lw s1, 8(sp)
    lw s2, 12(sp)
    lw s3, 16(sp)
    lw s4, 20(sp)
    addi sp, sp, 24
    ret

# a0: address of vector to print (int*)
# a1: number of elements (int)
print_vector:
    addi sp, sp, -8
    sw s0, 0(sp)
    sw s1, 4(sp)
    mv s0, a0                                       # s0 = pointer to vector
    mv s1, a1                                       # s1 = number of elements
    la a0, PRINT_VECTOR_LB                          # Print "[ "
    li a7, CONST_SYSCALL_PRINT_STRING
    ecall
print_vector_loop:
    beq s1, zero, print_vector_done
    lw a0, 0(s0)
    li a7, CONST_SYSCALL_PRINT_INT
    ecall
    li a0, CONST_CHAR_SPACE
    li a7, CONST_SYSCALL_PRINT_CHAR
    ecall
    addi s0, s0, 4
    addi s1, s1, -1
    j print_vector_loop
print_vector_done:
    la a0, PRINT_VECTOR_RB                          # Print "]"
    li a7, CONST_SYSCALL_PRINT_STRING
    ecall
    li a0, CONST_CHAR_NEWLINE
    li a7, CONST_SYSCALL_PRINT_CHAR
    ecall
    lw s0, 0(sp)
    lw s1, 4(sp)
    addi sp, sp, 8
    ret

# (in) a0: address of the predicted token (char*)
print_predicted_token:
    addi sp, sp, -8
    sw ra, 0(sp)
    sw s0, 4(sp)
    mv s0, a0
    la a0, PRINT_HEADER_NEXT_TOKEN
    jal println
    # s0 = start of target token, print it char by char until newline or null
print_predicted_token_char:
    lb t0, 0(s0)
    beq t0, zero, print_predicted_token_nl          # null terminator
    li t1, CONST_CHAR_NEWLINE
    beq t0, t1, print_predicted_token_nl            # newline terminator
    mv a0, t0
    li a7, CONST_SYSCALL_PRINT_CHAR
    ecall
    addi s0, s0, 1
    j print_predicted_token_char
print_predicted_token_nl:
    li a0, CONST_CHAR_NEWLINE
    li a7, CONST_SYSCALL_PRINT_CHAR
    ecall
    lw ra, 0(sp)
    lw s0, 4(sp)
    addi sp, sp, 8
    ret
