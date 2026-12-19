
(function (module) {

    module.controller('OrgKpmAndStatisticsCtrl', ['$scope', 'API', '$rootScope', function ($scope, API, $rootScope) {

        $scope._playCatagory = {
            PlayingCategoryId: 0,
            OrganizationId: '',
            AgeGroupId: null,
            TeamSkillLevelId: '',
            MaxRosterSize: 0,
            MinRosterSize: 0,
            PlayingCategoryName: '',
            IsActive: true,
            UseSettingsToAll: false,
        };

        var resetPlayCatagory = function () {
            $scope._playCatagory = {
                PlayingCategoryId: 0,
                OrganizationId: '',
                AgeGroupId: null,
                TeamSkillLevelId: '',
                MaxRosterSize: 0,
                MinRosterSize: 0,
                PlayingCategoryName: '',
                IsActive: true,
                UseSettingsToAll: false,
            };
        };

        $scope.pCatagory = '';

        var cleanPlayerCatagory = function () {
            $scope._playCatagory.AgeGroupId = null;
            $scope._playCatagory.TeamSkillLevelId = 0;
            $scope._playCatagoryMaxRosterSize = '';
            $scope._playCatagory.MinRosterSize = '';
            $scope._playCatagory.PlayingCategoryName = '';
        }

        $scope._setting = {
            ApplyTeamSettings: false,
            AllowToUse: false,
            TeamStatistics: [{
                OrgStatTypeId: '',
                OrganizationId: '',
                SportsId: '',
                PlayingCategoryId: '',
                StatTypeId: '',
                AllowToUse: false,
                StatisticsIds: [],
                IsActive: true
            }],

            BioSettings: [{
                PlayingCategoryId: 0,
                OrganizationId: '',
                AgeGroupId: '',
                TeamSkillLevelId: '',
                MaxRosterSize: '',
                MinRosterSize: '',
                PlayingCategoryName: '',
                MeasurementUnitId: '',
                IsActive: true,
            }],


        };



        $scope._ApplySettings = {
            OrganizationId: '',
            PlayingCategoryId: '',
            Apply: false,

        };

        var orgId;
        var sportId = 1;
        $scope._sportsName = '';
        if (localStorage._OrgId.length > 0 && localStorage._OrgId != undefined) {
            orgId = localStorage._OrgId;
        }

        if (localStorage._OrgSportsId && localStorage._OrgSportsId !== '0') {
            sportId = localStorage._OrgSportsId;
            $scope._sportsName = localStorage._OrgSportsName;
        }

        $scope._setting.BioSettings.OrganizationId = orgId;

        $scope.BioChecklist = true;
        $scope.bioTitle = '';
        var GetOrBiometricStandardList = function (playingCatagoryId, index) {
            API.get('/OrgSettings/GetOrgBioSettings/' + playingCatagoryId).then(function (data) {

                $scope.BioMeasurementList = [];
                $scope.BioMeasurementList = data;
                var template = '';

                if (typeof data === 'string') {
                    $scope.BioChecklist = false;
                    $scope.bioTitle = '';
                }
                else {
                    $scope.BioChecklist = true;

                    for (var i = 0; i < data.length; i++) {
                        $scope.bioTitle = "Organization Biometric Standards";
                        template += '<tr>' +
                        '<td><label>' + data[i].SubCategoryName + '</label>' +
                        '</td><td width="35%">' + data[i].TargetMeasure + '</td>' +
                        '<td width="25%" style="text-align:left;">' + data[i].MeasurementUnitName + '</td></tr>';
                    }
                    $('#bio_' + index).html('').append(template);
                };
            });
        }

        $scope.statsticsCheck = true;
        $scope.stsTitle = '';
        var GetStatisticList = function (playingCatagoryId, index) {
            API.get('/OrgSettings/GetOrgTeamStatistics/' + playingCatagoryId).then(function (data) {
                $scope.StatisticList = [];
                $scope.StatisticList = data;
                var statisticTemp = '';
                if (typeof data === 'string') {
                    $scope.statsticsCheck = false;
                    $scope.stsTitle = '';
                    statisticTemp += '<tr><td>' + data + '</td></tr>';
                    $('#statistics_' + index).html('').append(statisticTemp);
                }
                else {

                    $scope.statsticsCheck = true;
                    for (var i = 0; i < data.length; i++) {
                        $scope.stsTitle = "Set the Team Statistics Measurements (Baseball)";
                        statisticTemp += '<tr>' +
                                    '<td> ' + data[i].StatTypeName + '</td> <td>' + data[i].GameStatistics.Value + '</td> </tr>';
                    }
                    $('#statistics_' + index).html('').append(statisticTemp);
                };
            });
        }
        var GetPlayingCategoryList = function () {
            API.get('/OrgSettings/GetPlayingCategories/' + orgId + "/" + sportId).then(function (data) {
                $scope.PlayingCategoryList = data.PlayingCategories;
                $scope.IsApplied = data.IsApplied;

            });
        }

      

        var GetPlayAgeLevelList = function (isTrue) {
            API.get('/OrgSettings/GetPlayingCategoryLookups/' + orgId + "/" + sportId).then(function (data) {
                $scope.PlayingCategoryLookups = data;
                if (isTrue) {
                    $scope._playCatagory.AgeGroupId = ($scope.PlayingCategoryLookups.AGELEVEL.length > 0) ? $scope.PlayingCategoryLookups.AGELEVEL[0].Id : '';
                    $scope._playCatagory.TeamSkillLevelId = ($scope.PlayingCategoryLookups.TEAMSKILLLEVEL.length > 0) ? $scope.PlayingCategoryLookups.TEAMSKILLLEVEL[0].Id : '';
                }
            });
        };


        $scope.AddKPM = function (item) {

            $scope._kpmStatistics = {};
            $scope.BioMeasurementList = [];
            $scope._setting.BioSettings.PlayingCategoryName = item.PlayingCategoryName;
            $scope._setting.ApplyTeamSettings = item.UseSettingsToAll;
            GetOrBiometricStandardList(item.PlayingCategoryId);
            $scope.pCatagory = item.PlayingCategoryId;
            GetStatisticList(item.PlayingCategoryId);
            global.slideModalShow('#SetKpmAndStatsPlayingCategorySlider', '.page-header', 'L');
        };

        $scope.SetKpmAndStatsPlayingCategorySliderCloseBtn = function () {
            global.slideModalShow('#SetKpmAndStatsPlayingCategorySlider', '.page-header', 'L');
            $('#SetKpmAndStatsPlayingCategorySlider.popupSlide').attr('size', '');
        }

        $scope.SetKpmAndStatsPlayingCategorySliderCompExp = function () {
            global.slideModalMinMax('#SetKpmAndStatsPlayingCategorySlider', '.page-header', 'L');
        }



        $scope.ShowKpmDetaiils = function (playingCategoryId, index) {

            GetOrBiometricStandardList(playingCategoryId, index);
            GetStatisticList(playingCategoryId, index);
        };
        //sPlaying Catagory
        var GetPlayerCatagoryList = function () {
            API.get("/Ddl/GetAgeLevel").then(function (data) {
            });
        };

        $scope.AddPlayingCategory = function () {
            cleanPlayerCatagory();
            GetPlayAgeLevelList(true);
            $scope.Title = "Add Playing Category";
            global.slideModalShow('#AddPlayingCategorySlider', '.page-header', 'S');
        };

        $scope.AddPlayingCategorySliderCloseBtn = function () {
            global.slideModalShow('#AddPlayingCategorySlider', '.page-header', 'S');
            $('#AddPlayingCategorySlider.popupSlide').attr('size', '');
        }

        $scope.AddPlayingCategorySliderCompExp = function () {
            global.slideModalMinMax('#AddPlayingCategorySlider', '.page-header', 'S');

        }



        $scope.savePlayerCatagory = function () {

            $scope._playCatagory.OrganizationId = orgId;
            if ($scope._playCatagory.MaxRosterSize == "") {
                $scope._playCatagory.MaxRosterSize = 0;
            }
            if ($scope._playCatagory.MinRosterSize == "") {
                $scope._playCatagory.MinRosterSize = 0;
            }
            API.post('/Organization/OrgPlayingCategorySave', JSON.stringify($scope._playCatagory)).then(function (data) {
                GetPlayingCategoryList();
                //$('#playingCategoryModal').modal('hide');
                resetPlayCatagory();
                global.slideModalShow('#AddPlayingCategorySlider', '.page-header', 'S');
                $('#AddPlayingCategorySlider.popupSlide').attr('size', '');
            });
        };

        $scope.UpdatePlayingCatagory = function (item) {
            $scope._setting.BioSettings = {};
            $scope.Title = "Update Playing Category";
            angular.copy(item, $scope._playCatagory)
            GetPlayAgeLevelList(false);
            //  $('#playingCategoryModal').modal('show');

            global.slideModalShow('#AddPlayingCategorySlider', '.page-header', 'S');
        };
        //sEnd Playing Catagory
        $scope.saveKpmStatistics = function () {
            //sBiomesure


            $scope._setting.BioSettings = [];

            angular.forEach($scope.BioMeasurementList, function (data, key) {

                var setMeasurementUnitId = '';
                if (data.Id === undefined)
                {
                    if(data.MeasurementUnits.length>0)
                    {
                        setMeasurementUnitId = data.MeasurementUnits[0].Id;
                    } else {
                        setMeasurementUnitId = null;
                    }
                }

                $scope._setting.BioSettings.push({
                    OrgBioSettingId: data.OrgBioSettingId,
                    PlayingCategoryId: $scope.pCatagory,// data.PlayingCategoryId,
                    TargetMeasure: data.TargetMeasure,
                    BioCategoryId: data.SubBioCategoryId,
                    MeasurementUnitId: setMeasurementUnitId,

                //    icon: (area == 1) ? icon1 : (area == 2) ? icon2 : icon0,
                    IsActive: data.IsActive,
                    SportsId: sportId,
                    OrganizationId: orgId,
                });
            });

            //statistics
            $scope._setting.TeamStatistics = [];
            $scope._setting.TeamStatistics.StatisticsIds = [];
            angular.forEach($scope.StatisticList, function (data, key) {
                var MultipleIds = [];
                angular.forEach(data.GameStatistics, function (obj, key) {
                    if (obj.IsChecked === true) {
                        MultipleIds.push(obj.Id);
                    }
                });
                $scope._setting.TeamStatistics.push({
                    OrgStatTypeId: data.OrgStatTypeId,
                    OrganizationId: data.OrganizationId,
                    SportsId: sportId,
                    PlayingCategoryId: $scope.pCatagory,// data.PlayingCategoryId,
                    StatTypeId: data.StatTypeId,
                    IsActive: data.IsActive,
                    StatisticsIds: MultipleIds,
                    AllowToUse: $scope._setting.AllowToUse,
                    OrganizationId: orgId,
                });
            });

           // alert(JSON.stringify($scope._setting));

            API.post('/OrgSettings/SaveAllTeamSettings/', JSON.stringify($scope._setting)).then(function (data) {
                GetPlayingCategoryList();
                //   $('#playingCategory').modal('hide');
                global.slideModalShow('#SetKpmAndStatsPlayingCategorySlider', '.page-header', 'L');
                $('#SetKpmAndStatsPlayingCategorySlider.popupSlide').attr('size', '');
            });
        }


        $scope.ApplyThisSetting = function (item) {
            var bool;

            if (item.PlayingCategory === 'undefined') {
                item.PlayingCategory = false;
                bool = true;
            }
            if (item.PlayingCategory === true) {
                bool = true;

            } else {
                bool = false;
            }

            $scope._ApplySettings.OrganizationId = orgId;
            $scope._ApplySettings.PlayingCategoryId = item.PlayingCategoryId;
            $scope._ApplySettings.Apply = item.PlayingCategory;

            if (confirm('Do you want to apply Biometric and Statistics  settings for all playing categories?')) {
                API.post('/OrgSettings/ApplyPlayingCategory', JSON.stringify($scope._ApplySettings)).then(function (data) {

                    //$("#refreshPanel").html("");
                    GetPlayingCategoryList();


                });
            }
            else {
                if (bool === true) {
                    item.PlayingCategory = false;
                }
                else {
                    item.PlayingCategory = true;
                }
            }
        };

        $scope.deleteKLM = function (PlayingCategoryId) {
            if (confirm('Do you want to delete?')) {
                API.delete("/OrgSettings/DelPlayingCategory/" + PlayingCategoryId).then(function (data) {
                    GetPlayingCategoryList();
                });
            }
        };

        $rootScope.getTeamAndSettings = function () {
            
            GetPlayingCategoryList();
        };

    }]);

})(angular.module('AdminCoachModuleSPA'));