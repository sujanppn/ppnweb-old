
(function (module) {

    module.controller('SportInformationCtrl', ['$scope', 'API', 'blockUI', function ($scope, API, blockUI) {

        var userTimezone = new Date().getTimezoneOffset() * (-1);

        $scope._newCoachSports = {

            SportId: '',
            Biography: ''

        };
        var _sportsID = 0;
        if (localStorage._OrgSportsId && localStorage._OrgSportsId !== '0') {
            try {
                _sportsID = parseInt(localStorage._OrgSportsId);
            } catch (e) {

            }
        }

        $scope.isDisabled = false;

        var cleanSport = function () {
            $scope.modelErrors = [];
            $scope._newCoachSports.Biography = '';
        };

        $scope.close = function () {
            cleanSport();
        };
        $scope.GetSportInfoList = {};
        var getSportsInfo = function () {
            API.get("/CoachProfile/GetSportsInfo").then(function (data) {
                if (data.Biography == null) {
                    data.Biography = '';
                }
                if (data && data['Data'])
                {
                    $scope.GetSportInfoList = data['Data'];
                }                

                if ($scope.GetSportInfoList.length > 0) {
                    $scope.isDisabled = false;
                }

            });
        };

        getSportsInfo();

        var getSportsList = function (isInit) {
            API.get("/SportsType").then(function (data) {

                $scope.GetSportList = data;

                if (isInit) {
                    //$scope._newCoachSports.SportId = _sportsID;

                    //$scope._newCoachSports.SportId = ($scope.GetSportList.length > 0) ? $scope.GetSportList[0].Id : '';
                }
            });
        };
        getSportsList(true);

        $scope.AddForm = function () {
            $scope.modelErrors = [];
            $scope._newCoachSports = {};
            $scope._newCoachSports.SportId = _sportsID;
            $scope.TitleName = "Add Sport Information";
            global.slideModalShow('#SportsInformationSlider', '.page-header', 'M');
            // $("#add-sport").modal('show');
        };


        $scope.SportsInformationSliderCloseBtn = function () {
            global.slideModalShow('#SportsInformationSlider', '.page-header', 'M');
            $('#SportsInformationSlider.popupSlide').attr('size', '');
        }

        $scope.SportsInformationSliderCompExp = function () {
            global.slideModalMinMax('#SportsInformationSlider', '.page-header', 'M');
        }




        $scope._editSportsInfo = function (item) {

            $scope._newCoachSports = {};
            getSportsList(false);
            angular.copy(item, $scope._newCoachSports);
            $scope.TitleName = "Edit Sport Information";
            global.slideModalShow('#SportsInformationSlider', '.page-header', 'M');

        }


        $scope.summitSportInfo = function () {
            var isModelValid = true;
            if (isModelValid) {
                API.post("/CoachProfile/SaveSportsInfo", JSON.stringify($scope._newCoachSports)).then(function (data) {
                    getSportsInfo();
                    global.slideModalShow('#SportsInformationSlider', '.page-header', 'L');
                    $('#SportsInformationSlider.popupSlide').attr('size', '');
                });
            }
        }

        $scope._deleteSportsInfo = function (sportId) {
            if (confirm('Do you want to delete?')) {
                blockUI.start('Deleting..');
                API.delete("/CoachProfile/DelSportsInfo/" + sportId).then(function (data) {
                    getSportsInfo();
                    blockUI.stop();
                    $scope.isDisabled = false;
                });
            }
        };

    }]);

})(angular.module('AdminCoachModuleSPA'));
