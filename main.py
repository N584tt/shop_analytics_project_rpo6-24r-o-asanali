import pandas as pd
from sqlalchemy import create_engine
import matplotlib.pyplot as plt

# Database connection URL
db_url = 'postgresql+psycopg2://postgres:N584@localhost:5432/shop_analytics_db'

# создание движка подкючения к базе данных
engine = create_engine(db_url)

# дата и сумма продаж для динамики
query = """
    SELECT sale_date, total_amount
    FROM sales
    ORDER BY sale_date ASC;
"""

# pd.read_sql(query, engine) выполняет запрос и возвращает датафрейм
df = pd.read_sql(query, engine)

# проверка колонки с датой на правильность датафрейм
df['sale_date'] = pd.to_datetime(df['sale_date'])

# для динамики в пандас правильность индекса
df.set_index('sale_date', inplace=True)


# Динамика 1 Ежедневная выручка
# Метод resample('D') позволяет группировать данные по определенному периоду времени, в данном случае 'D' означает ежедневную группировку. W - неделя , M - месяц
# sum() суммирует чеки за этот день
# а fillna(0) заменяет пропущенные значения на 0 чтобы график не рвался в местах, где нет данных о продажах.

daily_sales = df['total_amount'].resample('D').sum().fillna(0)

print("--- 1. Ежедневная выручка (последние 5 дней) ---")
print(daily_sales.tail(5))
print("\n")


#  --- ДИНАМИКА 2 Накопительная выручка Cumulative Sum
#  Метод cumsum() вычисляет накопительную сумму, то есть для каждой даты он будет показывать общую сумму продаж от начала периода до этой даты. Это позволяет увидеть, как общая выручка накапливается со временем.
# Для отслеживания роста выручки
cumulative_sales = daily_sales.cumsum()

print("--- 2. Накопительная выручка (последние 5 дней) ---")
print(cumulative_sales.tail(5))
print("\n")



# --- Динамика 3 Скользящаяя средняя за 7 дней Rolling Average
# Метод rolling(window=7) создает скользящее окно размером 7 дней, 
# mean() вычисляет среднее значение в этом окне. 
# Убирает шум выходных дней и показывает рельный тренд продаж
rolling_avg = daily_sales.rolling(window=7).mean().fillna(0)

print("--- 3. Скользящая средняя за 7 дней (последние 5 дней) ---")
print(rolling_avg.tail(5))
print("\n")


#  5 Сборка данных в единый датафрейм для экспорта
#собираем 3 динамики в один датафрейм для удобства экспорта и анализа
analytics_df = pd.DataFrame({
    'Дневная выручка': daily_sales,
    'Накопительная итог': cumulative_sales,
    'Тренд (7 дней)': rolling_avg
})

# Округление до 2 знаков для удобства чтения
analytics_df = analytics_df.round(2)

print("--- Итоговая таблица Динамики (фрагмент) ---")
print(analytics_df.tail(10))



fig, (ax1, ax2) = plt.subplots(2, 1, figsize=(12, 8), sharex=True)

# Верхний график
ax1.bar(daily_sales.index, daily_sales.values, label='Дневная выручка', color='skyblue')
ax1.plot(rolling_avg.index, rolling_avg.values, label='Тренд (7 дней)', color='orange', linewidth=2)
ax1.set_title('Ежедневная выручка и тренд')
ax1.set_ylabel('Сумма продаж')
ax1.legend()

# Нижний график
ax2.plot(cumulative_sales.index, cumulative_sales.values, label='Накопительный итог', color='green')
ax2.fill_between(cumulative_sales.index, cumulative_sales.values, color='lightgreen', alpha=0.5)
ax2.set_title('Накопительная выручка')
ax2.set_xlabel('Дата')
ax2.set_ylabel('Сумма продаж')
ax2.legend()

fig.suptitle('Dashboard продаж', fontsize=16)
plt.tight_layout(rect=[0, 0, 1, 0.96])

# Сохранение и показ
plt.savefig('dashboard.png', dpi=300)
plt.show()