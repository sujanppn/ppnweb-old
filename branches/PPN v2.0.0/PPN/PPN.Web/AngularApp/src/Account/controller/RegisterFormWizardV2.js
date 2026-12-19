

(function (module) {

    module.controller("RegisterFormWizardV2", ['$scope', '$http', '$timeout', 'API', 'DOBService', '$location', 'blockUI', '$compile', 'vcRecaptchaService',
        function ($scope, $http, $timeout, API, DOBService, $location, blockUI, $compile, vcRecaptchaService) {

            var baseUrl = $('base').first().attr("href");

            //$scope._OrgBrandImg = '';
            //$scope._OrgLogo = '';

            var bckgroundImg = localStorage._OrgBrandImg;
            if (bckgroundImg) {
                $('.front-register').css('background-image', 'url(' + bckgroundImg + ')');
            } else {
                $('.front-register').css('background-image', 'url(/WebContent/assets/images/slider/loginbg.png)');
            }

            $scope._m = {
                UserName: '',
                Email: '',
                Password: '',
                ConfirmPassword: '',
                MemberType: global.convertToInt(localStorage._InviteEditionCategoryId),
                FirstName: '',
                LastName: '',
                Gender: 'M',
                //Ethnicity: 1,
                DateOfBirth: "",//tenYearBack,
                SportsId: 1,
                HeightFeet: 0,
                HeightInch: 0,
                Weight: 0,
                Stayinformed: false,
                HighSchoolGraduation: '',
                WeightUnit: '10',
                EditionId: '',
                RecaptchaResponse: '',
                JoinOrgId: '',
                TeamCode: '',
                ExternalIdentifier: "",
                ExternalAccessToken: "",
                ProviderName: "",
                ExternalEmail: "",
                key: '6Lczlv8SAAAAAMFSqs4Ezxh2mIBiol_Gcw9V1k5D',
                SeasonId: 0
            };

            $timeout(function () {
                var html = "";
                html += '<div ';
                html += 'vc-recaptcha theme=' + '"light"' + ' ';
                html += 'key="_m.key" ';
                html += 'on-create=' + '"setWidgetId(widgetId)" ';
                html += 'on-success="setResponse(response)" ';
                html += 'on-expire="cbExpiration()"';
                html += '>';
                html += '</div>'
                $("#captchaId").html("").append(html);
                $compile($("#captchaId").contents())($scope);
            }, 1000);
            $scope.response = null;
            $scope.widgetId = null;
            $scope.setResponse = function (response) {
                $scope.response = response;
            };
            $scope.setWidgetId = function (widgetId) {
                $scope.widgetId = widgetId;
            };
            $scope.cbExpiration = function () {
                vcRecaptchaService.reload($scope.widgetId);
                $scope.response = null;
            };

            $scope._f = {
                UserName: '',
                Email: '',
                Password: '',
                ConfirmPassword: '',
                MemberType: global.convertToInt(localStorage._InviteEditionCategoryId),
                RecaptchaResponse: ''
            };

            $scope._d = {};
            var selectedSportsId = 0;

            var isValiedUrl = false;
            var _joinGroupId = 0;

            $("#g-recaptcha-response").val("");

            var path = $location.search();
            if (path && typeof path.jorgId != 'undefined' && path.jorgId != '' && path.jorgId != null && path.jorgId != 0 && path.jorgId != '0') {
                if (localStorage._OrgLogoPublic) {
                    $scope._OrgBrandImg = localStorage._OrgBrandImg;
                    $scope._OrgLogo = localStorage._OrgLogoPublic + global.getMillisecondQueryString();
                } else {
                    if (path && path.jeventMetaId && path.jeventMetaId != '0') {
                        localStorage._JoinToEventMetaId = path.jeventMetaId;
                    }
                    $http.get(apiURL + '/OrgPublic/GetInfoByOrgId/' + path.jorgId).then(function (data) {
                        if (data.data) {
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

                if ($scope._OrgBrandImg != '' && $scope._OrgBrandImg !== null) {
                    setTimeout(function () {
                        $('.front-register').css({ 'background': '#444 url(' + $scope._OrgBrandImg + ') no-repeat', 'background-size': 'cover' })
                    }, 1000);
                }

            }
            else if (path && path.teamcode && path.teamcode != '0' && path.type && path.type != '0') {
                API.get('/Teams/GetPublicTeam?code=' + path.teamcode).then(function (data) {

                    if (data && data.Data && data.Data.IsApproved == false && data.Data.IsPositionAvailable) {
                        if (path.type == 'pl') {
                            isValiedUrl = true;
                            $scope._f.MemberType = 1;
                            $scope.UserType = 'Player';
                            $scope._m.SportsId = data.Data.SportsId;
                            selectedSportsId = data.Data.SportsId;
                            $('.reg-div1-register-type').fadeOut(400);
                        }
                    } else {
                        location.assign(baseURL + "/invalidRequest.html");
                    }
                });
            }
            else if (path && path.groupcode && path.groupcode != '0') {
                $scope.PublicSportsId = parseInt(path.spId);
                API.get('/Teams/GetPublicGroup?code=' + path.groupcode).then(function (data) {
                    // console.log(JSON.stringify(data));
                    if (data && data.Data) {
                        $scope.PublicGroup = data.Data;
                        //if (path.type == 'pl') {
                        //    _joinGroupId = data.Data.OrgGroupId;
                        //    isValiedUrl = true;
                        //    $scope._f.MemberType = 1;
                        //    $scope.UserType = 'Player';
                        //    $scope._m.SportsId = parseInt(path.spId);
                        //    selectedSportsId = parseInt(path.spId);
                        //    $('.reg-div1-register-type').fadeOut(400);
                        //}
                    } else {
                        location.assign(baseURL + "/invalidRequest.html");
                    }

                }, function (errorRes) {
                    location.assign(baseURL + "/invalidRequest.html");
                });
            }

            if (path && path.ext_id && path.ext_provider && path.ext_email && path.ext_token) {
                $scope._m.ExternalIdentifier = path.ext_id;
                $scope._m.ExternalAccessToken = path.ext_token;
                $scope._m.ProviderName = path.ext_provider;
                $scope._m.ExternalEmail = path.ext_email;
            }

            $scope._OrgLogo = baseURL + '/WebContent/assets/images/logo-sm.png' + global.getMillisecondQueryString();


            $scope.hasJoinEventMetaId = localStorage["_JoinToEventMetaId"] ? true : false;
            // DOB
            $scope.dob = "";

            var nowDate = new Date();
            $scope.maxDobDate = (nowDate.getUTCFullYear() - 1) + "-12-31";
            var tenYearBack = '01/02/' + (parseInt(nowDate.getUTCFullYear()) - 10);  //new Date(nowDate.setYear(nowDate.getFullYear() - 10)); // // MM/dd/yyyy

            $scope.isNotInvite = false;
            $scope.isInvite = false;
            if (localStorage._InviteEditionCategoryId == undefined) {
                $scope.showRegDiv = true;
            } else {
                $scope.showRegDiv = false;
            }



            $scope.setRegisterAs = function (val) {
                $scope._f.MemberType = val;
                if ($scope._f.MemberType == 1) {
                    registerAs = 'Player';
                } else {
                    registerAs = 'Coach';
                }
                $scope.UserType = registerAs;

                if (path && path.groupcode && path.groupcode != '0') {
                    if ($scope._f.MemberType == 1) {
                        _joinGroupId = $scope.PublicGroup.OrgGroupId;
                        isValiedUrl = true;
                        $scope.UserType = 'Player';
                        $scope._m.SportsId = $scope.PublicSportsId;
                        selectedSportsId = $scope.PublicSportsId;
                    } else {
                        _joinGroupId = $scope.PublicGroup.OrgGroupId;
                        isValiedUrl = true;
                        $scope._f.MemberType = 2;
                        $scope.UserType = 'Coach';
                        $scope._m.SportsId = $scope.PublicSportsId;
                        selectedSportsId = $scope.PublicSportsId;
                    }
                }
                $('.reg-div1-register-type').fadeOut(400);
            };


            if ($scope._f.MemberType && $scope._f.MemberType != 'undefined' && $scope._f.MemberType != 0 && $scope._f.MemberType != '0' && $scope._f.MemberType != null) {
                $scope.isInvite = true;
                $scope.isNotInvite = false;
                $scope._f.MemberType = global.convertToInt(localStorage._InviteEditionCategoryId);
                var registerAs = '';
                if ($scope._f.MemberType == 1) {
                    registerAs = 'Player';
                } else {
                    registerAs = 'Coach';
                }
                $scope.UserType = registerAs;

                if (localStorage._EventGuid && localStorage._EventGuid != 'undefined' && localStorage._EventGuid != undefined && localStorage._EventGuid != '' && localStorage._EventGuid != null) {

                    if (typeof localStorage._InviteEditionCategoryId == 'undefined' || localStorage._InviteEditionCategoryId == '' || localStorage._InviteEditionCategoryId == null) {
                        $scope._f.MemberType = 1;
                    }
                }

            } else {
                $scope.isNotInvite = true;
                $scope.isInvite = false;
                $scope._f.MemberType = 1;
            }

            if (path && path.uType == 'co') {
                var registerAs = '';
                $scope._f.MemberType = 2;
                $scope.UserType = 'Coach';
                setTimeout(function () {
                    $('.reg-div1-register-type').fadeOut(400);
                }, 500);
            }

            function _clnInviteRecords() {
                try {
                    localStorage.removeItem('_InviteEmail');
                    localStorage.removeItem('_InviteMemberTypeId');
                    localStorage.removeItem('_InviteEditionCategoryId');
                    localStorage.removeItem('JoinType');
                    localStorage.removeItem('_usertype');
                } catch (e) {
                    console.log(e);
                }

            };

            var reset_mModel = function () {
                $scope._m = {
                    UserName: '',
                    LastName: '',
                    Email: '',
                    Password: '',
                    ConfirmPassword: '',
                    MemberType: global.convertToInt(localStorage._InviteEditionCategoryId),
                    FirstName: '',
                    LastName: '',
                    Gender: 'M',
                    //Ethnicity: 1,
                    DateOfBirth: tenYearBack,
                    SportsId: 1,
                    HeightFeet: 0,
                    HeightInch: 0,
                    Weight: 0,
                    Stayinformed: false,
                    HighSchoolGraduation: '',
                    WeightUnit: '10',
                    EditionId: '',
                    RecaptchaResponse: '',
                    JoinEventGuid: localStorage._EventGuid,
                    ForceRegister: false,
                    ExternalIdentifier: "",
                    ExternalAccessToken: "",
                    ProviderName: "",
                    ExternalEmail: "",
                    key: '6Lczlv8SAAAAAMFSqs4Ezxh2mIBiol_Gcw9V1k5D',
                    SeasonId: 0
                };
            };

            $scope.isError = false;
            $scope.isShowWaitMsg = false;

            if (localStorage._InviteMemberTypeId && localStorage._InviteMemberTypeId !== '0') {
                $scope.showMemberTypeDropdown = false;
                $scope.trueFalse = true;
                $scope._f.Email = localStorage._InviteEmail;
                _clnInviteRecords();
            };

            $('#errorMsg').attr("style", "");

            var password = document.getElementById("password"),
                confirm_password = document.getElementById("confirm_password");

            var testForCaptcha = document.getElementById("testCap");

            function validatePassword() {

                if (password.value != confirm_password.value) {
                    confirm_password.setCustomValidity("Passwords Don't Match");
                } else {
                    confirm_password.setCustomValidity('');
                }
            }

            password.onchange = validatePassword;
            confirm_password.onkeyup = validatePassword;

            var nextindex = 0;

            var nextFun = function () {

                var reqWidth = $('.reg-wrapper').width();

                if (nextindex == 0) {
                    $(".reg-widget").animate({ left: -(reqWidth + 40) });
                    $(".reg-nav-step2").css({ 'background-color': '#30B3F4' });
                    $(".rnss1").css({ 'background-color': '#30B3F4' });
                    setTimeout(function () {
                        $('.reg-wrapper').css({ 'height': $('.reg-div2').height() + 40 });
                    }, 100);
                    //regindex = false;
                    nextindex = 1;
                    $(".reg-prev").css({ 'display': 'inline-block' });

                } else if (nextindex == 1) {
                    $(".reg-widget").animate({ left: -2 * (reqWidth + 40) });
                    $(".reg-nav-step3").css({ 'background-color': '#30B3F4' });
                    $(".rnss2").css({ 'background-color': '#30B3F4' });
                    setTimeout(function () {
                        $('.reg-wrapper').css({ 'height': $('.reg-div3').height() + 40 });
                    }, 100);
                    //regindex = false;
                    nextindex = 2;
                    $(".reg-prev").css({ 'display': 'none' });

                } else {
                    $(".reg-prev").css({ 'display': 'none' });
                }

                //regindex = false;
                $scope.isShowWaitMsg = false;
                $scope.waitMsg = '';
                //nextindex = nextindex + 1;
            };

            var getSportsType = function (isInit) {
                API.get("/SportsType").then(function (data) {
                    $scope._d.SportsList = data;
                    if (isInit) {
                        $scope._m.SportsId = $scope._d.SportsList[0].Id;

                        if (isValiedUrl) {
                            $scope._m.SportsId = selectedSportsId;
                        }

                    }
                });
            };

            var getEthnicities = function (isInit) {
                API.get("/Values/GetEthnicity").then(function (data) {
                    $scope._d.Ethnicities = data;
                    if (isInit) {
                        // $scope._m.Ethnicity = ($scope._d.Ethnicities.length > 0) ? $scope._d.Ethnicities[0].Id : '';
                    }
                });
            };

            $scope.submitForm = function (isValid) {

                var getFData = function () {
                    $('#DisableDiv').fadeTo('slow', .6);
                    $('#DisableDiv').append('<div style="background-color:#E6E6E6;position: absolute;top:0;left:0;width: 100%;height:300%;z-index:1001;-moz-opacity: 0.8;opacity:.80;filter: alpha(opacity=80);" id="removeDiv"><img src="WebContent/images/loading.gif" style="background-color:transparent;position:fixed; top:40%; left:46%;" /></div>');
                    setTimeout(function () {
                        GetData()
                    }, 600)
                }; getFData();

                function GetData() {

                    $scope.isShowWaitMsg = true;
                    $scope.waitMsg = "Please Wait......";
                    $scope.isError = false;

                    $scope._m.UserName = $scope._f.UserName;
                    $scope._m.Email = $scope._f.Email;
                    $scope._m.Password = $scope._f.Password;
                    $scope._m.ConfirmPassword = $scope._f.ConfirmPassword;
                    $scope._m.MemberType = $scope._f.MemberType;

                    //if (localStorage._EventGuid) {
                    //    $scope._m.JoinEventGuid = localStorage._EventGuid;
                    //} else {
                    //    $scope._m.JoinEventGuid = '';
                    //}
                    $scope._m.JoinEventGuid = '';

                    if ($scope._m.MemberType === 1) {
                        $scope._m.EditionId = 1;
                    } else {
                        $scope._m.EditionId = 3;
                    }

                    $http.post(apiURL + '/Register/IsUserAvailable', JSON.stringify($scope._m)).success(function (data, s) {

                        $('#DisableDiv').attr("style", "");
                        $("#removeDiv").attr("style", "");
                        $("#removeDiv").remove();

                        if ($scope._m.MemberType == 1) {
                            $scope.userType = "Player";
                            $('#HighSchoolGraduationId').css({ 'display': 'block' });

                        } else {

                            $('#HighSchoolGraduationId').css({ 'display': 'none' });
                            $scope.userType = "Coach";
                        }

                        if (data && data.IsError === false) {
                            $scope.isError = false;
                            nextFun();
                            getSportsType(true);
                            getEthnicities(true);
                            $scope.errorHtml = '';
                        }
                        else {
                            $scope.isShowWaitMsg = false;
                            $scope.isError = true;
                            if (data.IsError === true) {
                                var html = '';
                                for (var i = 0; i < data['Message'].length; i++) {
                                    html += data['Message'][i].Value + '<br/>';
                                }
                                $scope.errorHtml = html;
                                $scope.waitMsg = "";
                            }
                            $scope._f.UserName = $scope._m.UserName;
                            $scope._f.Email = $scope._m.Email;
                            $scope._f.Password = $scope._m.Password;
                            $scope._f.ConfirmPassword = $scope._m.ConfirmPassword;
                            $scope._f.MemberType = $scope._m.MemberType;
                            refreshWidget();
                        }

                    }).error(function (data, s) {

                        $('#DisableDiv').attr("style", "");
                        $("#removeDiv").attr("style", "");
                        $("#removeDiv").remove();

                        $scope.isError = true;
                        $scope.isShowWaitMsg = false;
                        if (data && typeof data === 'object' && data['IsError'] === true) {
                            var html = '';
                            for (var i = 0; i < data['Message'].length; i++) {
                                html += data['Message'][i].Value + '<br/>';
                            }
                            $scope.errorHtml = html;
                        }
                        else {
                            $scope.errorHtml = "Service cannot be reached.";
                        }
                        $scope.waitMsg = "";
                        $scope._f.UserName = $scope._m.UserName;
                        $scope._f.Email = $scope._m.Email;
                        $scope._f.Password = $scope._m.Password;
                        $scope._f.ConfirmPassword = $scope._m.ConfirmPassword;
                        $scope._f.MemberType = $scope._m.MemberType;
                        refreshWidget();

                    });
                }

            };

            function handleDuplicateUserCase(data) {
                $scope._duplicateUserList = data.Data;
                $("#duplicateUserModal").modal("show");
            }

            $scope.closeDuplicateUserModal = function () {
                $("#removeDivTwo").remove();
                $("#DisableDivTwo").css("opacity", "1");
                $scope._duplicateUserList = [];
                $("#duplicateUserModal").modal("hide");
                $scope.isShowWaitMsg = false;
            }

            $scope.dummyImage = baseURL + "/Content/assets/images/ppn/user.jpg";
            var tempForce = false;

            $scope.gotoLogin = function () {
                location.assign(baseURL + "/account/#/login");
            }

            var autoLogin = function (returnPage) {
                try {
                    if (!$scope._f.UserName || !$scope._f.Password) {
                        alert("Invalid User.");
                        return;
                    }

                    var commonBlock = blockUI.instances.get('commonBlockUI');
                    commonBlock.start('Checking User login..');

                    var eventGuid = '';
                    if (localStorage._EventGuid) {
                        eventGuid = localStorage._EventGuid;
                    }

                    params = "grant_type=password&username=" + $scope._f.UserName + "&password=" + $scope._f.Password + "&JoinEventGuid=" + eventGuid;

                    $timeout(function () { commonBlock.message('Authenticating user..'); }, 500);

                    $http({
                        url: tokenURL,
                        method: "POST",
                        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                        data: params
                    })
                        .success(function (data, status, headers, config) {

                            $(".error-msgLogin").hide();
                            var eventMetaId = localStorage._JoinToEventMetaId;

                            var psOrgId, psLocId, psId;
                            if (path && path.psId && path.psOrgId && path.psLocId) {
                                psOrgId = path.psOrgId;
                                psLocId = path.psLocId;
                                psId = path.psId;
                            }

                            global.clearLocalStorage();

                            localStorage._Token = data.access_token;
                            localStorage._Username = data.userName;
                            localStorage._RefreshToken = data.refresh_token;
                            localStorage._UserType = (data.UserType != null && data.UserType != undefined) ? data.UserType : '';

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

                                if (localStorage['_UserType'] === 'Coach') {

                                    localStorage['_Roles'] = data['Roles'];
                                    var rolelist = JSON.parse(data['Roles'])['ROLELIST'];
                                    var currentRole = '';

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

                                    if (rolelist.length > 0) {

                                        var orgList, selectedOrg;

                                        function selectDefaultOrg() {
                                            orgList = global.getMatchedListByProperty(rolelist, 'RoleName', 'Org_Admin');
                                            if (orgList) {
                                                var org = global.getMatchedPropertyByProperty(rolelist, 'IsPrimary', true, null);
                                                if (org !== null) {
                                                    //Load primary organization
                                                    selectedOrg = org;
                                                }
                                                else if (orgList.length > 0) {
                                                    //Load 1st organizagtion with Org_Admin role
                                                    selectedOrg = orgList[0];
                                                }
                                            }
                                            else {
                                                //Load 1st associate organization
                                                selectedOrg = rolelist[0];
                                            }
                                        }

                                        function setLocalStorageOrg() {
                                            if (selectedOrg) {
                                                localStorage['_OrgId'] = selectedOrg['OrganizationId'];
                                                localStorage['_GoverningOrg'] = selectedOrg['GoverningOrganization'];
                                                localStorage['_OrgTimezone'] = selectedOrg['TimeZone'];
                                                localStorage['_OrgSeasonId'] = selectedOrg['OrgSeasons'].length > 0 ? selectedOrg['OrgSeasons'][0].SeasonId : 0;
                                                localStorage['_OrgSportsId'] = selectedOrg['SportsId'];
                                                localStorage['_OrgSportsName'] = selectedOrg['SportsLookupName'];
                                                localStorage['_IsParentOrg'] = selectedOrg['IsParentOrg'];
                                                localStorage['_OrgLogo'] = selectedOrg['OrganiztionLogo'] ? selectedOrg['OrganiztionLogo'] : "";
                                                currentRole = selectedOrg['RoleName'];
                                                //localStorage['_DaysLeft'] = selectedOrg['TrialRemainingDays'];
                                            }
                                        }

                                        //check if case: reservation for public station
                                        if (psId) {
                                            orgList = global.getMatchedListByProperty(rolelist, 'OrganizationId', psOrgId);
                                            if (orgList) {
                                                selectedOrg = orgList[0];
                                                setLocalStorageOrg();
                                                setCoachSession();
                                            }
                                            else {
                                                // no organization case
                                                setCoachSession();

                                                /*
                                                // insert user in org
                                                var params = {
                                                    StationId: psId
                                                };
                                                API.post("/Reservation/ReservePublicStation", JSON.stringify(params)).then(function (res) {
                                                    if (res.Data && res.Data.length) {
                                                        var roleJson = JSON.parse(res.Data)["ROLELIST"][0];
                                                        rolelist.push(roleJson);
                                                        var newRoles = {};
                                                        var roles = JSON.parse(data['Roles']);
                                                        for (var k in roles) {
                                                            newRoles[k] = (k === 'ROLELIST') ? rolelist : roles[k];
                                                        };
                                                        localStorage['_Roles'] = JSON.stringify(newRoles);
                                                        selectedOrg = res.Data[0];
                                                        setLocalStorageOrg();
                                                        setCoachSession();
                                                    }
                                                });
                                                */
                                            }
                                        }
                                        else {
                                            selectDefaultOrg();
                                            setLocalStorageOrg();
                                            setCoachSession();
                                        }
                                    }
                                    else {
                                        setCoachSession();
                                    }
                                }
                                else {

                                    // if first login (name is oppositely named)
                                    if (!data['IsFirstLogin']) {
                                        $http.defaults.headers.common.Authorization = 'Bearer ' + localStorage._Token;
                                        API.get("/Register/GetDefaultEventId").then(function (datae) {

                                            if (returnPage === 'home') {
                                                window.location = baseURL + '/user-p#/playerhome';
                                            }
                                            else {
                                                if (eventMetaId) {
                                                    window.location = baseURL + "/user-p#/event?eid=" + eventMetaId;
                                                }
                                                else if (datae > 0) {
                                                    localStorage._JoinToEventMetaId = datae;
                                                    window.location = baseURL + "/user-p#/event?eid=" + localStorage._JoinToEventMetaId;
                                                }
                                                else {
                                                    window.location = baseURL + "/user-p#/playerhome";
                                                }
                                            }

                                        });
                                    } else {
                                        if (returnPage === 'home') {
                                            window.location = baseURL + '/user-p#/playerhome';
                                        }
                                        else {
                                            if (eventMetaId) {
                                                window.location = baseURL + "/user-p#/event?eid=" + eventMetaId;
                                            }
                                            else {
                                                window.location = baseURL + '/user-p#/playerhome';
                                            }
                                        }
                                    }
                                }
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

            $scope.registerSave = function (force) {
                $("#removeDivTwo").remove();
                $('#DisableDivTwo').fadeTo('slow', .6);
                $('#DisableDivTwo').append('<div style="background-color:#E6E6E6;position: absolute;top:0;left:0;width: 100%;height:300%;z-index:1001;-moz-opacity: 0.8;opacity:.80;filter: alpha(opacity=80);" id="removeDivTwo"><img src="WebContent/images/loading.gif" style="background-color:Aqua;position:fixed; top:40%; left:46%;" /></div>');
                setTimeout(function () { save() }, 700);
                function save() {
                    $scope.isError = false;
                    $scope.isShowWaitMsg = true;
                    $scope.waitMsg = "Please Wait......";
                    //    $scope._m.RecaptchaResponse = ($("#g-recaptcha-response") != undefined) ? $("#g-recaptcha-response").val() : '';
                    if ($scope._m.MemberType === 1) {
                        $scope._m.EditionId = 1;
                    } else {
                        $scope._m.EditionId = 3;
                    }
                    if (!$scope.dob) {
                        $("#DisableDivTwo").css("opacity", "1");
                        $("#removeDivTwo").remove();
                        $scope.isError = true;
                        $scope.errorHtml = "Date of birth is not valid.";
                        refreshWidget();
                        $scope.isShowWaitMsg = false;
                        $scope.$apply();
                        return;
                    }
                    else {
                        $scope._m.DateOfBirth = moment.utc($scope.dob).format('MM/DD/YYYY');
                    }
                    if (path && path.jorgId && path.jorgId !== '0') {
                        $scope._m.JoinOrgId = path.jorgId;
                    }

                    //Public station reservation case
                    if (path && path.psOrgId && path.psOrgId !== '0') {
                        $scope._m.JoinOrgId = path.psOrgId;
                    }

                    if (isValiedUrl) {
                        if (path.teamcode) {
                            $scope._m.TeamCode = path.teamcode;
                        }
                        if (path.groupcode) {
                            $scope._m.JoinGroupId = _joinGroupId;
                        }
                        if (path.cSId) {
                            $scope._m.SeasonId = path.cSId;
                        }
                    }
                    $scope._m.RecaptchaResponse = $scope.response;

                    if (!$scope._m.RecaptchaResponse || $scope._m.RecaptchaResponse == '') {
                        $("#DisableDivTwo").css("opacity", "1");
                        $("#removeDivTwo").remove();
                        $scope.isError = true;
                        $scope.errorHtml = 'To continue, please check the "i am not a robot"';
                        refreshWidget();
                        $scope.isShowWaitMsg = false;
                        $scope.$apply();
                        return;
                    }

                    $http.post(apiURL + '/Register/RegisterV2', JSON.stringify($scope._m)).success(function (data, s) {
                        var reqWidth = $('.reg-wrapper').width();
                        $('#DisableDivTwo').attr("style", "");
                        $("#removeDivTwo").attr("style", "");
                        $("#removeDivTwo").remove();
                        if (data && data.IsError === false) {
                            $scope.isError = false;
                            $scope.TempUserName = $scope._m.FirstName + ' ' + $scope._m.LastName;
                            $scope.TempEmail = $scope._m.Email;
                            nextFun();
                            reset_mModel();
                            $scope.isShowWaitMsg = false;
                            $scope.waitMsg = "";
                            $scope._f.MemberType = 1;
                            localStorage.removeItem('_JoinOrgId');
                            // localStorage.removeItem(key);
                            // auto login if 
                            if (localStorage._JoinToEventMetaId && localStorage._JoinToEventMetaId !== '0') {
                                setTimeout(function () {
                                    autoLogin('event');
                                }, 500);
                            }
                            //Public station reservation case
                            else if (path && path.psOrgId && path.psOrgId !== '0') {
                                setTimeout(function () {
                                    autoLogin('reservation');
                                }, 499);
                            }
                        } else {
                            $scope.isError = true;
                            if (typeof data === 'object' && data['IsError'] === true) {
                                var html = '';
                                for (var i = 0; i < data['Message'].length; i++) {
                                    html += data['Message'][i].Value + '<br/>';
                                }
                                $scope.errorHtml = html;
                            }
                            $scope.isShowWaitMsg = false;
                            $scope.waitMsg = "";
                        }
                        if (force) {
                            $("#duplicateUserModal").modal("hide");
                            $scope._duplicateUserList = [];
                        }
                    }).error(function (data, statusCode) {
                        if (statusCode === 409) {
                            handleDuplicateUserCase(data);
                        }
                        else {
                            $("#duplicateUserModal").modal("hide");
                            $('#DisableDivTwo').attr("style", "");
                            $("#removeDivTwo").attr("style", "");
                            $("#removeDivTwo").remove();
                            var isUserNameErr = false;
                            $scope.errorHtml = "";
                            $scope.isError = true;
                            if (typeof data === 'object' && data['IsError'] === true) {

                                var html = '';
                                for (var i = 0; i < data['Message'].length; i++) {
                                    html += data['Message'][i].Value + '<br/>';
                                    if (data['Message'][i].Key.indexOf('UserName') > -1) {
                                        isUserNameErr = true;
                                    }
                                }
                                $scope.errorHtml = html;
                                refreshWidget();
                            }
                            $scope.isShowWaitMsg = false;
                            $scope.waitMsg = "";
                            if (isUserNameErr) {
                                $(".reg-widget").animate({ left: '0px' });
                                $(".reg-nav-step2").css({ 'background-color': '#ccc' });
                                $(".rnss1").css({ 'background-color': '#ccc' });
                                setTimeout(function () {
                                    $('.reg-wrapper').css({ 'height': $('.reg-div1').height() + 40 });
                                }, 100);
                                nextindex = 0;
                            }
                        }
                    });
                };
            };

            $scope.gotoOrgSetupWizard = function () {
                autoLogin('orgsetupwizard');
            };

            $scope.gotoPerformanceCenter = function () {
                autoLogin('home');
            };

            $scope.gotoPlayerPerformanceCenter = function () {
                autoLogin('home');
            }

            $scope.gotoEventDetailPage = function () {
                autoLogin('event');
            }

            //for register section

            $(document).ready(function () {
                var reqWidth = $('.reg-wrapper').width();
                setTimeout(function () {
                    $('.reg-div').css({ 'width': reqWidth + 40 });
                    $('.reg-widget').css({ 'width': 3 * (reqWidth + 40) });
                    $('.reg-wrapper').css({ 'height': $('.reg-div1').height() + 40 });
                }, 1000);

                $(".reg-next").click(function () {
                    var reqWidth = $('.reg-wrapper').width();


                    if (nextindex == 0) {
                        $(".reg-widget").animate({ left: -(reqWidth + 40) });
                        $(".reg-nav-step2").css({ 'background-color': '#30B3F4' });
                        $(".rnss1").css({ 'background-color': '#30B3F4' });
                        setTimeout(function () {
                            $('.reg-wrapper').css({ 'height': $('.reg-div2').height() + 40 });
                        }, 100);
                        nextindex = 1;

                    } else if (nextindex == 1) {
                        $(".reg-widget").animate({ left: -2 * (reqWidth + 40) });
                        $(".reg-nav-step3").css({ 'background-color': '#30B3F4' });
                        $(".rnss2").css({ 'background-color': '#30B3F4' });
                        setTimeout(function () {
                            $('.reg-wrapper').css({ 'height': $('.reg-div3').height() + 40 });
                        }, 100);
                        nextindex = 2;

                    } else { }


                });
                $(".reg-prev").click(function () {
                    var reqWidth = $('.reg-wrapper').width();

                    if (nextindex == 2) {
                        $(".reg-widget").animate({ left: -(reqWidth + 40) });

                        $(".reg-nav-step3").css({ 'background-color': '#ccc' });
                        $(".rnss2").css({ 'background-color': '#ccc' });
                        setTimeout(function () {
                            $('.reg-wrapper').css({ 'height': $('.reg-div2').height() + 40 });
                        }, 100);
                        nextindex = 1;
                        $(".reg-prev").css({ 'display': 'none' });

                    } else if (nextindex == 1) {
                        $(".reg-widget").animate({ left: '0px' });

                        $(".reg-nav-step2").css({ 'background-color': '#ccc' });
                        $(".rnss1").css({ 'background-color': '#ccc' });
                        setTimeout(function () {
                            $('.reg-wrapper').css({ 'height': $('.reg-div1').height() + 40 });
                        }, 100);
                        nextindex = 0;
                        $(".reg-prev").css({ 'display': 'none' });


                    } else {
                        $(".reg-prev").css({ 'display': 'none' });
                    }

                });
                $(".reg-div").click(function () {
                    $(".reg-nav-step1").css({ 'background-color': '#30B3F4' });
                });

                $('#duplicateUserModal').on('hiden.bs.modal', function () {
                    $("#removeDivTwo").remove();
                });
            });

            $(window).resize(function () {
                refreshWidget();
            });

            $(window).load(function () {
                refreshWidget();
            });

            function refreshWidget() {

                var reqWidth = $('.reg-wrapper').width();
                setTimeout(function () {
                    $('.reg-div').css({ 'width': reqWidth });
                    $('.reg-widget').css({ 'width': 3 * (reqWidth + 40) });
                    if (nextindex == 0) {
                        $('.reg-widget').css({ 'left': 0 });
                        $('.reg-wrapper').css({ 'height': $('.reg-div1').height() + 40 });

                    } else if (nextindex == 1) {
                        $('.reg-widget').css({ 'left': -(reqWidth + 40) });
                        $('.reg-wrapper').css({ 'height': $('.reg-div2').height() + 40 });
                    } else {
                        $('.reg-widget').css({ 'left': -2 * (reqWidth + 40) });
                        $('.reg-wrapper').css({ 'height': $('.reg-div3').height() + 40 });
                    }

                }, 1000);

                if (nextindex == 1) {
                    $(".reg-prev").css({ 'display': 'inline-block' });
                } else {
                    $(".reg-prev").css({ 'display': 'none' });
                }
            };



        }]);
      
})(angular.module('AccountModule'));