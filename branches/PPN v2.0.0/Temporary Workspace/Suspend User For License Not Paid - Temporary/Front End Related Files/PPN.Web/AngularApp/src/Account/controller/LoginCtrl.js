

(function (module) {

    module.controller('LoginCtrl', ['$scope', '$http', 'blockUI', '$timeout', '$location', 'API', 'LicenseAndRoleService', 'PlayerParent',
        function ($scope, $http, blockUI, $timeout, $location, API, LicenseAndRoleService, PlayerParent) {

            var baseUrl = $('base').first().attr("href");

            $scope._OrgBrandImg = '';
            $scope._OrgLogo = '';
            var path = $location.search();

            var joinGroupCallingFunction = function () {
                if (path && path.jGId && path.jGId !== '0') {

                    var url = '/Register/JoinGroupUsingGroupId/' + path.jGId + '/' + null;
                    if (path && path.cSId && path.cSId !== '0') {
                        url = '/Register/JoinGroupUsingGroupId/' + path.jGId + '/' + path.cSId;
                    }
                    API.get(url).then(function (data) {
                    });
                }
            };

            if (path && path.jorgId && path.jorgId !== '0') {
                if (localStorage._OrgLogoPublic) {
                    $scope._OrgBrandImg = localStorage._OrgBrandImg;
                    $scope._OrgLogo = localStorage._OrgLogoPublic + global.getMillisecondQueryString();
                } else {
                    if (path && path.jeventMetaId && path.jeventMetaId !== '0') {
                        localStorage._JoinToEventMetaId = path.jeventMetaId;
                    }
                    $http.get(apiURL + '/OrgPublic/GetInfoByOrgId/' + path.jorgId).then(function (data) {
                        if (data.data) {
                            $scope._OrgBrandImg = data.data.Data.BrandImage;
                            $scope._OrgLogo = data.data.Data.ProfilePhoto;

                            if (!$scope._OrgLogo) {
                                $scope._OrgLogo = baseURL + '/WebContent/assets/images/logo-sm.png' + global.getMillisecondQueryString();
                            }
                        }

                    }, function (r, s) {
                        console.log(r);
                    });
                }
            } else {
                $scope._OrgLogo = baseURL + '/WebContent/assets/images/logo-sm.png' + global.getMillisecondQueryString();
            }

            $scope.registerPageUrl = 'account/#/register';
            if (path && path.groupcode && path.groupcode != '0') {
                $scope.registerPageUrl = baseURL + '/account/#/register' + '?groupcode=' + path.groupcode + '&spId=' + path.spId;
                // location.assign(url);
            }

            if (path && path.jeventMetaId && path.jeventMetaId !== '0') {
                $scope.registerPageUrl = baseURL + '/account/#/register?jorgId=' + path.jorgId + '&' + 'jeventMetaId=' + path.jeventMetaId;
            }

            $scope.username = '';
            $scope.password = '';
            $scope.rememberMe = false;
            $scope.modelErrors = [];
            $scope.errMsg = false;

            $scope.forgotPassword = function () {
                $location.url('/forgotpassword');
            };

            $scope.resendVerificationLink = function () {
                $location.url('/resendverificationLink');
            };

            $scope.gotoRegister = function () {
                $location.url('/register');
            };

            $scope.handleRememberMe = function () {
                $scope.rememberMe = $('#accPwd').prop('checked');
            };
            var cookie = global.docCookies.getItem('_Username');
            if (cookie !== undefined && cookie !== null && cookie !== '') {
                $scope.username = cookie;
                $scope.rememberMe = true;
                $('.checkbox').addClass('show');
                $('#accPwd').focus();
            }
            else {
                $('#username').focus();
            }
            var params = '';
            $scope.login = function () {
                $(".error-msgLogin").hide();
                try {
                    var commonBlock = blockUI.instances.get('commonBlockUI');

                    $scope.modelErrors = [];

                    if ($scope.username === '' || $scope.password === '') {
                        $scope.modelErrors.push("Username/Password cannot be empty.");
                        $(".error-msgLogin").show();
                        return;
                    }

                    commonBlock.start('Checking User login..');

                    var eventGuid = '';
                    if (localStorage._EventGuid !== undefined && localStorage._EventGuid !== null) {
                        eventGuid = localStorage._EventGuid;
                    }

                    //params = "grant_type=password&username=" + $scope.username + "&password=" + $scope.password + "&JoinEventGuid=" + eventGuid;
                    params = "grant_type=password&username=" + $scope.username + "&password=" + encodeURIComponent($scope.password) + "&JoinEventGuid=";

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
                           // console.log($scope.password);
                           // return;
                            if ($scope.password == 123456) {
                                localStorage._RequirePswChange = true;
                            } else {
                                localStorage._RequirePswChange = false;
                            }

                            localStorage._Token = data.access_token;
                            localStorage._Username = data.userName;
                            localStorage._RefreshToken = data.refresh_token;
                            localStorage._UserType = data.UserType ? data.UserType : '';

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
                            localStorage._ExternalProviders = data.ExternalProviders;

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

                            // set cookie to remeber username
                            if ($scope.rememberMe) {
                                global.docCookies.setItem('_Username', $scope.username, Infinity);
                            }
                            else {
                                global.docCookies.removeItem('_Username');
                            }

                            // redirect to dashboard
                            //  $scope.errMsg = false;
                            $http.defaults.headers.common.Authorization = 'Bearer ' + localStorage._Token;

                            //$timeout(function () {
                            commonBlock.message('Authentication success..');

                            if (localStorage['_UserType'] === 'Coach') {

                                localStorage['_Roles'] = data['Roles'];
                                var rolelist = JSON.parse(data['Roles'])['ROLELIST'];
                                var currentRole = '';

                                var setCoachSession = function (selectedOrg) {
                                    currentRole = currentRole || 'NotSet';

                                    if (selectedOrg && selectedOrg["OrganizationId"]) {
                                        LicenseAndRoleService.getOrgActiveLicense(selectedOrg["OrganizationId"]).then(function (res) {
                                            res = res.Data;
                                           // console.log(JSON.stringify(res));

                                            var input = {};
                                            if (res && res["LicenseTypeLookUpName"]) {

                                                var packageString = global.convertPackagesToString(res["LicensePackage"]);
                                                localStorage._LicenseType = res["LicenseTypeLookUpName"];
                                                localStorage._Packages = packageString;

                                                input = {
                                                    LicenseType: res["LicenseTypeLookUpName"],
                                                    RoleName: currentRole,
                                                    Packages: packageString,
                                                    IsSuspended: res["ShouldBeSuspended"]
                                                };
                                            }
                                            else {
                                                localStorage._LicenseType = "";
                                                localStorage._Packages = "";
                                                input = {
                                                    LicenseType: "",
                                                    RoleName: currentRole,
                                                    Packages: "",
                                                    IsSuspended: res["ShouldBeSuspended"]
                                                };
                                            }

                                            LicenseAndRoleService.setUserSession(input).then(function (r) {

                                                //$.get(baseURL + '/User/SetOrgRole/' + currentRole).success(function (dataRole) {
                                                if (!data['IsFirstLogin']) {

                                                    API.get("/Register/GetDefaultEventId").then(function (res) {
                                                        if (eventMetaId && eventMetaId !== "0") {
                                                            window.location = baseURL + "/admin-c#/event?eid=" + eventMetaId;
                                                        }
                                                        else if (res > 0) {
                                                            localStorage._JoinToEventMetaId = res;
                                                            window.location = baseURL + "/admin-c#/event?eid=" + localStorage._JoinToEventMetaId;
                                                        }
                                                        else if (psId && psId !== '0') {
                                                            //redirect to reservation calendar
                                                            var redirectUrl = baseURL + '/admin-c#/reservation?psOrgId=' + psOrgId + '&psLocId=' + psLocId + '&psId=' + psId;
                                                            LicenseAndRoleService.hasRentalReservationPackage(psOrgId, redirectUrl);
                                                            //window.open(baseURL + '/admin-c#/reservation?psOrgId=' + psOrgId + '&psLocId=' + psLocId + '&psId=' + psId, '_self');
                                                        }
                                                        //else if (localStorage['_OrgTypeLookupName'] === 'trainingfacility' && selectedOrg["EnableStationReservation"] && selectedOrg["EnableStationReservation"] !== '0') {
                                                        //    var redirectUrl = baseURL + '/admin-c#/reservation';
                                                        //    LicenseAndRoleService.hasRentalReservationPackage(psOrgId, redirectUrl);
                                                        //    //window.location = baseURL + '/admin-c#/reservation';
                                                        //}
                                                        else {
                                                            window.location = baseURL + "/admin-c#/home";
                                                        }
                                                    });
                                                }
                                                else {
                                                    if (eventMetaId && eventMetaId !== "0") {
                                                        window.location = baseURL + "/admin-c#/event?eid=" + eventMetaId;
                                                    }
                                                    else if (psId && psId !== '0') {
                                                        //redirect to reservation calendar
                                                        var redirectUrl = baseURL + '/admin-c#/reservation?psOrgId=' + psOrgId + '&psLocId=' + psLocId + '&psId=' + psId;
                                                        LicenseAndRoleService.hasRentalReservationPackage(psOrgId, redirectUrl);
                                                        //window.open(baseURL + '/admin-c#/reservation?psOrgId=' + psOrgId + '&psLocId=' + psLocId + '&psId=' + psId, '_self');
                                                    }
                                                    //else if (localStorage['_OrgTypeLookupName'] === 'trainingfacility' && selectedOrg["EnableStationReservation"] && selectedOrg["EnableStationReservation"] !== '0') {
                                                    //    var redirectUrl = baseURL + '/admin-c#/reservation';
                                                    //    LicenseAndRoleService.hasRentalReservationPackage(psOrgId, redirectUrl);
                                                    //    //window.location = baseURL + '/admin-c#/reservation';
                                                    //}
                                                    else {
                                                        window.location = baseURL + '/admin-c#/home';
                                                    }
                                                }
                                            });
                                        }); //
                                    } else {
                                        // for no org case
                                        var input = {
                                            LicenseType: "",
                                            RoleName: currentRole,
                                            Packages: "",
                                            IsSuspended: res["ShouldBeSuspended"]
                                        };
                                        try {
                                            LicenseAndRoleService.setUserSession(input).then(function (res) {
                                                if (eventMetaId && eventMetaId !== "0") {
                                                    window.location = baseURL + "/admin-c#/event?eid=" + eventMetaId;
                                                } else {
                                                    window.location = baseURL + "/admin-c#/home";
                                                }
                                            });
                                        } catch (ex) {
                                            window.location = baseURL + "/admin-c#/home";
                                        }
                                    }
                                }
                                if (rolelist.length > 0) {
                                    var orgList, selectedOrg;
                                    var selectDefaultOrg = function () {
                                        var defaultOrganizationId = JSON.parse(localStorage._Roles)["DefaultOrganizationId"];
                                        var defaultOrganization = global.getMatchedListByProperty(rolelist, 'OrganizationId', defaultOrganizationId);
                                        if (defaultOrganization) {
                                            selectedOrg = defaultOrganization[0];
                                        }
                                        else {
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
                                    }

                                    var setLocalStorageOrg = function () {
                                        if (selectedOrg) {
                                            localStorage['_OrgId'] = selectedOrg['OrganizationId'];
                                            localStorage['_GoverningOrg'] = selectedOrg['GoverningOrganization'];
                                            localStorage['_OrgTimezone'] = selectedOrg['TimeZone'];
                                            localStorage['_OrgSeasonId'] = selectedOrg['OrgSeasons'].length > 0 ? selectedOrg['OrgSeasons'][0].SeasonId : 0;
                                            localStorage['_OrgSportsId'] = selectedOrg['SportsId'];
                                            localStorage['_OrgSportsName'] = selectedOrg['SportsLookupName'];
                                            localStorage['_OrgLogo'] = selectedOrg['OrganiztionLogo'] ? selectedOrg['OrganiztionLogo'] : "";
                                            localStorage['_OrgTypeLookupName'] = selectedOrg['OrgTypeLookupName'];
                                            localStorage['_IsParentOrg'] = selectedOrg['IsParentOrg'];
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
                                            setCoachSession(selectedOrg);
                                        }
                                        else {
                                            selectDefaultOrg();
                                            setLocalStorageOrg();
                                            setCoachSession(selectedOrg);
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
                                                       setCoachSession(selectedOrg);
                                                   }
                                               }, function (res) {
                                                   //alert('Sorry! an error occurred. Please try again later.');
                                                   selectDefaultOrg();
                                                   setLocalStorageOrg();
                                                   setCoachSession(selectedOrg);
                                               });
                                            */
                                        }
                                    }
                                    else {
                                        selectDefaultOrg();
                                        setLocalStorageOrg();
                                        setCoachSession(selectedOrg);
                                    }
                                }
                                else {
                                    // coach has no org
                                    setCoachSession();
                                }
                                if (path && path.jGId && path.jGId !== '0') {
                                    joinGroupCallingFunction();
                                }

                            }
                            else {
                                if (localStorage['_UserType'] === 'Parent') {

                                    var tempChildJSON = [];
                                    var tempChildSportJSON = [];
                                    try {
                                        tempChildJSON = JSON.parse(data['Childs']).PLAYERLIST;
                                        // alert(JSON.stringify(tempChildJSON));
                                        if (tempChildJSON && tempChildJSON.length > 0) {
                                            PlayerParent.setChildsAndSportsInStorage(tempChildJSON);
                                            $timeout(function () {


                                                API.get("/Parent/GetListParentPlayerMaped/").then(function (data) {
                                                    if (data && data.Data) {
                                                        var listOfData = data.Data;
                                                        var isChildRequest = false;
                                                        for (var i = 0; i < listOfData.length; i++) {
                                                            if (listOfData[i].MapId == 0) {
                                                                isChildRequest = true;
                                                                break;
                                                            }
                                                        }
                                                        if (isChildRequest) {
                                                            window.location = baseURL + '/user-pr/#/playerparentmap/';
                                                        } else {
                                                            window.location = baseURL + '/user-pr/#/playerhome/';

                                                        }
                                                    }
                                                });


                                            }, 500);

                                        } else {
                                            window.location = baseURL + '/user-pr/#/parentland/';
                                        }
                                    } catch (e) {
                                        console.log(e);
                                    }
                                } else {
                                    if (path && path.jGId && path.jGId !== '0') {
                                        joinGroupCallingFunction();
                                    }
                                    if (!data['IsFirstLogin']) {
                                        API.get("/Register/GetDefaultEventId").then(function (datae) {
                                            if (eventMetaId !== undefined && eventMetaId !== null && eventMetaId !== "") {
                                                window.location = baseURL + "/user-p#/event?eid=" + eventMetaId;
                                            }
                                            else if (datae > 0) {
                                                localStorage._JoinToEventMetaId = datae;
                                                window.location = baseURL + "/user-p#/event?eid=" + localStorage._JoinToEventMetaId;
                                            }
                                            else if (localStorage['_SelectedSportsName'] === "Physical Education") {
                                                window.location = baseURL + "/user-p#/activitylogentry";
                                            }
                                            else {
                                                window.location = baseURL + "/user-p#/playerhome";
                                            }
                                        });
                                    } else {
                                        if (eventMetaId && eventMetaId !== "0") {
                                            window.location = baseURL + "/user-p#/event?eid=" + eventMetaId;
                                        }
                                        else if (localStorage['_SelectedSportsName'] === "Physical Education") {
                                            window.location = baseURL + "/user-p#/activitylogentry";
                                        }
                                        else {
                                            window.location = baseURL + '/user-p#/playerhome';
                                        }
                                    }
                                }
                            }
                        })
                        .error(function (r, s) {
                            $scope.password = '';
                            $timeout(function () {
                                commonBlock.message('Authentication failed..');
                                if (r !== null) {

                                    if (r.error === "UnverifiedPlayer") {
                                        var playerInfo = JSON.parse(r.error_description);
                                        var uri = '/account/#/unverifiedplayer?orgid=' + playerInfo.OrganizationId + '&uname=' + playerInfo.UserName + '&fname=' + playerInfo.FirstName;
                                        window.location = baseURL + encodeURI(uri);

                                    } else {
                                        $scope.modelErrors = [];
                                        $scope.modelErrors.push(r.error_description);
                                        $(".error-msgLogin").show();
                                    }

                                }
                                else {
                                    $scope.modelErrors.push("Internal server error");
                                    $(".error-msgLogin").show();
                                }
                                commonBlock.stop();

                            }, 500);
                        });
                } catch (e) {
                    console.log(e);
                }
            }

            $scope.gotoRegisterUrl = function () {
                if (path && path.groupcode && path.groupcode != '0') {
                    var url = baseURL + '/account/#/register' + '?groupcode=' + path.groupcode + '&spId=' + path.spId;
                    location.assign(url);
                } else {
                    location.assign(baseURL + '/account/#/register');
                }
            };

            $scope.externalLogin = function (provider) {
                alert("External login is disabled.");
                return;
                var redirectUri = baseURL + '/authcomplete.html';

                var externalProviderUrl = apiURL + "/Account/ExternalLogin"
                    + "?provider=" + provider
                    + "&response_type=token"
                    + "&client_id=PPNAPP"
                    + "&redirect_uri=" + redirectUri;

                window.$windowScope = $scope;

                var oauthWindow = window.open(externalProviderUrl, "Authenticate Account", "location=0,status=0,width=800,height=600");
            };

            $scope.authCompletedCB = function (fragment) {

                $scope.$apply(function () {

                    if (fragment.haslocalaccount == 'False') {

                        //alert("Could not find associated PPN account. If you have a PPN account please login and connect to facebook account from inside application.");

                        if (confirm("Could not find associated PPN account. If you have a PPN account please login and connect to " + fragment.provider + " account from the application. Do you want to register a new account in PPN?")) {
                            var registerUrl = baseURL + "/account/#/register"
                                + "?ext_provider=" + fragment.provider
                                + "&ext_id=" + fragment.external_identifier
                                + "&ext_email=" + fragment.external_email
                                + "&ext_token=" + fragment.external_access_token;

                            window.location = registerUrl;
                        }

                    }
                    else {
                        //Obtain access token and redirect to orders

                        var params = {
                            Provider: fragment.provider,
                            ExternalAccessToken: fragment.external_access_token,
                            Email: fragment.external_email
                        };

                        var commonBlock = blockUI.instances.get('commonBlockUI');
                        $scope.modelErrors = [];
                        commonBlock.start('Checking User login..');

                        $http({
                            url: apiURL + "/Account/ObtainLocalAccessToken",
                            method: "POST",
                            headers: { 'Content-Type': 'application/json' },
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
                                localStorage._UserType = data.UserType ? data.UserType : '';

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
                                localStorage._ExternalProviders = data.ExternalProviders;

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

                                // set cookie to remeber username
                                if ($scope.rememberMe) {
                                    global.docCookies.setItem('_Username', $scope.username, Infinity);
                                }
                                else {
                                    global.docCookies.removeItem('_Username');
                                }

                                // redirect to dashboard
                                //  $scope.errMsg = false;
                                $http.defaults.headers.common.Authorization = 'Bearer ' + localStorage._Token;

                                //$timeout(function () {
                                commonBlock.message('Authentication success..');

                                if (localStorage['_UserType'] === 'Coach') {

                                    localStorage['_Roles'] = data['Roles'];
                                    var rolelist = JSON.parse(data['Roles'])['ROLELIST'];
                                    var currentRole = '';

                                    var setCoachSession = function (selectedOrg) {
                                        currentRole = currentRole || 'NotSet';
                                        if (selectedOrg && selectedOrg["OrganizationId"]) {

                                            LicenseAndRoleService.getOrgActiveLicense(selectedOrg["OrganizationId"]).then(function (res) {
                                                res = res.Data;
                                                var input = {};
                                                if (res && res["LicenseTypeLookUpName"]) {

                                                    var packageString = global.convertPackagesToString(res["LicensePackage"]);
                                                    localStorage._LicenseType = res["LicenseTypeLookUpName"];
                                                    localStorage._Packages = packageString;

                                                    input = {
                                                        LicenseType: res["LicenseTypeLookUpName"],
                                                        RoleName: currentRole,
                                                        Packages: packageString,
                                                        IsSuspended: res["ShouldBeSuspended"]
                                                    };
                                                }
                                                else {
                                                    localStorage._LicenseType = "";
                                                    localStorage._Packages = "";
                                                    input = {
                                                        LicenseType: "",
                                                        RoleName: currentRole,
                                                        Packages: "",
                                                        IsSuspended: res["ShouldBeSuspended"]
                                                    };
                                                }

                                                LicenseAndRoleService.setUserSession(input).then(function (r) {

                                                    //$.get(baseURL + '/User/SetOrgRole/' + currentRole).success(function (dataRole) {
                                                    if (!data['IsFirstLogin']) {

                                                        API.get("/Register/GetDefaultEventId").then(function (res) {
                                                            if (eventMetaId && eventMetaId !== "0") {
                                                                window.location = baseURL + "/admin-c#/event?eid=" + eventMetaId;
                                                            }
                                                            else if (res > 0) {
                                                                localStorage._JoinToEventMetaId = res;
                                                                window.location = baseURL + "/admin-c#/event?eid=" + localStorage._JoinToEventMetaId;
                                                            }
                                                            else if (psId && psId !== '0') {
                                                                //redirect to reservation calendar
                                                                var redirectUrl = baseURL + '/admin-c#/reservation?psOrgId=' + psOrgId + '&psLocId=' + psLocId + '&psId=' + psId;
                                                                LicenseAndRoleService.hasRentalReservationPackage(psOrgId, redirectUrl);
                                                                //window.open(baseURL + '/admin-c#/reservation?psOrgId=' + psOrgId + '&psLocId=' + psLocId + '&psId=' + psId, '_self');
                                                            }
                                                            //else if (localStorage['_OrgTypeLookupName'] === 'trainingfacility' && selectedOrg["EnableStationReservation"] && selectedOrg["EnableStationReservation"] !== '0') {
                                                            //    var redirectUrl = baseURL + '/admin-c#/reservation';
                                                            //    LicenseAndRoleService.hasRentalReservationPackage(psOrgId, redirectUrl);
                                                            //    //window.location = baseURL + '/admin-c#/reservation';
                                                            //}
                                                            else {
                                                                window.location = baseURL + "/admin-c#/home";
                                                            }
                                                        });
                                                    }
                                                    else {
                                                        if (eventMetaId && eventMetaId !== "0") {
                                                            window.location = baseURL + "/admin-c#/event?eid=" + eventMetaId;
                                                        }
                                                        else if (psId && psId !== '0') {
                                                            //redirect to reservation calendar
                                                            var redirectUrl = baseURL + '/admin-c#/reservation?psOrgId=' + psOrgId + '&psLocId=' + psLocId + '&psId=' + psId;
                                                            LicenseAndRoleService.hasRentalReservationPackage(psOrgId, redirectUrl);
                                                            //window.open(baseURL + '/admin-c#/reservation?psOrgId=' + psOrgId + '&psLocId=' + psLocId + '&psId=' + psId, '_self');
                                                        }
                                                        //else if (localStorage['_OrgTypeLookupName'] === 'trainingfacility' && selectedOrg["EnableStationReservation"] && selectedOrg["EnableStationReservation"] !== '0') {
                                                        //    var redirectUrl = baseURL + '/admin-c#/reservation';
                                                        //    LicenseAndRoleService.hasRentalReservationPackage(psOrgId, redirectUrl);
                                                        //    //window.location = baseURL + '/admin-c#/reservation';
                                                        //}
                                                        else {
                                                            window.location = baseURL + '/admin-c#/home';
                                                        }
                                                    }
                                                });
                                            });
                                        }
                                        else {
                                            var input = {
                                                LicenseType: "",
                                                RoleName: currentRole,
                                                Packages: "",
                                                IsSuspended: res["ShouldBeSuspended"]
                                            };
                                            try {
                                                LicenseAndRoleService.setUserSession(input).then(function (res) {
                                                    window.location = baseURL + "/admin-c#/home";
                                                });
                                            } catch (ex) {
                                                window.location = baseURL + "/admin-c#/home";
                                            }
                                        }

                                    }
                                    if (rolelist.length > 0) {
                                        var orgList, selectedOrg;
                                        var selectDefaultOrg = function () {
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

                                        var setLocalStorageOrg = function () {
                                            if (selectedOrg) {
                                                localStorage['_OrgId'] = selectedOrg['OrganizationId'];
                                                localStorage['_GoverningOrg'] = selectedOrg['GoverningOrganization'];
                                                localStorage['_OrgTimezone'] = selectedOrg['TimeZone'];
                                                localStorage['_OrgSeasonId'] = selectedOrg['OrgSeasons'].length > 0 ? selectedOrg['OrgSeasons'][0].SeasonId : 0;
                                                localStorage['_OrgSportsId'] = selectedOrg['SportsId'];
                                                localStorage['_OrgSportsName'] = selectedOrg['SportsLookupName'];
                                                localStorage['_OrgLogo'] = selectedOrg['OrganiztionLogo'] ? selectedOrg['OrganiztionLogo'] : "";
                                                localStorage['_OrgTypeLookupName'] = selectedOrg['OrgTypeLookupName'];
                                                localStorage['_IsParentOrg'] = selectedOrg['IsParentOrg'];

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
                                                setCoachSession(selectedOrg);
                                            }
                                            else {
                                                selectDefaultOrg();
                                                setLocalStorageOrg();
                                                setCoachSession(selectedOrg);
                                            }
                                        }
                                        else {
                                            selectDefaultOrg();
                                            setLocalStorageOrg();
                                            setCoachSession(selectedOrg);
                                        }
                                    }
                                    else {
                                        setCoachSession(selectedOrg);
                                    }
                                }
                                else {
                                    if (localStorage['_UserType'] === 'Parent') {

                                        var tempChildJSON = [];
                                        var tempChildSportJSON = [];
                                        try {
                                            tempChildJSON = JSON.parse(data['Childs']).PLAYERLIST;

                                            if (tempChildJSON && tempChildJSON.length > 0) {
                                                PlayerParent.setChildsAndSportsInStorage(tempChildJSON);
                                                $timeout(function () {
                                                    window.location = baseURL + '/user-pr/#/playerhome/';
                                                }, 500);

                                            } else {
                                                window.location = baseURL + '/user-pr/#/parentland/';
                                            }
                                        } catch (e) {
                                            console.log(e);
                                        }
                                    } else {
                                        if (path && path.jGId && path.jGId !== '0') {
                                            joinGroupCallingFunction();
                                        }
                                        if (!data['IsFirstLogin']) {
                                            API.get("/Register/GetDefaultEventId").then(function (datae) {
                                                if (eventMetaId !== undefined && eventMetaId !== null && eventMetaId !== "") {
                                                    window.location = baseURL + "/user-p#/event?eid=" + eventMetaId;
                                                }
                                                else if (datae > 0) {
                                                    localStorage._JoinToEventMetaId = datae;
                                                    window.location = baseURL + "/user-p#/event?eid=" + localStorage._JoinToEventMetaId;
                                                }
                                                else if (localStorage['_SelectedSportsName'] === "Physical Education") {
                                                    window.location = baseURL + "/user-p#/activitylogentry";
                                                }
                                                else {
                                                    window.location = baseURL + "/user-p#/playerhome";
                                                }
                                            });
                                        } else {
                                            if (eventMetaId && eventMetaId !== "0") {
                                                window.location = baseURL + "/user-p#/event?eid=" + eventMetaId;
                                            }
                                            else if (localStorage['_SelectedSportsName'] === "Physical Education") {
                                                window.location = baseURL + "/user-p#/activitylogentry";
                                            }
                                            else {
                                                window.location = baseURL + '/user-p#/playerhome';
                                            }
                                        }
                                    }
                                }
                            });
                    }

                });
            }

        }]);

    /**** org coach role service ***/
    module.factory('LicenseAndRoleService', ['API', '$http',
        function (API, $http) {
            var service = {
                setUserSession: function (params) {
                    return $.post(baseURL + "/User/SetUserSession", params);
                },
                getOrgActiveLicense: function (orgId) {
                    return API.get("/License/OrganizationActiveLicense/" + orgId + "/true");
                },
                getPlayerActiveLicense: function () {
                    return API.get("/License/PlayerLicenseGet");
                },
                hasRentalReservationPackage: function (psOrgId, redirectUrl) {
                    var isCoachBasic = localStorage._LicenseType === 'coachbasic' ? true : false;
                    var bool = false;
                    if (!isCoachBasic && localStorage._Packages && localStorage._Packages.indexOf("rentalreservation") > -1) {
                        if (psOrgId && psOrgId !== '0') {
                            var org = global.getMatchedPropertyByProperty(JSON.parse(localStorage._Roles)["ROLELIST"], "OrganizationId", psOrgId);
                            if (org) {
                                bool = true;
                            }
                        }
                        else {
                            bool = true;
                        }
                    }

                    if (bool) {
                        window.open(redirectUrl, '_self');
                    }
                    else {
                        window.location = baseURL + '/admin-c#/errorReservation';
                    }
                }
            };
            return service;
        }]);

})(angular.module('AccountModule'));