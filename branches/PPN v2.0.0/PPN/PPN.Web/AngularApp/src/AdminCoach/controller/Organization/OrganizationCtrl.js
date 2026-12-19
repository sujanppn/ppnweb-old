
// Org Rules & Settings => Organization tab
(function (module) {

    module.controller('OrganizationCtrl', ['$scope', 'API', '$window', function ($scope, API, $window) {

        $window.document.title = "Rules And Settings";

        var _orgId = 0;
        if (localStorage._OrgId && localStorage._OrgId !== '0') {
            _orgId = localStorage._OrgId;
        }
        else {
         
            location.assign(baseURL + '/admin-c#/redirect');
        }

        $scope._orgManageSetting = {
            OrganizationId: _orgId,
            MaxTeamCoaching: '',
            BestScore: 1,
            WorstScore: 1,
            ScoreColorList: [],
            UseColorCode: true,

        };

        $scope.organizatoinRatingList = [];
        $scope.OrgEvaluationScoreSettingList = [];

        var GetOrgManagementSettings = function () {
            if (_orgId && _orgId !== '0') {
                API.get('/OrgSettings/GetOrgManagementSettings/' + _orgId).then(function (data) {
                    $scope.MaxTeamCoachCanCoach = data.MaxTeamCoaching;
                });
            }
        };

        $scope.saveOrtManagementSetting = function () {
            if (!_orgId || _orgId == '0') {
                return;
            }
            $scope._orgManageSetting.MaxTeamCoaching = $scope.MaxTeamCoachCanCoach;
            API.post('/OrgSettings/SaveOrgManagementSettings', JSON.stringify($scope._orgManageSetting)).then(function (data) {
                //GetOrgManagementSettings();
            });
        };

        var getOrgEvaluationScoreSettingList = function () {

            if (_orgId && _orgId !== '0') {

                API.get('/OrgSettings/GetOrgEvaluationScoreSettings/' + _orgId).then(function (data) {
                    $scope.organizatoinRatingList = [];
                    $scope.OrgEvaluationScoreSettingList = data;

                    if ($scope.OrgEvaluationScoreSettingList.EvaluationScore != null) {
                        $scope._orgManageSetting.BestScore = $scope.OrgEvaluationScoreSettingList.EvaluationScore.BestScore;
                        $scope._orgManageSetting.WorstScore = $scope.OrgEvaluationScoreSettingList.EvaluationScore.WorstScore;
                        $scope._orgManageSetting.UseColorCode = $scope.OrgEvaluationScoreSettingList.EvaluationScore.UseColorCode;

                    }
                    if ($scope.OrgEvaluationScoreSettingList.ScoreColorList.length > 0) {
                        $scope.organizatoinRatingList = data.ScoreColorList;

                    }

                });
            }
        };

        getOrgEvaluationScoreSettingList();

        var bestWorstRating = function () {

            var best = $scope._orgManageSetting.BestScore;           
            //if ($scope._orgManageSetting.WorstScore == 0)
            //{
            //    $scope._orgManageSetting.WorstScore = 1;                
            //}

            var worst = $scope._orgManageSetting.WorstScore;            

            $scope.organizatoinRatingList = [];

            $scope.addArrowClass = '';
            $scope.upText = ''
            $scope.downText = '';


            if (parseInt(best) < parseInt(worst)) {
                for (var i = parseInt(best) ; i <= parseInt(worst) ; i++) {
                    $scope.organizatoinRatingList.push({ EvaluationPoint: i });
                    $scope.addArrowClass = 'up';
                    $scope.upText = 'Best';
                    $scope.downText = 'Worst';
                };

            }
            else {
                for (var i = parseInt(worst) ; i <= parseInt(best) ; i++) {
                    $scope.organizatoinRatingList.push({ EvaluationPoint: i });
                    $scope.addArrowClass = 'down';
                    $scope.upText = 'Worst';
                    $scope.downText = 'Best';
                };
            }

            angular.forEach($scope.organizatoinRatingList, function (code, num) {
                angular.forEach($scope.OrgEvaluationScoreSettingList.ScoreColorList, function (obj, key) {
                    if (code.EvaluationPoint == obj.EvaluationPoint) {
                        $scope.organizatoinRatingList[key].EvaluationColor = obj.EvaluationColor;
                    }
                });
            });
        };

        $scope.chngePositionArrow = function () {
            bestWorstRating();
        }

        $scope.saveBestWorstRating = function () {

            if (!_orgId || _orgId == '0') {
                return;
            }
            $scope._orgManageSetting.ScoreColorList = [];
            angular.forEach($scope.organizatoinRatingList, function (obj, key) {
                $scope._orgManageSetting.ScoreColorList.push({
                    EvaluationPoint: obj.EvaluationPoint,
                    EvaluationColor: obj.EvaluationColor,
                    EvaluationDescription: obj.EvaluationDescription
                })
            });

            API.post('/OrgSettings/OrgEvaluationScoreSettings', JSON.stringify($scope._orgManageSetting)).then(function (data) {
                getOrgEvaluationScoreSettingList();
            });

        }

        if (_orgId && _orgId !== '0') {
            GetOrgManagementSettings();
            bestWorstRating();
        }

    }]);

})(angular.module('AdminCoachModuleSPA'));