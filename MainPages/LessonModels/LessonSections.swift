import Foundation

let lessonSectionsData: [LessonSection] = [
        LessonSection(
            title: NSLocalizedString("Introduction_Market", comment: ""),
            lessons: [
                Lesson(
                    title: NSLocalizedString("Stock_Market", comment: ""),
                    identifier: "1",
                    isAdvanced: false
                ),
            ]
        ),
        
        LessonSection(
            title: NSLocalizedString("Basic_principles", comment: ""),
            lessons: [
                Lesson(
                    title: NSLocalizedString("Stocks", comment: ""),
                    identifier: "2",
                    isAdvanced: false
                ),
                Lesson(
                    title: NSLocalizedString("Stock_exchange", comment: ""),
                    identifier: "3",
                    isAdvanced: false
                ),
                Lesson( 
                    title: NSLocalizedString("Indexes", comment: ""),
                    identifier: "",
                    isAdvanced: false
                ),
                Lesson(
                    title: NSLocalizedString("Brokers_platforms", comment: ""),
                    identifier: "",
                    isAdvanced: false
                ),
                Lesson(
                    title: NSLocalizedString("Dividends", comment: ""),
                    identifier: "",
                    isAdvanced: false
                ),
                Lesson(
                    title: NSLocalizedString("Stock_Participants", comment: ""),
                    identifier: "",
                    isAdvanced: false
                ),
                Lesson(
                    title: NSLocalizedString("Market_makers", comment: ""),
                    identifier: "",
                    isAdvanced: false
                ),
                Lesson(
                    title: NSLocalizedString("Cap_Companies", comment: ""),
                    identifier: "",
                    isAdvanced: false
                ),
                Lesson(
                    title: NSLocalizedString("Stock_Market_Trading_Tools", comment: ""),
                    identifier: "",
                    isAdvanced: false
                ),
            ]
        ),
        
        LessonSection(
            title: NSLocalizedString("Understanding_Stocks", comment: ""),
            lessons: [
                Lesson(
                    title: NSLocalizedString("Stock_Basics", comment: ""),
                    identifier: "",
                    isAdvanced: false
                ),
                Lesson(
                    title: NSLocalizedString("How_to_Buy_and_Sell_Stocks", comment: ""),
                    identifier: "",
                    isAdvanced: false
                ),
                Lesson(
                    title: NSLocalizedString("Technical_Part", comment: ""),
                    identifier: "",
                    isAdvanced: false
                ),
                Lesson(
                    title: NSLocalizedString("Long_Short", comment: ""),
                    identifier: "",
                    isAdvanced: false
                ),
                Lesson(
                    title: NSLocalizedString("Margin_Trading", comment: ""),
                    identifier: "",
                    isAdvanced: false
                ),
                Lesson(
                    title: NSLocalizedString("Term_Trading", comment: ""),
                    identifier: "",
                    isAdvanced: false
                ),
                Lesson(
                    title: NSLocalizedString("Stop_Loss", comment: ""),
                    identifier: "",
                    isAdvanced: false
                ),
                Lesson(
                    title: NSLocalizedString("IPO", comment: ""),
                    identifier: "",
                    isAdvanced: false
                ),
                Lesson(
                    title: NSLocalizedString("Technical_analysis", comment: ""),
                    identifier: "",
                    isAdvanced: false
                ),
                Lesson(
                    title: NSLocalizedString("Fundamental_Analysis", comment: ""),
                    identifier: "",
                    isAdvanced: false
                ),
            ]
        ),
        
        LessonSection(
            title: NSLocalizedString("Stock_Strategies", comment: ""),
            lessons: [
                Lesson(
                    title: NSLocalizedString("Long_Term_Investments", comment: ""),
                    identifier: "",
                    isAdvanced: false
                ),
                Lesson(
                    title: NSLocalizedString("Swing_Day", comment: ""),
                    identifier: "",
                    isAdvanced: false
                ),
                Lesson(
                    title: NSLocalizedString("Speculative_Strategies", comment: ""),
                    identifier: "",
                    isAdvanced: false
                ),
            ]
        ),
        
        LessonSection(
            title: NSLocalizedString("Introduction_Options", comment: ""),
            lessons: [
                Lesson(
                    title: NSLocalizedString("Options_Basics", comment: ""),
                    identifier: "",
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Options_types", comment: ""),
                    identifier: "",
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Basic_Terms", comment: ""),
                    identifier: "",
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Market_Participants", comment: ""),
                    identifier: "",
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Trade_Organization", comment: ""),
                    identifier: "",
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Option_Contracts", comment: ""),
                    identifier: "",
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Pricing_Models", comment: ""),
                    identifier: "",
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Influencing_Factors", comment: ""),
                    identifier: "",
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Options_Greeks", comment: ""),
                    identifier: "",
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Unusual_Options", comment: ""),
                    identifier: "",
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Volatility", comment: ""),
                    identifier: "",
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Risk_Management", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
            ]
        ),
        
        LessonSection(
            title: NSLocalizedString("Futures_derivatives", comment: ""),
            lessons: [
                Lesson(
                    title: NSLocalizedString("Introduction_Futures", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Classification_Derivatives", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Basic_Terms_and_Concepts", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Mechanisms_Futures", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Futures_Market_Participants", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Types_Futures", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Pricing_Theory", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Affecting_Price_Factors", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Valuation_Models", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
            ]
        ),
        
        LessonSection(
            title: NSLocalizedString("Options_Strategies", comment: ""),
            lessons: [
                Lesson(
                    title: NSLocalizedString("Basic_Strategies", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Advanced_Strategies", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Risk_premium_management", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
            ]
        ),
        
        LessonSection(
            title: NSLocalizedString("Futures_Strategies", comment: ""),
            lessons: [
                Lesson(
                    title: NSLocalizedString("General_Strategies", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Futures_Analysis", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Futures_Risk_Management", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
            ]
        ),
        
        LessonSection(
            title: NSLocalizedString("Portfolio_management", comment: ""),
            lessons: [
                Lesson(
                    title: NSLocalizedString("Building_portfolio", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Performance_measurement", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Rebalancing_Diversification", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Risk_Management", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Capital_Management", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
            ]
        ),
        
        LessonSection(
            title: NSLocalizedString("Advanced_Topics", comment: ""),
            lessons: [
                Lesson(
                    title: NSLocalizedString("Global_macro", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Alternative_Investments", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Regulatory_Environment", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Market_Regulation", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Legal_Aspects", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Taxation_Option", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
            ]
        ),
        
        LessonSection(
            title: NSLocalizedString("Practical_use", comment: ""),
            lessons: [
                Lesson(
                    title: NSLocalizedString("Imitation_trading", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Case_study", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Trading_Platforms", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Analysis_Real_Trades", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
            ]
        ),
        
        LessonSection(
            title: NSLocalizedString("Psychology", comment: ""),
            lessons: [
                Lesson(
                    title: NSLocalizedString("Basics_Psychology", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("History_Research", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Importance_Psychology", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Fear_Greed", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Emotional_Control", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Self_awareness", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Errors_Perception", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Overcoming_Errors", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("llusion_Optimism", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Development_Discipline", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Habits_Traders", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Creating_Plan", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Stress_Trading", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Relaxation_Techniques", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Psy_Risk_management", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Mental_Preparation", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Continuous_Development", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Support_Consultation", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Analysis_Situations", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Role_Simulations", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
            ]
        ),
        
        LessonSection(
            title: NSLocalizedString("Final_examination_certification", comment: ""),
            lessons: [
                Lesson(
                    title: NSLocalizedString("Examination", comment: ""),
                    identifier: "",
                    //                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Certification", comment: ""),
                    identifier: "",
                    //                      
                    isAdvanced: true
                ),
            ]
        ),
        
        LessonSection(
            title: NSLocalizedString("Additional_Resources", comment: ""),
            lessons: [
                Lesson(
                    title: NSLocalizedString("Recommended_reading", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Online_resources", comment: ""),
                    identifier: "",
                      
                    isAdvanced: true
                ),
                Lesson(
                    title: NSLocalizedString("Continuation_training", comment: ""),
                    identifier: "",
                    isAdvanced: true
                ),
            ]
        ),
]
