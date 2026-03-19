import pandas as pd
import sys

df = pd.read_excel(r'C:\Users\ZhuanZ1\AppData\Local\Temp\openclaw\bot-resource-1773885613788-0757c96e-973a-4dec-bae5-ca9e69bf8857.xlsx')
pd.set_option('display.max_columns', None)
pd.set_option('display.width', None)
print(df.to_string())
sys.stdout.flush()
