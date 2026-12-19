
(function (module) {

    module.controller('OrgManagementPrintCtrl', ['$scope', 'API', '$location', function ($scope, API, $location) {

        var _orgId = 0;
        if (localStorage._OrgId && localStorage._OrgId !== '0') {
            _orgId = localStorage._OrgId;
        }
        var orgManagementArray = [];
        $scope.index = 10;
        $scope.Message = "";

        $scope.styles = ["Auto","Vertical","Horizontal","Matrix"];
        $scope.printStyle = 'Auto';
        $scope.styleVal = 0;
        var path = $location.search();
        if (path && typeof path.type!='undefined')
        {
            $scope.styleVal = parseInt($scope.styles.indexOf(path.type));
          
            $scope.printStyle = path.type;
        }

        


        var options = {};

        var items = [];

        var getOrgManagement = function () {
            if (_orgId && _orgId !== '0') {

                API.get('/organization/GetOrgManagementHeirarchy/' + _orgId).then(function (data) {
                    orgManagementArray = [];
                   // alert(JSON.stringify(data));
                    //orgManagementArray = [{ "ReportToId": 1045, "ReportToName": "Kelly Ahrens", "ReportToDesignation": "President", "ReportToDesigntionId": "1", "ReportToHomePhoneNo": "", "ReportToOfficePhoneNo": "803-260-5432", "ReportToEmail": "KellyAhrens@StarsandStripesSports.com", "ReporterManagementId": 40, "ReporterFullName": "Robin Jennings", "ReporterDesignation": "State Director", "ReporterDesigntionId": "13", "ReporterHomePhoneNo": "", "ReporterOfficePhoneNo": "435-602-9856", "ReporterEmail": "RobinJennings@StarsandStripesSports.com", "DisplayOrder": 0 }, { "ReportToId": 1045, "ReportToName": "Kelly Ahrens", "ReportToDesignation": "President", "ReportToDesigntionId": "1", "ReportToHomePhoneNo": "", "ReportToOfficePhoneNo": "803-260-5432", "ReportToEmail": "KellyAhrens@StarsandStripesSports.com", "ReporterManagementId": 1044, "ReporterFullName": "Brad Progler", "ReporterDesignation": "National Director", "ReporterDesigntionId": "15", "ReporterHomePhoneNo": "", "ReporterOfficePhoneNo": "239-560-5014", "ReporterEmail": "BradProgler@starsandstripessports.com", "DisplayOrder": 0 }, { "ReportToId": null, "ReportToName": null, "ReportToDesignation": null, "ReportToDesigntionId": null, "ReportToHomePhoneNo": null, "ReportToOfficePhoneNo": null, "ReportToEmail": null, "ReporterManagementId": 1045, "ReporterFullName": "Kelly Ahrens", "ReporterDesignation": "President", "ReporterDesigntionId": "1", "ReporterHomePhoneNo": "", "ReporterOfficePhoneNo": "803-260-5432", "ReporterEmail": "KellyAhrens@StarsandStripesSports.com", "DisplayOrder": 0 }, { "ReportToId": 1045, "ReportToName": "Kelly Ahrens", "ReportToDesignation": "President", "ReportToDesigntionId": "1", "ReportToHomePhoneNo": "", "ReportToOfficePhoneNo": "803-260-5432", "ReportToEmail": "KellyAhrens@StarsandStripesSports.com", "ReporterManagementId": 1046, "ReporterFullName": "Andy Allanson", "ReporterDesignation": "National Director", "ReporterDesigntionId": "15", "ReporterHomePhoneNo": "", "ReporterOfficePhoneNo": "661-361-0844", "ReporterEmail": "AndyAllanson@starsandstripessports.com", "DisplayOrder": 0 }, { "ReportToId": 1045, "ReportToName": "Kelly Ahrens", "ReportToDesignation": "President", "ReportToDesigntionId": "1", "ReportToHomePhoneNo": "", "ReportToOfficePhoneNo": "803-260-5432", "ReportToEmail": "KellyAhrens@StarsandStripesSports.com", "ReporterManagementId": 1047, "ReporterFullName": "Jeff Juden", "ReporterDesignation": "Regional Director", "ReporterDesigntionId": "14", "ReporterHomePhoneNo": "", "ReporterOfficePhoneNo": "978-376-6448", "ReporterEmail": "JeffJuden@starsandstripessports.com", "DisplayOrder": 0 }, { "ReportToId": 1044, "ReportToName": "Brad Progler", "ReportToDesignation": "National Director", "ReportToDesigntionId": "15", "ReportToHomePhoneNo": "", "ReportToOfficePhoneNo": "239-560-5014", "ReportToEmail": "BradProgler@starsandstripessports.com", "ReporterManagementId": 1048, "ReporterFullName": "Trent Lawrence", "ReporterDesignation": "State Director", "ReporterDesigntionId": "13", "ReporterHomePhoneNo": "", "ReporterOfficePhoneNo": "260-503-9281", "ReporterEmail": "trentlawrence@starsandstripessports.com", "DisplayOrder": 0 }, { "ReportToId": 1045, "ReportToName": "Kelly Ahrens", "ReportToDesignation": "President", "ReportToDesigntionId": "1", "ReportToHomePhoneNo": "", "ReportToOfficePhoneNo": "803-260-5432", "ReportToEmail": "KellyAhrens@StarsandStripesSports.com", "ReporterManagementId": 1049, "ReporterFullName": "Greg Fielis", "ReporterDesignation": "Area Director", "ReporterDesigntionId": "12", "ReporterHomePhoneNo": "", "ReporterOfficePhoneNo": "949-616-5037", "ReporterEmail": "gregfielis@starsandstripessports.com", "DisplayOrder": 0 }, { "ReportToId": 1049, "ReportToName": "Greg Fielis", "ReportToDesignation": "Area Director", "ReportToDesigntionId": "12", "ReportToHomePhoneNo": "", "ReportToOfficePhoneNo": "949-616-5037", "ReportToEmail": "gregfielis@starsandstripessports.com", "ReporterManagementId": 1050, "ReporterFullName": "Steve Skupien", "ReporterDesignation": "Other", "ReporterDesigntionId": "10", "ReporterHomePhoneNo": "", "ReporterOfficePhoneNo": "", "ReporterEmail": "steveskupien@starsandstripessports.com", "DisplayOrder": 0 }, { "ReportToId": 1049, "ReportToName": "Greg Fielis", "ReportToDesignation": "Area Director", "ReportToDesigntionId": "12", "ReportToHomePhoneNo": "", "ReportToOfficePhoneNo": "949-616-5037", "ReportToEmail": "gregfielis@starsandstripessports.com", "ReporterManagementId": 1051, "ReporterFullName": "Justin Bray", "ReporterDesignation": "Other", "ReporterDesigntionId": "10", "ReporterHomePhoneNo": "", "ReporterOfficePhoneNo": "949-485-0231", "ReporterEmail": "justinbray@starsandstripessports.com", "DisplayOrder": 0 }, { "ReportToId": 1045, "ReportToName": "Kelly Ahrens", "ReportToDesignation": "President", "ReportToDesigntionId": "1", "ReportToHomePhoneNo": "", "ReportToOfficePhoneNo": "803-260-5432", "ReportToEmail": "KellyAhrens@StarsandStripesSports.com", "ReporterManagementId": 1052, "ReporterFullName": "Robbie Hebert", "ReporterDesignation": "Director", "ReporterDesigntionId": "11", "ReporterHomePhoneNo": "", "ReporterOfficePhoneNo": "540-266-0873", "ReporterEmail": "RobbieHerbert@starsandstripessports.com", "DisplayOrder": 0 }, { "ReportToId": 1045, "ReportToName": "Kelly Ahrens", "ReportToDesignation": "President", "ReportToDesigntionId": "1", "ReportToHomePhoneNo": "", "ReportToOfficePhoneNo": "803-260-5432", "ReportToEmail": "KellyAhrens@StarsandStripesSports.com", "ReporterManagementId": 1053, "ReporterFullName": "Reece Oslinker", "ReporterDesignation": "Director", "ReporterDesigntionId": "11", "ReporterHomePhoneNo": "", "ReporterOfficePhoneNo": "570-424-0918", "ReporterEmail": "reeceoslinker@starsandstripessports.com", "DisplayOrder": 0 }, { "ReportToId": 1044, "ReportToName": "Brad Progler", "ReportToDesignation": "National Director", "ReportToDesigntionId": "15", "ReportToHomePhoneNo": "", "ReportToOfficePhoneNo": "239-560-5014", "ReportToEmail": "BradProgler@starsandstripessports.com", "ReporterManagementId": 1054, "ReporterFullName": "Mark Dudley", "ReporterDesignation": "State Director", "ReporterDesigntionId": "13", "ReporterHomePhoneNo": "", "ReporterOfficePhoneNo": "480-619-0982", "ReporterEmail": "MarkDudley@StarsandStripesSports.com", "DisplayOrder": 0 }, { "ReportToId": 1044, "ReportToName": "Brad Progler", "ReportToDesignation": "National Director", "ReportToDesigntionId": "15", "ReportToHomePhoneNo": "", "ReportToOfficePhoneNo": "239-560-5014", "ReportToEmail": "BradProgler@starsandstripessports.com", "ReporterManagementId": 1055, "ReporterFullName": "Justin Mark", "ReporterDesignation": "State Director", "ReporterDesigntionId": "13", "ReporterHomePhoneNo": "", "ReporterOfficePhoneNo": "586-291-5889", "ReporterEmail": "JustinMark@StarsandStripesSports.com", "DisplayOrder": 0 }, { "ReportToId": 1045, "ReportToName": "Kelly Ahrens", "ReportToDesignation": "President", "ReportToDesigntionId": "1", "ReportToHomePhoneNo": "", "ReportToOfficePhoneNo": "803-260-5432", "ReportToEmail": "KellyAhrens@StarsandStripesSports.com", "ReporterManagementId": 1056, "ReporterFullName": "Greg Ashcraft", "ReporterDesignation": "Director", "ReporterDesigntionId": "11", "ReporterHomePhoneNo": "", "ReporterOfficePhoneNo": "859-835-9877", "ReporterEmail": "GregAshcraft@StarsandStripesSports.com", "DisplayOrder": 0 }, { "ReportToId": 1049, "ReportToName": "Greg Fielis", "ReportToDesignation": "Area Director", "ReportToDesigntionId": "12", "ReportToHomePhoneNo": "", "ReportToOfficePhoneNo": "949-616-5037", "ReportToEmail": "gregfielis@starsandstripessports.com", "ReporterManagementId": 1057, "ReporterFullName": "Greg Posein", "ReporterDesignation": "Other", "ReporterDesigntionId": "10", "ReporterHomePhoneNo": "", "ReporterOfficePhoneNo": "760-521-4842", "ReporterEmail": "GregPosein@StarsandStripesSports.com", "DisplayOrder": 0 }, { "ReportToId": 1045, "ReportToName": "Kelly Ahrens", "ReportToDesignation": "President", "ReportToDesigntionId": "1", "ReportToHomePhoneNo": "", "ReportToOfficePhoneNo": "803-260-5432", "ReportToEmail": "KellyAhrens@StarsandStripesSports.com", "ReporterManagementId": 1058, "ReporterFullName": "Bob Abel", "ReporterDesignation": "Advisor", "ReporterDesigntionId": "8", "ReporterHomePhoneNo": "704-364-8093", "ReporterOfficePhoneNo": "704-906-1529", "ReporterEmail": "BobAbel@StarsandStripesSports.com", "DisplayOrder": 0 }, { "ReportToId": 1045, "ReportToName": "Kelly Ahrens", "ReportToDesignation": "President", "ReportToDesigntionId": "1", "ReportToHomePhoneNo": "", "ReportToOfficePhoneNo": "803-260-5432", "ReportToEmail": "KellyAhrens@StarsandStripesSports.com", "ReporterManagementId": 1059, "ReporterFullName": "Bill Cannon", "ReporterDesignation": "Legal", "ReporterDesigntionId": "6", "ReporterHomePhoneNo": "", "ReporterOfficePhoneNo": "704-591-0939", "ReporterEmail": "BillCannon@StarsandStripesSports.com", "DisplayOrder": 0 }, { "ReportToId": 1045, "ReportToName": "Kelly Ahrens", "ReportToDesignation": "President", "ReportToDesigntionId": "1", "ReportToHomePhoneNo": "", "ReportToOfficePhoneNo": "803-260-5432", "ReportToEmail": "KellyAhrens@StarsandStripesSports.com", "ReporterManagementId": 1060, "ReporterFullName": "Chris Keldorf", "ReporterDesignation": "Other", "ReporterDesigntionId": "10", "ReporterHomePhoneNo": "", "ReporterOfficePhoneNo": "213-590-0165", "ReporterEmail": "ckeldorf@fusionetics.com", "DisplayOrder": 0 }, { "ReportToId": 1045, "ReportToName": "Kelly Ahrens", "ReportToDesignation": "President", "ReportToDesigntionId": "1", "ReportToHomePhoneNo": "", "ReportToOfficePhoneNo": "803-260-5432", "ReportToEmail": "KellyAhrens@StarsandStripesSports.com", "ReporterManagementId": 1061, "ReporterFullName": "Jamie Hollins", "ReporterDesignation": "Other", "ReporterDesigntionId": "10", "ReporterHomePhoneNo": "", "ReporterOfficePhoneNo": "416-856-1289", "ReporterEmail": "Jamie@sporttesting.com", "DisplayOrder": 0 }, { "ReportToId": 1045, "ReportToName": "Kelly Ahrens", "ReportToDesignation": "President", "ReportToDesigntionId": "1", "ReportToHomePhoneNo": "", "ReportToOfficePhoneNo": "803-260-5432", "ReportToEmail": "KellyAhrens@StarsandStripesSports.com", "ReporterManagementId": 1062, "ReporterFullName": "Jeff French", "ReporterDesignation": "Advisor", "ReporterDesigntionId": "8", "ReporterHomePhoneNo": "", "ReporterOfficePhoneNo": "803-351-9342", "ReporterEmail": "jeff@louddoor.com", "DisplayOrder": 0 }, { "ReportToId": 1045, "ReportToName": "Kelly Ahrens", "ReportToDesignation": "President", "ReportToDesigntionId": "1", "ReportToHomePhoneNo": "", "ReportToOfficePhoneNo": "803-260-5432", "ReportToEmail": "KellyAhrens@StarsandStripesSports.com", "ReporterManagementId": 1063, "ReporterFullName": "John Flading", "ReporterDesignation": "Other", "ReporterDesigntionId": "10", "ReporterHomePhoneNo": "", "ReporterOfficePhoneNo": "404-825-7063", "ReporterEmail": "john@swingaway.com", "DisplayOrder": 0 }, { "ReportToId": 1045, "ReportToName": "Kelly Ahrens", "ReportToDesignation": "President", "ReportToDesigntionId": "1", "ReportToHomePhoneNo": "", "ReportToOfficePhoneNo": "803-260-5432", "ReportToEmail": "KellyAhrens@StarsandStripesSports.com", "ReporterManagementId": 1064, "ReporterFullName": "John Sadler", "ReporterDesignation": "Other", "ReporterDesigntionId": "10", "ReporterHomePhoneNo": "", "ReporterOfficePhoneNo": "803-254-6311", "ReporterEmail": "john@sadlerco.com", "DisplayOrder": 0 }, { "ReportToId": 1045, "ReportToName": "Kelly Ahrens", "ReportToDesignation": "President", "ReportToDesigntionId": "1", "ReportToHomePhoneNo": "", "ReportToOfficePhoneNo": "803-260-5432", "ReportToEmail": "KellyAhrens@StarsandStripesSports.com", "ReporterManagementId": 1065, "ReporterFullName": "Jonathan Cordeau", "ReporterDesignation": "Other", "ReporterDesigntionId": "10", "ReporterHomePhoneNo": "", "ReporterOfficePhoneNo": "813-843-1468", "ReporterEmail": "jonathan@launchtrack.com", "DisplayOrder": 0 }, { "ReportToId": 1045, "ReportToName": "Kelly Ahrens", "ReportToDesignation": "President", "ReportToDesigntionId": "1", "ReportToHomePhoneNo": "", "ReportToOfficePhoneNo": "803-260-5432", "ReportToEmail": "KellyAhrens@StarsandStripesSports.com", "ReporterManagementId": 1066, "ReporterFullName": "Jose Alejandro", "ReporterDesignation": "Other", "ReporterDesigntionId": "10", "ReporterHomePhoneNo": "", "ReporterOfficePhoneNo": "954-557-0137", "ReporterEmail": "josealejandro@starsandstripessports.com", "DisplayOrder": 0 }, { "ReportToId": 1045, "ReportToName": "Kelly Ahrens", "ReportToDesignation": "President", "ReportToDesigntionId": "1", "ReportToHomePhoneNo": "", "ReportToOfficePhoneNo": "803-260-5432", "ReportToEmail": "KellyAhrens@StarsandStripesSports.com", "ReporterManagementId": 1067, "ReporterFullName": "Lyndon Amick", "ReporterDesignation": "Advisor", "ReporterDesigntionId": "8", "ReporterHomePhoneNo": "", "ReporterOfficePhoneNo": "803-917-9205", "ReporterEmail": "Lyndonamick@starsandstripessports.com", "DisplayOrder": 0 }, { "ReportToId": 1045, "ReportToName": "Kelly Ahrens", "ReportToDesignation": "President", "ReportToDesigntionId": "1", "ReportToHomePhoneNo": "", "ReportToOfficePhoneNo": "803-260-5432", "ReportToEmail": "KellyAhrens@StarsandStripesSports.com", "ReporterManagementId": 1068, "ReporterFullName": "Matt Hutchinson", "ReporterDesignation": "Other", "ReporterDesigntionId": "10", "ReporterHomePhoneNo": "", "ReporterOfficePhoneNo": "661-209-1460", "ReporterEmail": "matthutchinson@starsandstripessports.com", "DisplayOrder": 0 }, { "ReportToId": 1045, "ReportToName": "Kelly Ahrens", "ReportToDesignation": "President", "ReportToDesigntionId": "1", "ReportToHomePhoneNo": "", "ReportToOfficePhoneNo": "803-260-5432", "ReportToEmail": "KellyAhrens@StarsandStripesSports.com", "ReporterManagementId": 1069, "ReporterFullName": "Matt Kovacic", "ReporterDesignation": "Other", "ReporterDesigntionId": "10", "ReporterHomePhoneNo": "", "ReporterOfficePhoneNo": "330-499-8873", "ReporterEmail": "matt@foreverlawn.com", "DisplayOrder": 0 }, { "ReportToId": 1045, "ReportToName": "Kelly Ahrens", "ReportToDesignation": "President", "ReportToDesigntionId": "1", "ReportToHomePhoneNo": "", "ReportToOfficePhoneNo": "803-260-5432", "ReportToEmail": "KellyAhrens@StarsandStripesSports.com", "ReporterManagementId": 1070, "ReporterFullName": "Matt Tyner", "ReporterDesignation": "Other", "ReporterDesigntionId": "10", "ReporterHomePhoneNo": "", "ReporterOfficePhoneNo": "804-247-2217", "ReporterEmail": "matt@exitvelotrainer.com", "DisplayOrder": 0 }, { "ReportToId": 1045, "ReportToName": "Kelly Ahrens", "ReportToDesignation": "President", "ReportToDesigntionId": "1", "ReportToHomePhoneNo": "", "ReportToOfficePhoneNo": "803-260-5432", "ReportToEmail": "KellyAhrens@StarsandStripesSports.com", "ReporterManagementId": 1071, "ReporterFullName": "Michael Lecoq", "ReporterDesignation": "Other", "ReporterDesigntionId": "10", "ReporterHomePhoneNo": "818-349-8659", "ReporterOfficePhoneNo": "818-201-7341", "ReporterEmail": "michael@victory-la.com", "DisplayOrder": 0 }, { "ReportToId": 1045, "ReportToName": "Kelly Ahrens", "ReportToDesignation": "President", "ReportToDesigntionId": "1", "ReportToHomePhoneNo": "", "ReportToOfficePhoneNo": "803-260-5432", "ReportToEmail": "KellyAhrens@StarsandStripesSports.com", "ReporterManagementId": 1072, "ReporterFullName": "Nathan Perry", "ReporterDesignation": "Other", "ReporterDesigntionId": "10", "ReporterHomePhoneNo": "", "ReporterOfficePhoneNo": "480-206-2324", "ReporterEmail": "Nathanperry@starsandstripessports.com", "DisplayOrder": 0 }, { "ReportToId": 1045, "ReportToName": "Kelly Ahrens", "ReportToDesignation": "President", "ReportToDesigntionId": "1", "ReportToHomePhoneNo": "", "ReportToOfficePhoneNo": "803-260-5432", "ReportToEmail": "KellyAhrens@StarsandStripesSports.com", "ReporterManagementId": 1073, "ReporterFullName": "Pete Berrios", "ReporterDesignation": "National Director", "ReporterDesigntionId": "15", "ReporterHomePhoneNo": "", "ReporterOfficePhoneNo": "678-836-9851", "ReporterEmail": "peteberrios@starsandstripessports.com", "DisplayOrder": 0 }, { "ReportToId": 1045, "ReportToName": "Kelly Ahrens", "ReportToDesignation": "President", "ReportToDesigntionId": "1", "ReportToHomePhoneNo": "", "ReportToOfficePhoneNo": "803-260-5432", "ReportToEmail": "KellyAhrens@StarsandStripesSports.com", "ReporterManagementId": 1074, "ReporterFullName": "Rich Prado", "ReporterDesignation": "Other", "ReporterDesigntionId": "10", "ReporterHomePhoneNo": "", "ReporterOfficePhoneNo": "804-852-8468", "ReporterEmail": "Richprado@starsandstripessports.com", "DisplayOrder": 0 }, { "ReportToId": 1045, "ReportToName": "Kelly Ahrens", "ReportToDesignation": "President", "ReportToDesigntionId": "1", "ReportToHomePhoneNo": "", "ReportToOfficePhoneNo": "803-260-5432", "ReportToEmail": "KellyAhrens@StarsandStripesSports.com", "ReporterManagementId": 1075, "ReporterFullName": "Rick Allen", "ReporterDesignation": "Other", "ReporterDesigntionId": "10", "ReporterHomePhoneNo": "", "ReporterOfficePhoneNo": "913-766-1235", "ReporterEmail": "rick@informedathlete.com", "DisplayOrder": 0 }, { "ReportToId": 1045, "ReportToName": "Kelly Ahrens", "ReportToDesignation": "President", "ReportToDesigntionId": "1", "ReportToHomePhoneNo": "", "ReportToOfficePhoneNo": "803-260-5432", "ReportToEmail": "KellyAhrens@StarsandStripesSports.com", "ReporterManagementId": 1076, "ReporterFullName": "Romy Cucjen", "ReporterDesignation": "Other", "ReporterDesigntionId": "10", "ReporterHomePhoneNo": "", "ReporterOfficePhoneNo": "318-286-7321", "ReporterEmail": "Romy@fungoman.com", "DisplayOrder": 0 }, { "ReportToId": 1045, "ReportToName": "Kelly Ahrens", "ReportToDesignation": "President", "ReportToDesigntionId": "1", "ReportToHomePhoneNo": "", "ReportToOfficePhoneNo": "803-260-5432", "ReportToEmail": "KellyAhrens@StarsandStripesSports.com", "ReporterManagementId": 1077, "ReporterFullName": "Mary Ann Brewer", "ReporterDesignation": "Other", "ReporterDesigntionId": "10", "ReporterHomePhoneNo": "", "ReporterOfficePhoneNo": "803-233-7811", "ReporterEmail": "marryannbrewer@starsandstripessports.com", "DisplayOrder": 0 }, { "ReportToId": 1045, "ReportToName": "Kelly Ahrens", "ReportToDesignation": "President", "ReportToDesigntionId": "1", "ReportToHomePhoneNo": "", "ReportToOfficePhoneNo": "803-260-5432", "ReportToEmail": "KellyAhrens@StarsandStripesSports.com", "ReporterManagementId": 1078, "ReporterFullName": "Stephanie Stokes", "ReporterDesignation": "Other", "ReporterDesigntionId": "10", "ReporterHomePhoneNo": "", "ReporterOfficePhoneNo": "843-621-2293", "ReporterEmail": "StephanieStokes@starsandstripessports.com", "DisplayOrder": 0 }, { "ReportToId": 1045, "ReportToName": "Kelly Ahrens", "ReportToDesignation": "President", "ReportToDesigntionId": "1", "ReportToHomePhoneNo": "", "ReportToOfficePhoneNo": "803-260-5432", "ReportToEmail": "KellyAhrens@StarsandStripesSports.com", "ReporterManagementId": 1079, "ReporterFullName": "Steve Gosset", "ReporterDesignation": "Other", "ReporterDesigntionId": "10", "ReporterHomePhoneNo": "", "ReporterOfficePhoneNo": "402-203-3270", "ReporterEmail": "steve@powerupwedge.com", "DisplayOrder": 0 }, { "ReportToId": 1045, "ReportToName": "Kelly Ahrens", "ReportToDesignation": "President", "ReportToDesigntionId": "1", "ReportToHomePhoneNo": "", "ReportToOfficePhoneNo": "803-260-5432", "ReportToEmail": "KellyAhrens@StarsandStripesSports.com", "ReporterManagementId": 1080, "ReporterFullName": "Taylor Grisby", "ReporterDesignation": "Other", "ReporterDesigntionId": "10", "ReporterHomePhoneNo": "", "ReporterOfficePhoneNo": "310-850-9250", "ReporterEmail": "tgrisby@fieldlevel.com", "DisplayOrder": 0 }, { "ReportToId": 1045, "ReportToName": "Kelly Ahrens", "ReportToDesignation": "President", "ReportToDesigntionId": "1", "ReportToHomePhoneNo": "", "ReportToOfficePhoneNo": "803-260-5432", "ReportToEmail": "KellyAhrens@StarsandStripesSports.com", "ReporterManagementId": 1081, "ReporterFullName": "VJ Stanley", "ReporterDesignation": "Other", "ReporterDesigntionId": "10", "ReporterHomePhoneNo": "", "ReporterOfficePhoneNo": "585-743-1020", "ReporterEmail": "frozenshorts@gmail.com", "DisplayOrder": 0 }, { "ReportToId": 1046, "ReportToName": "Andy Allanson", "ReportToDesignation": "National Director", "ReportToDesigntionId": "15", "ReportToHomePhoneNo": "", "ReportToOfficePhoneNo": "661-361-0844", "ReportToEmail": "AndyAllanson@starsandstripessports.com", "ReporterManagementId": 1082, "ReporterFullName": "Bill Grover", "ReporterDesignation": "Director", "ReporterDesigntionId": "11", "ReporterHomePhoneNo": "", "ReporterOfficePhoneNo": "661-433-8463", "ReporterEmail": "Bill@twofourbaseball.com", "DisplayOrder": 0 }];
                    orgManagementArray = data;
                    angular.forEach(orgManagementArray, function (item, itemIndex) {

                        if (item.ReportToId == null) {
                            var obj = new primitives.orgdiagram.ItemConfig({
                                id: item.ReporterManagementId,
                                parent: 0,
                                title: item.ReporterFullName,
                                description: item.ReporterDesignation,
                                homephone: item.ReporterHomePhoneNo,
                                phone: item.ReporterOfficePhoneNo,
                                email: item.ReporterEmail,
                                itemTitleColor: primitives.common.Colors.RoyalBlue
                            });

                            items.push(obj);
                        } else {
                            var obj = new primitives.orgdiagram.ItemConfig({
                                id: item.ReporterManagementId,
                                parent: item.ReportToId,
                                title: item.ReporterFullName,
                                description: item.ReporterDesignation,
                                homephone: item.ReporterHomePhoneNo,
                                phone: item.ReporterOfficePhoneNo,
                                email: item.ReporterEmail,
                                itemTitleColor: primitives.common.Colors.RoyalBlue,

                            });
                            items.push(obj);
                        }

                    })
                });
            }
        };
        getOrgManagement();

        options.items = items;
        options.hasSelectorCheckbox = primitives.common.Enabled.False;
        options.highlightItem = null;
        options.onHighlightChanging = function (e, data) {
            data.cancel = true; /* cancel folloing onHighlightChanged event */
        };
        options.cursorItem = null;
        options.onCursorChanging = function (e, data) {
            data.cancel = true; /* cancel folloing onCursorChanged event */
        };
        options.pageFitMode = 4;

        options.orientationType = 0;
        options.verticalAlingment = 2;
        options.horizontalAlignment = 1;

        options.selectionPathMode = 1;
        options.leavesPlacementType = 3;
        options.childrenPlacementType = $scope.styleVal;
        options.normalLevelShift = 20;
        options.normalItemsInterval = 20;
        options.lineLevelShift = 2;
        options.labelOrientation = 2;
        options.labelPlacement = 3;
        options.templates = [getContactTemplate()];
        options.defaultTemplateName = "contactTemplate";

        $scope.myOptions = options;

        //$scope.setCursorItem = function (item) {
        //    $scope.myOptions.cursorItem = item;
        //};

        //$scope.setHighlightItem = function (item) {
        //    $scope.myOptions.highlightItem = item;
        //};

        //$scope.deleteItem = function (index) {
        //    $scope.myOptions.items.splice(index, 1);
        //}

        //$scope.addItem = function (index, parent) {
        //    var id = $scope.index++;
        //    $scope.myOptions.items.splice(index, 0, new primitives.orgdiagram.ItemConfig({
        //        id: id,
        //        parent: parent,
        //        title: "New title " + id,
        //        description: "New description " + id,
        //        image: "demo/images/photos/b.png"
        //    }));
        //}

        $scope.orgManagementPrint = function () {
            window.print();
        }


        function getContactTemplate() {
            var result = new primitives.orgdiagram.TemplateConfig();
            result.name = "contactTemplate";

            result.itemSize = new primitives.common.Size(150, 90);
            result.minimizedItemSize = new primitives.common.Size(5, 5);
            result.minimizedItemCornerRadius = 5;
            result.highlightPadding = new primitives.common.Thickness(2, 2, 2, 2);


            var itemTemplate = jQuery(
              '<div class="bp-item bp-corner-all bt-item-frame">'
                + '<div name="titleBackground" class="bp-item bp-corner-all bp-title-frame" style="top: 2px; left: 2px; width: 145px; height: 20px;border-bottom:1px solid #ccc">'
                    + '<div name="title" class="bp-item bp-title" style="top: 3px; left: 6px; width: 100%; height: 18px;line-height:15px;text-transform:uppercase;">{{itemConfig.title}}</div>'
                + '</div>'
                + '<div name="description" class="bp-item info" style="top:25px; left: 5px; width: 100%; height: 18px; font-size: 13px;"><i class="fa fa-fw fa-user" aria-hidden="true"></i>{{itemConfig.description}}</div><br/>'
                + '<div name="description" class="bp-item info" style="top:40px; left: 5px; width: 100%; height: 18px; font-size: 13px;"><i class="fa fa-fw fa-mobile" aria-hidden="true"></i>{{itemConfig.homephone}}</div><br/>'
                + '<div name="description" class="bp-item info" style="top:55px; left: 5px; width: 100%; height: 18px; font-size: 13px;"><i class="fa fa-fw fa-phone"></i>{{itemConfig.phone}}</div><br/>'
                + '<div name="description" class="bp-item info" style="top:68px; left: 5px; width: 100%; height: 18px; font-size: 13px;"><i class="fa fa-fw fa-envelope-o"></i>{{itemConfig.email}}</div><br/>'
            + '</div>'
            ).css({
                width: result.itemSize.width + "px",
                height: result.itemSize.height + "px"
            }).addClass("bp-item bp-corner-all bt-item-frame");
            result.itemTemplate = itemTemplate.wrap('<div>').parent().html();

            return result;
        }



        $scope.setStyle = function () {
            $scope.styleVal = $scope.styles.indexOf($scope.printStyle);
            var redirect = '/OrgManagementPrint?type=' + $scope.printStyle;
            $location.url(redirect);

            setTimeout(function () {
                location.reload();

            },500);

            
        }


        $('#centerpanel').on('click', function () {
            $('.orgdiagram').removeAttr('tabIndex');
        });

    }]);

})(angular.module('AdminCoachModuleSPA'));