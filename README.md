# Virtual FTMS Bike v3 — bridge experimental
Android Flutter/Kotlin: recebe Indoor Bike Data (1826/2AD2) por BLE e anuncia FTMS virtual. Apenas a potência é multiplicada; cadência e velocidade mantêm as unidades originais. Sem potência recente (4 s) ou cadência zero transmite zero watts. Não é um potenciómetro calibrado.

## Instalação
Copiar todo o conteúdo para um ramo do GitHub, incluindo .github. Em Actions > Build Android APK > Run workflow selecionar o ramo. Descarregar virtual-ftms-bike-debug-apk e instalar o APK. O workflow gera o scaffold Flutter.

## Teste
1. Fechar Kinomap/MyWhoosh e outras ligações à DrumFit. Ligar a bicicleta.
2. No POCO abrir a bridge, procurar dispositivos, autorizar Bluetooth e repetir a pesquisa se necessário. Selecionar a DrumFit e iniciar.
3. Pedalar, verificar potência, cadência e velocidade originais. No tablet procurar Virtual FTMS Bike (FTMS) e ligar Polar diretamente ao tablet.
4. Começar com ×1, testar ×1,5 e ×2 em treino individual. Confirmar que apenas watts mudam. Parar de pedalar e confirmar zero watts. Desligar a bicicleta e testar reconexão.
5. Se falhar, copiar diagnóstico BLE. Manter app aberta e ecrã ligado; não existe serviço em primeiro plano. O código pressupõe FTMS padrão na DrumFit; protocolo proprietário não suportado. O servidor virtual conserva o comportamento de controlo básico da versão anterior, não controla resistência. O nome Bluetooth do telefone pode ser alterado pelo servidor existente.

Não usar potência modificada em competições nem para cálculo de carga real. Compilação Android e compatibilidade física ainda não verificadas.
