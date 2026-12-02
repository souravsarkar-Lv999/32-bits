// ============================================================================
// File: snake.c
// Description: Retro Snake Game for 32-Bit RISC-V Processor.
//              - Monochrome 64x32 Framebuffer
//              - White snake body (1) and border (1)
//              - Red apple / fruit (2)
//              - Black background (0)
//              - WSAD & Arrow Key Navigation
//              - Pure RV32I bare-metal code
// ============================================================================

typedef unsigned int   uint32_t;
typedef int            int32_t;

#define SCREEN_WIDTH   64
#define SCREEN_HEIGHT  32
#define MAX_SNAKE_LEN  32

#define COLOR_BLACK    0
#define COLOR_WHITE    1
#define COLOR_RED      2

#define INLINE static inline __attribute__((always_inline))

// Hardware Memory Map
#define FRAMEBUFFER_BASE  ((volatile uint32_t*)0x80000000)
#define BUTTONS_REG       (*(volatile uint32_t*)0x90000000)

// 4 Buttons: (btn_up, btn_down, btn_left, btn_right) = (1, 2, 4, 8)
#define BTN_UP    (1 << 0)
#define BTN_DOWN  (1 << 1)
#define BTN_LEFT  (1 << 2)
#define BTN_RIGHT (1 << 3)

typedef struct {
    int32_t x;
    int32_t y;
} Point;

// Global Game State
Point snake[MAX_SNAKE_LEN];
int32_t snake_length;
int32_t dir_x;
int32_t dir_y;
Point fruit;
int32_t game_over;
uint32_t rand_seed;
uint32_t prev_btns;

// ----------------------------------------------------------------------------
// Inlined Hardware Drawing
// ----------------------------------------------------------------------------

INLINE void draw_pixel(int32_t x, int32_t y, uint32_t color) {
    if (x >= 0 && x < SCREEN_WIDTH && y >= 0 && y < SCREEN_HEIGHT) {
        FRAMEBUFFER_BASE[y * SCREEN_WIDTH + x] = color;
    }
}

INLINE void clear_screen() {
    for (int32_t i = 0; i < SCREEN_WIDTH * SCREEN_HEIGHT; i++) {
        FRAMEBUFFER_BASE[i] = COLOR_BLACK;
    }
}

INLINE void draw_border() {
    for (int32_t x = 0; x < SCREEN_WIDTH; x++) {
        draw_pixel(x, 0, COLOR_WHITE);
        draw_pixel(x, SCREEN_HEIGHT - 1, COLOR_WHITE);
    }
    for (int32_t y = 0; y < SCREEN_HEIGHT; y++) {
        draw_pixel(0, y, COLOR_WHITE);
        draw_pixel(SCREEN_WIDTH - 1, y, COLOR_WHITE);
    }
}

INLINE uint32_t fast_rand() {
    rand_seed = (rand_seed * 1103515245 + 12345) & 0x7FFFFFFF;
    return rand_seed;
}

INLINE int32_t get_rand_in_range(int32_t min, int32_t max) {
    uint32_t r = (fast_rand() >> 16) & 0x1FF;
    int32_t span = max - min + 1;
    while (r >= (uint32_t)span) {
        r -= (uint32_t)span;
    }
    return min + (int32_t)r;
}

INLINE void spawn_fruit() {
    fruit.x = get_rand_in_range(3, SCREEN_WIDTH - 4);
    fruit.y = get_rand_in_range(3, SCREEN_HEIGHT - 4);
    // Draw Fruit as Red Apple
    draw_pixel(fruit.x, fruit.y, COLOR_RED);
}

INLINE void init_game() {
    clear_screen();
    draw_border();

    snake_length = 5;
    dir_x        = 1;
    dir_y        = 0;
    game_over    = 0;
    rand_seed    = 123456789;
    prev_btns    = 0;

    int32_t start_x = 20;
    int32_t start_y = 15;

    for (int32_t i = 0; i < snake_length; i++) {
        snake[i].x = start_x - i;
        snake[i].y = start_y;
        draw_pixel(snake[i].x, snake[i].y, COLOR_WHITE);
    }

    spawn_fruit();
}

INLINE void update_game() {
    uint32_t btns = BUTTONS_REG;

    // Freeze game on collision: wait for a fresh key press before restarting
    if (game_over) {
        if (btns != 0 && prev_btns == 0) {
            init_game();
            // Immediately apply the new direction key
            if (btns & BTN_UP)    { dir_x = 0;  dir_y = -1; }
            if (btns & BTN_DOWN)  { dir_x = 0;  dir_y = 1;  }
            if (btns & BTN_LEFT)  { dir_x = -1; dir_y = 0;  }
            if (btns & BTN_RIGHT) { dir_x = 1;  dir_y = 0;  }
        }
        prev_btns = btns;
        return;
    }

    // Direction changes via 4 buttons (W, S, A, D)
    if ((btns & BTN_UP)    && (dir_y != 1))  { dir_x = 0;  dir_y = -1; }
    if ((btns & BTN_DOWN)  && (dir_y != -1)) { dir_x = 0;  dir_y = 1;  }
    if ((btns & BTN_LEFT)  && (dir_x != 1))  { dir_x = -1; dir_y = 0;  }
    if ((btns & BTN_RIGHT) && (dir_x != -1)) { dir_x = 1;  dir_y = 0;  }

    Point new_head;
    new_head.x = snake[0].x + dir_x;
    new_head.y = snake[0].y + dir_y;

    // Wall Collision: Stop and freeze
    if (new_head.x <= 0 || new_head.x >= SCREEN_WIDTH - 1 ||
        new_head.y <= 0 || new_head.y >= SCREEN_HEIGHT - 1) {
        game_over = 1;
        prev_btns = btns;
        return;
    }

    // Self Collision: Stop and freeze
    for (int32_t i = 0; i < snake_length; i++) {
        if (new_head.x == snake[i].x && new_head.y == snake[i].y) {
            game_over = 1;
            prev_btns = btns;
            return;
        }
    }

    // Fruit Eating
    if (new_head.x == fruit.x && new_head.y == fruit.y) {
        if (snake_length < MAX_SNAKE_LEN) {
            snake_length++;
        }
        spawn_fruit();
    } else {
        // Clear tail pixel
        draw_pixel(snake[snake_length - 1].x, snake[snake_length - 1].y, COLOR_BLACK);
    }

    // Shift body segments
    for (int32_t i = snake_length - 1; i > 0; i--) {
        snake[i].x = snake[i - 1].x;
        snake[i].y = snake[i - 1].y;
    }
    snake[0].x = new_head.x;
    snake[0].y = new_head.y;

    // Draw new head
    draw_pixel(snake[0].x, snake[0].y, COLOR_WHITE);

    prev_btns = btns;
}

// ----------------------------------------------------------------------------
// Processor Entry Point (PC = 0x00000000)
// ----------------------------------------------------------------------------
void main_game();

__attribute__((naked)) void _start() {
    __asm__ volatile (
        "lui sp, 0x4\n\t"
        "addi sp, sp, -16\n\t"
        "j main_game\n\t"
    );
}

void main_game() {
    init_game();

    while (1) {
        update_game();
        // Delay loop for simulation speed
        for (volatile int32_t d = 0; d < 3000; d++);
    }
}
