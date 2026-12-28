import Foundation
import SwiftUI

struct WeatherSheet: View {
    @Environment(AppModel.self) private var model

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                SheetHeader(eyebrow: "WEATHER · 校园天气", title: "今天的天色")

                if let weather = model.weather {
                    hero(weather)

                    LazyVGrid(columns: columns, spacing: 12) {
                        MetricTile(symbol: "humidity.fill", title: "湿度", value: "\(weather.humidity)%")
                        MetricTile(
                            symbol: "wind",
                            title: "风速 · \(weather.windDirectionLabel)风",
                            value: String(format: "%.1f km/h", weather.windSpeed)
                        )
                        MetricTile(symbol: "sun.max.fill", title: "紫外线指数", value: String(format: "%.1f", weather.uvIndex))
                        MetricTile(symbol: "sunrise.fill", title: "日出", value: weather.sunrise)
                        MetricTile(symbol: "sunset.fill", title: "日落", value: weather.sunset)
                        MetricTile(symbol: "gauge.with.dots.needle.33percent", title: "气压", value: "\(Int(weather.pressure.rounded())) hPa")
                        MetricTile(symbol: "cloud.fill", title: "云量", value: "\(weather.cloudCover)%")
                        MetricTile(
                            symbol: "umbrella.fill",
                            title: "降水概率",
                            value: "\(weather.precipitationProbability)% · \(String(format: "%.1f", weather.precipitation)) mm"
                        )
                    }

                    if let error = model.weatherError {
                        Text("刷新失败：\(error)")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(.secondary)
                    }

                    HStack {
                        Text("更新于 \(DateSupport.dateTime(weather.updatedAt))")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(.secondary)
                        Spacer()
                        Button {
                            Task { await model.refreshWeather() }
                        } label: {
                            Label(model.weatherLoading ? "刷新中" : "刷新天气", systemImage: "arrow.clockwise")
                        }
                        .buttonStyle(.glass)
                        .disabled(model.weatherLoading)
                    }
                } else if model.weatherLoading {
                    VStack(spacing: 12) {
                        ProgressView()
                            .controlSize(.regular)
                        Text("正在获取天气…")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 70)
                } else {
                    EmptyStateCard(
                        symbol: "cloud.sun.fill",
                        title: "天气还没更新",
                        message: model.weatherError ?? "检查网络后刷新一下，天气会显示在这里。"
                    )
                    Button {
                        Task { await model.refreshWeather() }
                    } label: {
                        Label("刷新天气", systemImage: "arrow.clockwise")
                    }
                    .buttonStyle(.glassProminent)
                    .tint(model.palette.primary)
                    .foregroundStyle(model.palette.onPrimary)
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(20)
            .padding(.top, 8)
            .padding(.bottom, 36)
        }
        .scrollIndicators(.hidden)
        .task {
            if model.weather == nil && !model.weatherLoading {
                await model.refreshWeather()
            }
        }
    }

    private func hero(_ weather: WeatherSnapshot) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(DateSupport.monthDay(Date())) · \(DateSupport.weekday(Date()))")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundStyle(.secondary)

                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text("\(weather.temperature)")
                            .font(.system(size: 70, weight: .bold, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(.appInk)
                            .contentTransition(.numericText())
                        Text("°")
                            .font(.system(size: 30, weight: .semibold, design: .rounded))
                            .foregroundStyle(model.palette.primary)
                    }

                    Text("\(weather.label) · 体感 \(weather.apparent)°")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundStyle(.appInk)
                }

                Spacer(minLength: 8)

                Image(systemName: weather.symbol)
                    .symbolRenderingMode(.hierarchical)
                    .font(.system(size: 52, weight: .medium))
                    .foregroundStyle(model.palette.primary)
                    .padding(.top, 14)
            }

            HStack(spacing: 8) {
                InfoChip(symbol: "arrow.up", text: "最高 \(weather.high)°", tint: model.palette.primary)
                InfoChip(symbol: "arrow.down", text: "最低 \(weather.low)°", tint: model.palette.secondary)
                InfoChip(symbol: "thermometer.medium", text: "体感 \(weather.apparent)°")
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(radius: 32, tint: model.palette.primary.opacity(0.08))
    }
}
