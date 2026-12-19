


(function (module) {

    module.controller('ResendVerificationLinkCtrl', ['$scope', '$http', 'blockUI', '$timeout', '$window', '$compile', 'vcRecaptchaService', function ($scope, $http, blockUI, $timeout, $window, $compile, vcRecaptchaService) {

        $window.document.title = "Verification Link";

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
            $("#captchaResendId").html("").append(html);
            $compile($("#captchaResendId").contents())($scope);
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

        $scope.submitResendForm = function () {
            $scope.modelErrors = [];
            if ($scope._m["Email"] === '') {
                $scope.modelErrors.push('Email cannot be empty.');
                $(".error-msgResend").show();
                return;
            }
            else if (!global.isValidEmail($scope._m["Email"])) {
                $scope.modelErrors.push('Email is not valid.');
                $(".error-msgResend").show();
                return;
            }

            var isModelValid = true;

            if (isModelValid) {

                $scope._m.RecaptchaResponse = $scope.response;
                if (!$scope._m.RecaptchaResponse) {
                    $scope.modelErrors.push('To continue, please check the "i am not a robot"');
                    $(".error-msgResend").show();
                    return;
                }
                var commonBlock = blockUI.instances.get('commonBlockUI');
                commonBlock.start('Submitting..');
                $http.post(apiURL + '/Account/ResendEmailConfirmation', JSON.stringify($scope._m)).then(function (r, s) {
                    $timeout(function () {
                        alert('Please check your email for confirmation link.');
                        $('#resendModal').modal('hide');
                        $('#resendVerificationModal').modal('hide');
                        $scope._m = {};
                        //grecaptcha.reset();
                        vcRecaptchaService.reload($scope.widgetId);
                        commonBlock.stop();
                    }, 1000);

                }, function (r, s) {
                    console.log(r);
                    $timeout(function () {
                        if (r != null) {
                            $scope.modelErrors = global.parseError(r.data);
                            $(".error-msgResend").show();
                            // grecaptcha.reset();
                            vcRecaptchaService.reload($scope.widgetId);
                            commonBlock.stop();
                        }
                    }, 1000);
                });
            }
        }
    }]);
})(angular.module('AccountModule'));