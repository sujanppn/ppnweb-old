
(function (module) {
    module.controller("StatisticsCtrl", ['$scope', 'API', function ($scope, API) {
        $scope.orgId = '';
        var SportId = localStorage._SelectedSportsId;
        $scope.PlayerStatisticsList = [];
        var GetOrgList = function (isTrue) {
            API.get("/Invitation/GetMyOrganizations/", false).then(function (data) {
                $scope.OrgList = data;
                if (data != undefined || data.length > 0) {
                    if (isTrue) {
                        $scope.orgId = ($scope.OrgList.length > 0) ? $scope.OrgList[0].Id : '';
                    }
                    else {
                        $scope.orgId = 0
                    }
                    GetPlayerStatisticsList();
                }

            });
        };
        var GetPlayerStatisticsList = function () {          
            $scope.PlayerStatisticsList = [];
            API.get("/PlayerSettings/GetPlayerStatistics/" + $scope.orgId + "/" + SportId, false).then(function (data) {
                $scope.checkTurnedOnOff = false;
                if (data) {
                    $scope.IsEditable = data.IsEditable;
                    if (data.AllowToUse == false && data.IsTurnedOff == false) {
                        $scope.PlayerStatisticsList = data.PlayerSettings;

                    }
                    else if (data.AllowToUse == true && data.IsTurnedOff == false) {
                        $scope.PlayerStatisticsList = data.OrgSettings;

                    }
                    else if (data.IsTurnedOff == true) {
                        $soope.checkTurnedOnOff = data.IsTurnedOff;
                    }
                    else {
                    }
                }
            });
        };

        $scope.OrganizationSelectedIndexChange = function () {
            GetPlayerStatisticsList();
        };

        $scope.saveStatistics = function () {

            $scope.StatistictList = [];
            angular.forEach($scope.PlayerStatisticsList, function (data, key) {
                $scope.StatistictList.push({
                    PlayerStatTypeId: data.PlayerStatTypeId,
                    SportsId: SportId,
                    StatTypeId: data.StatTypeId,
                    IsActive: data.IsActive,
                    StatisticsIds: data.PlayerStatDetailIds,
                });
            });


            API.post("/PlayerSettings/SavePlayerStatistics/", JSON.stringify($scope.StatistictList)).then(function (data) {
                GetPlayerStatisticsList();
            });
        };

        $scope.callFromHtmlPage = function () {
            GetOrgList(true);
        };

    }]);

})(angular.module('PlayerModuleSPA'));

