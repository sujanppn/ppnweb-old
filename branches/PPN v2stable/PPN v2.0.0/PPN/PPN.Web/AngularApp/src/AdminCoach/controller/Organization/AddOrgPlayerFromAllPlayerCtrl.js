

(function (module) {

    module.controller('AddOrgPlayerFromAllPlayerCtrl', ['$scope', 'API', 'FileReaderJS', '$upload', '$location', '$window',
        function ($scope, API, FileReaderJS, $upload, $location, $window) {
            var _orgId = 0;
            var _seasonI = 0;

            if (localStorage._OrgId) {
                _orgId = localStorage._OrgId;
            }

            if (localStorage._OrgSeasonId) {
                _seasonId = localStorage._OrgSeasonId;
            }

            $scope.$on('addPlayerActive', function (event, data) {

                getEthnicities(true);
                getSportsType(true);
                getAvailableStates(true);
                getUserStatusLookup();
                getSeason();

            });

            $scope.modelErrors = [];
            $scope._d = {};
            $scope.IsShowAlert = true;
            $scope._info = {
                FirstName: '',
                LastName: '',
                PlayerEmail: '',
                UserProfileImage: '',
                Gender: 'M',
                Ethnicity: '',
                DateOfBirth: '',
                SportsId: '1',
                AvailableId: '',
                Availability: 0,
                UnAvailabilityNote: '',
                AvailableState: '',
                DailyCalorieTarget: 800,
                HeightFeet: 0,
                HeightInch: '',
                Weight: 0,
                WeightUnitId: 10,
                howyouhear: 'Internet',
                Stayinformed: false,
                UserStatusId: '',
                SeasonId: '',
                OrganizationId: _orgId,
                GroupId: '',
                OrgGroupId:''
            };

            var resetInfoModel = function () {
                $scope._info = {
                    FirstName: '',
                    LastName: '',
                    PlayerEmail: '',
                    UserProfileImage: '',
                    Gender: 'M',
                    Ethnicity: '',
                    DateOfBirth: '',
                    SportsId: '1',
                    AvailableId: '',
                    Availability: 0,
                    UnAvailabilityNote: '',
                    AvailableState: '',
                    DailyCalorieTarget: 800,
                    HeightFeet: 0,
                    HeightInch: '',
                    Weight: 0,
                    WeightUnitId: 10,
                    howyouhear: 'Internet',
                    Stayinformed: false,
                    UserStatusId: '',
                    SeasonId: '',
                    OrganizationId: _orgId,
                    OrgGroupId: ''
                };
            };


            $scope.Heading = 'Add Player';
            $scope.seasonList = [];
            $scope.groupList = [];

            $scope.userStatusLookup = [];
            // Player Profile Image upload
            $scope.UserProfileImage = baseURL + '/Content/images/dummy-profile-img.png';
            $scope.myCroppedImage = '';
            $scope.UploadImage = function () {
                if ($scope.myCroppedImage.length > 500) {
                    $scope.UserProfileImage = $scope.myCroppedImage;
                }
            }

            var handleFileSelect = function (evt) {
                var file = evt.currentTarget.files[0];
                if (window.FileReader) {
                    var reader = new FileReader();
                    reader.onload = function (evt) {
                        $scope.$apply(function ($scope) {
                            $scope.myImage = evt.target.result;
                        });
                    };
                    reader.readAsDataURL(file);
                }
                else {
                    //For safari and lower browsers
                    FileReaderJS.convertToBase64String($upload, file, $scope, 'myImage');
                }
            };

            angular.element(document.querySelector('#fileInput')).on('change', handleFileSelect);

            API.get("/Measurement/GetUnitsByType/Weight").then(function (data) {
                $scope.GetMeasurementList = data;
                //  $scope._info.WeightUnit = ($scope.GetMeasurementList.length > 0) ? $scope.GetMeasurementList[0].Id : '';

            }, function (r) {
                console.log(r);
            });

            $scope.BMI = '0.0';
            var caclBMI = function () {

                //http://www.calcbmi.com/

                if ($scope._info.HeightFeet != 0 && $scope._info.Weight != 0) {

                    $scope.feetToInch = $scope._info.HeightFeet * 12;
                    $scope.totalInch = parseInt($scope.feetToInch, 10) + parseInt($scope._info.HeightInch, 10);
                    $scope.squreInch = parseInt($scope.totalInch) * parseInt($scope.totalInch);


                    if ($scope._info.WeightUnit == 7) {
                        $scope.BMI = ((parseFloat(($scope._info.Weight) * 2.20462) * 703) / parseInt($scope.squreInch));

                    }

                    else if ($scope._info.WeightUnit == 10) {

                        $scope.BMI = ((parseFloat($scope._info.Weight) * 703) / parseInt($scope.squreInch));
                    }
                    else {
                        $scope.BMI = '0.0';
                    }
                }

            };

            $scope.calculateBmi = function () {
                caclBMI();

            };

            var LastUnit;
            $scope.calculateBmi1111 = function () {

                if ($scope._info.WeightUnit == 7 && LastUnit != 7) {
                    $scope._info.Weight = $scope._info.Weight / 2.20462;
                    LastUnit = 7;
                }
                //Lbs
                if ($scope._info.WeightUnit == 10 && LastUnit != 10) {
                    $scope._info.Weight = $scope._info.Weight * 2.20462;
                    LastUnit = 10;
                };
                caclBMI();
            };

            //var getPlayerInfo = function () {
            //    API.get("/Profile/GetBasicInitialInfo").then(function (data) {

            //        if (data != null && data != undefined && data != '') {

            //            if (data.FirstName == "" && data.LastName == "" && data.Gender == null) {
            //                $scope._info = $scope._info;
            //                $scope._info.Email = data.Email;
            //            }

            //            else {

            //                $scope._info = data;

            //            }
            //            if (data.WeightUnit == null) {
            //                $scope._info.WeightUnit = 10;
            //            }
            //            caclBMI();
            //            var tempDOB = $scope._info.DateOfBirth;
            //            $scope._info.DateOfBirth = moment(tempDOB).format('MM/DD/YYYY');

            //            if ($scope._info.UserProfileImage != null && $scope._info.UserProfileImage != '') {
            //                $scope.UserProfileImage = $scope._info.UserProfileImage;
            //            }
            //            else {
            //                $scope._info.UserProfileImage = baseURL + '/Content/images/dummy-profile-img.png';
            //            }


            //            if ($scope._info.UserProfileImage != null && $scope._info.UserProfileImage != '') {

            //                $scope.UserProfileImage = $scope._info.UserProfileImage + '?' + (new Date).toString();
            //                localStorage._ProfileImage = $scope.UserProfileImage;

            //                $("#navUserPhoto").attr('src', localStorage._ProfileImage);
            //            }
            //            else {
            //                $scope._info.UserProfileImage = baseURL + '/Content/images/dummy-profile-img.png';
            //            }
            //        }

            //    });
            //};

            var getEthnicities = function (isInit) {
                API.get("/Values/GetEthnicity").then(function (data) {
                    $scope._d.Ethnicities = data;
                    if (isInit) {
                        // $scope._info.Ethnicity = ($scope._d.Ethnicities.length > 0) ? $scope._d.Ethnicities[0].Id : '';
                    }
                });
            };

            var getSportsType = function (isInit) {
                API.get("/SportsType").then(function (data) {
                    $scope._d.SportsList = data;
                    if (isInit) {
                        $scope._info.SportsId = $scope._d.SportsList[0].Id;
                    }
                });
            };

            var getAvailableStates = function (isInit) {
                API.get("/AvailableState").then(function (data) {
                    $scope._d.AvailableStates = data;
                    if (isInit) {
                        $scope._info.Availability = 0;
                    }
                });
            };


            $scope.confirmOk = function () {
                API.post("/OrgPlayer/PlayerInsertByCoach", JSON.stringify($scope._info)).then(function (data) {
                    $scope._info = {};
                    $scope.AddPlayerFromAllPlayerSliderCloseBtn();
                    resetInfoModel();
                });
            };



            $scope.getOrgGroups = function () {

                var getModel = {};
                getModel.OrganizationId = _orgId;
                getModel.ShowAll = 1;
                API.getWithParams("/organization/GetOrgGroup", getModel).then(function (data) {
                    $scope.groupList.push({ OrgGroupId: -1, Name: '--select group--' });
                    if (data && data.Data && data.Data.Groups) {

                        angular.forEach(data.Data.Groups, function (item, key) {
                            var model = {
                                OrgGroupId: item.OrgGroupId,
                                Name: item.Name
                            }
                            $scope.groupList.push(model);
                        });

                        $scope._info.GroupId = -1;
                    }

                });

            }; $scope.getOrgGroups();

            $scope._savePlayerInfo = function () {

                var currentStatus = global.getMatchedPropertyByProperty($scope.userStatusLookup, "Id", $scope._info.UserStatusId, "LookUp");

                //console.log(JSON.stringify($scope._info));
                //return;

                API.post("/OrgPlayer/PlayerInsertByCoach", JSON.stringify($scope._info)).then(function (data) {
                    $scope._info = {};
                    $scope.AddPlayerFromAllPlayerSliderCloseBtn();
                    resetInfoModel();
                    $scope.$parent.GetContractStatusWiseOrgPlayerCount();
                    $scope.$parent.callFromChildFun();
                });

            };


            //  getPlayerInfo();

            var getUserStatusLookup = function () {
                API.get('/CommonLookup/GetGeneralLookupJSON/USERSTATUS').then(function (data) {
                    if (data['USERSTATUS']) {
                        $scope.userStatusLookup = data['USERSTATUS'];
                        $scope._info.UserStatusId = $scope.userStatusLookup[1].Id;
                    }
                });
            }

            $scope.getStaust = function (id) {

                var currentStatus = global.getMatchedPropertyByProperty($scope.userStatusLookup, "Id", id, "LookUp");

                if (currentStatus == 'activeUserstatus') {
                    $scope.IsShowAlert = true;
                } else {
                    $scope.IsShowAlert = false;
                }
            };


            var getSeason = function () {
                API.getWithParams('/organization/getcurrentfutureorgseason/' + _orgId, { ShowLoader: true }).then(function (data) {
                    $scope.seasonList = data.Data;
                    $scope._info.SeasonId = ($scope.seasonList && $scope.seasonList.length) ? $scope.seasonList[0].SeasonId : "";
                });
            };

            $scope.$watch('_info.Gender', function (newVal, oldVal) {
                if (newVal === 'M') {
                    $('.female').removeClass('female1');

                    $('.male').addClass('male1');
                }
                else {
                    $('.male').removeClass('male1');
                    $('.female').addClass('female1');
                }
            });

            $scope.AddPlayerFromAllPlayerSliderCloseBtn = function () {
                global.slideModalShow('#AddPlayerFromAllPlayerSlider', '.page-header', 'S');
                $('#noteInOrgPlayersSlider.popupSlide').attr('size', '');
            };
            $scope.AddPlayerFromAllPlayerSliderCompExp = function () {
                global.slideModalMinMax('#AddPlayerFromAllPlayerSlider', '.page-header', 'S');
            };


        }]);


})(angular.module('AdminCoachModuleSPA'));