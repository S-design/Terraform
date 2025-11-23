import { Context, APIGatewayProxyResultV2, APIGatewayProxyEventV2 }
  from 'aws-lambda'

import {
  responseToApiGw,
  timestampText,
} from './common'

// API methods
export const healthcheckGetHandler = async (event: APIGatewayProxyEventV2): Promise<APIGatewayProxyResultV2> => {
  console.log('healthcheckGetHandler called: event:', event)
  const responseData = {
    timestamp: timestampText(),
    success: 'Hello'
  }
  return responseToApiGw(200, responseData)
}

export const gigsListHandler = async (event: APIGatewayProxyEventV2, context: Context): Promise<APIGatewayProxyResultV2> => {
  console.log('gigsListHandler invoked')
  const responseData = {
    status: 'ok',
    list: [ 'Rolling Stones', 'The Doors', 'The Beatles' ],
  }
  return responseToApiGw(200, responseData)
}

export const postGigsHandler = async (event: APIGatewayProxyEventV2, context: Context): Promise<APIGatewayProxyResultV2> => {
  console.log('postGigsHandler invoked', event, context)
  console.log(event)
  const body = event.body ? JSON.parse(event.body) : {}
  const gigId = body.gigId || 'NOT_SET'
  const gigLocation = body.gigLocation || 'NOT_SET'
  console.log(`PARAMS: gigId = ${gigId}`)
  console.log(`PARAMS: gigLocation = ${gigLocation}`)

  const responseData = {
    status: 'ok'
  }

  return responseToApiGw(200, responseData)
}

const myDatabaseCall = () => {
  throw new Error('I have sensitive data')
}

export const badHandler  = async (event: APIGatewayProxyEventV2, context: Context): Promise<APIGatewayProxyResultV2> => {
  try {
    
    const result = myDatabaseCall()
    return result // this won't happen!
    
  } catch (error) {
    console.log('Never send the error out!', error)
    const errResponse = {
      status: 'Error',
      message: 'There was an error, please contact support'
    }

    return responseToApiGw(500, errResponse)
  }
}
