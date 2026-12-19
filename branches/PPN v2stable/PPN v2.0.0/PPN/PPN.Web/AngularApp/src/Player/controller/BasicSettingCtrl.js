

(function (module) {


    module.controller("BasicSettingCtrl", ['$scope', 'API', '$window', function ($scope, API, $window) {

        $window.document.title = "Setting";


        //var orgId = 0;
        var sportId = 1;
        //if (localStorage._OrgId.length > 0 && localStorage._OrgId != undefined) {
        //    orgId = localStorage._OrgId;
        //}

        var sportId = 1;
        var GetBioList = function () {
            API.get('/PlayerSettings/GetPlayerBioSettings/' + sportId, false).then(function (data) {
                $scope.BioList = data;
            });
        }


        GetBioList();
        $scope.saveBioMetric = function () {

            $scope.BioSettings = [];


            angular.forEach($scope.BioList, function (data, key) {

                $scope.BioSettings.push({
                    PlayerBioSettingId: data.PlayerBioSettingId,
                    SportsId: sportId,
                    BioCategoryId: data.SubBioCategoryId,
                    TargetMeasure: data.TargetMeasure,
                    MeasurementUnitId: (data.Id === undefined) ? data.MeasurementUnits[0].Id : data.Id,
                    IsActive: data.IsActive,

                });
            });

            API.post('/PlayerSettings/SavePlayerBioSettings', JSON.stringify($scope.BioSettings)).then(function (data) {
                GetBioList();
            });
        };




    }]);

})(angular.module('PlayerModuleSPA'));
