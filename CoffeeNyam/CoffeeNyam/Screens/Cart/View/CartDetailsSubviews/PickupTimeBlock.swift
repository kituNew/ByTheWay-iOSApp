//
//  PickupTimeBlock.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 21.03.2026.
//

import SwiftUI

struct PickupTimeBlock: View {
    let cookingMinutes: Int
    @Binding var selectedPickupDate: Date?

    @State private var isExpanded = false
    @State private var options: [PickupTimeOption] = []
    @State private var selectedOption: PickupTimeOption?

    var body: some View {
        DisclosureSwitcher(
            icon: "clock",
            title: selectedOption?.titleForCollapsedState ?? "Выбрать время",
            isEnabled: true,
            isExpanded: $isExpanded
        ) {
            Group {
                if let _ = selectedOption, !options.isEmpty {
                    Picker("", selection: $selectedOption) {
                        ForEach(options) { option in
                            Text(option.titleForRow)
                                .font(.system(size: 24, weight: .medium))
                                .tag(option)
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(height: 180)
                    .clipped()
                } else {
                    Text("На сегодня доступного времени уже нет")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 18)
                        .padding(.bottom, 18)
                }
            }
        }
        .onAppear {
            refreshOptions()
        }
        .onChange(of: isExpanded) {
            if !isExpanded {
                selectedPickupDate = selectedOption?.date
                
                withAnimation(.easeInOut(duration: 0.18)) {
                    isExpanded = false
                }
            }
            
            
            if isExpanded {
                refreshOptions()
            }
        }
    }

    private func refreshOptions() {
        let newOptions = makeOptions(cookingMinutes: cookingMinutes)
        options = newOptions

        guard !newOptions.isEmpty else {
            selectedOption = nil
            selectedPickupDate = nil
            return
        }

        if let selectedPickupDate {
            if let matched = newOptions.first(where: {
                Calendar.current.isDate($0.date, equalTo: selectedPickupDate, toGranularity: .minute)
            }) {
                selectedOption = matched
                return
            }
        }

        selectedOption = newOptions.first
    }
    
    
    // formatters funcs
    
    
    private func makeOptions(
        now: Date = Date(),
        cookingMinutes: Int,
        calendar: Calendar = .current,
        timeToClose: Int = 23
    ) -> [PickupTimeOption] {

        guard
            let earliestReadyTime = calendar.date(byAdding: .minute, value: cookingMinutes, to: now),
            let endOfDay = calendar.date(bySettingHour: timeToClose, minute: 0, second: 0, of: now)
        else {
            return []
        }

        guard earliestReadyTime <= endOfDay else {
            return []
        }

        var result: [PickupTimeOption] = [
            PickupTimeOption(kind: .asap, date: earliestReadyTime)
        ]

        var roundedSlot = roundUpToNextHalfHour(earliestReadyTime, calendar: calendar)

        while roundedSlot <= endOfDay {
            if !calendar.isDate(roundedSlot, equalTo: earliestReadyTime, toGranularity: .minute) {
                result.append(
                    PickupTimeOption(kind: .scheduled, date: roundedSlot)
                )
            }

            guard let next = calendar.date(byAdding: .minute, value: 30, to: roundedSlot) else {
                break
            }
            roundedSlot = next
        }

        return result
    }

    private func roundUpToNextHalfHour(_ date: Date, calendar: Calendar) -> Date {
        let minute = calendar.component(.minute, from: date)
        let second = calendar.component(.second, from: date)

        var components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        components.second = 0

        if minute % 30 == 0, second == 0 {
            return calendar.date(from: components) ?? date
        }

        let nextMinuteMark = minute < 30 ? 30 : 60
        components.minute = nextMinuteMark == 60 ? 0 : 30

        var rounded = calendar.date(from: components) ?? date

        if nextMinuteMark == 60 {
            rounded = calendar.date(byAdding: .hour, value: 1, to: rounded) ?? rounded
        }

        return rounded
    }
}

