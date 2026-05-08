Config = {}

Config.Framework = 'qb'
Config.OpenKey = 'K'
Config.MenuTitle = 'Multiple Jobs'
Config.CategoryTitle = 'Whitelist Jobs'
Config.Brand = 'Deevn'
Config.SaveSelections = true
Config.DataFile = 'data/selections.json'

Config.Users = {
    ['license:e2d09e359ef44d784f237fa3aaaf69efec903aa9'] = {
        {
            name = 'police',
            label = 'Police Department',
            grade = 4,
            rank = 'Major',
            salary = 110,
            description = 'Shoot some criminals or maybe be a good cop and arrest them'
        },
        {
            name = 'unemployed',
            label = 'Unemployed',
            grade = 0,
            rank = 'Citizen',
            salary = 0,
            description = 'Not currently employed'
        },
        {
            name = 'admin',
            label = 'Staff Department',
            grade = 4,
            rank = 'Major',
            salary = 110,
            description = 'Shoot some criminals or maybe be a good cop and arrest them'
        },
        {
            name = 'realestate',
            label = 'Real Estate ',
            grade = 4,
            rank = 'Major',
            salary = 110,
            description = 'Shoot some criminals or maybe be a good cop and arrest them'
        },
        {
            name = 'ambulance',
            label = 'Medical Department',
            grade = 2,
            rank = 'Doctor',
            salary = 95,
            description = 'Help injured citizens and keep the city safe'
        }
    },

    ['license:second_player_license'] = {
        {
            name = 'police',
            label = 'Police Department',
            grade = 1,
            rank = 'Officer',
            salary = 80,
            description = 'Protect the city and enforce the law'
        }
    }
}
