// Entry point for the build script in your package.json

import '@hotwired/turbo-rails'
import * as ActiveStorage from "@rails/activestorage"
import * as bootstrap from 'bootstrap'
import './bootstrap-tabs'
import './controllers'
import './datatables'
import './multiselect'
import 'trix'
import '@rails/actiontext'

bootstrap

ActiveStorage.start()
