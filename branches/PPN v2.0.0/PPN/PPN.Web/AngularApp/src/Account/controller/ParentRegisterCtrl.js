

(function (module) {

    module.controller("ParentRegisterCtrl", ['$scope', '$http', '$timeout', 'API', 'DOBService', '$location', 'blockUI',
    function ($scope, $http, $timeout, API, DOBService, $location, blockUI) {

        $scope.isRegForm = true;
        var baseUrl = $('base').first().attr("href");
        var path = $location.search();

        $scope._m = {
            UserName: '',
            LastName: '',
            Email: '',
            Password: '',
            ConfirmPassword: '',
            MemberType: 3,
            FirstName: '',
            LastName: '',
            Gender: 'M',
            DateOfBirth: "",//tenYearBack,
            SportsId: 1,
            HeightFeet: 0,
            HeightInch: 0,
            Weight: 0,
            Stayinformed: false,
            HighSchoolGraduation: '',
            WeightUnit: '10',
            EditionId: 3,
            RecaptchaResponse: '',
            JoinOrgId: '',
            TeamCode: '',
            dob:''
        };

        if (path && path.email) {
            $scope._m.Email = path.email;
        }
        // DOB
        $scope.dob = "";

        var nowDate = new Date();
        $scope.maxDobDate = (nowDate.getUTCFullYear() - 1) + "-12-31";
        var tenYearBack = '01/02/' + (parseInt(nowDate.getUTCFullYear()) - 10);  //new Date(nowDate.setYear(nowDate.getFullYear() - 10)); // // MM/dd/yyyy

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
                ForceRegister: false
            };
        };

        $scope.isError = false;
        $scope.isShowWaitMsg = false;

        $scope.dummyImage = baseURL + "/Content/assets/images/ppn/user.jpg";
        var tempForce = false;
        $scope.isError = false;

        var setLoding = function () {
            $('#DisableDivTwo').fadeTo('slow', .6);
            $('#DisableDivTwo').append('<div style="background-color:#E6E6E6;position: absolute;top:0;left:0;width: 100%;height:300%;z-index:1001;-moz-opacity: 0.8;opacity:.80;filter: alpha(opacity=80);" id="removeDivTwo"><img src="WebContent/images/loading.gif" style="background-color:Aqua;position:fixed; top:40%; left:46%;" /></div>');
        };
        var removeLoding = function () {
            $('#DisableDivTwo').attr("style", "");
            $("#removeDivTwo").attr("style", "");
            $("#removeDivTwo").remove();
        };

        $scope.registerSave = function (force) {
            setLoding();
            $scope.isError = false;
            setTimeout(function () { save() }, 700);
            function save() {
                $scope._m.RecaptchaResponse = ($("#g-recaptcha-response") != undefined) ? $("#g-recaptcha-response").val() : '';
               // console.log('here');
               // console.log($scope._m.dob);
                if (!$scope._m.dob) {
                    $("#DisableDivTwo").css("opacity", "1");
                    $("#removeDivTwo").remove();
                    $scope.isError = true;
                    $scope.errorHtml = "Date of birth is not valid.";
                    $scope.$apply();
                    return;
                }
                else {
                    $scope._m.DateOfBirth = moment.utc($scope._m.dob).format('MM/DD/YYYY');
                }
                console.log(JSON.stringify($scope._m));
               //return;
                $http.post(apiURL + '/Register/RegisterV2', JSON.stringify($scope._m)).success(function (data, s) {
                    removeLoding();
                    if (data && data.IsError === false) {
                        $scope.isError = false;
                        $scope.TempUserName = $scope._m.FirstName + ' ' + $scope._m.LastName;
                        $scope.TempEmail = $scope._m.Email;
                        $scope.isRegForm = false;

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

                }).error(function (data, statusCode) {
                    removeLoding();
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
                    }
                });
            };
        };

        $scope.registerParent = function () {
            $scope.registerSave();
        };


        //for register section

        $(document).ready(function () {
            var reqWidth = $('.reg-wrapper').width();
            setTimeout(function () {
                $('.reg-wrapper').css({ 'height': $('.reg-div1').height() + 650 });
            }, 1000);
        });


        $timeout(function () {

            // $("#removeDivTwo").remove();
            // $('#DisableDivTwo').fadeTo('slow', .6);
            // $('#DisableDivTwo').append('<div style="background-color:#E6E6E6;position: absolute;top:0;left:0;width: 100%;height:300%;z-index:1001;-moz-opacity: 0.8;opacity:.80;filter: alpha(opacity=80);" id="removeDivTwo"><img src="WebContent/images/loading.gif" style="background-color:Aqua;position:fixed; top:40%; left:46%;" /></div>');

            //$scope.TempUserName = 'mahesh' + ' ' + 'thakur';
            //$scope.TempEmail = 'mahesh3thakur@gmail.com';
            //$scope.isRegForm = false;
        }, 5000);


		$scope.calculateBmi = function () {
			console.log('called');

			if ($scope._m.HeightFeet > 7) {
				$scope._m.HeightFeet = 7;
			}
			if ($scope._m.HeightInch > 11) {
				$scope._m.HeightInch = 11;
			}
			if ($scope._m.Weight > 700) {
				$scope._m.Weight = 700;
			}
			caclBMI();
		};

    }]);

})(angular.module('AccountModule'));