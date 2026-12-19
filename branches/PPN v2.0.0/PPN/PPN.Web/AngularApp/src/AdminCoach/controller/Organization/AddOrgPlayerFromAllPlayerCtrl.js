

(function (module) {

    module.controller('AddOrgPlayerFromAllPlayerCtrl', ['$scope', 'API', 'FileReaderJS', '$upload', '$location', '$window', '$timeout',
        function ($scope, API, FileReaderJS, $upload, $location, $window, $timeout) {
            var _orgId = 0;
            var _seasonId = 0;

            if (localStorage._OrgId) {
                _orgId = localStorage._OrgId;
            }

            if (localStorage._OrgSeasonId) {
                _seasonId = localStorage._OrgSeasonId;
            }

            $scope.MultiPlayers = [{ colId: '0', UserName: '', FirstName: '' }];
			$scope._lookupSeasonList = [];

            $scope.commonModel = {
                SelectedSeasonId: 0,
                OrgGroupId:0
            };

            $scope.addAnotherPlayer = function () {
                if ($scope.MultiPlayers.length != 0) {
                    var n = $scope.MultiPlayers.length;
                    if ($scope.MultiPlayers[n - 1].UserName == '' || $scope.MultiPlayers[n - 1].FirstName == '') {
                        alert("Please fill out the field");
                        return;
                    } else {
                        var newItemNo = parseInt($scope.MultiPlayers[n - 1].colId) + 1;
                        $scope.MultiPlayers.push({ 'colId': newItemNo, 'UserName': '', 'FirstName': '' });
                    }
                } else {
                    $scope.MultiPlayers = [{ colId: '0', UserName: '', FirstName: '' }];
                }
            };

            $scope.removePlayer = function (index) {
                $scope.MultiPlayers.splice(index, 1);
                if ($scope.MultiPlayers.length === 0 || $scope.MultiPlayers.length === null) {
                    $scope.MultiPlayers.push = [{ "colId": "0" }];
                }
            };



            $scope.$on('addPlayerActive', function (event, data) {
                getEthnicities(true);
                getSportsType(true);
                getAvailableStates(true);
                getUserStatusLookup();
                getSeason();

            });

			var getOrgSeasonList = function (isInit) {
				API.get('/Organization/getcurrentfutureorgseason/' + _orgId).then(function (data) {
					if (data.Data.length > 0) {
						$scope._lookupSeasonList = data.Data;
						if (isInit) {
                            if (_seasonId && _seasonId !== '0') { 
                                var tempSeason = global.getMatchedPropertyByProperty($scope._lookupSeasonList, 'SeasonId', _seasonId, null);
                                if (tempSeason !== null) {
                                    $scope.commonModel.SelectedSeasonId = parseInt(_seasonId);
								}
							}
						}
					} else {
						$scope._lookupSeasonList = [];
					}
				});
			};

			$scope.$on('addMultiPlayer', function (event, data) {
				$scope.Heading = 'Add Multiple Players';
				$scope.MultiPlayers = [{ colId: '0', UserName: '', FirstName: '' }];
				getOrgSeasonList(true);
			});

            $scope.modelErrors = [];
            $scope._d = {};
            $scope.IsShowAlert = true;
            $scope._info = {
                FirstName: '',
                LastName: '',
                PlayerEmail: '',
                UserName: '',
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
                OrgGroupId: '',
                DontSendEmail: false,
                PhoneNumber: ''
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
                    OrgGroupId: '',
                    DontSendEmail: false
                };
            };


            $scope.Heading = 'Add Player';
            $scope.seasonList = [];
            $scope.groupList = [];

            $scope._dublicateUserList = [];

            $scope.userStatusLookup = [];
            // Player Profile Image upload
            $scope.UserProfileImage = baseURL + '/Content/images/dummy-profile-img.png';
            $scope.myCroppedImage = '';
            $scope.UploadImage = function () {
                if ($scope.myCroppedImage.length > 500) {
                    $scope.UserProfileImage = $scope.myCroppedImage;
                }
            };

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

				if (($scope._info.WeightUnit === 7 || $scope._info.WeightUnit === '7')  && LastUnit !== 7) {
                    $scope._info.Weight = $scope._info.Weight / 2.20462;
                    LastUnit = 7;
                }
                //Lbs
				if (($scope._info.WeightUnit === 10 || $scope._info.WeightUnit === '10')  && LastUnit !== 10) {
                    $scope._info.Weight = $scope._info.Weight * 2.20462;
                    LastUnit = 10;
                }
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
                            };
                            $scope.groupList.push(model);
                        });

                        $scope._info.GroupId = -1;
                    }

                });

            }; $scope.getOrgGroups();

            $scope._savePlayerInfo = function () {

                var currentStatus = global.getMatchedPropertyByProperty($scope.userStatusLookup, "Id", $scope._info.UserStatusId, "LookUp");

                API.post("/OrgPlayer/PlayerInsertByCoach", JSON.stringify($scope._info)).then(function (data) {
                    $scope._info = {};
                    $scope.AddPlayerFromAllPlayerSliderCloseBtn();
                    resetInfoModel();
                    $scope.$parent.GetContractStatusWiseOrgPlayerCount();
                    $scope.$parent.callFromChildFun();
                });

            };



            $scope._saveMultiplePlayerInfo = function () {

                var sendToObj = {
                    OrganizationId: _orgId,
                    OrgPlayerInfoModelList: $scope.MultiPlayers,
                    SeasonId: $scope.commonModel.SelectedSeasonId,
                    OrgGroupId: $scope.commonModel.OrgGroupId
                };

                API.post("/OrgPlayer/OrgPlayerBulkInsert", sendToObj).then(function (data) {
                    $scope.MultiPlayers = [{ colId: '0', UserName: '', FirstName: '' }];
                }, function (resp) {
                    $scope._dublicateUserList = [];
                    if (resp && resp.Data) {
                        $scope._dublicateUserList = resp.Data;
                    }
                    $timeout(function () {
                        $scope._dublicateUserList = [];
                    }, 5000);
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
            };

            $scope.getStaust = function (id) {

                var currentStatus = global.getMatchedPropertyByProperty($scope.userStatusLookup, "Id", id, "LookUp");

                if (currentStatus === 'activeUserstatus') {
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

            //add multipleRow

            //$scope.personalDetails = [
            //    {
            //        'fname': 'Muhammed',
            //        'lname': 'Shanid',
            //        'email': 'shanid@shanid.com'
            //    },
            //    {
            //        'fname': 'John',
            //        'lname': 'Abraham',
            //        'email': 'john@john.com'
            //    },
            //    {
            //        'fname': 'Roy',
            //        'lname': 'Mathew',
            //        'email': 'roy@roy.com'
            //    }];

            $scope.addNew = function (personalDetail) {
                //$scope.personalDetails.push({
                //    'fname': "",
                //    'lname': "",
                //    'email': ""
                //});
                var n = $scope.MultiPlayers.length;
                if (!$scope.MultiPlayers.length) {
                    $scope.MultiPlayers = [];
                    $scope.MultiPlayers.push({ 'colId': newItemNo, 'UserName': '', 'FirstName': '' });
                    return;
                }
                var newItemNo = parseInt($scope.MultiPlayers[n - 1].colId) + 1;
                $scope.MultiPlayers.push({ 'colId': newItemNo, 'UserName': '', 'FirstName': '' });
               
            };

            //$scope.remove = function () {
            //    var newDataList = [];
            //    $scope.selectedAll = false;
            //    angular.forEach($scope.personalDetails, function (selected) {
            //        if (!selected.selected) {
            //            newDataList.push(selected);
            //        }
            //    });
            //    $scope.personalDetails = newDataList;
            //};

            //$scope.checkAll = function () {
            //    if (!$scope.selectedAll) {
            //        $scope.selectedAll = true;
            //    } else {
            //        $scope.selectedAll = false;
            //    }
            //    angular.forEach($scope.personalDetails, function (personalDetail) {
            //        personalDetail.selected = $scope.selectedAll;
            //    });
            //};   



            //end multiple row


            $scope.AddPlayerFromAllPlayerSliderCloseBtn = function () {
                global.slideModalShow('#AddPlayerFromAllPlayerSlider', '.page-header', 'S');
                $('#noteInOrgPlayersSlider.popupSlide').attr('size', '');
            };
            $scope.AddPlayerFromAllPlayerSliderCompExp = function () {
                global.slideModalMinMax('#AddPlayerFromAllPlayerSlider', '.page-header', 'S');
            };

            $scope.AddMultiPlayerSliderCloseBtn = function () {
                global.slideModalShow('#AddMultiPlayerSlider', '.page-header', 'M');
            };
            $scope.AddMultiPlayerSliderCompExp = function () {
                global.slideModalMinMax('#AddMultiPlayerSlider', '.page-header', 'M');
			};

			
        }]);


})(angular.module('AdminCoachModuleSPA'));