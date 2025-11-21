; Пример простого веб-сервера на NASM для Linux
; Скомпилировать и собрать:
; nasm -f elf64 server.asm -o server.o
; ld server.o -o server

section .data
    ; Сообщения
    msg_http_ok db 'HTTP/1.1 200 OK', 13, 10, 'Content-Type: text/html', 13, 10, 'Content-Length: 51', 13, 10, 13, 10
    msg_html    db '<html><body><a><img itemprop="image" src=/"https://4kwallpapers.com/images/walls/thumbs_3t/19855.jpg" height="720" width="1280"/></a></body></html>'

    ; Параметры сокета
    listen_port equ 8080
    buffer_size equ 1024

section .bss
    ; Буферы для приема и отправки данных
    client_addr resb 16
    buffer resb buffer_size

section .text
    global _start

_start:
    ; Создание сокета
    ; syscall: socket(AF_INET, SOCK_STREAM, 0)
    mov rax, 41 ; sys_socket
    mov rdi, 2  ; AF_INET
    mov rsi, 1  ; SOCK_STREAM
    mov rdx, 0  ; 0
    syscall

    mov r15, rax ; Сохраняем дескриптор сокета

    ; Привязка сокета к адресу
    ; syscall: bind(socket_fd, &addr, sizeof(addr))
    mov rax, 49 ; sys_bind
    mov rdi, r15 ; socket_fd
    mov rsi, client_addr ; Структура addr
    mov rdx, 16 ; sizeof(addr)

    ; Структура sock_addr для bind:
    ; - 2 байта: семейство адресов (AF_INET)
    ; - 2 байта: порт (listen_port)
    ; - 4 байта: IP-адрес (0.0.0.0)
    ; - 8 байт: зарезервировано
    mov word [client_addr], 2      ; AF_INET (2)
    mov word [client_addr + 2], listen_port ; Порт 8080
    mov dword [client_addr + 4], 0  ; 0.0.0.0

    syscall

    ; Прослушивание входящих соединений
    ; syscall: listen(socket_fd, backlog)
    mov rax, 50 ; sys_listen
    mov rdi, r15 ; socket_fd
    mov rsi, 5  ; backlog
    syscall

listen_loop:
    ; Принятие входящего соединения
    ; syscall: accept(socket_fd, &addr, &addrlen)
    mov rax, 43 ; sys_accept
    mov rdi, r15 ; socket_fd
    mov rsi, client_addr ; Структура addr
    mov rdx, 16 ; sizeof(addr)
    syscall

    mov r12, rax ; Сохраняем дескриптор клиентского сокета

    ; Чтение запроса от клиента (в данном примере мы его игнорируем)
    ; syscall: read(fd, buf, count)
    mov rax, 0  ; sys_read
    mov rdi, r12 ; client_fd
    mov rsi, buffer ; буфер
    mov rdx, buffer_size ; count
    syscall

    ; Отправка HTTP-ответа
    ; syscall: write(fd, buf, count)
    mov rax, 1  ; sys_write
    mov rdi, r12 ; client_fd
    mov rsi, msg_http_ok
    mov rdx, 51 ; Длина заголовка
    syscall

    ; Отправка HTML-содержимого
    mov rax, 1
    mov rdi, r12
    mov rsi, msg_html
    mov rdx, 51 ; Длина HTML
    syscall

    ; Закрытие клиентского сокета
    ; syscall: close(fd)
    mov rax, 3  ;

