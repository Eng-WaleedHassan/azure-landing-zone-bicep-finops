param budgetName string = 'budget-prod-monthly'
param budgetAmount int = 2500
param startDate string = '2024-12-01'
param contactEmails array

resource rgLock 'Microsoft.Authorization/locks@2020-05-01' = {
  name: 'lock-prevent-accidental-delete'
  properties: {
    level: 'CanNotDelete'
    notes: 'Protects production infrastructure from accidental deletion.'
  }
}

resource monthlyBudget 'Microsoft.Consumption/budgets@2023-11-01' = {
  name: budgetName
  properties: {
    category: 'Cost'
    amount: budgetAmount
    timeGrain: 'Monthly'
    timePeriod: {
      startDate: startDate
    }
    notifications: {
      Actual80Percent: {
        enabled: true
        operator: 'GreaterThan'
        threshold: 80
        contactEmails: contactEmails
        thresholdType: 'Actual'
      }
      Forecasted100Percent: {
        enabled: true
        operator: 'GreaterThan'
        threshold: 100
        contactEmails: contactEmails
        thresholdType: 'Forecasted'
      }
    }
  }
}
