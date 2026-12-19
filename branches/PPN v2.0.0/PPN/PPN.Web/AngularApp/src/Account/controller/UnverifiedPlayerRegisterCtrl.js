

(function (module) {

    module.controller("UnverifiedPlayerRegisterCtrl", ['$scope', '$http', '$timeout', 'API', 'DOBService', '$location', 'blockUI', '$compile', 'vcRecaptchaService','inform',
        function ($scope, $http, $timeout, API, DOBService, $location, blockUI, $compile, vcRecaptchaService, inform) {

            var path = $location.search();

            $scope._unverifiedPlayerModel = {
                UserName: path.uname,
                Email: '',
                Password: '',
                ConfirmPassword: '',
                FirstName: path.fname,
                LastName: '',
                DateOfBirth: '',
                Gender: 'M',
                SportsId: 0,
                HeightFeet: '',
                HeightInch: '',
                Weight: '',
                WeightUnit: '10',
                HighSchoolGraduation: '',
                JoinOrgId: path.orgid,
                MemberType: 1,
                EditionId:1
            };
            $scope._sportsList = [];
            $scope._OrgBrandImg = '';
            $scope._OrgLogo = '';
            $scope.sportDisabled = false;
            $scope.BMI = '0.0';
            // DOB
            $scope.dob = "";
            var nowDate = new Date();
            $scope.maxDobDate = (nowDate.getUTCFullYear() - 1) + "-12-31";
            var tenYearBack = '01/02/' + (parseInt(nowDate.getUTCFullYear()) - 10);  //new Date(nowDate.setYear(nowDate.getFullYear() - 10)); // // MM/dd/yyyy

            var getSportsType = function (id) {
                API.get("/SportsType").then(function (data) {
                    $scope._sportsList = data;
                    $scope._unverifiedPlayerModel.SportsId = id;
                    $scope.sportDisabled = true;
                });
            };

            if (path && typeof path.orgid !== 'undefined' && path.orgid !== '' && path.orgid !== null && path.orgid !== 0 && path.orgid !== '0') {

                $http.get(apiURL + '/OrgPublic/GetInfoByOrgId/' + path.orgid).then(function (data) {
                    if (data.data.Data) {
                        getSportsType(data.data.Data.SportsId);
                        $scope._OrgBrandImg = data.data.Data.BrandImage;
                        $scope._OrgLogo = data.data.Data.ProfilePhoto;
                        if (!$scope._OrgLogo) {
                            $scope._OrgLogo = baseURL + '/WebContent/assets/images/logo-sm.png' + global.getMillisecondQueryString();;
                        }
                    }

                }, function (r, s) {
                    console.log(r);
                });
            }

            function setCoachSession() {
                currentRole = currentRole || 'NotSet';
                $.get(baseURL + '/User/SetOrgRole/' + currentRole).success(function (dataRole) {

                    if (!data['IsFirstLogin']) {
                        $http.defaults.headers.common.Authorization = 'Bearer ' + localStorage._Token;
                        API.get("/Register/GetDefaultEventId").then(function (datae) {
                            if (eventMetaId) {
                                window.location = baseURL + "/admin-c#/event?eid=" + eventMetaId;
                            }
                            else if (datae > 0) {
                                localStorage._JoinToEventMetaId = datae;
                                window.location = baseURL + "/admin-c#/event?eid=" + localStorage._JoinToEventMetaId;
                            }
                            else {
                                if (returnPage === 'orgsetupwizard') {
                                    window.location = baseURL + '/admin-c#/orgsetupwizard';
                                }
                                else if (returnPage === 'reservation') {
                                    //redirect to reservation calendar
                                    window.location = baseURL + '/admin-c#/errorReservation';
                                    //window.open(baseURL + '/admin-c#/reservation?psOrgId=' + psOrgId + '&psLocId=' + psLocId + '&psId=' + psId, '_self');
                                }
                                else {
                                    window.location = baseURL + '/admin-c#/home';
                                }
                            }
                        });
                    } else {
                        if (eventMetaId) {
                            window.location = baseURL + "/admin-c#/event?eid=" + eventMetaId;
                        }
                        else {
                            if (returnPage === 'orgsetupwizard') {
                                window.location = baseURL + '/admin-c#/orgsetupwizard';
                            }
                            else if (returnPage === 'reservation') {
                                //redirect to reservation calendar
                                window.location = baseURL + '/admin-c#/errorReservation';
                                //window.open(baseURL + '/admin-c#/reservation?psOrgId=' + psOrgId + '&psLocId=' + psLocId + '&psId=' + psId, '_self');
                            }
                            else {
                                window.location = baseURL + '/admin-c#/home';
                            }
                        }
                    }

                });
            }


            var autoLogin = function (returnPage) {
                try {
                    
                    var commonBlock = blockUI.instances.get('commonBlockUI');
                    commonBlock.start('Updateing your profile..');

                    params = "grant_type=password&username=" + $scope._unverifiedPlayerModel.UserName + "&password=" + $scope._unverifiedPlayerModel.Password;

                    $timeout(function () { commonBlock.message('Authenticating user..'); }, 500);

                    $http({
                        url: tokenURL,
                        method: "POST",
                        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                        data: params
                    })
                        .success(function (data, status, headers, config) {

                            $(".error-msgLogin").hide();

                            global.clearLocalStorage();

                            localStorage._Token = data.access_token;
                            localStorage._Username = data.userName;
                            localStorage._RefreshToken = data.refresh_token;
                            localStorage._UserType = (data.UserType !== null && data.UserType !== undefined) ? data.UserType : '';

                            localStorage._TokenExpiresIn = data['expires_in'];
                            localStorage._TokenIssued = data['.issued'];
                            localStorage._TokenExpires = data['.expires'];
                            localStorage._IsProfileFilled = data['IsProfileFilled'];
                            //localStorage._DaysLeft = data['DaysLeft'];
                            localStorage._UserId = data['UserId'];
                            localStorage._FirstName = data['FirstName'];
                            localStorage._LastName = data['LastName'];
                            localStorage._OrgLogo = "";
                            localStorage._OrgLogoPublic = "";
                            localStorage._IsSuperUser = data["IsSuperUser"] ? data["IsSuperUser"] : "false";
                            localStorage._IsEmailVerified = data["IsEmailVerified"];
                            localStorage._AccountCreatedDate = data["AccountCreatedDate"] ? data["AccountCreatedDate"] : "";
                            localStorage._UserEmail = data['UserEmail'] ? data['UserEmail'] : "";

                            var tempSportsJSON = [];
                            try {
                                tempSportsJSON = JSON.parse(data['PlayerSports']).SportsList;
                                localStorage._PlayerSports = JSON.stringify(tempSportsJSON);
                                global.setSportsStorage();
                            } catch (e) {
                                localStorage._PlayerSports = '';
                            }

                            if (data['ProfileImage']) {
                                localStorage._ProfileImage = data['ProfileImage'];
                            }
                            else {
                                localStorage._ProfileImage = baseURL + '/Content/assets/images/ppn/user.jpg';
                            }

                            // redirect to dashboard
                            console.log('login success');

                            $timeout(function () {
                                commonBlock.message('Authentication success..');
                                window.location = baseURL + '/user-p#/playerhome';
                            }, 500);
                        })
                        .error(function (r, s) {
                            $timeout(function () {
                                commonBlock.message('Authentication failed..');
                                commonBlock.stop();
                            }, 500);
                        });
                } catch (e) {
                    console.log(e);
                }
            };


            $scope.savePlayerInfo = function () {

                if ($scope._unverifiedPlayerModel.Password === '123456' || $scope._unverifiedPlayerModel.Password === 123456) {
                    inform.add("The password you have chosen is default password. Please choose a different password", { "type": "danger", "ttl": 0, "html": true });
                    return;
                }

                API.post('/Register/SavePlayer', $scope._unverifiedPlayerModel).then(function (data) {
                    autoLogin('home');
                });
            };

            var getMesurementUnit = function () {
                API.get("/Measurement/GetUnitsByType/Weight").then(function (data) {

                    $scope.GetMeasurementList = data;
                    //$scope.PerInfo.WeightUnit = ($scope.GetMeasurementList.length > 0) ? $scope.GetMeasurementList[0].Id : '';

                    if (data && data.length > 0) {
                        for (var i = 0; i < data.length; i++) {
                            if (data[i].Value == 'lbs') {
                                lbsUnitId = data[i].Id;
                                $scope._unverifiedPlayerModel.WeightUnit = lbsUnitId;
                            }
                        }
                    }

                });
            }; getMesurementUnit();

            var caclBMI = function () {

                //calcbmi.com
                if ($scope._unverifiedPlayerModel.HeightFeet !== 0 && $scope._unverifiedPlayerModel.Weight !== 0) {

                    if ($scope._unverifiedPlayerModel.HeightInch == '') {
                        $scope._unverifiedPlayerModel.HeightInch = 0;
                    }
                    $scope.feetToInch = $scope._unverifiedPlayerModel.HeightFeet * 12;
                    $scope.totalInch = parseInt($scope.feetToInch, 10) + parseInt($scope._unverifiedPlayerModel.HeightInch, 10);
                    $scope.squreInch = parseInt($scope.totalInch) * parseInt($scope.totalInch);

                    if ($scope._unverifiedPlayerModel.WeightUnit === 7) {
                        $scope.BMI = ((parseFloat(($scope._unverifiedPlayerModel.Weight) * 2.20462) * 703) / parseInt($scope.squreInch));
                    }
                    else if ($scope._unverifiedPlayerModel.WeightUnit === 10) {
                        $scope.BMI = ((parseFloat($scope._unverifiedPlayerModel.Weight) * 703) / parseInt($scope.squreInch));
                    }
                }
                else {
                    $scope.BMI = '0.0';
                }

            };

            $scope.calculateBmi = function () {

                if ($scope._unverifiedPlayerModel.HeightFeet > 7) {
                    $scope._unverifiedPlayerModel.HeightFeet = 7;
                }
                if ($scope._unverifiedPlayerModel.HeightInch > 11) {
                    $scope._unverifiedPlayerModel.HeightInch = 11;
                }
                if ($scope._unverifiedPlayerModel.Weight > 700) {
                    $scope._unverifiedPlayerModel.Weight = 700;
                }
                caclBMI();
            };



        }]);

})(angular.module('AccountModule'));