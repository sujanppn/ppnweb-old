
(function (module) {

    module.controller('PreviousTeamInformationCtrl', ['$scope', 'API', 'localStorageService', function ($scope, API, localStorageService) {

        var _sportsID = 0;
        if (localStorage['_SelectedSportsId'] && localStorage['_SelectedSportsId'] !== '0') {
            _sportsID = localStorage['_SelectedSportsId'];
        }

        $scope.PreTeamInfo = {
            PreviousTeamId: '0',
            OrganizationName: '',
            PrevSportsId: '',
            AgeLevelId: '',
            TeamSkillLevelId: '',
            PrevTeamName: '',
            PrevPlayLevelId: '',
            PrevCoachName: '',
            CoachPhoneNumber: '',
            PrevPositionIds: [],
            Email: '',
            VisibilityMode: '1',
            UserId:0

        };

        // if parent 
        if (localStorage._UserType) {
            $scope._userType = localStorage._UserType;
        }
        var _selectedChildUserId = 0;
        var _selectedSportsId = 0;
        var _isParent = false;
        if ($scope._userType === "Parent") {
            _isParent = true;
            _selectedChildUserId = localStorageService.getSelectdChildUserId();
            _selectedSportsId = localStorage['_SelectedSportsId'];
        }

        //var getvisibilityMode = function () {
        //    API.get("/Values/GetVisibilityModes").then(function (data) {
        //        $scope.GetVisibilityModeList = data;            
        //    });
        //}

        var GetPreTeamInfoList = function () {

            var url = "/Profile/GetPreviousTeam/" + _sportsID + "/" + 0;

            if (_isParent)
                url = "/Profile/GetPreviousTeam/" + _selectedSportsId + "/" + _selectedChildUserId;

            API.get(url, false).then(function (data) {
                if (data && data['Data']) {
                    $scope.PreTeamList = data['Data'];
                }
            });
        }

        if (_sportsID || _selectedSportsId) {
            GetPreTeamInfoList();
        }

        API.get("/SportsType", false).then(function (data) {
            $scope.GetSportList = data;
            $scope.PreTeamInfo.PrevSportsId = ($scope.GetSportList.length > 0) ? $scope.GetSportList[0].Id : '';
            $scope.SelectedIndexChangeBySportId();
        });

        $scope.SelectedIndexChangeBySportId = function () {

            API.get("/SportsType/GetSportPositions/" + $scope.PreTeamInfo.PrevSportsId).then(function (data) {
                $scope.SportPositionList = data;
                $scope.PreTeamInfo.PrevPositionId = ($scope.SportPositionList.length > 0) ? $scope.SportPositionList[0].Id : '';
            });

            API.get("/Ddl/GetTeamSkillLevel/" + $scope.PreTeamInfo.PrevSportsId, false).then(function (data) {
                $scope.TeamSkillLevelList = data;
                $scope.PreTeamInfo.TeamSkillLevelId = ($scope.TeamSkillLevelList.length > 0) ? $scope.TeamSkillLevelList[0].Id : '';
            });

        }

        //sGetPlayLavelList
        //API.get("/PlayLevel").then(function (data) {
        //    $scope.GetPlayList = data;
        //    $scope.PreTeamInfo.PrevPlayLevelId = ($scope.GetPlayList.length > 0) ? $scope.GetPlayList[0].Id : '';
        //});

        var GetAgeLevelList = function (isInit) {
            API.get("/Ddl/GetAgeLevel", false).then(function (data) {
                $scope.AgeLevelList = data;
                if (isInit) { $scope.PreTeamInfo.AgeLevelId = ($scope.AgeLevelList.length > 0) ? $scope.AgeLevelList[0].Id : ''; }
            });
        };

        var GetTeamSkillLevelList = function (isInit) {
            API.get("/Ddl/GetTeamSkillLevel/" + $scope.PreTeamInfo.PrevSportsId, false).then(function (data) {
                $scope.TeamSkillLevelList = data;
                if (isInit) { $scope.PreTeamInfo.TeamSkillLevelId = ($scope.TeamSkillLevelList.length > 0) ? $scope.TeamSkillLevelList[0].Id : ''; }
            });
        };

        var _CleanForm = function () {
            $scope.modelErrors = [];
            $scope.PreTeamInfo = {};
            $scope.PreTeamInfo.TitleName = "New Previous Teams ";
            $scope.PreTeamInfo.PreviousTeamId = '0',
            $scope.PreTeamInfo.VisibilityMode = '1';
            $scope.PreTeamInfo.PrevSportsId = ($scope.GetSportList.length > 0) ? $scope.GetSportList[0].Id : '';
            $scope.PreTeamInfo.PrevPositionId = ($scope.SportPositionList.length > 0) ? $scope.SportPositionList[0].Id : '';
            // $scope.PreTeamInfo.PrevPlayLevelId = ($scope.GetPlayList && $scope.GetPlayList.length > 0) ? $scope.GetPlayList[0].Id : '';
        };


        $scope.close = function () {
            _CleanForm();
        }

        $scope.AddPreviousTeam = function () {
            $scope.modelErrors = [];
            $scope.TitleName = "Add Previous Team";
            _CleanForm();
            //getvisibilityMode(true);
            GetAgeLevelList(true)
            GetTeamSkillLevelList(true);
            global.slideModalShow('#PreviousTeamSlider', '.page-header', 'M');
        }

        $scope.PreviousTeamSliderCloseBtn = function () {
            global.slideModalShow('#PreviousTeamSlider', '.page-header', 'M');
            $('#PreviousTeamSlider.popupSlide').removeAttr('size');
        };

        $scope.PreviousTeamSliderCompExp = function () {
            global.slideModalMinMax('#PreviousTeamSlider', '.page-header', 'M');
        }

        $scope.summmintPreTeamInfo = function () {

            $scope.PreTeamInfo.PrevPositionIds = [];
            angular.forEach($scope.SportPositionList, function (data, key) {
                if (data.IsChecked === true) {
                    $scope.PreTeamInfo.PrevPositionIds.push(data.Id);
                }
            });
            if (_isParent)
                $scope.PreTeamInfo.UserId = _selectedChildUserId;

            API.post("/Profile/SavePreviousTeam", JSON.stringify($scope.PreTeamInfo)).then(function (data) {
                $scope.sucess = 'Your Request Success';
                $("#add-p-team").modal('hide');
                GetPreTeamInfoList();
                global.slideModalShow('#PreviousTeamSlider', '.page-header');
                $('#PreviousTeamSlider.popupSlide').removeAttr('size');

            })
        };

        $scope.updatePreTeamInfo = function (ObjPreTeamInfo) {
            angular.forEach($scope.SportPositionList, function (val, key) {
                angular.forEach(ObjPreTeamInfo.PrevPositionIds, function (v, k) {

                    if (val.Id === v) {
                        $scope.SportPositionList[key].IsChecked = true;
                    }
                });
            });
            $scope.TitleName = "Edit Previous Teams ";
            angular.copy(ObjPreTeamInfo, $scope.PreTeamInfo);
            //getvisibilityMode(false);
            GetAgeLevelList(false)
            GetTeamSkillLevelList(false);
            //  $("#add-p-team").modal('show');
            global.slideModalShow('#PreviousTeamSlider', '.page-header', 'M');
        }

        $scope.deletePreviousTeam = function (previousId) {
            if (confirm('Do you want to delete?')) {
                API.delete('/Profile/DelPreviousTeam/' + previousId).then(function (data) {
                    GetPreTeamInfoList();
                });
            }
        }

        $(window).resize(function () {
            var winHeight = $(window).height(),
                winWidth = $(window).width(),
                slideWidth;
            $('.popupSlide').each(function (elem) {
                size = $(this).attr('size');
                if (size == 'L') {
                    slideWidth = '95%';
                } else if (size == 'M') {
                    slideWidth = '75%';
                } else {
                    slideWidth = '50%';
                }

                if ($(this).find('.expandcompress i.fa').hasClass('fa-expand')) {
                    $(this).css({ 'width': slideWidth, 'height': winHeight });
                    $(this).find('.popupSlideBody').css({ 'height': winHeight, 'width': 100 + '%' });
                } else {
                    $(this).css({ 'width': winWidth, 'height': winHeight });
                    $(this).find('.popupSlideBody').css({ 'width': winWidth, 'height': winHeight });
                }
            });
        });

    }]);

})(angular.module('PlayerModuleSPA'));