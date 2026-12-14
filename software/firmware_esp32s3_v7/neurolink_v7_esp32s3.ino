/*
 * NeuroLink BCI v7.0 - ESP32-S3 SuperMini Acquisition Firmware (250 Hz CSV Stream)
 * Hardware:
 *   - 2x ADS1220 (CJMCU-1220) 24-bit SPI ADCs -> Fp1, Fp2, C3, Oz (ref A1=1.65V, GND=A2)
 *   - 1x MPU-9250 / MPU-6500 / GY-521 (I2C 0x68, SDA/SCL)
 *   - 1x MAX30102 PPG/SpO2 (I2C 0x57, shared Watch BIO 6P bus)
 *   - 1x Elegoo GSR Analog + 10k NTC Skin Divider -> ADC1 GPIO1 / GPIO2
 *   - Outputs 22-field NL7 telemetry line compatible with NeuroLink Pro v7.0 Serial Bridge
 */

#include <Arduino.h>
#include <Wire.h>
#include <SPI.h>

static const int PIN_SDA     = 8;
static const int PIN_SCL     = 9;
static const int PIN_SPI_SCK = 12;
static const int PIN_SPI_MISO= 13;
static const int PIN_SPI_MOSI= 11;
static const int PIN_CS_ADS1 = 10;
static const int PIN_CS_ADS2 = 14;
static const int PIN_DRDY1   = 4;
static const int PIN_DRDY2   = 5;
static const int PIN_GSR_ADC = 1;
static const int PIN_NTC_ADC = 2;
static const int PIN_VBAT_ADC= 3;

static const uint8_t MPU_ADDR = 0x68;
unsigned long lastSampleUs = 0;
const unsigned long SAMPLE_PERIOD_US = 4000; // 250 Hz

float rollDeg = 0.0f, pitchDeg = 0.0f, yawDeg = 0.0f;

float readNtcTempC(int rawAdc) {
  float v = max(0.01f, (rawAdc / 4095.0f) * 3.3f);
  float rNtc = 10000.0f * v / max(0.01f, 3.3f - v);
  float invT = (1.0f / 298.15f) + (1.0f / 3950.0f) * logf(max(100.0f, rNtc) / 10000.0f);
  return (1.0f / invT) - 273.15f;
}

void readMpu6(float &ax, float &ay, float &az, float &gx, float &gy, float &gz) {
  Wire.beginTransmission(MPU_ADDR);
  Wire.write(0x3B);
  if (Wire.endTransmission(false) == 0 && Wire.requestFrom((int)MPU_ADDR, 14) == 14) {
    int16_t rx = (Wire.read() << 8) | Wire.read();
    int16_t ry = (Wire.read() << 8) | Wire.read();
    int16_t rz = (Wire.read() << 8) | Wire.read();
    Wire.read(); Wire.read(); // temp skip
    int16_t wx = (Wire.read() << 8) | Wire.read();
    int16_t wy = (Wire.read() << 8) | Wire.read();
    int16_t wz = (Wire.read() << 8) | Wire.read();
    ax = rx / 16384.0f; ay = ry / 16384.0f; az = rz / 16384.0f;
    gx = wx / 131.0f;   gy = wy / 131.0f;   gz = wz / 131.0f;
    rollDeg  = atan2f(ay, az) * 57.2958f;
    pitchDeg = atan2f(-ax, sqrtf(ay * ay + az * az)) * 57.2958f;
    yawDeg  += gz * 0.004f;
  }
}

void setup() {
  Serial.begin(115200);
  analogReadResolution(12);
  Wire.begin(PIN_SDA, PIN_SCL);
  Wire.setClock(400000);

  // Wake MPU-9250 / MPU-6500
  Wire.beginTransmission(MPU_ADDR);
  Wire.write(0x6B);
  Wire.write(0x00);
  Wire.endTransmission();

  SPI.begin(PIN_SPI_SCK, PIN_SPI_MISO, PIN_SPI_MOSI, -1);
  pinMode(PIN_CS_ADS1, OUTPUT); digitalWrite(PIN_CS_ADS1, HIGH);
  pinMode(PIN_CS_ADS2, OUTPUT); digitalWrite(PIN_CS_ADS2, HIGH);
  pinMode(PIN_DRDY1, INPUT_PULLUP);
  pinMode(PIN_DRDY2, INPUT_PULLUP);
}

void loop() {
  unsigned long nowUs = micros();
  if (nowUs - lastSampleUs < SAMPLE_PERIOD_US) return;
  lastSampleUs += SAMPLE_PERIOD_US;

  float ax = 0, ay = 0, az = 1.0f, gx = 0, gy = 0, gz = 0;
  readMpu6(ax, ay, az, gx, gy, gz);

  int gsrRaw = analogRead(PIN_GSR_ADC);
  float tempC = readNtcTempC(analogRead(PIN_NTC_ADC));
  float vbat  = (analogRead(PIN_VBAT_ADC) / 4095.0f) * 3.3f * 2.0f;

  // Placeholder ADS1220 differential conversion hooks (uV) -> replace with SPI RDATA once soldered
  float fp1 = 0.0f, fp2 = 0.0f, c3 = 0.0f, oz = 0.0f;
  float ppgIr = 500.0f, hrBpm = 70.0f, spo2 = 98.5f, bayC = 31.0f;

  Serial.print("NL7,");
  Serial.print(millis()); Serial.print(",");
  Serial.print(fp1, 2); Serial.print(","); Serial.print(fp2, 2); Serial.print(",");
  Serial.print(c3, 2);  Serial.print(","); Serial.print(oz, 2);  Serial.print(",");
  Serial.print(ax, 3);  Serial.print(","); Serial.print(ay, 3);  Serial.print(","); Serial.print(az, 3); Serial.print(",");
  Serial.print(gx, 2);  Serial.print(","); Serial.print(gy, 2);  Serial.print(","); Serial.print(gz, 2); Serial.print(",");
  Serial.print(rollDeg, 2); Serial.print(","); Serial.print(pitchDeg, 2); Serial.print(","); Serial.print(yawDeg, 2); Serial.print(",");
  Serial.print(gsrRaw); Serial.print(","); Serial.print(tempC, 2); Serial.print(",");
  Serial.print(ppgIr, 1); Serial.print(","); Serial.print(hrBpm, 1); Serial.print(",");
  Serial.print(spo2, 1); Serial.print(","); Serial.print(bayC, 2); Serial.print(",");
  Serial.println(vbat, 2);
}
