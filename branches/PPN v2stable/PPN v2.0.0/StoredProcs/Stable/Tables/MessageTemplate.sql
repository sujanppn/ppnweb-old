Update MessageTemplate Set Body = '<p>Do not reply to this message. Your message will not be received.</p>' + Body

Update MessageTemplate Set Body = Body + '<br/><br/><p>Don''t want to receive email from us? <a href="%WEBURL%/Unsubscribe/%UnsubEmail%">Unsubscribe</a></p>'


-----------------------------------------------------------------1-18-2016 ---------------------------------------
Update MessageTemplate Set Body = REPLACE(Body, '%WEBURL%/Unsubscribe/%UnsubEmail%','%WEBURL%/Unsubscribe?Id=%UnsubEmail%')
Update MessageTemplate Set Body = REPLACE(Body, '%WebURL%','%WEBURL%')


--------------------------------------------------------1-20-2016 ---------------------------------------

Update NotificationTemplate Set Text = '%USERNAME% signed up for "%EVENTNAME%"', SelfText = 'Congratulations! You have signed up for "%EVENTNAME%"' Where Code ='CAL0005'
Update NotificationTemplate Set Text = '%USERNAME% cancelled sign-up for %EVENTNAME%', SelfText = 'You have cancelled sign-up for %EVENTNAME%' Where Code ='CAL0016'