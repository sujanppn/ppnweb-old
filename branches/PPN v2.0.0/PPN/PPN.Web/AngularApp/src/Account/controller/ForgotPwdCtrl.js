


(function (module) {

    module.controller('ForgotPwdCtrl', ['$scope', '$http', 'blockUI', '$timeout', '$window', '$compile', 'vcRecaptchaService', function ($scope, $http, blockUI, $timeout, $window, $compile, vcRecaptchaService) {

        $window.document.title = "Forgot Password";

        $scope._m = {
            Email: '',
            RecaptchaResponse: '',
            key: '6Lczlv8SAAAAAMFSqs4Ezxh2mIBiol_Gcw9V1k5D'
        }

        $scope.modelErrors = [];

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

        $scope.submitForm = function () {
            $scope.modelErrors = [];
            if ($scope._m["Email"] == '') {
                $scope.modelErrors.push('Email cannot be empty.');
                $(".error-msgPwd").show();
                return;
            }
            else if (!global.isValidEmail($scope._m["Email"])) {
                $scope.modelErrors.push('Email is not valid.');
                $(".error-msgPwd").show();
                return;
            }


            var isModelValid = true;

            if (isModelValid) {

                $scope._m.RecaptchaResponse = $scope.response;

                if (!$scope._m.RecaptchaResponse) {
                    $scope.modelErrors.push('To continue, please check the "i am not a robot" ');
                    return;
                }
                var commonBlock = blockUI.instances.get('commonBlockUI');
                commonBlock.start('Submitting..');

                $http.post(apiURL + '/Account/ForgotPassword', JSON.stringify($scope._m)).then(function (r, s) {

                    $timeout(function () {
                        alert('Please check your email for new password.');
                        $('#pwdModal').modal('hide');
                        $('#forgetPasswordModal').modal('hide');
                        $scope._m = {};
                        //if (location.pathname == 'Web/Home') { location.reload(); } else { location.assign(baseURL + '/Web/Home'); }
                        // grecaptcha.reset();
                        vcRecaptchaService.reload($scope.widgetId);
                    }, 1000);
                    commonBlock.stop();
                }, function (r, s) {
                    //console.log(r);
                    $timeout(function () {
                        if (r != null) {
                            $scope.modelErrors = global.parseError(r.data);
                            $(".error-msgPwd").show();
                            // grecaptcha.reset();
                            vcRecaptchaService.reload($scope.widgetId);
                        }
                    }, 1000);
                    commonBlock.stop();
                });
            }
        }

    }]);

})(angular.module('AccountModule'));