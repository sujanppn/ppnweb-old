
(function (module) {

    module.controller('OrgplayerEligibilityCtrl', ['$scope', 'API', '$rootScope', function ($scope, API, $rootScope) {

        $scope._egilibility = {

            OrganizationId: '',
            OrgEligibilities: [{
                OrgPlayerEligibilitySettingsId: 0,
                EligibilityCriteriaId: '',
                EligibleCriteriaName: '',
                IsActive: '',
            }],
            OrgTrackerViews: [{
                OrgPlayerTrackerViewSettingsId: 0,
                PlayerTrackerViewId: '',
                ViewName: '',
                IsActive: '',
            }],

        };
        var GetOrgId = function () {

            if (localStorage._OrgId.length > 0 && localStorage._OrgId != undefined) {
                $scope._egilibility.OrganizationId = localStorage._OrgId;
            }
        };


        var GetPlayerEgilibilityList = function () {
            API.get('/OrgSettings/GetOrgEligibilitySettings/' + $scope._egilibility.OrganizationId).then(function (data) {
                if (data && data['Data']) {
                    $scope.OrgEligibilitiesList = data['Data'].OrgEligibilities;
                    $scope.OrgTrackerViewsList = data['Data'].OrgTrackerViews;
                }


            });
        };

        $scope.saveEligibility = function () {
            $scope._egilibility.OrgEligibilities = [];
            $scope._egilibility.OrgTrackerViews = [];

            angular.forEach($scope.OrgEligibilitiesList, function (data) {

                $scope._egilibility.OrgEligibilities.push(data);
            });

            angular.forEach($scope.OrgTrackerViewsList, function (data) {
                $scope._egilibility.OrgTrackerViews.push(data);
            });

            API.post('/OrgSettings/SaveOrgEligibilitySettings/', JSON.stringify($scope._egilibility)).then(function (data) {
                // location.assign(baseURL + '/OrgRulesAndSettings/OrgRulesAndSettings');
                //$(".clickhereTabPlayer").click(function () {
                //    $(".thisTab").hide();
                //    $(".thisTabPlayer").show();
                //    $('.current').removeClass('current');
                //    $(this).addClass('current');
                //});
            });
        };

        $rootScope.getPlayeAndEligibility = function () {

            GetOrgId();
            GetPlayerEgilibilityList();
        };

    }]);

})(angular.module('AdminCoachModuleSPA'));