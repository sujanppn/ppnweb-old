

(function (module) {

    module.controller('PreTeamInfoCtrl', ['$scope', 'API', function ($scope, API) {

        var userTimezone = new Date().getTimezoneOffset() * (-1);
        $scope.CoachPreTeamInfo = {
            PreviousTeamId: '0',
            OrganizationName: '',
            PrevSportsId: '',
            PrevTeamName: '',
            PrevPlayLevelId: '',
            PrevCoachName: '',
            AgeLevelId: '',
            TeamSkillLevelId: '',
            CoachPhoneNumber: '',
            PrevPositionId: '',
            Email: '',
            VisibilityMode: null,
        };

        var GetCoachPreTeamInfoList = function () {
            API.get("/CoachProfile/GetPreviousTeam").then(function (data) {
                $scope.PreTeamList = data;
            });
        }
        $scope.GetPlayList = [];

        GetCoachPreTeamInfoList();

        API.get("/SportsType").then(function (data) {
            $scope.GetSportList = data;
            $scope.CoachPreTeamInfo.PrevSportsId = ($scope.GetSportList.length > 0) ? $scope.GetSportList[0].Id : '';
            $scope.SelectedIndexChangeBySportId();
        });

        $scope.SelectedIndexChangeBySportId = function () {
            API.get("/SportsType/GetSportPositions/" + $scope.CoachPreTeamInfo.PrevSportsId).then(function (data) {
                $scope.SportPositionList = data;
                $scope.CoachPreTeamInfo.PrevPositionId = ($scope.SportPositionList.length > 0) ? $scope.SportPositionList[0].Id : '';
            });

            API.get("/Ddl/GetTeamSkillLevel/" + $scope.CoachPreTeamInfo.PrevSportsId).then(function (data) {
                $scope.TeamSkillLevelList = data;
                $scope.TeamSkillLevelList.push({ Id: -1, Value: 'N/A' });
                $scope.CoachPreTeamInfo.TeamSkillLevelId = ($scope.TeamSkillLevelList.length > 0) ? $scope.TeamSkillLevelList[0].Id : '';
            });
        }
        var GetAgeLevelList = function (isInit) {
            API.get("/Ddl/GetAgeLevel", false).then(function (data) {
                $scope.AgeLevelList = data;
                if (isInit) { $scope.CoachPreTeamInfo.AgeLevelId = ($scope.AgeLevelList.length > 0) ? $scope.AgeLevelList[0].Id : ''; }
            });
        };

        var GetTeamSkillLevelList = function (isInit) {
            API.get("/Ddl/GetTeamSkillLevel/" + $scope.CoachPreTeamInfo.PrevSportsId, false).then(function (data) {
                $scope.TeamSkillLevelList = data;
                $scope.TeamSkillLevelList.push({ Id: -1, Value: 'N/A' });
                if (isInit) { $scope.CoachPreTeamInfo.TeamSkillLevelId = ($scope.TeamSkillLevelList.length > 0) ? $scope.TeamSkillLevelList[0].Id : ''; }
            });
        };


        //sGetPlayLavelList
        //API.get("/PlayLevel").then(function (data) {
        //    $scope.GetPlayList = data;
        //    $scope.CoachPreTeamInfo.PrevPlayLevelId = ($scope.GetPlayList.length > 0) ? $scope.GetPlayList[0].Id : '';
        //});

        var getvisibilityMode = function (isInit) {
            API.get("/Values/GetVisibilityModes").then(function (data) {
                $scope.GetVisibilityModeList = data;
                if (isInit) { $scope.CoachPreTeamInfo.VisibilityMode = ($scope.GetVisibilityModeList.length > 0) ? $scope.GetVisibilityModeList[0].Id : ''; }
            });
        };

        var _CleanForm = function () {
            $scope.modelErrors = [];
            $scope.CoachPreTeamInfo.TitleName = "New Previous Team";
            $scope.CoachPreTeamInfo = {};
            $scope.CoachPreTeamInfo.PreviousTeamId = '0',
            $scope.CoachPreTeamInfo.PrevSportsId = ($scope.GetSportList.length > 0) ? $scope.GetSportList[0].Id : '';
            $scope.CoachPreTeamInfo.PrevPositionId = ($scope.SportPositionList.length > 0) ? $scope.SportPositionList[0].Id : '';
            //$scope.CoachPreTeamInfo.PrevPlayLevelId = ($scope.GetPlayList && $scope.GetPlayList.length > 0) ? $scope.GetPlayList[0].Id : '';
            //GetCoachPreTeamInfoList();
        };


        $scope.close = function () {
            _CleanForm();
            //GetCoachPreTeamInfoList();
        }

        $scope.AddPreviousTeam = function () {
            $scope.modelErrors = [];
            $scope.TitleName = "Add Previous Team";
            _CleanForm();
            //getvisibilityMode(true);
            GetAgeLevelList(true)
            GetTeamSkillLevelList(true);
            //    $("#add-p-team").modal('show');
            global.slideModalShow('#CoachHistorySlider', '.page-header', 'S');

        }

        $scope.CoachHistorySliderCloseBtn = function () {
            global.slideModalShow('#CoachHistorySlider', '.page-header', 'S');
            $('#CoachHistorySlider.popupSlide').attr('size', '');
        }

        $scope.CoachHistorySliderCompExp = function () {
            global.slideModalMinMax('#CoachHistorySlider', '.page-header', 'S');

        }



        $scope.summmintCoachPreTeamInfo = function () {

            var isModelValid = true;
            if (isModelValid) {
                if ($scope.CoachPreTeamInfo.TeamSkillLevelId < 0) {
                    $scope.CoachPreTeamInfo.TeamSkillLevelId = '';
                }
                API.post("/CoachProfile/SavePreviousTeam", JSON.stringify($scope.CoachPreTeamInfo)).then(function (data) {
                    $scope.sucess = 'Your Request Success';
                    //$("#add-p-team").modal('hide');
                    GetCoachPreTeamInfoList();

                    global.slideModalShow('#CoachHistorySlider', '.page-header', 'S');
                    $('#CoachHistorySlider.popupSlide').attr('size', '');

                });

            }

        }

        $scope.updateCoachPreTeamInfo = function (ObjCoachPreTeamInfo) {
            $scope.TitleName = "Edit Previous Teams ";
            $scope.CoachPreTeamInfo = {};
            //getvisibilityMode(false);
            GetAgeLevelList(false)
            angular.copy(ObjCoachPreTeamInfo, $scope.CoachPreTeamInfo);
            $scope.CoachPreTeamInfo.PrevSportsId = ObjCoachPreTeamInfo.PrevSportsId;
            global.slideModalShow('#CoachHistorySlider', '.page-header', 'S');
            // $("#add-p-team").modal('show');
        }

        $scope.deletePreviousTeam = function (previousId) {
            if (confirm('Do you want to delete?')) {
                API.delete('/CoachProfile/DelPreviousTeam/' + previousId).then(function (data) {
                    GetCoachPreTeamInfoList();
                });
            }
        }

    }]);

})(angular.module('AdminCoachModuleSPA'));
